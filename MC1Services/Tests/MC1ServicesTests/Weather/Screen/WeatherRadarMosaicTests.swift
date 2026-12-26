import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// Every held picture merged into one (docs/MESHWX_UI.md §18.2).
// One at a time: the long ones would keep the cores from the tests that wait on short timers.
@Suite("Weather radar mosaic", .serialized)
struct WeatherRadarMosaicTests {
  typealias F = WeatherRadarScreenTests
  typealias P = WeatherRadarPageTests

  /// 12:16 on some day; the other times are said by their minutes past 12.
  static let quarterPast: UInt32 = 29_832_496
  static let now = Date(unixMinutes: quarterPast + 4)
  /// Austin's patch of 2 degrees, and of 4.
  static let sharp = P.closest
  static let wide = P.middle
  /// On both patches.
  static let point = MeshWXCoordinate(latitude: 30.27, longitude: -97.74)

  /// A picture printed at 12 and so many minutes, all of it at one level.
  static func picture(
    _ tile: MeshWXRadarTile, _ minute: Int, level: UInt8 = 0, isCoarse: Bool = false,
    bounds: MeshWXRadarBounds? = nil, arrived: Double = 0
  ) -> WeatherStoredRadarTile {
    let size = isCoarse ? 16 : 32
    let wet = level == 0 ? [] : (0..<size * size).filter {
      bounds?.contains(row: $0 / size, col: $0 % size) != false
    }.map { ($0 / size, $0 % size, level) }
    return F.tile(
      south: tile.south, west: tile.west, zoom: tile.zoom, takenMinutes: UInt32(Int(quarterPast) - 16 + minute),
      isCoarse: isCoarse, bounds: bounds, wet: wet, receivedAt: now.addingTimeInterval(arrived))
  }

  static func mosaic(_ tiles: [WeatherStoredRadarTile], now: Date = now) -> WeatherRadarMosaic {
    .make(tiles: tiles, now: now)
  }

  /// The color of the block a point is in, which is what a person sees there; nil on dry ground.
  static func seen(_ mosaic: WeatherRadarMosaic, _ point: MeshWXCoordinate) -> WeatherRadarMosaic.Kind? {
    mosaic.blocks.first { $0.box.holds(point) }?.kind
  }

  @Test
  func `a picture whose western edge is off the map is not kept and not drawn`() {
    for zoom in 0...3 {
      for (west, isKept) in [(-181.0, false), (-180, true), (179, true), (180, false), (-32768, false), (32767, false)] {
        let stored = Self.picture(MeshWXRadarTile(south: 50, west: west, zoom: zoom), 16, level: 1)
        #expect(WeatherStateReducer.retainedRadarTiles([stored]) == (isKept ? [stored] : []), "\(west) z\(zoom)")
        #expect(Self.mosaic([stored]).blocks.contains { $0.kind == .light } == isKept, "\(west) z\(zoom)")
      }
      // An edge past a pole is as far as the wire's byte goes.
      for south in [-128.0, -91, 89, 127] {
        let stored = Self.picture(MeshWXRadarTile(south: south, west: 10, zoom: zoom), 16, level: 1)
        #expect(WeatherStateReducer.retainedRadarTiles([stored]) == [stored])
        _ = Self.mosaic([stored])
      }
    }
  }

