import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The radar rules (docs/MESHWX_UI.md §18): which held tile answers
/// for a place, how old it is, what it says in words, and how its cells reach a map.
@Suite("WeatherRadar screen rules")
struct WeatherRadarScreenTests {
  /// 2026-09-20 23:38 UTC, the minute printed on the vector's Dallas picture.
  static let takenMinutes: UInt32 = 29_832_458
  static let taken = Date(unixMinutes: takenMinutes)
  /// Austin, which the zoom 0 tile 29N/99W contains.
  static let austin = MeshWXCoordinate(latitude: 30.27, longitude: -97.74)
  /// The cell of that tile Austin falls in, at the fine grid. Worked out from the lattice rather
  /// than written down, so the fixtures move with the tile if the lattice ever does.
  static let austinCell: (row: Int, col: Int) = MeshWXRadarTile(south: 29, west: -99, zoom: 0)
    .cell(latitude: austin.latitude, longitude: austin.longitude, size: MeshWXWire.radarGrid)
    ?? (row: 0, col: 0)

  static func place(
    _ coordinate: MeshWXCoordinate = austin, label: String = "Austin, TX"
  ) -> WeatherPlace {
    WeatherPlace(
      kind: .current, coordinate: coordinate, label: label, uncertaintyKilometres: 0.5,
      locatedAt: taken)
  }

  /// A held tile, built from the cells it should carry rather than from a wire round trip: these
  /// rules are about the grid, and the codec has its own suite.
  static func tile(
    south: Double = 29,
    west: Double = -99,
    zoom: Int = 0,
    takenMinutes: UInt32 = takenMinutes,
    isCoarse: Bool = false,
    bounds: MeshWXRadarBounds? = nil,
    wet: [(Int, Int, UInt8)] = [],
    receivedAt: Date = taken,
    source: MeshWXDataSource = .goesSatellite
  ) -> WeatherStoredRadarTile {
    let size = isCoarse ? MeshWXWire.radarCoarseGrid : MeshWXWire.radarGrid
    var cells = [UInt8](repeating: 0, count: size * size)
    for (row, col, level) in wet {
      cells[row * size + col] = level
    }
    let radar = MeshWXRadar(
      takenMinutes: takenMinutes, south: south, west: west, zoom: zoom, product: 1,
      isCoarse: isCoarse, bounds: bounds, cells: cells)
    return WeatherStoredRadarTile(
      tile: radar.tile, radar: radar, receivedAt: receivedAt, source: source)
  }

  // MARK: - Picking

