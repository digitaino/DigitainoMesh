import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// Which square the radar page is about as the person moves the map (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar look")
struct WeatherRadarLookTests {
  typealias F = WeatherRadarScreenTests
  typealias P = WeatherRadarPageTests

  static let now = P.now
  /// The part of the list round Texas and Louisiana, where these tests look.
  static let towns = MeshWXTables.shared.places.filter { (24...36).contains($0.lat) && (-106 ... -88).contains($0.lon) }
  static let austin = F.place()
  static let houston = MeshWXCoordinate(latitude: 29.76, longitude: -95.37)

  /// The radar page's resting room on his phone, on some ground, at a scale that shows the closest square
  /// about whole.
  static func room(_ latitude: Double, _ longitude: Double, scale: Double = 178) -> WeatherRadarRoom {
    WeatherRadarRoom(
      width: 357, height: 455, pointsPerDegree: scale,
      middle: MeshWXCoordinate(latitude: latitude, longitude: longitude)
    )
  }

  static func room(_ point: MeshWXCoordinate, scale: Double = 178) -> WeatherRadarRoom {
    room(point.latitude, point.longitude, scale: scale)
  }

  /// The room with a square framed in it, then moved by parts of its span, and zoomed.
  static func framed(
    _ square: MeshWXRadarTile, north: Double = 0, east: Double = 0, zoomed: Double = 1
  ) throws -> WeatherRadarRoom {
    let middle = moved(square, north: north, east: east)
    let fit = try #require(WeatherRadarFit.scale(of: square, in: room(middle)))
    return room(middle, scale: fit * zoomed)
  }

  /// The middle of a framed square, moved by parts of its span.
  static func moved(_ square: MeshWXRadarTile, north: Double = 0, east: Double = 0) -> MeshWXCoordinate {
    var middle = WeatherRadarFit.middle(of: square)
    middle.latitude += north * square.spanDegrees
    middle.longitude += east * square.spanDegrees
    return middle
  }

  static func home(
    zoom: Int = 0, place: WeatherPlace = austin, places: [MeshWXPlace] = towns
  ) -> WeatherRadarLook {
    .home(place: place, tiles: [P.held(WeatherRadarSquare.own(place, zoom: zoom))], now: now, places: places)
  }

  /// A pan that ended with the map on this ground. Without a start it began with the square framed.
  static func rest(
    _ look: WeatherRadarLook, _ latitude: Double, _ longitude: Double, from start: MeshWXCoordinate? = nil,
    tiles: [WeatherStoredRadarTile] = [], places: [MeshWXPlace] = []
  ) -> WeatherRadarLook {
    look.following(
      room(latitude, longitude), from: start, isZoom: false, place: austin, tiles: tiles, now: now, places: places)
  }

  /// A drag of the framed square by parts of its span.
  static func drag(
    _ look: WeatherRadarLook, north: Double = 0, east: Double = 0, tiles: [WeatherStoredRadarTile] = []
  ) -> WeatherRadarLook {
    let end = moved(look.square, north: north, east: east)
    return rest(look, end.latitude, end.longitude, tiles: tiles)
  }

  /// A look on a square, framed.
  static func look(on square: MeshWXRadarTile) -> WeatherRadarLook {
    WeatherRadarLook(square: square, point: WeatherRadarSquare.middle(square), isHome: false)
  }

  /// The square some steps, halves of the span, away.
  static func step(_ square: MeshWXRadarTile, north: Double = 0, east: Double = 0) -> MeshWXRadarTile {
    let step = square.spanDegrees / 2
    return MeshWXRadarTile(south: square.south + north * step, west: square.west + east * step, zoom: square.zoom)
  }

  static func tile(_ south: Double, _ west: Double, _ zoom: Int = 0) -> MeshWXRadarTile {
    MeshWXRadarTile(south: south, west: west, zoom: zoom)
  }

  // MARK: - Panning