  /// Pictures of all sizes and ages round Texas, whole and partial, with random cells.
  static func randomTiles(_ count: Int, using random: inout SeededRandom, zooms: ClosedRange<Int> = 0...3) -> [WeatherStoredRadarTile] {
    (0..<count).map { _ in
      let tile = MeshWXRadarTile.containing(
        latitude: .random(in: 27...33, using: &random), longitude: .random(in: -101 ... -94, using: &random),
        zoom: .random(in: zooms, using: &random))
      let isCoarse = Int.random(in: 0..<5, using: &random) == 0
      let size = isCoarse ? 16 : 32
      func ends() -> (UInt8, UInt8) {
        let ends = [Int.random(in: 0..<size, using: &random), Int.random(in: 0..<size, using: &random)].sorted()
        return (UInt8(ends[0]), UInt8(ends[1]))
      }
      var bounds: MeshWXRadarBounds?
      if Int.random(in: 0..<4, using: &random) == 0 {
        let (rows, columns) = (ends(), ends())
        bounds = MeshWXRadarBounds(row0: rows.0, row1: rows.1, col0: columns.0, col1: columns.1)
      }
      let wet = (0..<60).map { _ in
        (Int.random(in: 0..<size, using: &random), Int.random(in: 0..<size, using: &random), UInt8.random(in: 1...3, using: &random))
      }.filter { bounds?.contains(row: $0.0, col: $0.1) != false }
      return F.tile(
        south: tile.south, west: tile.west, zoom: tile.zoom,
        takenMinutes: quarterPast - UInt32.random(in: 0...130, using: &random), isCoarse: isCoarse, bounds: bounds,
        wet: wet, receivedAt: now.addingTimeInterval(.random(in: -3000...0, using: &random)))
    }
  }

  // MARK: - One picture for each piece of ground

  @Test
  func `a newer dry picture hides older rain`() {
    let mosaic = Self.mosaic([Self.picture(Self.sharp, 1, level: 2), Self.picture(Self.wide, 16)])
    #expect(Self.seen(mosaic, Self.point) == nil)
    #expect(mosaic.level(at: Self.point) == MeshWXRadarLevel.none)
    #expect(mosaic.blocks.allSatisfy { $0.kind == .veil })
  }

  @Test
  func `an older heavy cell never lies over a newer light one`() {
    let mosaic = Self.mosaic([Self.picture(Self.sharp, 16, level: 1), Self.picture(Self.wide, 1, level: 3)])
    #expect(Self.seen(mosaic, Self.point) == .light)
    // Round the sharp one the older is still the only one.
    #expect(Self.seen(mosaic, MeshWXCoordinate(latitude: 31.5, longitude: -98)) == .heavy)
    let both = mosaic.blocks.filter { $0.box.holds(Self.point) }
    #expect(both.count == 1)
  }

  @Test
  func `sharp 12:14 beats coarse 12:16`() {
    let sharp = Self.picture(Self.sharp, 14)
    #expect(Self.mosaic([Self.picture(Self.wide, 16), sharp]).picture(at: Self.point) == sharp)
  }

  @Test
  func `sharp 12:06 beats coarse 12:16, and 12:05 does not`() {
    let coarse = Self.picture(Self.wide, 16)
    let (six, five) = (Self.picture(Self.sharp, 6), Self.picture(Self.sharp, 5))
    #expect(Self.mosaic([coarse, six]).picture(at: Self.point) == six)
    #expect(Self.mosaic([coarse, five]).picture(at: Self.point) == coarse)
  }

  @Test
  func `two pictures of one patch go by time, 12:16 at 16 x 16 over 12:06 at 32 x 32`() {
    let newer = Self.picture(Self.sharp, 16, isCoarse: true)
    #expect(Self.mosaic([newer, Self.picture(Self.sharp, 6)]).picture(at: Self.point) == newer)
    // The same minute: the finer grid, then the last to arrive.
    let fine = Self.picture(Self.sharp, 16)
    #expect(Self.mosaic([newer, fine]).picture(at: Self.point) == fine)
    let later = Self.picture(Self.sharp, 16, level: 1, arrived: 5)
    #expect(Self.mosaic([later, fine]).picture(at: Self.point) == later)
  }

  @Test
  func `a newer partial picture of a patch leaves the older one outside its bounds`() {
    let north = Self.picture(
      Self.sharp, 16, bounds: MeshWXRadarBounds(row0: 0, row1: 9, col0: 0, col1: 31))
    let older = Self.picture(Self.sharp, 1, level: 1)
    let mosaic = Self.mosaic([north, older])
    // Ten cells of a sixteenth down from 31.
    #expect(mosaic.picture(at: MeshWXCoordinate(latitude: 30.38, longitude: -98)) == north)
    #expect(mosaic.picture(at: MeshWXCoordinate(latitude: 30.37, longitude: -98)) == older)
    #expect(Self.seen(mosaic, MeshWXCoordinate(latitude: 30.38, longitude: -98)) == nil)
    #expect(Self.seen(mosaic, MeshWXCoordinate(latitude: 30.37, longitude: -98)) == .light)
  }