  @Test
  func `the newest quarter hour wins, then the narrowest tile, then the finer grid`() {
    let now = Self.taken.addingTimeInterval(120)
    let local = Self.tile()
    let wide = Self.tile(south: 24, west: -104, zoom: 3)
    let older = Self.tile(south: 28, west: -100, zoom: 2, takenMinutes: Self.takenMinutes - 30)
    // Every one of the three contains Austin, so only the order decides.
    #expect(WeatherRadarPick.best(for: Self.austin, tiles: [wide, local, older], now: now)?.tile
      == local.tile)
    // Take the narrow one away and the wide one is still a picture of the place.
    #expect(WeatherRadarPick.best(for: Self.austin, tiles: [wide, older], now: now)?.tile
      == wide.tile)

    // Same square, same minute, two grids: the fine one.
    let coarse = Self.tile(isCoarse: true, receivedAt: Self.taken.addingTimeInterval(30))
    #expect(WeatherRadarPick.best(for: Self.austin, tiles: [coarse, local], now: now)?.radar.size
      == MeshWXWire.radarGrid)

    // Stamps a minute apart inside one quarter hour do not reorder the widths: the mosaics are
    // made about every fifteen minutes, and a wide tile stamped a minute later is not newer news.
    let widerButLater = Self.tile(
      south: 24, west: -104, zoom: 3, takenMinutes: Self.takenMinutes + 1)
    #expect(WeatherRadarPick.best(for: Self.austin, tiles: [widerButLater, local], now: now)?.tile
      == local.tile)
  }

  @Test
  func `a tile that does not reach the place is not the place's picture`() {
    let now = Self.taken.addingTimeInterval(60)
    // Dallas's tile: Austin is not in it.
    #expect(WeatherRadarPick.best(
      for: Self.austin, tiles: [Self.tile(south: 32, west: -98)], now: now) == nil)
    // Inside the square but outside a partial picture's bounds, which is not an answer either.
    let partial = Self.tile(bounds: MeshWXRadarBounds(row0: 0, row1: 5, col0: 0, col1: 31))
    #expect(WeatherRadarPick.best(for: Self.austin, tiles: [partial], now: now) == nil)
    #expect(!WeatherRadarPick.reaches(partial, coordinate: Self.austin))
  }

  /// Two hours of weather is not this weather (docs/MESHWX_UI.md §3.1 U-45), so past that nothing
  /// is drawn at all.
  @Test
  func `a picture over two hours old is not offered`() {
    let tile = Self.tile()
    #expect(WeatherRadarPick.best(
      for: Self.austin, tiles: [tile], now: Self.taken.addingTimeInterval(119 * 60)) != nil)
    #expect(WeatherRadarPick.best(
      for: Self.austin, tiles: [tile], now: Self.taken.addingTimeInterval(121 * 60)) == nil)
  }

  @Test
  func `picking at one zoom ignores every other`() {
    let now = Self.taken.addingTimeInterval(60)
    let local = Self.tile()
    let regional = Self.tile(south: 28, west: -100, zoom: 1)
    let tiles = [local, regional]
    #expect(WeatherRadarPick.best(for: Self.austin, zoom: 0, tiles: tiles, now: now)?.tile.zoom == 0)
    #expect(WeatherRadarPick.best(for: Self.austin, zoom: 1, tiles: tiles, now: now)?.tile.zoom == 1)
    #expect(WeatherRadarPick.best(for: Self.austin, zoom: 2, tiles: tiles, now: now) == nil)
  }

  // MARK: - Age

  @Test
  func `the age is measured from the time printed on the picture`() {
    let fresh = WeatherRadarAge.make(
      takenMinutes: Self.takenMinutes, now: Self.taken.addingTimeInterval(12 * 60))
    #expect(fresh.minutes == 12)
    #expect(!fresh.isOld)
    #expect(!fresh.isTooOldToDraw)

    let old = WeatherRadarAge.make(
      takenMinutes: Self.takenMinutes, now: Self.taken.addingTimeInterval(30 * 60))
    #expect(old.minutes == 30)
    #expect(old.isOld, "two mosaics have been made since")

    let ancient = WeatherRadarAge.make(
      takenMinutes: Self.takenMinutes, now: Self.taken.addingTimeInterval(121 * 60))
    #expect(ancient.isTooOldToDraw)

    // A bot a minute ahead must not produce a negative age.
    #expect(WeatherRadarAge.make(
      takenMinutes: Self.takenMinutes, now: Self.taken.addingTimeInterval(-90)).minutes == 0)
  }

  // MARK: - The summary

  @Test
  func `the summary says what is falling on the place`() {
    let own = Self.austinCell
    let summary = WeatherRadarSummary.make(
      tile: Self.tile(wet: [(own.row, own.col, 2)]), coordinate: Self.austin)
    #expect(summary.here == .moderate)
    #expect(summary.nearest == nil, "the place's own cell is what `here` answers for")
    #expect(summary.nearestHeavy == nil)
    #expect(!summary.isAllDry)
  }

  @Test
  func `a dry place gets the nearest precipitation and its bearing`() {
    let own = Self.austinCell
    // Four cells due west of the place: a cell is 1/16°, so about 24 km at this latitude.
    let summary = WeatherRadarSummary.make(
      tile: Self.tile(wet: [(own.row, own.col - 4, 1)]), coordinate: Self.austin)
    #expect(summary.here == MeshWXRadarLevel.none)
    let nearest = try! #require(summary.nearest)
    #expect(nearest.level == .light)
    #expect(nearest.bearing == .west)
    #expect(nearest.kilometres > 15 && nearest.kilometres < 35)
    #expect(summary.nearestHeavy == nil)
  }

  /// Eight points and not sixteen: a cell is seven kilometres across at zoom 0, so
  /// "north-north-west" would be a precision the picture does not have.
  @Test
  func `bearings are the eight points`() {
    let own = Self.austinCell
    let bearings: [(Int, Int, MeshWXCompass)] = [
      (-6, 0, .north), (6, 0, .south), (0, 6, .east), (0, -6, .west),
      (-6, 6, .northEast), (6, 6, .southEast), (-6, -6, .northWest), (6, -6, .southWest),
      // A cell that would read NNW on sixteen points folds up to N.
      (-8, -3, .north),
      // And NNE folds to N too, not on to NE: 12° east of north is north on the bot's `radar`
      // reply and on the web, which round the bearing itself, so it is north here.
      (-8, 2, .north)
    ]
    for (rowOffset, colOffset, expected) in bearings {
      let summary = WeatherRadarSummary.make(
        tile: Self.tile(wet: [(own.row + rowOffset, own.col + colOffset, 1)]),
        coordinate: Self.austin)
      #expect(summary.nearest?.bearing == expected, "\(rowOffset),\(colOffset)")
    }
    #expect(MeshWXCompass.allCases.filter { $0.rawValue % 2 == 0 }.count == 8)
  }

  /// A separate heavy core is worth its own sentence; the same cell twice is not.
  @Test
  func `the heavy core is named only when it is somewhere else`() {
    let own = Self.austinCell
    let apart = WeatherRadarSummary.make(
      tile: Self.tile(wet: [
        (own.row, own.col - 2, 1),
        (own.row + 10, own.col, 3)
      ]),
      coordinate: Self.austin)
    #expect(apart.nearest?.level == .light)
    #expect(apart.nearestHeavy?.level == .heavy)
    #expect(apart.nearestHeavy!.kilometres > apart.nearest!.kilometres)

    // The nearest cell is itself the heavy one: one sentence, not two.
    let same = WeatherRadarSummary.make(
      tile: Self.tile(wet: [(own.row + 4, own.col, 3)]), coordinate: Self.austin)
    #expect(same.nearest?.level == .heavy)
    #expect(same.nearestHeavy == nil)

    // Heavy precipitation over the place itself: nothing to point at.
    let overhead = WeatherRadarSummary.make(
      tile: Self.tile(wet: [(own.row, own.col, 3), (own.row + 8, own.col, 3)]),
      coordinate: Self.austin)
    #expect(overhead.here == .heavy)
    #expect(overhead.nearestHeavy == nil)
  }

  /// Outside a partial picture's bounds, `here` is nil — "this picture does not reach here",
  /// which is a different sentence from "dry here" and must never be shown as one. The cells out
  /// there are level 0 on the wire and are not counted as dry ground either.
  @Test
  func `a place outside the picture has no reading at all`() {
    let own = Self.austinCell
    let summary = WeatherRadarSummary.make(
      tile: Self.tile(
        bounds: MeshWXRadarBounds(row0: 0, row1: UInt8(own.row - 1), col0: 0, col1: 31),
        wet: [(own.row - 3, own.col, 2)]),
      coordinate: Self.austin)
    #expect(summary.here == nil)
    #expect(summary.nearest?.level == .moderate, "what the picture does reach is still reported")
    #expect(!summary.isAllDry)
  }

  @Test
  func `a summary of the mosaic counts only drawn cells in the box`() {
    let now = Self.taken.addingTimeInterval(120)
    // Austin's widest picture, a quarter of a degree to a cell: heavy just north of the closest square, light
    // farther off inside it, and heavy under the sharp picture of the square to the south.
    let wide = Self.tile(south: 28, west: -100, zoom: 2, wet: [(19, 9, 3), (27, 5, 1), (30, 9, 3)])
    let south = Self.tile(south: 27, west: -99, zoom: 0)
    let mosaic = WeatherRadarMosaic.make(tiles: [wide, south], now: now)
    let square = WeatherRadarRectangle(MeshWXRadarTile(south: 29, west: -99, zoom: 0))
    let inside = WeatherRadarSummary.make(mosaic: mosaic, coordinate: Self.austin, in: square)
    #expect(inside.nearest?.level == .light && inside.nearestHeavy == nil)
    #expect(inside.here == MeshWXRadarLevel.none)
    let below = WeatherRadarRectangle(level: .none, south: 28, west: -99, north: 31, east: -97)
    #expect(WeatherRadarSummary.make(mosaic: mosaic, coordinate: Self.austin, in: below).nearestHeavy == nil,
      "the heavy cell lies under a dry picture")
    let around = WeatherRadarRectangle(level: .none, south: 28, west: -100, north: 36, east: -92)
    #expect(WeatherRadarSummary.make(mosaic: mosaic, coordinate: Self.austin, in: around).nearest?.level == .heavy)
    // With one picture and all of it in the box, it says what the picture says.
    let one = WeatherRadarMosaic.make(tiles: [wide], now: now)
    #expect(WeatherRadarSummary.make(mosaic: one, coordinate: Self.austin, in: around)
      == WeatherRadarSummary.make(tile: wide, coordinate: Self.austin))
  }

  @Test
  func `a picture with nothing on it says so`() {
    let summary = WeatherRadarSummary.make(tile: Self.tile(), coordinate: Self.austin)
    #expect(summary.here == MeshWXRadarLevel.none)
    #expect(summary.nearest == nil)
    #expect(summary.isAllDry)
  }

  // MARK: - The card

  @Test
  func `the card has three states and no fourth`() {
    let now = Self.taken.addingTimeInterval(600)
    #expect(WeatherRadarCard.make(place: nil, tiles: [Self.tile()], now: now) == .noCoordinate)
    #expect(WeatherRadarCard.make(place: Self.place(), tiles: [], now: now) == .missing)
    // Held only for somewhere else, which is the same nothing.
    #expect(WeatherRadarCard.make(
      place: Self.place(), tiles: [Self.tile(south: 32, west: -98)], now: now) == .missing)

    let card = WeatherRadarCard.make(place: Self.place(), tiles: [Self.tile(wet: [(0, 0, 1)])], now: now)
    let picture = try! #require(card.picture)
    #expect(picture.age.minutes == 10)
    #expect(!picture.isCoarse)
    #expect(picture.summary.here == MeshWXRadarLevel.none)
  }

  // MARK: - Now, and pictures of other ground

  private static let houstonMiddle = MeshWXRadarTile(south: 28, west: -98, zoom: 1)

  @Test
  func `the still keeps the place's own picture when a newer one of other ground contains the place`() {
    let now = Self.taken.addingTimeInterval(120)
    // A square whose western edge runs just west of the place.
    let place = Self.place(MeshWXCoordinate(latitude: 30.27, longitude: -97.5), label: "East Austin, TX")
    #expect(Self.houstonMiddle.contains(latitude: 30.27, longitude: -97.5))
    let own = WeatherRadarCard.tile(for: place)
    let held = Self.tile(south: own.south, west: own.west, takenMinutes: Self.takenMinutes - 20)
    let newer = Self.tile(south: 28, west: -98, zoom: 1, wet: [(4, 4, 2)])
    let card = WeatherRadarCard.make(place: place, tiles: [newer, held], now: now)
    #expect(card.picture?.stored == held)
  }

  @Test
  func `a wide picture of other ground serves while it covers the home square`() {
    let now = Self.taken.addingTimeInterval(120)
    // Houston's widest, 24 to 32 north and 100 to 92 west, covers all of Austin's closest.
    let wide = Self.tile(south: 24, west: -100, zoom: 2)
    #expect(WeatherRadarCard.make(place: Self.place(), tiles: [wide], now: now).picture?.stored == wide)
    // A picture of only part of the square is never the still, rain or no rain.
    let part = Self.tile(south: 30, west: -99, wet: [(20, 20, 2)])
    #expect(WeatherRadarPick.reaches(part, coordinate: Self.austin))
    #expect(WeatherRadarCard.make(place: Self.place(), tiles: [part], now: now) == .missing)
  }

  @Test
  func `the ask is for the home square, whatever the still is`() {
    let now = Self.taken.addingTimeInterval(120)
    let wide = Self.tile(south: 24, west: -100, zoom: 2)
    #expect(WeatherRadarCard.make(place: Self.place(), tiles: [wide], now: now).picture?.stored.tile == wide.tile)
    let home = WeatherRadarSquare.opening(place: Self.place(), tiles: [wide], now: now)
    #expect(WeatherRadarCard.ask(square: home).wireText == ">radar 30,-98")
  }

  private typealias P = WeatherRadarPageTests

  private static func shown(
    _ square: MeshWXRadarTile, _ tiles: [WeatherStoredRadarTile]
  ) -> (tile: WeatherStoredRadarTile, reach: WeatherRadarPick.Reach)? {
    WeatherRadarPick.shown(in: square, tiles: tiles, now: P.now)
  }

  @Test
  func `the still opens on the place's own square with the picture that answers for the place`() {
    func opening(_ tiles: [WeatherStoredRadarTile]) -> MeshWXRadarTile {
      WeatherRadarSquare.opening(place: Self.place(), tiles: tiles, now: P.now)
    }
    #expect(opening([]) == P.closest)
    #expect(opening([P.held(P.middle)]) == P.middle)
    #expect(opening([P.held(P.middle), P.held(P.closest)]) == P.closest)
    // The neighbour's square contains the place, and is not its own.
    #expect(opening([P.held(P.neighbour)]) == P.closest)
    #expect(opening([P.held(P.neighbour), P.held(P.middle, minutesOld: 30)]) == P.middle)
    // An old picture is still drawn, so it is still the one to open on; past two hours it is nothing.
    #expect(opening([P.held(P.widest, minutesOld: 90)]) == P.widest)
    #expect(opening([P.held(P.widest, minutesOld: 119)]) == P.closest)
  }

  @Test
  func `the square's own picture is shown first, then one of the whole square, then none`() throws {
    let own = try #require(Self.shown(P.middle, [P.held(P.widest), P.held(P.middle, minutesOld: 20)]))
    #expect(own.reach == .own && own.tile.tile == P.middle)
    // One that stops short of the place is still the square's own.
    let bounds = MeshWXRadarBounds(row0: 0, row1: 5, col0: 0, col1: 31)
    #expect(Self.shown(P.closest, [P.held(P.closest, bounds: bounds)])?.reach == .own)
    // Zoomed in, the next one out.
    let near = try #require(Self.shown(P.closest, [P.held(P.widest), P.held(P.middle)]))
    #expect(near.reach == .whole && near.tile.tile == P.middle)
    // A size never outranks a newer picture.
    #expect(Self.shown(P.closest, [P.held(P.widest), P.held(P.middle, minutesOld: 30)])?.tile.tile == P.widest)
    #expect(Self.shown(P.closest, []) == nil)
    #expect(Self.shown(P.middle, [P.held(P.middle, minutesOld: 119)]) == nil)
  }

  @Test
  func `an own picture gives way at thirty minutes to a newer whole one`() {
    /// Ages as the still reads them, two minutes after the newest picture could be taken.
    func reach(own: UInt32, whole: UInt32) -> WeatherRadarPick.Reach? {
      Self.shown(P.closest, [
        P.held(P.closest, minutesOld: own - 2), P.held(P.closest, minutesOld: own + 13),
        P.held(P.middle, minutesOld: whole - 2)
      ])?.reach
    }
    #expect(reach(own: 105, whole: 4) == .whole)
    #expect(reach(own: 20, whole: 4) == .own)
    #expect(reach(own: 29, whole: 4) == .own)
    #expect(reach(own: 30, whole: 4) == .whole)
    #expect(reach(own: 40, whole: 38) == .own)
  }

  @Test
  func `a picture with unknown ground in the square does not cover it`() {
    let inside = P.held(P.widest, bounds: MeshWXRadarBounds(row0: 10, row1: 31, col0: 8, col1: 31))
    #expect(Self.shown(P.houstons[0], [inside])?.reach == .whole)
    let bounds = MeshWXRadarBounds(row0: 0, row1: 31, col0: 0, col1: 19)
    #expect(Self.shown(P.houstons[0], [P.held(P.widest, bounds: bounds)]) == nil)
    let wet = P.held(P.widest, bounds: bounds, wet: P.everyCell.filter { $0.1 < 20 })
    #expect(Self.shown(P.houstons[0], [wet])?.reach == .part)
  }

  /// The ask is the middle of the square and never the place: the lattice turns the middle back into
  /// the same square, and the channel does not hear where the phone is.
  @Test
  func `the ask names the square's middle and the width`() {
    let local = WeatherRadarCard.ask(square: WeatherRadarCard.tile(for: Self.place()))
    #expect(local == .radar(latitude: 30, longitude: -98, zoom: 0))
    #expect(local.wireText == ">radar 30,-98")
    #expect(WeatherRadarCard.ask(square: WeatherRadarCard.tile(for: Self.place(), zoom: 2))
      == .radar(latitude: 32, longitude: -96, zoom: 2))
    // What a width's ask would come back as, so a screen can say what it already holds for it.
    #expect(WeatherRadarCard.tile(for: Self.place()) == MeshWXRadarTile(south: 29, west: -99, zoom: 0))
    #expect(WeatherRadarCard.tile(for: Self.place(), zoom: 2)
      == MeshWXRadarTile(south: 28, west: -100, zoom: 2))
  }

  /// Every bot's tiles in one list: the lattice is shared, so a tile of this square from the bot
  /// next door is a picture of the same storm.
  @Test
  func `the card reads every bot's tiles`() {
    var first = WeatherBotState(botID: 1)
    first.radarTiles = [Self.tile(south: 32, west: -98)]
    var second = WeatherBotState(botID: 2)
    second.radarTiles = [Self.tile(wet: [(0, 0, 1)])]
    let tiles = WeatherRadarCard.tiles(in: [1: first, 2: second])
    #expect(tiles.count == 2)
    #expect(WeatherRadarCard.make(
      place: Self.place(), tiles: tiles, now: Self.taken.addingTimeInterval(60)).picture != nil)
  }

  // MARK: - The cells as rectangles

  /// One rectangle per horizontal run of one level, so a map draws hundreds of shapes and not a
  /// thousand.
  @Test
  func `a row of one level is one rectangle`() {
    let radar = Self.tile(wet: (0..<5).map { (3, $0 + 2, UInt8(1)) }).radar
    let rectangles = WeatherRadarCells.rectangles(radar: radar)
    #expect(rectangles.count == 1)
    let box = try! #require(rectangles.first)
    #expect(box.level == .light)
    let cell = 2.0 / 32
    #expect(abs(box.west - (-99 + 2 * cell)) < 1e-9)
    #expect(abs(box.east - (-99 + 7 * cell)) < 1e-9)
    #expect(abs(box.north - (31 - 3 * cell)) < 1e-9)
    #expect(abs(box.south - (31 - 4 * cell)) < 1e-9)
  }

  @Test
  func `runs break on a change of level, on a dry cell and at the row's end`() {
    let radar = Self.tile(wet: [
      (0, 0, 1), (0, 1, 1), (0, 2, 2),   // two runs: light then moderate
      (0, 4, 1),                          // a dry cell between them starts a third
      (1, 30, 3), (1, 31, 3),             // a run that ends at the row's edge
      (2, 0, 1)                           // a row of its own, never merged upwards
    ]).radar
    let rectangles = WeatherRadarCells.rectangles(radar: radar)
    #expect(rectangles.count == 5)
    #expect(rectangles.map(\.level) == [.light, .moderate, .light, .heavy, .light])
    // Nothing is merged vertically: the two single cells in rows 0 and 2 stay apart.
    #expect(Set(rectangles.map(\.north)).count == 3)
  }

  @Test
  func `dry cells draw nothing`() {
    #expect(WeatherRadarCells.rectangles(radar: Self.tile().radar).isEmpty)
    #expect(WeatherRadarCells.unknownRectangles(radar: Self.tile().radar).isEmpty)
  }

  /// The cells outside a partial tile's bounds come back separately and are never merged into the
  /// wet ones: drawn in the dry colour they would claim clear weather over ground the mosaic
  /// never covered.
  @Test
  func `unknown cells are returned on their own`() {
    let radar = Self.tile(
      bounds: MeshWXRadarBounds(row0: 0, row1: 9, col0: 0, col1: 31),
      wet: [(2, 3, 1)]).radar
    let wet = WeatherRadarCells.rectangles(radar: radar)
    #expect(wet.count == 1)
    #expect(wet.first?.level == .light)

    let unknown = WeatherRadarCells.unknownRectangles(radar: radar)
    #expect(unknown.count == 22, "rows 10 to 31, each one full-width run")
    #expect(unknown.allSatisfy { $0.level == MeshWXRadarLevel.none })
    #expect(unknown.allSatisfy { abs($0.west - (-99)) < 1e-9 && abs($0.east - (-97)) < 1e-9 })
    // The southern edge of the tile is the southern edge of the last unknown row.
    #expect(abs(unknown.map(\.south).min()! - 29) < 1e-9)
  }

  @Test
  func `a coarse tile's rectangles are twice the size`() {
    let radar = Self.tile(isCoarse: true, wet: [(0, 0, 2)]).radar
    let box = try! #require(WeatherRadarCells.rectangles(radar: radar).first)
    #expect(abs((box.east - box.west) - 2.0 / 16) < 1e-9)
    #expect(abs((box.north - box.south) - 2.0 / 16) < 1e-9)
  }

  // MARK: - The refusals

  @Test
  func `the wire's reasons split into the four the screen says different things for`() {
    #expect(WeatherRadarRefusal(reason: .noData) == .noPicture)
    #expect(WeatherRadarRefusal(reason: .unknownLocation) == .unknownPlace)
    #expect(WeatherRadarRefusal(reason: .unsupported) == .unsupported)
    #expect(WeatherRadarRefusal(reason: .rateLimited) == .sentRecently)
    #expect(WeatherRadarRefusal(reason: .botError) == .other(.botError))
    #expect(WeatherRadarRefusal(reason: .other(9)) == .other(.other(9)))
  }

  // MARK: - The page snapshot

  /// The card rides in the snapshot exactly as the forecast card does, so a view draws it and
  /// asks the model nothing.
  @Test
  func `the page snapshot carries the radar card`() {
    var state = WeatherPhoneFixture.state()
    state.radarTiles = [Self.tile(
      takenMinutes: WeatherPhoneFixture.nowMinutes - 8,
      wet: [(0, 0, 1)],
      receivedAt: WeatherPhoneFixture.now)]
    let snapshot = WeatherScreenSnapshot.make(
      WeatherScreenSnapshot.Inputs(
        states: [WeatherPhoneFixture.botID: state],
        bots: [],
        pick: nil,
        place: Self.place(),
        isRadioConnected: true,
        firmwareSupportsWeather: true,
        firmwareVersion: "1.15.0",
        hasWeatherChannel: true,
        session: WeatherSessionInfo(),
        now: WeatherPhoneFixture.now,
        calendar: WeatherPhoneFixture.calendar),
      geometry: UnloadedGeometry(),
      tables: .shared)
    #expect(snapshot.radar.picture?.age.minutes == 8)

    // No coordinate, no section.
    let noPlace = WeatherScreenSnapshot.make(
      WeatherScreenSnapshot.Inputs(
        states: [WeatherPhoneFixture.botID: state],
        bots: [],
        pick: nil,
        place: nil,
        isRadioConnected: true,
        firmwareSupportsWeather: true,
        firmwareVersion: "1.15.0",
        hasWeatherChannel: true,
        session: WeatherSessionInfo(),
        now: WeatherPhoneFixture.now,
        calendar: WeatherPhoneFixture.calendar),
      geometry: UnloadedGeometry(),
      tables: .shared)
    #expect(noPlace.radar == .noCoordinate)
  }

  // MARK: - Revision 13: frames and loops

  /// Frames: a square's picture is the newest of its pictures.
  @Test
  func `a square's newest frame is the one held for it`() {
    let now = Self.taken.addingTimeInterval(120)
    let frames = [30, 0, 15].map { Self.tile(takenMinutes: Self.takenMinutes - UInt32($0)) }
    #expect(WeatherRadarPick.held(frames[0].tile, tiles: frames, now: now)?.takenMinutes == Self.takenMinutes)
    #expect(WeatherRadarCard.make(place: Self.place(), tiles: frames, now: now).picture?.stored.takenMinutes
      == Self.takenMinutes)
  }

  /// The last hour of one square, oldest first, five at most, the newest kept; `held` newest
  /// first; nothing from another square.
  @Test
  func `a loop is the last hour of one square, oldest first`() {
    let now = Self.taken.addingTimeInterval(120)
    let frames = [75, 60, 45, 30, 15, 0].map { Self.tile(takenMinutes: Self.takenMinutes - UInt32($0)) }
    let other = Self.tile(south: 28, west: -100, zoom: 2, takenMinutes: Self.takenMinutes - 5)
    let loop = WeatherRadarLoop.make(tile: frames[0].tile, tiles: frames.shuffled() + [other], now: now)
    #expect(loop.frames.map(\.takenMinutes) == [60, 45, 30, 15, 0].map { Self.takenMinutes - UInt32($0) },
      "within 60 minutes of the newest, and 75 is not")
    #expect(loop.held == [0, 15, 30, 45, 60].map { Self.takenMinutes - UInt32($0) })
    #expect(loop.isFull)
    #expect(loop.newest?.takenMinutes == Self.takenMinutes)

    // Seven pictures ten minutes apart inside the hour: the newest five.
    let dense = [60, 50, 40, 30, 20, 10, 0].map { Self.tile(takenMinutes: Self.takenMinutes - UInt32($0)) }
    let five = WeatherRadarLoop.make(tile: dense[0].tile, tiles: dense, now: now)
    #expect(five.frames.count == WeatherRadarLoop.maxFrames)
    #expect(five.frames.map(\.takenMinutes) == [40, 30, 20, 10, 0].map { Self.takenMinutes - UInt32($0) })
  }

  @Test
  func `a loop is full at five pictures and not before`() {
    let now = Self.taken.addingTimeInterval(120)
    let frames = [35, 15, 0].map { Self.tile(takenMinutes: Self.takenMinutes - UInt32($0)) }
    let three = WeatherRadarLoop.make(tile: frames[0].tile, tiles: frames, now: now)
    #expect(!three.isFull)
    let one = WeatherRadarLoop.make(tile: frames[0].tile, tiles: [frames[0]], now: now)
    #expect(!one.isFull)
  }

  /// The "not drawn" rule of revision 11 holds for every frame: past two hours a picture is in
  /// no loop, and a square whose newest picture is that old has no loop at all.
  @Test
  func `frames past two hours old are not in the loop`() {
    let frames = [30, 0].map { Self.tile(takenMinutes: Self.takenMinutes - UInt32($0)) }
    let later = Self.taken.addingTimeInterval(100 * 60)
    #expect(WeatherRadarLoop.make(tile: frames[0].tile, tiles: frames, now: later).frames.map(\.takenMinutes)
      == [Self.takenMinutes])
    let muchLater = Self.taken.addingTimeInterval(130 * 60)
    #expect(WeatherRadarLoop.make(tile: frames[0].tile, tiles: frames, now: muchLater) == .empty)
    #expect(WeatherRadarLoop.make(tile: frames[0].tile, tiles: [], now: later) == .empty)
  }

  /// Two radios' copies of one minute are one frame — the finer copy — and the loop's ask lists
  /// that minute once.
  @Test
  func `two copies of one minute are one frame, the finer`() {
    let now = Self.taken.addingTimeInterval(120)
    let fine = Self.tile(receivedAt: Self.taken)
    let coarse = Self.tile(isCoarse: true, receivedAt: Self.taken.addingTimeInterval(30))
    let loop = WeatherRadarLoop.make(tile: fine.tile, tiles: [coarse, fine], now: now)
    #expect(loop.frames == [fine])
    #expect(loop.held == [Self.takenMinutes])
    #expect(loop.ask(square: fine.tile)
      == .radarLoop(latitude: 30, longitude: -98, zoom: 0, held: [Self.takenMinutes]))
  }

  // MARK: - What the last hour costs

  /// The figure beside "Ask for the last hour", with pictures so many minutes old.
  ///
  /// - Parameters:
  ///   - fromSource: the bot asked sent them; false for another bot's.
  ///   - products: the mosaic each was cut from, when they are not all from one.
  private func cost(_ ages: [UInt32], fromSource: Bool = true, products: [UInt8]? = nil, zoom: Int = 0) -> Int {
    let square = WeatherRadarCard.tile(for: Self.place(), zoom: zoom)
    let tiles = ages.enumerated().map { index, age in
      var stored = Self.tile(south: square.south, west: square.west, zoom: zoom, takenMinutes: Self.takenMinutes - age)
      if let products { stored.radar.product = products[index] }
      return stored
    }
    let loop = WeatherRadarLoop.make(tile: square, tiles: tiles, now: Self.taken)
    return loop.packetCost(square: square, sourceTiles: fromSource ? tiles : [], now: Self.taken)
  }

  @Test
  func `the last hour costs five packets less what the bot leaves out`() {
    #expect(cost([]) == 5)
    // 6:38 at 6:50, then 6:08.
    #expect(cost([12]) == 4)
    #expect(cost([42]) == 4)
    // 5:38, 6:08, 6:23 and 6:38: the first is over an hour old, so the bot is not about to send it.
    #expect(cost([72, 42, 27, 12]) == 2)
    #expect(cost([57, 42, 27, 12]) == 1)
    #expect(cost([57, 42, 27, 12], fromSource: false) == 5)
  }

  @Test
  func `a picture exactly an hour old, or of another mosaic, is not counted`() {
    #expect(cost([59, 14]) == 3)
    #expect(cost([60, 14]) == 4)
    #expect(cost([30, 15, 0], products: [2, 1, 1]) == 3)
    // The newest picture says which mosaic the bot uses now.
    #expect(cost([30, 15, 0], products: [1, 1, 2]) == 4)
  }

  /// The bot picks its own pictures from a series made closer together, so none held may be among them.
  @Test
  func `pictures closer than a quarter of an hour count for nothing`() {
    // 6:20, 6:30, 6:40 and 6:50 at 6:57.
    #expect(cost([37, 27, 17, 7]) == 5)
    #expect(cost([13, 0]) == 5)
    #expect(cost([14, 0]) == 3)
  }

  /// Only what the request has room to list is left out: three pictures with a zoom word in it.
  @Test
  func `a held picture the request cannot list is not counted`() {
    #expect(cost([57, 42, 27, 12], zoom: 0) == 1)
    #expect(cost([57, 42, 27, 12], zoom: 1) == 2)
    #expect(cost([57, 42, 27, 12], zoom: 2) == 2)
  }
}