  @Test
  func `from Austin to Houston the square is Houston's`() {
    // Houston lies a quarter of a degree south of the middle of Austin's closest square: just enough of
    // the smaller span to go a row south as well.
    for (zoom, square) in [(0, Self.tile(28, -96)), (1, Self.tile(28, -98, 1))] {
      let look = Self.rest(Self.home(zoom: zoom), Self.houston.latitude, Self.houston.longitude, places: Self.towns)
      #expect(look.square == square)
      #expect(look.spot?.name == "Houston")
      #expect(look.point == Self.houston)
      #expect(!look.isHome)
    }
  }

  @Test
  func `a drag of an eighth of the frame goes to the next square`() {
    for start in [P.closest, P.middle, P.widest, Self.tile(60, -150), Self.tile(60, -152, 2), Self.tile(-36, 148, 1)] {
      let look = Self.look(on: start)
      for way in [1.0, -1] {
        #expect(Self.drag(look, north: way / 8).square == Self.step(start, north: way), "\(start)")
        #expect(Self.drag(look, east: way / 8).square == Self.step(start, east: way), "\(start)")
        #expect(Self.drag(look, north: way / 8, east: way / 8).square == Self.step(start, north: way, east: way))
      }
    }
  }

  @Test
  func `a tenth returns`() {
    for start in [P.closest, P.middle, P.widest, Self.tile(60, -152, 2)] {
      let look = Self.look(on: start)
      for way in [0.1, -0.1, 0.119, -0.119] {
        #expect(Self.drag(look, north: way).square == start)
        #expect(Self.drag(look, east: way).square == start)
        #expect(Self.drag(look, north: way, east: -way).square == start)
      }
    }
  }