  @Test
  func `ground outside a partial picture shows the one below, and the veil without one`() {
    let partial = Self.picture(
      Self.sharp, 16, bounds: MeshWXRadarBounds(row0: 0, row1: 9, col0: 0, col1: 31))
    let below = Self.picture(Self.wide, 10, level: 2)
    let south = MeshWXCoordinate(latitude: 29.5, longitude: -98)
    #expect(Self.mosaic([partial, below]).picture(at: south) == below)
    #expect(Self.mosaic([partial]).picture(at: south) == nil)
    #expect(Self.seen(Self.mosaic([partial]), south) == .veil)
  }

  @Test
  func `a picture elsewhere changes nothing here`() {
    var random = SeededRandom(seed: 3)
    let tiles = Self.randomTiles(12, using: &random)
    let far = Self.picture(MeshWXRadarTile(south: 40, west: -80, zoom: 1), 16, level: 3)
    let (without, with) = (Self.mosaic(tiles), Self.mosaic(tiles + [far]))
    let box = WeatherRadarRectangle(level: .none, south: 24, west: -104, north: 36, east: -92)
    #expect(without.cells(in: box).map(\.box) == with.cells(in: box).map(\.box))
    for point in WeatherRadarGroundTests.view(30, -98, width: 6).points {
      #expect(without.picture(at: point) == with.picture(at: point))
    }
  }

  @Test
  func `pictures of two radios are one layer`() {
    var (first, second) = (WeatherBotState(botID: 1), WeatherBotState(botID: 2))
    let (austin, houston) = (Self.picture(Self.sharp, 16, level: 1), Self.picture(P.houstons[0], 14, level: 2))
    first.radarTiles = [austin]
    second.radarTiles = [houston]
    let mosaic = Self.mosaic(WeatherRadarCard.tiles(in: [1: first, 2: second]))
    #expect(mosaic.picture(at: Self.point) == austin)
    #expect(mosaic.picture(at: P.houston.coordinate) == houston)
  }

  @Test
  func `a 16 degree picture is drawn`() {
    let tile = MeshWXRadarTile.containing(latitude: 30, longitude: -98, zoom: 3)
    let picture = Self.picture(tile, 16, level: 1)
    #expect(Self.seen(Self.mosaic([picture]), Self.point) == .light)
  }

  @Test
  func `a patch that goes on past 180 is drawn on both sides`() {
    let picture = Self.picture(MeshWXRadarTile(south: 10, west: 179, zoom: 0), 16, level: 1)
    let mosaic = Self.mosaic([picture])
    for longitude in [179.5, -179.5] {
      let point = MeshWXCoordinate(latitude: 11, longitude: longitude)
      #expect(mosaic.picture(at: point) == picture && Self.seen(mosaic, point) == .light)
    }
    #expect(mosaic.picture(at: MeshWXCoordinate(latitude: 11, longitude: -178.5)) == nil)
    let box = WeatherRadarGroundTests.view(11, 180, width: 1).box
    #expect(mosaic.cells(in: box).count > 100)
  }

  /// The rule worked out point by point, without the squares the merge works by.
  static func expected(_ point: MeshWXCoordinate, _ tiles: [WeatherStoredRadarTile]) -> WeatherStoredRadarTile? {
    let usable = tiles.filter { $0.takenMinutes + 116 >= quarterPast && $0.knownGround.holds(point) }
    let newest = Dictionary(grouping: usable, by: \.tile).values.compactMap { patch in
      patch.max { ($0.takenMinutes, $0.radar.size, $0.receivedAt) < ($1.takenMinutes, $1.radar.size, $1.receivedAt) }
    }
    guard let time = newest.map(\.takenMinutes).max() else { return nil }
    return newest.filter { $0.takenMinutes + 10 >= time }.max {
      (-$0.tile.zoom, $0.radar.size, $0.takenMinutes, $0.receivedAt)
        < (-$1.tile.zoom, $1.radar.size, $1.takenMinutes, $1.receivedAt)
    }
  }

