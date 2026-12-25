import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The square the Map's radar page is about, and what the page says and asks for it
/// (docs/MESHWX_UI.md §18).
@Suite("Weather radar page")
struct WeatherRadarPageTests {
  typealias F = WeatherRadarScreenTests

  static let now = F.taken.addingTimeInterval(120)
  static let closest = MeshWXRadarTile(south: 29, west: -99, zoom: 0)
  static let middle = MeshWXRadarTile(south: 28, west: -100, zoom: 1)
  static let widest = MeshWXRadarTile(south: 28, west: -100, zoom: 2)
  /// The square north of Austin's own, which also contains Austin.
  static let neighbour = MeshWXRadarTile(south: 30, west: -99, zoom: 0)

  static func held(
    _ square: MeshWXRadarTile, minutesOld: UInt32 = 0, bounds: MeshWXRadarBounds? = nil,
    wet: [(Int, Int, UInt8)] = [], receivedAt: Date = F.taken
  ) -> WeatherStoredRadarTile {
    F.tile(
      south: square.south, west: square.west, zoom: square.zoom, takenMinutes: F.takenMinutes - minutesOld,
      bounds: bounds, wet: wet, receivedAt: receivedAt
    )
  }

  /// The page for a square, looked at from the place unless the ground is given.
  static func page(
    _ square: MeshWXRadarTile, _ tiles: [WeatherStoredRadarTile], spot: WeatherRadarSpot? = austin,
    isHome: Bool = false, isFarOut: Bool = false, now: Date = now
  ) -> WeatherRadarPage {
    let point = spot?.coordinate ?? WeatherRadarSquare.middle(square)
    let look = WeatherRadarLook(
      square: square, point: point, isHome: isHome, spot: spot, isFarOut: isFarOut)
    return .make(look: look, tiles: tiles, now: now)
  }

  static let austin = WeatherRadarSpot(name: "Austin", coordinate: F.austin)
  static let houston = WeatherRadarSpot(
    name: "Houston", coordinate: MeshWXCoordinate(latitude: 29.76, longitude: -95.37))
  /// Houston's square of each size.
  static let houstons = [
    MeshWXRadarTile(south: 29, west: -96, zoom: 0), MeshWXRadarTile(south: 28, west: -98, zoom: 1),
    MeshWXRadarTile(south: 24, west: -100, zoom: 2)
  ]
  static let everyCell = (0..<32).flatMap { row in (0..<32).map { (row, $0, UInt8(1)) } }

  static func area(_ boxes: [WeatherRadarRectangle]) -> Double {
    boxes.map { ($0.north - $0.south) * ($0.east - $0.west) }.reduce(0, +)
  }

  // MARK: - The square