  @Test
  func `a square with a picture can be left with the same drag as one without`() {
    for start in [P.closest, P.middle, P.widest] {
      for way in [0.125, -0.125] {
        let tiles = [P.held(start)]
        #expect(Self.drag(Self.look(on: start), east: way, tiles: tiles).square
          == Self.drag(Self.look(on: start), east: way).square)
        #expect(Self.drag(Self.look(on: start), north: way, tiles: tiles).square != start)
      }
    }
  }

  @Test
  func `a long drag never ends behind where it began, and returns by at most a quarter span`() {
    var random = WeatherRadarSeededRandom(seed: 68)
    for zoom in 0...2 {
      for _ in 0..<2000 {
        let start = MeshWXCoordinate(
          latitude: Double.random(in: -60...60, using: &random), longitude: Double.random(in: -140...140, using: &random))
        let square = MeshWXRadarTile.containing(latitude: start.latitude, longitude: start.longitude, zoom: zoom)
        let span = square.spanDegrees
        let north = Double.random(in: -1.5...1.5, using: &random)
        let east = Double.random(in: -1.5...1.5, using: &random)
        let end = MeshWXCoordinate(latitude: start.latitude + north * span, longitude: start.longitude + east * span)
        let look = Self.rest(Self.look(on: square), end.latitude, end.longitude, from: start)
        let middle = WeatherRadarFit.middle(of: look.square)
        for (moved, from, to, at) in [
          (north, start.latitude, end.latitude, middle.latitude), (east, start.longitude, end.longitude, middle.longitude)
        ] where abs(moved) >= WeatherRadarLook.leastPan {
          let way = moved > 0 ? 1.0 : -1
          #expect((at - from) * way > 0)
          // The rows are laid out on the map a little apart from their latitudes.
          #expect((to - at) * way <= 0.26 * span)
        }
      }
    }
  }

  @Test
  func `two flicks in a row are each judged from where they began`() {
    for start in [P.closest, P.middle, P.widest] {
      func flick(_ look: WeatherRadarLook, from: Double, to: Double) -> WeatherRadarLook {
        let end = Self.moved(start, east: to)
        return Self.rest(look, end.latitude, end.longitude, from: Self.moved(start, east: from))
      }
      let first = flick(Self.look(on: start), from: 0, to: 0.15)
      #expect(first.square == Self.step(start, east: 1))
      let second = flick(first, from: 0.15, to: 0.3)
      #expect(second.square == Self.step(start, east: 1))
      #expect(flick(second, from: 0.3, to: 0.15).square == start)
    }
  }

  @Test
  func `a drag along one axis keeps the other`() {
    for start in [P.closest, P.middle, P.widest] {
      let look = Self.look(on: start)
      for long in [0.3, 1.1, 2.4, -0.7] {
        #expect(Self.drag(look, north: 0.11, east: long).square.south == start.south)
        #expect(Self.drag(look, north: long, east: -0.11).square.west == start.west)
      }
    }
  }

  @Test
  func `a new size takes the square round the middle`() {
    let out = Self.home().following(
      Self.room(Self.houston, scale: 90), from: Self.houston, isZoom: true, place: Self.austin, tiles: [],
      now: Self.now, places: [])
    #expect(out.square == Self.tile(28, -98, 1))
    let inwards = out.following(
      Self.room(32.78, -96.80, scale: 200), from: nil, isZoom: true, place: Self.austin, tiles: [], now: Self.now,
      places: [])
    #expect(inwards.square == Self.tile(32, -98))
  }

  // MARK: - The size and the far-out map

  @Test
  func `a pan never changes the size`() {
    for zoom in 0...2 {
      for scale in [1.0, 20, 100, 5000] {
        for latitude in [40.0, 70] {
          let look = Self.home(zoom: zoom).following(
            Self.room(latitude, -80, scale: scale), from: nil, isZoom: false, place: Self.austin, tiles: [],
            now: Self.now, places: [])
          #expect(look.square.zoom == zoom && !look.isFar)
          #expect(look.square.contains(latitude: latitude, longitude: -80))
        }
      }
    }
  }

  @Test
  func `a pan neither enters nor leaves the far-out state`() throws {
    let start = Self.look(on: P.widest)
    // Framed, it is framed again wherever a pan goes.
    let north = Self.rest(start, 60, -96)
    #expect(north.square.zoom == 2 && !north.isFar)
    #expect(!Self.rest(north, 30, -96).isFar)

    let room = try Self.framed(P.widest, zoomed: 0.6)
    let far = start.following(
      room, from: nil, isZoom: true, place: Self.austin, tiles: [], now: Self.now, places: [])
    #expect(far.square == P.widest && far.farScale == room.pointsPerDegree)
    // At 60 degrees north the square is so tall that it would fill the room at that scale.
    let up = far.following(
      Self.room(60, -96, scale: room.pointsPerDegree), from: nil, isZoom: false, place: Self.austin, tiles: [],
      now: Self.now, places: [])
    #expect(up.farScale == far.farScale)
    let back = Self.rest(up, 32, -96)
    #expect(back.farScale == far.farScale && back.square == P.widest)
    #expect(!back.framed.isFar)
  }

  // MARK: - Ground with a picture

  @Test
  func `the nearest square's own picture beats a neighbor's`() {
    // 0.3 of a span on: the next square is the nearest, and Austin's north neighbor is near enough too.
    let end = Self.moved(P.closest, north: 0.3, east: 0.3)
    let next = Self.step(P.closest, north: 1, east: 1)
    let other = Self.tile(29, -95)
    func rest(_ tiles: [WeatherStoredRadarTile]) -> MeshWXRadarTile {
      Self.rest(Self.look(on: P.closest), end.latitude, end.longitude, tiles: tiles).square
    }
    #expect(rest([]) == next)
    #expect(rest([P.held(next, minutesOld: 20), P.held(P.closest)]) == next)
    // On opening too, though the neighbor's is newer.
    func opening(_ tiles: [WeatherStoredRadarTile]) -> MeshWXRadarTile? {
      Self.looking(Self.room(30.4, -95.35), tiles: tiles)?.square
    }
    #expect(opening([P.held(Self.tile(29, -96), minutesOld: 20), P.held(Self.tile(30, -96))]) == Self.tile(29, -96))
    #expect(opening([P.held(Self.tile(30, -96)), P.held(other)]) == Self.tile(30, -96))
  }

  @Test
  func `a neighbor's recent picture ahead beats none`() {
    // From 97 W to 95.35 W at 30.4 N: the nearest is 30 N, 95 W.
    let start = MeshWXCoordinate(latitude: 29.9, longitude: -97)
    func back(_ tiles: [WeatherStoredRadarTile]) -> MeshWXRadarTile {
      Self.rest(Self.look(on: Self.tile(29, -98)), 30.4, -95.35, from: start, tiles: tiles).square
    }
    let nearest = Self.tile(29, -96)
    #expect(back([]) == nearest)
    #expect(back([P.held(Self.tile(30, -96))]) == Self.tile(30, -96))
    #expect(back([P.held(Self.tile(30, -98))]) == nearest)
    // Newest quarter hour first, then the nearest.
    let two = [Self.tile(29, -97), Self.tile(30, -96)]
    #expect(back([P.held(two[0], minutesOld: 20), P.held(two[1])]) == two[1])
    // Another size is no neighbor.
    #expect(back([P.held(Self.tile(28, -98, 1))]) == nearest)
  }

  @Test
  func `not at thirty minutes`() {
    let start = MeshWXCoordinate(latitude: 29.9, longitude: -97)
    func back(_ minutesOld: UInt32) -> MeshWXRadarTile {
      // The page is read two minutes after the newest picture.
      Self.rest(
        Self.look(on: Self.tile(29, -98)), 30.4, -95.35, from: start,
        tiles: [P.held(Self.tile(30, -96), minutesOld: minutesOld - 2)]).square
    }
    #expect(back(29) == Self.tile(30, -96))
    #expect(back(30) == Self.tile(29, -96))
  }

  @Test
  func `not one behind`() {
    // 0.3 of a span on, the square just left is near enough to the middle to be taken for its picture.
    for start in [P.closest, P.middle, P.widest] {
      for way in [0.3, -0.3] {
        let tiles = [P.held(start)]
        #expect(Self.drag(Self.look(on: start), east: way, tiles: tiles).square
          == Self.step(start, east: way > 0 ? 1 : -1))
        #expect(Self.drag(Self.look(on: start), north: way, tiles: tiles).square
          == Self.step(start, north: way > 0 ? 1 : -1))
      }
    }
    // Nor one off the axis of the drag.
    let aside = [P.held(Self.step(P.closest, north: 1, east: 1))]
    #expect(Self.drag(Self.look(on: P.closest), north: 0.11, east: 0.3, tiles: aside).square
      == Self.step(P.closest, east: 1))
  }

  // MARK: - The edges of the world

  @Test
  func `a longitude past 180 is the same ground`() {
    for turn in [-360.0, 360, 720] {
      let look = Self.rest(Self.home(), 29.75, -95.375 + turn, places: Self.towns)
      #expect(look == Self.rest(Self.home(), 29.75, -95.375, places: Self.towns))
    }
    // The short way round: a map counting on past 180 has moved by nothing, or by little.
    let edge = Self.look(on: Self.tile(50, 178))
    #expect(Self.rest(edge, 51, -181).square == edge.square)
  }

  @Test
  func `at 179,9, −179,9 and −180 the square is inside the range, at each size`() {
    for zoom in 0...2 {
      for longitude in [179.9, -179.9, -180, 180] {
        let look = Self.rest(Self.home(zoom: zoom), 51, longitude)
        #expect(look.square.zoom == zoom)
        #expect(look.square.west >= -180 && look.square.east <= 180, "\(longitude)")
        #expect(look.square.contains(latitude: look.point.latitude, longitude: look.point.longitude))
        let middle = WeatherRadarSquare.middle(look.square)
        #expect(MeshWXRadarTile.containing(
          latitude: middle.latitude, longitude: middle.longitude, zoom: zoom) == look.square)
      }
    }
  }

  @Test
  func `a drag over 180 degrees comes out on the other side`() {
    let edge = Self.look(on: Self.tile(50, 178))
    let over = Self.rest(edge, 51, -179.2)
    #expect(over.square == Self.tile(50, -180))
    #expect(Self.rest(over, 51, 179.1).square == edge.square)
  }

  @Test
  func `no move west from the last square`() {
    for zoom in 0...2 {
      let last = Self.look(on: MeshWXRadarTile(south: 48, west: -180, zoom: zoom))
      #expect(last.moved(.west, place: Self.austin, places: []) == nil)
      #expect(!last.canMove(.west))
      #expect(last.moved(.east, place: Self.austin, places: []) != nil)
    }
  }

  @Test
  func `beyond 85 degrees, and with a middle that is not finite, the square stays`() {
    for (latitude, longitude) in [
      (85.1, -98.0), (-86, -98), (.nan, -98), (30, .nan), (30, .infinity), (-.infinity, -98)
    ] {
      let look = Self.rest(Self.home(), latitude, longitude)
      #expect(look == Self.home())
      #expect(Self.looking(Self.room(latitude, longitude)) == nil)
    }
  }

  // MARK: - Home

  @Test
  func `home is the place's own square, with a newer picture of a neighbouring square that contains the place`() {
    // East of Austin's middle, where Houston's squares of both sizes reach.
    let place = F.place(MeshWXCoordinate(latitude: 30.27, longitude: -97.6), label: "Austin, TX")
    for (zoom, houston) in [(1, Self.tile(28, -98, 1)), (2, Self.tile(24, -100, 2))] {
      #expect(houston.contains(latitude: 30.27, longitude: -97.6))
      let own = WeatherRadarSquare.own(place, zoom: zoom)
      #expect(own != houston)
      let tiles = [P.held(own, minutesOld: 40), P.held(houston)]
      #expect(WeatherRadarLook.home(place: place, tiles: tiles, now: Self.now, places: []).square == own)
      // With nothing but the neighbour's, the closest.
      #expect(WeatherRadarLook.home(place: place, tiles: [P.held(houston)], now: Self.now, places: []).square
        == WeatherRadarSquare.own(place, zoom: 0))
    }
  }

  @Test
  func `home takes the size of the newest own picture, else the closest`() {
    func home(_ tiles: [WeatherStoredRadarTile]) -> WeatherRadarLook {
      .home(place: Self.austin, tiles: tiles, now: Self.now, places: [])
    }
    #expect(home([]).square == P.closest)
    #expect(home([P.held(P.closest, minutesOld: 30), P.held(P.widest)]).square == P.widest)
    #expect(home([P.held(P.middle), P.held(P.widest)]).square == P.middle)
    let look = home([])
    #expect(look.isHome && look.point == F.austin && look.spot?.name == "Austin")
    #expect(look.spot?.isPlace == true && !look.isFar)
  }

  @Test
  func `at home the square follows the place past 0,35 of its span, away it does not`() {
    let near = F.place(MeshWXCoordinate(latitude: 30.69, longitude: -98), label: "Near, TX")
    let beyond = F.place(MeshWXCoordinate(latitude: 30.71, longitude: -98), label: "Beyond, TX")
    let home = Self.home()
    let stayed = home.kept(place: near, places: [])
    #expect(stayed.square == P.closest)
    #expect(stayed.spot?.name == "Near" && stayed.point == near.coordinate)
    let followed = home.kept(place: beyond, places: [])
    #expect(followed.square == P.neighbour)
    #expect(followed.isHome && followed.spot?.name == "Beyond")
    let away = Self.drag(home, east: 0.2)
    #expect(away.square != P.closest && !away.isHome)
    #expect(away.kept(place: beyond, places: []) == away)
    // The size is kept.
    #expect(Self.home(zoom: 1).kept(
      place: F.place(Self.houston, label: "Houston, TX"), places: []).square == Self.tile(28, -98, 1))
  }

  @Test
  func `a nudge at home stays home`() {
    // The second place is 0.3 of a span off the middle of the square, which is not the lattice's own for it.
    let off = F.place(MeshWXCoordinate(latitude: 30.6, longitude: -98), label: "Off, TX")
    for place in [Self.austin, off] {
      let home = Self.home().kept(place: place, places: Self.towns)
      #expect(home.square == P.closest && home.isHome)
      for isZoom in [false, true] {
        let end = Self.moved(P.closest, north: 0.1, east: -0.1)
        let nudged = home.following(
          Self.room(end), from: nil, isZoom: isZoom, place: place, tiles: [], now: Self.now, places: [])
        #expect(nudged == home)
      }
    }
    #expect(WeatherRadarSquare.own(off, zoom: 0) != P.closest)
  }

  @Test
  func `the place's own square is home by hand, by VoiceOver out and in, and by Show from another place's page`() throws {
    let home = Self.home()
    let away = Self.drag(home, east: 0.2)
    #expect(!away.isHome)
    let byHand = Self.rest(away, Self.moved(P.closest).latitude, -98, places: Self.towns)
    #expect(byHand == home)

    let out = try #require(home.resized(by: 1, place: Self.austin, places: Self.towns))
    #expect(out.isHome && out.square == P.middle && out.spot?.name == "Austin")
    #expect(out.resized(by: -1, place: Self.austin, places: Self.towns) == home)

    // Asked for from Dallas's page, where the square has a town's name.
    let dallas = F.place(MeshWXCoordinate(latitude: 32.78, longitude: -96.80), label: "Dallas, TX")
    let there = Self.look(on: P.closest).named(for: dallas, places: Self.towns)
    #expect(!there.isHome && there.spot?.name == "San Antonio")
    #expect(there.named(for: Self.austin, places: Self.towns) == home)
    // And the other way: Austin's home is not Dallas's.
    let shown = home.named(for: dallas, places: Self.towns)
    #expect(!shown.isHome && shown.spot?.name == "San Antonio" && shown.spot?.isPlace == false)
  }

  // MARK: - The name

  @Test
  func `the name changes with the square and not before`() {
    let shown = Self.rest(Self.home(), 29.9, Self.houston.longitude, places: Self.towns)
    #expect(shown.square == Self.tile(29, -96) && shown.spot?.name == "Houston")
    // A nudge reads no places.
    #expect(Self.rest(shown, 30.1, -94.9).spot == shown.spot)
    let next = Self.rest(shown, 30, -94.7, places: Self.towns)
    #expect(next.square == Self.tile(29, -95) && next.spot?.name == "Beaumont")
  }

  // MARK: - Opening

  static func looking(
    _ room: WeatherRadarRoom, seen: MeshWXCoordinate? = nil, last: WeatherRadarLook? = nil,
    tiles: [WeatherStoredRadarTile] = [], places: [MeshWXPlace] = []
  ) -> WeatherRadarLook? {
    .looking(
      at: room, seen: seen ?? room.middle, last: last, place: austin, tiles: tiles, now: now, places: places)
  }

  /// The list's panel is higher than the radar page's: what the person sees there has its middle this many
  /// points farther up the map.
  static func seenOnList(_ room: WeatherRadarRoom, points: Double = 85) -> MeshWXCoordinate {
    var middle = room.middle
    middle.latitude += points / room.pointsPerDegree * cos(middle.latitude * .pi / 180)
    return middle
  }

  @Test
  func `a nudge of 10 points keeps square and size`() throws {
    for square in [P.closest, P.middle, P.widest, Self.tile(29, -85), Self.tile(44, -124, 2)] {
      let last = Self.look(on: square)
      for (across, up) in [(10.0, 0.0), (-10, 0), (0, 10), (0, -10), (7, -7)] {
        var room = try Self.framed(square)
        room.middle.longitude += across / room.pointsPerDegree
        room.middle.latitude += up / room.pointsPerDegree * cos(room.middle.latitude * .pi / 180)
        #expect(Self.looking(room, seen: Self.seenOnList(room), last: last) == last)
      }
    }
    // Far out as well, at its own scale.
    let room = try Self.framed(Self.tile(44, -124, 2), zoomed: 0.5)
    var last = Self.look(on: Self.tile(44, -124, 2))
    last.farScale = room.pointsPerDegree
    #expect(Self.looking(room, seen: Self.seenOnList(room), last: last) == last)
  }

  @Test
  func `further it is the ground seen, sized for the radar page's room`() throws {
    let last = Self.look(on: P.closest)
    var room = Self.room(29.5, Self.houston.longitude)
    let look = try #require(Self.looking(room, seen: Self.houston, last: last, places: Self.towns))
    #expect(look.square == Self.tile(29, -96) && look.spot?.name == "Houston")
    #expect(look.point == Self.houston && !look.isHome && !look.isFar)
    // In the list's own room, 170 points less high, the same map would give the closest size's neighbor.
    room = Self.room(Self.houston, scale: 118)
    var list = room
    list.height -= 170
    #expect(WeatherRadarFit.size(in: room) != WeatherRadarFit.size(in: list))
    #expect(Self.looking(room, last: last)?.square.zoom == WeatherRadarFit.size(in: room))
    // The same ground at another size is another square.
    #expect(Self.looking(try Self.framed(P.closest, zoomed: 0.5), last: last)?.square == P.middle)
    // Without a last look the same rule holds.
    #expect(Self.looking(Self.room(Self.houston))?.square == Self.tile(29, -96))
  }

  @Test
  func `the Pacific Northwest far out opens there`() throws {
    let seattle = MeshWXCoordinate(latitude: 47.6, longitude: -122.3)
    let room = Self.room(seattle, scale: 12)
    let look = try #require(Self.looking(room, last: Self.home(), places: MeshWXTables.shared.places))
    #expect(look.square.zoom == 2 && look.square.contains(latitude: 47.6, longitude: -122.3))
    #expect(look.farScale == 12 && look.spot?.name == "Seattle")
  }

  @Test
  func `a map of the country with the place on it opens home`() {
    let kansas = MeshWXCoordinate(latitude: 38, longitude: -97)
    #expect(Self.looking(Self.room(kansas, scale: 6), last: Self.look(on: Self.tile(29, -96))) == nil)
    // Also after the widest square was framed there, and zoomed out from.
    #expect(Self.looking(Self.room(32, -96, scale: 6), last: Self.look(on: P.widest)) == nil)
    // Not so far out it is that part of the country.
    #expect(Self.looking(Self.room(36, -97, scale: 25))?.isFar == true)
  }

  // MARK: - VoiceOver

  @Test
  func `moving east and west again comes back, name included`() throws {
    for start in [Self.home(), Self.home(zoom: 1), Self.home(zoom: 2)] {
      let east = try #require(start.moved(.east, place: Self.austin, places: Self.towns))
      #expect(east.square == MeshWXRadarTile(
        south: start.square.south, west: start.square.west + start.square.spanDegrees / 2, zoom: start.square.zoom))
      // Austin can be the largest town of the next square too, and is a town there.
      #expect(!east.isHome && east.spot?.isPlace == false)
      let back = try #require(east.moved(.west, place: Self.austin, places: Self.towns))
      #expect(back.square == start.square)
      #expect(back.spot == start.spot)
    }
  }

  @Test
  func `the size actions keep the ground`() throws {
    var start = Self.look(on: Self.tile(29, -96))
    start.point = Self.houston
    let out = try #require(start.resized(by: 1, place: Self.austin, places: Self.towns))
    #expect(out.square == Self.tile(28, -98, 1))
    #expect(out.point == Self.houston && out.spot?.name == "Houston")
    #expect(try #require(out.resized(by: -1, place: Self.austin, places: Self.towns)).square == start.square)
  }

  @Test
  func `no move past a pole, no size past the ends`() throws {
    for zoom in 0...2 {
      for (direction, latitude) in [(WeatherRadarLook.Direction.north, 80.0), (.south, -80)] {
        var look = Self.look(on: MeshWXRadarTile.containing(latitude: latitude, longitude: -98, zoom: zoom))
        for _ in 0..<20 {
          guard let next = look.moved(direction, place: Self.austin, places: []) else { break }
          look = next
          #expect(look.square.south >= -90 && look.square.north <= 90)
        }
        #expect(look.moved(direction, place: Self.austin, places: []) == nil)
      }
    }
    #expect(Self.home(zoom: 2).resized(by: 1, place: Self.austin, places: []) == nil)
    #expect(Self.home(zoom: 0).resized(by: -1, place: Self.austin, places: []) == nil)
    #expect(Self.home(zoom: 1).canResize(by: 1) && Self.home(zoom: 1).canResize(by: -1))
  }
}