  /// The time in the panel and the map are the same value, and both are the rule's.
  @Test
  func `the time in the panel is that of the picture drawn at the middle`() throws {
    var random = SeededRandom(seed: 4)
    for _ in 0..<60 {
      let tiles = Self.randomTiles(.random(in: 1...25, using: &random), using: &random)
      let mosaic = Self.mosaic(tiles)
      for _ in 0..<20 {
        let view = WeatherRadarGroundTests.view(
          .random(in: 26...34, using: &random), .random(in: -102 ... -93, using: &random), width: 1)
        let drawn = Self.expected(view.middle, tiles)
        #expect(mosaic.picture(at: view.middle) == drawn)
        let page = WeatherRadarPage.make(
          ground: view, mosaic: mosaic, tiles: tiles, place: nil, spot: nil, hasUSPlace: nil, now: Self.now)
        #expect(page.picture?.stored == drawn)
        let level = drawn.flatMap { stored in
          stored.tile.cell(latitude: view.middle.latitude, longitude: view.middle.longitude, size: stored.radar.size)
            .map { stored.radar.level(row: $0.row, col: $0.col) }
        }
        let kind: WeatherRadarMosaic.Kind? = switch level {
        case nil: .veil
        case .some(.none): nil
        case .light: .light
        case .moderate: .moderate
        case .heavy: .heavy
        }
        #expect(Self.seen(mosaic, view.middle) == kind)
      }
    }
  }

  // MARK: - How it looks

  @Test
  func `the colors are faint from 30 minutes and gone after 120`() {
    let rain = Self.picture(Self.sharp, 16, level: 2)
    func faint(_ minutes: Double) -> [Bool] {
      Self.mosaic([rain], now: rain.takenAt.addingTimeInterval(minutes * 60)).blocks.filter { $0.kind != .veil }.map(\.isFaint)
    }
    #expect(faint(29) == [false])
    #expect(faint(30) == [true])
    #expect(faint(120) == [true])
    #expect(faint(121).isEmpty)
  }

  @Test
  func `the blocks cover the world with no gap and no overlap`() {
    var random = SeededRandom(seed: 5)
    let sizes = [0, 1, 3, 20, 80]
    for count in sizes {
      let mosaic = Self.mosaic(Self.randomTiles(count, using: &random))
      func area(_ boxes: [WeatherRadarRectangle]) -> Double { boxes.map(\.area).reduce(0, +) }
      // Dry ground is worked out from the pictures alone, on the finest grid there is.
      var dry = 0.0
      for latitude in stride(from: 10.0 + 1.0 / 32, to: 60, by: 1.0 / 16) {
        for longitude in stride(from: -130.0 + 1.0 / 32, to: -70, by: 1.0 / 16) {
          if mosaic.level(at: MeshWXCoordinate(latitude: latitude, longitude: longitude)) == MeshWXRadarLevel.none {
            dry += 1.0 / 256
          }
        }
      }
      let world = 360 * 2 * WeatherRadarMercator.end
      #expect(abs(area(mosaic.blocks.map(\.box)) + dry - world) < 1e-6, "\(count)")
      // The areas add up, so none overlap if every box is where its color is.
      for block in mosaic.blocks where block.kind != .veil {
        let middle = MeshWXCoordinate(
          latitude: (block.box.south + block.box.north) / 2, longitude: (block.box.west + block.box.east) / 2)
        #expect(mosaic.level(at: middle) == block.box.level)
        #expect(mosaic.blocks.count { $0.box.holds(middle) } == 1)
      }
      #expect(mosaic.blocks.allSatisfy { $0.box.west >= -180 && $0.box.east <= 180 && abs($0.box.north) <= 85.0511 && abs($0.box.south) <= 85.0511 })
    }
    #expect(Self.mosaic([]).blocks.count == 1)
    // One picture: a band above, one below, and one on either side.
    #expect(Self.mosaic([Self.picture(Self.sharp, 16)]).blocks.count == 4)
  }