  @Test
  func `the middle is whole degrees and names the same square`() {
    let places: [(Double, Double)] = [
      (30.267, -97.743), (32.78, -96.80), (35.687, -105.938), (18.22, -66.59), (47.61, -122.33),
      (64.84, -147.72), (-0.4, 0.4)
    ]
    for (latitude, longitude) in places {
      for zoom in 0...3 {
        let square = MeshWXRadarTile.containing(latitude: latitude, longitude: longitude, zoom: zoom)
        let middle = WeatherRadarSquare.middle(square)
        #expect(middle.latitude == middle.latitude.rounded() && middle.longitude == middle.longitude.rounded())
        #expect(MeshWXRadarTile.containing(
          latitude: middle.latitude, longitude: middle.longitude, zoom: zoom) == square)
        #expect(!WeatherRadarCard.ask(square: square).wireText.contains("."))
        #expect(WeatherRadarCard.ask(square: square).expectedReply == .radar(tile: square))
      }
    }
  }

  @Test
  func `the page opens on the place's own square with the picture that answers for the place`() {
    func opening(_ tiles: [WeatherStoredRadarTile]) -> MeshWXRadarTile {
      WeatherRadarSquare.opening(place: F.place(), tiles: tiles, now: Self.now)
    }
    #expect(opening([]) == Self.closest)
    #expect(opening([Self.held(Self.middle)]) == Self.middle)
    #expect(opening([Self.held(Self.middle), Self.held(Self.closest)]) == Self.closest)
    // The neighbour's square contains the place, and is not its own.
    #expect(opening([Self.held(Self.neighbour)]) == Self.closest)
    #expect(opening([Self.held(Self.neighbour), Self.held(Self.middle, minutesOld: 30)]) == Self.middle)
    // An old picture is still drawn, so it is still the one to open on; past two hours it is nothing.
    #expect(opening([Self.held(Self.widest, minutesOld: 90)]) == Self.widest)
    #expect(opening([Self.held(Self.widest, minutesOld: 119)]) == Self.closest)
  }

  /// Every row of the lattice at a few longitudes and every column at a few latitudes: the two halves of
  /// the request do not depend on each other.
  @Test
  func `the ask for every lattice square names whole degrees and comes back as the same square`() {
    for zoom in 0...2 {
      let step = 1 << zoom
      let souths = Array(stride(from: -84, through: 84 - 2 * step, by: step))
      let wests = Array(stride(from: -180, through: 180 - 2 * step, by: step))
      let edges = souths.flatMap { south in [-180, -step, 0, 180 - 2 * step].map { (south, $0) } }
        + wests.flatMap { west in [-84, -step, 28].map { ($0, west) } }
      for (south, west) in edges {
        let square = MeshWXRadarTile(south: Double(south), west: Double(west), zoom: zoom)
        let request = WeatherRadarCard.ask(square: square)
        let words = request.wireText.split(separator: " ")
        #expect(words[1] == "\(south + step),\(west + step)")
        #expect(request.expectedReply == .radar(tile: square))
        #expect(MeshWXRadarTile.containing(
          latitude: Double(south + step), longitude: Double(west + step), zoom: zoom) == square)
      }
    }
  }

  @Test
  func `a square kept after a nudge is asked for by its own middle, not by the point`() {
    typealias L = WeatherRadarLookTests
    let look = L.rest(
      L.look(on: Self.closest), 30.6, -97.35, from: MeshWXCoordinate(latitude: 30.5, longitude: -97.4))
    #expect(look.square == Self.closest)
    #expect(MeshWXRadarTile.containing(latitude: 30.6, longitude: -97.35, zoom: 0) != Self.closest)
    let page = WeatherRadarPage.make(look: look, tiles: [], now: Self.now)
    #expect(page.ask.request.wireText == ">radar 30,-98")
  }

  @Test
  func `the ground without a picture is the square less the picture`() {
    let whole = WeatherRadarSquare.uncovered(Self.closest, by: nil)
    #expect(whole == [WeatherRadarRectangle(level: .none, south: 29, west: -99, north: 31, east: -97)])
    #expect(WeatherRadarSquare.uncovered(Self.closest, by: Self.held(Self.closest).knownGround).isEmpty)
    // A wider picture lies over all of it.
    #expect(WeatherRadarSquare.uncovered(Self.closest, by: Self.held(Self.middle).knownGround).isEmpty)
    // The closest picture inside the next square: 16 square degrees less 4, on all four sides.
    let ring = WeatherRadarSquare.uncovered(Self.middle, by: Self.held(Self.closest).knownGround)
    #expect(ring.count == 4)
    #expect(Self.area(ring) == 12)
    // Half covered by the square to the north.
    #expect(WeatherRadarSquare.uncovered(Self.closest, by: Self.held(Self.neighbour).knownGround)
      == [WeatherRadarRectangle(level: .none, south: 29, west: -99, north: 30, east: -97)])
    // A picture of somewhere else covers none of it.
    #expect(WeatherRadarSquare.uncovered(
      Self.closest, by: Self.held(MeshWXRadarTile(south: 40, west: -80, zoom: 0)).knownGround) == whole)
    // A picture of the square itself that stops halfway down.
    let short = Self.held(Self.closest, bounds: MeshWXRadarBounds(row0: 0, row1: 15, col0: 0, col1: 31))
    #expect(WeatherRadarSquare.uncovered(Self.closest, by: short.knownGround)
      == [WeatherRadarRectangle(level: .none, south: 29, west: -99, north: 30, east: -97)])
  }

  // MARK: - The page

  @Test
  func `the square's own picture is shown first, then one of the whole square, then none`() {
    let own = Self.page(Self.middle, [Self.held(Self.widest), Self.held(Self.middle, minutesOld: 20)])
    #expect(own.reach == .own)
    #expect(own.picture?.stored.tile == Self.middle)
    #expect(own.picture?.age.minutes == 22)
    #expect(own.square == Self.middle && own.title == Self.austin)

    // One that stops short of the place is still the square's own.
    let short = Self.page(
      Self.closest, [Self.held(Self.closest, bounds: MeshWXRadarBounds(row0: 0, row1: 5, col0: 0, col1: 31))])
    #expect(short.reach == .own)
    #expect(short.picture?.isPartial == true)
    #expect(short.picture?.summary.here == nil)

    // Zoomed in, the next one out.
    let near = Self.page(Self.closest, [Self.held(Self.widest), Self.held(Self.middle)])
    #expect(near.reach == .whole)
    #expect(near.picture?.stored.tile == Self.middle)
    // A size never outranks a newer picture.
    let stale = Self.page(Self.closest, [Self.held(Self.widest), Self.held(Self.middle, minutesOld: 30)])
    #expect(stale.picture?.stored.tile == Self.widest)

    let none = Self.page(Self.closest, [])
    #expect(none.picture == nil)
    #expect(none.reach == nil)
    #expect(none.loop == .empty)
    // Past two hours nothing is drawn, and the square keeps its size.
    let gone = Self.page(Self.middle, [Self.held(Self.middle, minutesOld: 119)])
    #expect(gone.picture == nil)
    #expect(gone.square == Self.middle)
  }

  @Test
  func `at every size, Austin's dry picture is not on Houston's page`() {
    for (austins, houstons) in zip([Self.closest, Self.middle, Self.widest], Self.houstons) {
      let page = Self.page(houstons, [Self.held(austins)], spot: Self.houston)
      #expect(page.picture == nil && page.reach == nil)
      #expect(page.button == .here)
      #expect(page.emptyLabel == .noPicture)
      #expect(page.emptyLabelGround.count == 1 && page.emptyLabelGround.first?.contains(
        WeatherRadarRectangle(houstons)) == true)
    }
  }

  @Test
  func `with rain in the square it is part, with no reading`() {
    // The closest squares, 99 to 97 and 96 to 94 west, share no ground.
    for (austins, houstons) in zip([Self.middle, Self.widest], Self.houstons.dropFirst()) {
      let page = Self.page(houstons, [Self.held(austins, wet: Self.everyCell)], spot: Self.houston)
      #expect(page.reach == .part)
      #expect(page.picture?.stored.tile == austins)
      #expect(page.button == .here)
      #expect(!page.isFarOut)
      #expect(page.loop == .empty)
      #expect(page.reading == nil && page.isWetInside)
      // Rain only outside the square is not a picture of it.
      let west = Self.held(austins, wet: [(16, 0, 3)])
      #expect(west.isWet(inside: houstons) == (houstons.zoom == 2))
    }
    let away = Self.held(Self.middle, wet: [(16, 0, 3), (16, 15, 3)])
    #expect(Self.page(Self.houstons[1], [away], spot: Self.houston).picture == nil)
  }

  @Test
  func `a part is the newest, then the one with the most of the square, then the nearest in size`() {
    let square = Self.houstons[1]
    let half = Self.held(Self.middle, wet: Self.everyCell)
    // Austin's widest covers all of 98 to 94 west, and is cut here to its western three quarters.
    let more = Self.held(
      Self.widest, bounds: MeshWXRadarBounds(row0: 0, row1: 31, col0: 0, col1: 19), wet: Self.everyCell)
    #expect(Self.page(square, [half, more]).picture?.stored == more)
    // A newer one of less ground.
    let newer = Self.held(Self.houstons[0], wet: Self.everyCell)
    #expect(Self.page(square, [Self.held(Self.middle, minutesOld: 20, wet: Self.everyCell), newer])
      .picture?.stored == newer)
    // Two of the same ground: the one nearest in size.
    let sameGround = Self.held(
      Self.widest, bounds: MeshWXRadarBounds(row0: 16, row1: 31, col0: 0, col1: 15), wet: Self.everyCell)
    #expect(Self.page(square, [sameGround, half]).picture?.stored == half)
  }

  @Test
  func `a dry picture that covers part of the square is not drawn, also when it reaches the middle`() {
    let dry = Self.held(Self.neighbour)
    #expect(WeatherRadarPick.reaches(dry, coordinate: WeatherRadarSquare.middle(Self.closest)))
    #expect(Self.page(Self.closest, [dry]).picture == nil)
    #expect(Self.page(Self.middle, [Self.held(Self.closest)]).picture == nil)
  }

  @Test
  func `a picture of the ground that contains the whole square is whole`() {
    let page = Self.page(Self.houstons[0], [Self.held(Self.widest)], spot: Self.houston)
    #expect(Self.widest.north >= 31 && Self.widest.south <= 29)
    #expect(page.reach == .whole)
    #expect(page.button == .sharper)
    #expect(page.loop == .empty)
    // Cut by the radar's own edge, but not inside this square.
    let cut = Self.held(Self.widest, bounds: MeshWXRadarBounds(row0: 10, row1: 31, col0: 8, col1: 31))
    #expect(Self.page(Self.houstons[0], [cut]).reach == .whole)
  }

  @Test
  func `a wider partial picture with unknown ground in the square is not`() {
    let bounds = MeshWXRadarBounds(row0: 0, row1: 31, col0: 0, col1: 19)
    #expect(Self.page(Self.houstons[0], [Self.held(Self.widest, bounds: bounds)]).reach == nil)
    let wet = Self.held(Self.widest, bounds: bounds, wet: Self.everyCell.filter { $0.1 < 20 })
    #expect(Self.page(Self.houstons[0], [wet]).reach == .part)
  }

  /// The San Juan mosaic ends north of the island, inside the square next to this one.
  @Test
  func `a partial neighbour that overlaps only by unknown ground is not drawn`() {
    let square = MeshWXRadarTile(south: 20, west: -67, zoom: 0)
    let neighbour = MeshWXRadarTile(south: 19, west: -67, zoom: 0)
    let cells = Self.everyCell.filter { $0.0 >= 16 }
    let partial = Self.held(
      neighbour, bounds: MeshWXRadarBounds(row0: 16, row1: 31, col0: 0, col1: 31), wet: cells)
    #expect(Self.page(square, [partial], spot: nil).picture == nil)
    #expect(Self.page(neighbour, [partial], spot: nil).reach == .own)
  }

  @Test
  func `an own picture gives way at thirty minutes to a newer whole one`() {
    /// Ages as the page reads them, two minutes after the newest picture could be taken.
    func page(own: UInt32, whole: UInt32) -> WeatherRadarPage {
      Self.page(Self.closest, [
        Self.held(Self.closest, minutesOld: own - 2), Self.held(Self.closest, minutesOld: own + 13),
        Self.held(Self.middle, minutesOld: whole - 2)
      ])
    }
    let old = page(own: 105, whole: 4)
    #expect(old.reach == .whole && old.button == .sharper && old.loop == .empty)
    #expect(page(own: 20, whole: 4).reach == .own)
    #expect(page(own: 29, whole: 4).reach == .own)
    #expect(page(own: 30, whole: 4).reach == .whole)
    let kept = page(own: 40, whole: 38)
    #expect(kept.reach == .own && kept.loop.frames.count == 2)
  }

  @Test
  func `the loop is the square's own, and only while its own picture is drawn`() {
    let tiles = [Self.held(Self.middle, minutesOld: 15), Self.held(Self.middle)]
    #expect(Self.page(Self.middle, tiles).loop.frames.count == 2)
    #expect(Self.page(Self.closest, tiles).loop == .empty)
  }

  // MARK: - The button

  @Test
  func `the ask is always for the square`() {
    let request = WeatherRequest.radar(latitude: 30, longitude: -98, zoom: 1)
    for tiles in [[], [Self.held(Self.widest)], [Self.held(Self.middle)], [Self.held(Self.closest, wet: Self.everyCell)]] {
      #expect(Self.page(Self.middle, tiles).ask == WeatherRadarAsk(request: request))
    }
  }

  @Test
  func `the button's title and weight for each reach and age`() {
    let none = Self.page(Self.closest, [])
    let whole = Self.page(Self.closest, [Self.held(Self.middle)])
    let part = Self.page(Self.middle, [Self.held(Self.closest, wet: Self.everyCell)])
    #expect([none, whole, part].map(\.button) == [.here, .sharper, .here])
    #expect([none, whole, part].allSatisfy { $0.isProminent(answeredAt: nil, now: Self.now) })
    for (age, isProminent) in [(14, false), (15, true), (45, true)] {
      let now = F.taken.addingTimeInterval(Double(age) * 60)
      let page = Self.page(Self.closest, [Self.held(Self.closest)], now: now)
      #expect(page.button == .newer)
      #expect(page.isProminent(answeredAt: nil, now: now) == isProminent, "\(age)")
    }
  }

  @Test
  func `a picture taken 18 minutes ago and received a minute ago leaves it plain, received 16 minutes ago fills it`() {
    let now = F.taken.addingTimeInterval(18 * 60)
    func isProminent(receivedMinutesAgo: Double) -> Bool {
      let held = Self.held(Self.closest, receivedAt: now.addingTimeInterval(-receivedMinutesAgo * 60))
      return Self.page(Self.closest, [held], now: now).isProminent(answeredAt: nil, now: now)
    }
    #expect(!isProminent(receivedMinutesAgo: 1))
    #expect(isProminent(receivedMinutesAgo: 16))
  }

  @Test
  func `a refusal under five minutes old leaves it plain`() {
    for tiles in [[], [Self.held(Self.middle)], [Self.held(Self.closest, minutesOld: 40, receivedAt: F.taken.addingTimeInterval(-2400))]] {
      let page = Self.page(Self.closest, tiles)
      #expect(!page.isProminent(answeredAt: Self.now.addingTimeInterval(-299), now: Self.now))
      #expect(page.isProminent(answeredAt: Self.now.addingTimeInterval(-300), now: Self.now))
    }
  }

  // MARK: - The label

  @Test
  func `the label: none held, dry at 29, 30 and 110 minutes, far out, part on the uncovered ground, nothing for gray cells or rain`() {
    let square = [WeatherRadarRectangle(Self.closest)]
    let none = Self.page(Self.closest, [])
    #expect(none.emptyLabel == .noPicture && none.emptyLabelGround == square)

    func dry(_ age: UInt32, isFarOut: Bool = false) -> WeatherRadarPage {
      Self.page(Self.closest, [Self.held(Self.closest, minutesOld: age - 2)], isFarOut: isFarOut)
    }
    #expect(dry(29).emptyLabel == .clear(F.taken.addingTimeInterval(-27 * 60)))
    #expect(dry(29).emptyLabelGround == square)
    #expect(dry(30).emptyLabel == .clear(F.taken.addingTimeInterval(-28 * 60)))
    #expect(dry(110).emptyLabel == .clear(F.taken.addingTimeInterval(-108 * 60)))
    #expect(dry(110).emptyLabelGround == square)
    #expect(dry(29, isFarOut: true).emptyLabel == .farOut && dry(29, isFarOut: true).isFarOut)
    #expect(dry(90, isFarOut: true).emptyLabel == .farOut)
    #expect(!dry(29).isFarOut)

    // A wider picture is dry here when its rain is outside the square.
    let whole = Self.held(Self.widest, wet: [(0, 31, 3)])
    #expect(Self.page(Self.closest, [whole]).emptyLabel == .clear(F.taken))

    let part = Self.page(Self.houstons[1], [Self.held(Self.middle, wet: Self.everyCell)], spot: Self.houston)
    #expect(part.emptyLabel == .partMissing)
    #expect(part.emptyLabelGround
      == [WeatherRadarRectangle(level: .none, south: 28, west: -96, north: 32, east: -94)])

    let gray = Self.held(Self.closest, bounds: MeshWXRadarBounds(row0: 0, row1: 20, col0: 0, col1: 31))
    #expect(Self.page(Self.closest, [gray]).emptyLabel == nil && Self.page(Self.closest, [gray]).emptyLabelGround.isEmpty)
    let rain = Self.held(Self.closest, wet: [(3, 3, 1)])
    for isFarOut in [false, true] {
      #expect(Self.page(Self.closest, [rain], isFarOut: isFarOut).emptyLabel == nil)
      #expect(!Self.page(Self.closest, [rain], isFarOut: isFarOut).isFarOut)
    }
  }

  @Test
  func `the part's label has the largest piece of clear ground first`() {
    // The closest square in the south-west corner of the next: 2 by 4 to the north, 2 by 2 to the east.
    let page = Self.page(
      MeshWXRadarTile(south: 28, west: -98, zoom: 1), [Self.held(MeshWXRadarTile(south: 28, west: -98, zoom: 0), wet: Self.everyCell)])
    #expect(page.emptyLabelGround.map { Self.area([$0]) } == [8, 4])
  }

  // MARK: - The reading

  /// The first cells of a picture, row by row, at one level: 51 of the 1,024 are under a twentieth, 52 over.
  static func cells(_ count: Int, _ level: UInt8, from first: Int = 0) -> [(Int, Int, UInt8)] {
    (first..<first + count).map { ($0 / 32, $0 % 32, level) }
  }

  static func reading(_ wet: [(Int, Int, UInt8)], isHome: Bool = false) -> WeatherRadarPage.Reading? {
    page(closest, [held(closest, wet: wet)], isHome: isHome).reading
  }

  @Test
  func `what the label says is not said again`() {
    #expect(Self.reading([]) == nil && Self.reading([], isHome: true) == nil)
    #expect(Self.page(Self.closest, [Self.held(Self.closest)], isFarOut: true).reading == nil)
    #expect(Self.page(Self.closest, []).reading == nil)
    // Rain on the picture, outside the square.
    #expect(Self.page(Self.closest, [Self.held(Self.widest, wet: [(0, 31, 3)])]).reading == nil)
  }

  @Test
  func `gray cells and no wet one say only that part is outside the picture`() {
    let gray = MeshWXRadarBounds(row0: 0, row1: 20, col0: 0, col1: 31)
    for isHome in [false, true] {
      for isFarOut in [false, true] {
        let page = Self.page(
          Self.closest, [Self.held(Self.closest, bounds: gray)], isHome: isHome, isFarOut: isFarOut)
        #expect(page.reading == .partlyCovered && !page.isWetInside)
      }
    }
    // With rain in it, the rain.
    let wet = Self.held(Self.closest, bounds: gray, wet: Self.cells(100, 1))
    #expect(Self.page(Self.closest, [wet]).reading == .area(.light))
  }

  @Test
  func `at home it is measured from the place, and only from what is in the square`() throws {
    let place = WeatherRadarSpot(name: "Austin", coordinate: F.austin, isPlace: true)
    func read(_ tile: WeatherStoredRadarTile, spot: WeatherRadarSpot = place, isHome: Bool = true)
      -> WeatherRadarPage.Reading? {
      Self.page(Self.closest, [tile], spot: spot, isHome: isHome).reading
    }
    let cell = Self.held(Self.closest, wet: [(0, 16, 1)])
    guard case let .place(summary, name)? = read(cell) else { throw Missing() }
    #expect(name == "Austin" && summary.here == MeshWXRadarLevel.none && summary.nearest?.level == .light)
    // A wider picture with a nearer cell, just north of the square, than the one inside it.
    let wide = Self.held(Self.widest, wet: [(19, 9, 3), (27, 5, 1)])
    guard case let .place(inside, _)? = read(wide) else { throw Missing() }
    #expect(inside.nearest?.level == .light && inside.nearestHeavy == nil)
    #expect(WeatherRadarSummary.make(tile: wide, coordinate: F.austin).nearest?.level == .heavy)
    // A home without a name is called by a town, and nothing is measured from that.
    #expect(read(cell, spot: Self.austin) == .area(.little))
    #expect(read(cell, isHome: false) == .area(.little))
    // The place itself is on ground the radar did not cover.
    let bounds = MeshWXRadarBounds(row0: 0, row1: 5, col0: 0, col1: 31)
    #expect(read(Self.held(Self.closest, bounds: bounds, wet: Self.cells(64, 1))) == .area(.light))
  }

  private struct Missing: Error {}

  @Test
  func `one light cell is a little precipitation`() {
    #expect(Self.reading([(3, 3, 1)]) == .area(.little))
    #expect(Self.reading(Self.cells(51, 2)) == .area(.little))
    #expect(Self.reading(Self.cells(52, 1)) == .area(.light))
  }

  @Test
  func `heavy precipitation is always named, on under a twentieth as a small part`() {
    #expect(Self.reading([(3, 3, 3)]) == .area(.heavySpot))
    #expect(Self.reading(Self.cells(51, 3)) == .area(.heavySpot))
    #expect(Self.reading(Self.cells(52, 3)) == .area(.heavy))
    // On under a tenth of a square that is wet all over.
    #expect(Self.reading(Self.cells(40, 3) + Self.cells(984, 2, from: 40)) == .area(.heavySpot))
  }

  @Test
  func `moderate on at least a tenth of the wet cells is moderate, else light`() {
    #expect(Self.reading(Self.cells(10, 2) + Self.cells(90, 1, from: 10)) == .area(.moderate))
    #expect(Self.reading(Self.cells(9, 2) + Self.cells(91, 1, from: 9)) == .area(.light))
    #expect(Self.reading(Self.everyCell) == .area(.light))
  }

  @Test
  func `the last hour can be asked for with the square's own picture up, until it is all here`() {
    let hour = [0, 15, 30, 45, 60].map { Self.held(Self.closest, minutesOld: $0) }
    #expect(Self.page(Self.closest, [hour[0]]).offersLastHour)
    #expect(Self.page(Self.closest, Array(hour.dropLast())).offersLastHour)
    #expect(!Self.page(Self.closest, hour).offersLastHour)
    #expect(!Self.page(Self.closest, []).offersLastHour)
    #expect(!Self.page(Self.closest, [Self.held(Self.middle)]).offersLastHour)
  }

  // MARK: - VoiceOver

  @Test
  func `the page offers only the moves and sizes that lead somewhere`() {
    #expect(Self.page(Self.closest, []).moves == [.north, .south, .east, .west])
    #expect(Self.page(MeshWXRadarTile(south: 48, west: -180, zoom: 2), [], spot: nil).moves == [.north, .south, .east])
    let sizes = [Self.closest, Self.middle, Self.widest].map { Self.page($0, []) }
    #expect(sizes.map(\.canSeeFurther) == [true, true, false])
    #expect(sizes.map(\.canSeeCloser) == [false, true, true])
  }
}
