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

  /// The Map's room with the panel at half, on some ground.
  static func room(_ latitude: Double, _ longitude: Double, scale: Double = 100) -> WeatherRadarRoom {
    WeatherRadarRoom(
      width: 357, height: 243, pointsPerDegree: scale,
      middle: MeshWXCoordinate(latitude: latitude, longitude: longitude)
    )
  }

  static func room(_ point: MeshWXCoordinate, scale: Double = 100) -> WeatherRadarRoom {
    room(point.latitude, point.longitude, scale: scale)
  }

  static func home(
    zoom: Int = 0, place: WeatherPlace = austin, places: [MeshWXPlace] = towns
  ) -> WeatherRadarLook {
    .home(place: place, tiles: [P.held(WeatherRadarSquare.own(place, zoom: zoom))], now: now, places: places)
  }

  static func pan(
    _ look: WeatherRadarLook, _ latitude: Double, _ longitude: Double, tiles: [WeatherStoredRadarTile] = [],
    places: [MeshWXPlace] = []
  ) -> WeatherRadarLook {
    look.following(room(latitude, longitude), zoom: nil, place: austin, tiles: tiles, now: now, places: places)
  }

  /// A look on a square, as if a pan had ended on its middle.
  static func look(on square: MeshWXRadarTile) -> WeatherRadarLook {
    let middle = WeatherRadarSquare.middle(square)
    return WeatherRadarLook(square: square, point: middle, seenFrom: middle, isHome: false)
  }

  static func tile(_ south: Double, _ west: Double, _ zoom: Int = 0) -> MeshWXRadarTile {
    MeshWXRadarTile(south: south, west: west, zoom: zoom)
  }

  // MARK: - Panning

  @Test
  func `from Austin to Houston the square is Houston's`() {
    for (zoom, square) in [(0, Self.tile(29, -96)), (1, Self.tile(28, -98, 1))] {
      let look = Self.pan(Self.home(zoom: zoom), Self.houston.latitude, Self.houston.longitude, places: Self.towns)
      #expect(look.square == square)
      #expect(look.spot?.name == "Houston")
      #expect(look.point == Self.houston)
      #expect(!look.isHome)
    }
    // Austin's widest square has Houston well inside, so it stays, and the page is about Houston.
    let wide = Self.pan(Self.home(zoom: 2), Self.houston.latitude, Self.houston.longitude, places: Self.towns)
    #expect(wide.square == Self.tile(28, -100, 2))
    #expect(wide.spot?.name == "Houston")
    // From farther away the widest is Houston's own.
    let far = Self.pan(Self.look(on: Self.tile(28, -84, 2)), Self.houston.latitude, Self.houston.longitude)
    #expect(far.square == Self.tile(24, -100, 2))
  }

  @Test
  func `a pan changes the ground and never the size`() {
    for zoom in 0...2 {
      for scale in [1.0, 20, 100, 5000] {
        let look = Self.home(zoom: zoom).following(
          Self.room(40, -80, scale: scale), zoom: nil, place: Self.austin, tiles: [], now: Self.now, places: []
        )
        #expect(look.square == MeshWXRadarTile.containing(latitude: 40, longitude: -80, zoom: zoom))
      }
    }
  }

  @Test
  func `the square stays up to 0,35 of its span from its middle, and goes just past it`() {
    let start = Self.look(on: Self.tile(29, -99))
    #expect(Self.pan(start, 30, -97.31).square == Self.tile(29, -99))
    #expect(Self.pan(start, 30, -97.29).square == Self.tile(29, -98))
    #expect(Self.pan(start, 30.69, -98).square == Self.tile(29, -99))
    #expect(Self.pan(start, 30.71, -98).square == Self.tile(30, -99))
  }

  @Test
  func `a pan back and forth over a lattice line changes nothing`() {
    var look = Self.look(on: Self.tile(29, -99))
    for longitude in [-97.55, -97.45, -97.55, -97.4, -97.6] {
      look = Self.pan(look, 30, longitude)
      #expect(look.square == Self.tile(29, -99))
    }
  }

  @Test
  func `a new size takes the square round the middle`() {
    let out = Self.home().following(
      Self.room(Self.houston, scale: 40), zoom: .zoomOut, place: Self.austin, tiles: [], now: Self.now, places: []
    )
    #expect(out.square == Self.tile(28, -98, 1))
    let inwards = out.following(
      Self.room(32.78, -96.80, scale: 200), zoom: .zoomIn, place: Self.austin, tiles: [], now: Self.now, places: []
    )
    #expect(inwards.square == Self.tile(32, -98))
  }

  @Test
  func `the middle is always at least 0,15 of the span inside`() {
    var random = SystemRandomNumberGenerator()
    for zoom in 0...2 {
      var look = Self.look(on: WeatherRadarSquare.own(Self.austin, zoom: zoom))
      let margin = 0.15 * look.square.spanDegrees - 1e-6
      for index in 0..<200 {
        // Near the last middle and far from it in turn, clear of 180 degrees.
        let latitude = index % 2 == 0
          ? Double.random(in: -80...80, using: &random)
          : min(max(look.point.latitude + Double.random(in: -3...3, using: &random), -80), 80)
        let longitude = index % 2 == 0
          ? Double.random(in: -170...170, using: &random)
          : min(max(look.point.longitude + Double.random(in: -3...3, using: &random), -170), 170)
        let held = P.held(MeshWXRadarTile.containing(latitude: latitude + 0.5, longitude: longitude, zoom: zoom))
        look = Self.pan(look, latitude, longitude, tiles: [held])
        #expect(latitude - look.square.south >= margin && look.square.north - latitude >= margin)
        #expect(longitude - look.square.west >= margin && look.square.east - longitude >= margin)
      }
    }
  }

  // MARK: - Ground with a picture

  @Test
  func `back at 95,35 W from either side the square with the recent picture is taken`() {
    let held = Self.tile(30, -96)
    for start in [Self.tile(29, -99), Self.tile(29, -93)] {
      func back(_ tiles: [WeatherStoredRadarTile]) -> MeshWXRadarTile {
        Self.pan(Self.look(on: start), 30.4, -95.35, tiles: tiles).square
      }
      #expect(back([]) == Self.tile(29, -96))
      #expect(back([P.held(held)]) == held)
      // Newest quarter hour first, then the nearest.
      #expect(back([P.held(held), P.held(Self.tile(29, -96), minutesOld: 20)]) == held)
      #expect(back([P.held(held), P.held(Self.tile(29, -96))]) == Self.tile(29, -96))
    }
  }

  @Test
  func `not when that picture is thirty minutes old`() {
    func back(_ minutesOld: UInt32) -> MeshWXRadarTile {
      // The page is read two minutes after the newest picture.
      Self.pan(
        Self.look(on: Self.tile(29, -99)), 30.4, -95.35, tiles: [P.held(Self.tile(30, -96), minutesOld: minutesOld - 2)]
      ).square
    }
    #expect(back(29) == Self.tile(30, -96))
    #expect(back(30) == Self.tile(29, -96))
  }

  @Test
  func `nor when the square is not a candidate`() {
    let look = Self.pan(
      Self.look(on: Self.tile(29, -99)), 30.2, -95.35, tiles: [P.held(Self.tile(30, -96)), P.held(Self.tile(28, -98, 1))]
    )
    #expect(look.square == Self.tile(29, -96))
  }

  // MARK: - The edges of the world

  @Test
  func `a longitude past 180 is the same ground`() {
    for turn in [-360.0, 360, 720] {
      let look = Self.pan(Self.home(), 29.75, -95.375 + turn, places: Self.towns)
      #expect(look == Self.pan(Self.home(), 29.75, -95.375, places: Self.towns))
    }
    // The short way round: a map counting on past 180 has not moved.
    let edge = Self.look(on: Self.tile(50, 178))
    #expect(Self.pan(edge, 51, -181).square == edge.square)
  }

  @Test
  func `at 179,9, −179,9 and −180 the square is inside the range, at each size`() {
    for zoom in 0...2 {
      for longitude in [179.9, -179.9, -180, 180] {
        let look = Self.pan(Self.home(zoom: zoom), 51, longitude)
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
      let look = Self.pan(Self.home(), latitude, longitude)
      #expect(look.square == Self.home().square)
      #expect(look.spot?.name == "Austin")
      #expect(WeatherRadarLook.looking(
        at: Self.room(latitude, longitude), place: Self.austin, tiles: [], now: Self.now, places: []) == nil)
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
    #expect(look.seenFrom == WeatherRadarSquare.middle(look.square))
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
    let away = Self.pan(home, 30.1, -98)
    #expect(away.square == P.closest)
    #expect(away.kept(place: beyond, places: []) == away)
    // The size is kept.
    #expect(Self.home(zoom: 1).kept(
      place: F.place(Self.houston, label: "Houston, TX"), places: []).square == Self.tile(28, -98, 1))
  }

  @Test
  func `after any gesture the look is no longer home`() throws {
    let home = Self.home()
    #expect(!Self.pan(home, 30, -98).isHome)
    #expect(!home.following(
      Self.room(30, -98, scale: 101), zoom: .zoomIn, place: Self.austin, tiles: [], now: Self.now, places: []).isHome)
    #expect(try !#require(home.moved(.north, place: Self.austin, places: [])).isHome)
    #expect(try !#require(home.resized(by: 1, place: Self.austin, places: [])).isHome)
  }

  // MARK: - The name

  @Test
  func `a nudge keeps the name and the sentence`() {
    let shown = Self.pan(Self.home(), Self.houston.latitude, Self.houston.longitude, places: Self.towns).framed
    #expect(shown.square == Self.tile(29, -96) && shown.spot?.name == "Houston")
    let nudged = Self.pan(shown, 30.1, -95, places: Self.towns)
    #expect(nudged.spot == shown.spot)
    #expect(nudged.point == shown.point)
    // Without the rule the title would change under a square that stays.
    #expect(WeatherRadarSpot.at(
      MeshWXCoordinate(latitude: 30.1, longitude: -95), zoom: 0, place: Self.austin, places: Self.towns
    )?.name != "Houston")
  }

  @Test
  func `nudges add up`() {
    var look = Self.pan(Self.home(), Self.houston.latitude, Self.houston.longitude, places: Self.towns).framed
    look = Self.pan(look, 30.15, -95, places: Self.towns)
    #expect(look.spot?.name == "Houston")
    look = Self.pan(look, 30.3, -95, places: Self.towns)
    #expect(look.square == Self.tile(29, -96))
    #expect(look.spot?.name != "Houston")
  }

  @Test
  func `a pan inside one square from San Antonio to Austin renames`() {
    let start = Self.pan(Self.look(on: P.middle), 29.42, -98.49, places: Self.towns)
    #expect(start.square == P.middle && start.spot?.name == "San Antonio")
    let end = Self.pan(start, 30.27, -97.74, places: Self.towns)
    #expect(end.square == P.middle && end.spot?.name == "Austin")
  }

  // MARK: - The size

  @Test
  func `a map zoomed far out opens on the widest, and close in on the closest`() throws {
    func looking(_ scale: Double) throws -> WeatherRadarLook {
      try #require(WeatherRadarLook.looking(
        at: Self.room(Self.houston, scale: scale), place: Self.austin, tiles: [], now: Self.now, places: []))
    }
    let far = try looking(5)
    #expect(far.square == Self.tile(24, -100, 2) && far.isSmall && !far.isHome)
    #expect(far.point == Self.houston && far.seenFrom == Self.houston)
    let near = try looking(400)
    #expect(near.square == Self.tile(29, -96) && !near.isSmall)
    #expect(try looking(40).square == Self.tile(28, -98, 1))
  }

  @Test
  func `the widest square is small below 0,6 of the room`() throws {
    let one = try #require(WeatherRadarFit.fill(zoom: 2, room: Self.room(32, -96, scale: 1)))
    func look(_ fill: Double, zoom: Int) -> WeatherRadarLook {
      Self.home(zoom: zoom).following(
        Self.room(32, -96, scale: fill / one), zoom: nil, place: Self.austin, tiles: [], now: Self.now, places: [])
    }
    #expect(look(0.59, zoom: 2).isSmall)
    #expect(!look(0.61, zoom: 2).isSmall)
    #expect(!look(0.1, zoom: 1).isSmall)
    #expect(!look(0.59, zoom: 2).framed.isSmall)
  }

  // MARK: - VoiceOver

  @Test
  func `moving east and west again comes back, name included`() throws {
    for start in [Self.home(), Self.home(zoom: 1), Self.home(zoom: 2)] {
      let east = try #require(start.moved(.east, place: Self.austin, places: Self.towns))
      #expect(east.square == MeshWXRadarTile(
        south: start.square.south, west: start.square.west + start.square.spanDegrees / 2, zoom: start.square.zoom))
      #expect(east.spot?.name != "Austin")
      let back = try #require(east.moved(.west, place: Self.austin, places: Self.towns))
      #expect(back.square == start.square)
      #expect(back.spot == start.spot)
    }
  }

  @Test
  func `the size actions keep the ground`() throws {
    let start = Self.pan(Self.home(), Self.houston.latitude, Self.houston.longitude, places: Self.towns)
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