  @Test
  func `the key does not change with the clock but at 30 and 120 minutes`() {
    let tiles = [Self.picture(Self.sharp, 16, level: 1), Self.picture(Self.wide, 1)]
    let taken = tiles[0].takenAt
    // 12:01 turns 30 minutes old at 15 after 12:16, and passes two hours at 106.
    var changes: [Int] = []
    var last = WeatherRadarMosaic.key(tiles: tiles, now: taken)
    for minute in 1...125 {
      let now = taken.addingTimeInterval(Double(minute) * 60)
      let key = WeatherRadarMosaic.key(tiles: tiles.shuffled(), now: now)
      #expect(WeatherRadarMosaic.make(tiles: tiles, now: now).key == key)
      if key != last { changes.append(minute) }
      last = key
    }
    #expect(changes == [15, 30, 106, 121])
    // A picture hidden by a newer one of its patch is no part of it.
    let hidden = tiles + [Self.picture(Self.sharp, 1)]
    #expect(WeatherRadarMosaic.key(tiles: hidden, now: Self.now) == WeatherRadarMosaic.key(tiles: tiles, now: Self.now))
  }

  /// A full store in the slowest case there is: 8 degrees each, most of them partial.
  @Test
  func `80 pictures merge in under half a second`() {
    var random = SeededRandom(seed: 6)
    let wide = (0..<80).map { index in
      let cells = (0..<1024).map { _ in Int.random(in: 0..<4, using: &random) == 0 ? UInt8.random(in: 1...3, using: &random) : 0 }
      let bounds = index % 4 == 0 ? nil : MeshWXRadarBounds(row0: 3, row1: 29, col0: 2, col1: 30)
      return Self.stored(
        MeshWXRadarTile.containing(
          latitude: .random(in: 26...48, using: &random), longitude: .random(in: -122 ... -70, using: &random), zoom: 2),
        minutesOld: UInt32(index % 5) * 15, cells: cells, bounds: bounds)
    }
    let mixed = Self.randomTiles(80, using: &random, zooms: 0...2)
    for (name, tiles) in [("partial 8 degree", wide), ("mixed", mixed)] {
      var blocks = 0
      let time = ContinuousClock().measure { blocks = Self.mosaic(tiles).blocks.count }
      print("80 \(name) pictures: \(time), \(blocks) blocks")
      #expect(time < .milliseconds(500), "\(name)")
      let key = ContinuousClock().measure { _ = WeatherRadarMosaic.key(tiles: tiles, now: Self.now) }
      print("80 \(name) pictures: the key alone \(key)")
    }
  }

  static func stored(
    _ tile: MeshWXRadarTile, minutesOld: UInt32, cells: [UInt8], bounds: MeshWXRadarBounds? = nil
  ) -> WeatherStoredRadarTile {
    let radar = MeshWXRadar(
      takenMinutes: quarterPast - minutesOld, south: tile.south, west: tile.west, zoom: tile.zoom, product: 1,
      isCoarse: false, bounds: bounds, cells: cells)
    return WeatherStoredRadarTile(tile: tile, radar: radar, receivedAt: now, source: .goesSatellite)
  }

  // MARK: - The cells in a box

  @Test
  func `the cells in a box are the pictures' own, cut to it, dry ones too`() {
    let box = WeatherRadarRectangle(level: .none, south: 29.5, west: -98.53, north: 30.5, east: -97.5)
    let one = Self.mosaic([Self.picture(Self.sharp, 16)]).cells(in: box)
    #expect(one.count == 16 * 17)
    #expect(abs(one.map(\.box.area).reduce(0, +) - box.area) < 1e-9)
    // Under a sharp one a wide one has no cells there.
    let two = Self.mosaic([Self.picture(Self.sharp, 16), Self.picture(Self.wide, 16, level: 3)]).cells(in: box)
    #expect(two == one || two.allSatisfy { $0.level == .none })
  }
}
