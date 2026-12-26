import CoreGraphics
import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The 1 degree patch on the Map's radar page: how it is drawn, when it is asked for, and what is said of the
/// answer (docs/MESHWX_UI.md §18.2).
// One at a time: the long ones would keep the cores from the tests that wait on short timers.
@Suite("Weather radar, 1 degree", .serialized)
struct WeatherRadarFineTests {
  typealias A = WeatherRadarAimTests
  typealias F = WeatherRadarScreenTests
  typealias G = WeatherRadarGroundTests
  typealias M = WeatherRadarMosaicTests
  typealias P = WeatherRadarPageTests
  typealias L = WeatherRadarAskLineTests

  static let now = F.taken
  /// Round 30.5, -97.5: south 30 to 31, west 98 to 97.
  static let fine = MeshWXRadarTile(south: 30, west: -98, zoom: -1)
  static let fallback = MeshWXRadarTile(south: 30, west: -98, zoom: 0)
  static let middle = MeshWXCoordinate(latitude: 30.5, longitude: -97.5)
  /// Close in over it: 0.6 degrees wide and 0.68 high.
  static let close = G.view(30.5, -97.5, width: 0.6)

  static func aim(
    _ ground: WeatherRadarGround = close, _ tiles: [WeatherStoredRadarTile] = [], pending: [MeshWXRadarTile] = [],
    answers: [WeatherRadarAim.Answer] = [], offersFine: Bool = true, now: Date = now
  ) -> WeatherRadarAim {
    .make(
      ground: ground, mosaic: .make(tiles: tiles, now: now), tiles: tiles, pending: pending, answers: answers,
      offersFine: offersFine, now: now)
  }

  static func hour(
    _ ground: WeatherRadarGround = close, _ tiles: [WeatherStoredRadarTile], answers: [WeatherRadarAim.Answer] = [],
    offersFine: Bool = true
  ) -> (tile: MeshWXRadarTile, loop: WeatherRadarLoop)? {
    WeatherRadarPage.hour(
      on: ground, mosaic: .make(tiles: tiles, now: now), tiles: tiles, answers: answers, offersFine: offersFine, now: now)
  }

  static func held(
    _ tile: MeshWXRadarTile, _ minutes: UInt32 = 0, product: UInt8 = 1, bounds: MeshWXRadarBounds? = nil
  ) -> WeatherStoredRadarTile {
    var stored = A.held(tile, minutes, bounds: bounds)
    stored.radar.product = product
    return stored
  }

  // MARK: - The merged map

  @Test
  func `sharp 1 degree 12:06 beats 2 degrees 12:16, and 12:05 does not`() {
    let wide = M.picture(Self.fallback, 16)
    let (six, five) = (M.picture(Self.fine, 6), M.picture(Self.fine, 5))
    #expect(M.mosaic([wide, six]).picture(at: Self.middle) == six)
    #expect(M.mosaic([wide, five]).picture(at: Self.middle) == wide)
  }

  @Test
  func `half-degree edges are drawn where they are, with the 2 degree picture around them`() {
    let tile = MeshWXRadarTile(south: 29.5, west: -98.5, zoom: -1)
    let mosaic = M.mosaic([M.picture(P.closest, 16, level: 1), M.picture(tile, 14, level: 3)])
    let heavy = mosaic.blocks.filter { $0.kind == .heavy }.map(\.box)
    #expect(heavy == [WeatherRadarRectangle(level: .heavy, south: 29.5, west: -98.5, north: 30.5, east: -97.5)])
    for (latitude, longitude) in [(29.49, -98.0), (30.51, -98), (30, -98.51), (30, -97.49)] {
      #expect(M.seen(mosaic, MeshWXCoordinate(latitude: latitude, longitude: longitude)) == .light)
    }
    // One cell of 1/32 degree, in the north-western corner.
    var one = M.picture(tile, 14)
    one.radar.cells[0] = 2
    let cell = M.mosaic([one]).blocks.filter { $0.kind == .moderate }.map(\.box)
    #expect(cell == [WeatherRadarRectangle(
      level: .moderate, south: 30.5 - 1.0 / 32, west: -98.5, north: 30.5, east: -98.5 + 1.0 / 32)])
    // The southern edge belongs to it, the northern does not.
    #expect(M.mosaic([one]).picture(at: MeshWXCoordinate(latitude: 29.5, longitude: -98)) == one)
    #expect(M.mosaic([one]).picture(at: MeshWXCoordinate(latitude: 30.5, longitude: -98)) == nil)
  }

  @Test
  func `the blocks cover the world with no gap and no overlap, with all five sizes`() {
    var random = SeededRandom(seed: 21)
    for count in [1, 20, 80] {
      let mosaic = M.mosaic(M.randomTiles(count, using: &random, zooms: -1...3))
      let side = 1.0 / 32
      var dry = 0
      for latitude in stride(from: 14 + side / 2, to: 46, by: side) {
        for longitude in stride(from: -120 + side / 2, to: -76, by: side)
        where mosaic.level(at: MeshWXCoordinate(latitude: latitude, longitude: longitude)) == MeshWXRadarLevel.none {
          dry += 1
        }
      }
      let world = 360 * 2 * WeatherRadarMercator.end
      let area = mosaic.blocks.map(\.box.area).reduce(0, +)
      #expect(abs(area + Double(dry) * side * side - world) < 1e-6, "\(count)")
      for block in mosaic.blocks where block.kind != .veil {
        let middle = MeshWXCoordinate(
          latitude: (block.box.south + block.box.north) / 2, longitude: (block.box.west + block.box.east) / 2)
        #expect(mosaic.level(at: middle) == block.box.level)
      }
    }
  }

  @Test
  func `the picture at a point is the rule's, at 5,000 points`() {
    var random = SeededRandom(seed: 22)
    for _ in 0..<50 {
      let tiles = M.randomTiles(.random(in: 1...40, using: &random), using: &random, zooms: -1...3)
      let mosaic = M.mosaic(tiles)
      for _ in 0..<100 {
        let point = MeshWXCoordinate(
          latitude: .random(in: 26...34, using: &random), longitude: .random(in: -102 ... -93, using: &random))
        let drawn = M.expected(point, tiles)
        #expect(mosaic.picture(at: point) == drawn)
        let level = drawn.flatMap { stored in
          stored.tile.cell(latitude: point.latitude, longitude: point.longitude, size: stored.radar.size)
            .map { stored.radar.level(row: $0.row, col: $0.col) }
        }
        #expect(mosaic.level(at: point) == level)
        #expect(M.seen(mosaic, point)?.level ?? (level == nil ? nil : MeshWXRadarLevel.none)
          == (level == nil ? MeshWXRadarLevel.none : level))
      }
    }
  }

  @Test
  func `a coarse 16 degree picture, whose cells are larger than a square, beside a fine one`() {
    let wide = MeshWXRadarTile.containing(latitude: 30, longitude: -98, zoom: 3)
    var coarse = M.picture(wide, 16, level: 1, isCoarse: true)
    // The cell of one degree round 30.5, -97.5, and the one east of it.
    let row = Int(wide.north - 30.5), column = Int(-97.5 - wide.west)
    coarse.radar.cells[row * 16 + column] = 3
    coarse.radar.cells[row * 16 + column + 1] = 2
    let fine = M.picture(MeshWXRadarTile(south: 30, west: -97.5, zoom: -1), 16)
    let mosaic = M.mosaic([coarse, fine])
    #expect(mosaic.picture(at: MeshWXCoordinate(latitude: 30.2, longitude: -97.4)) == fine)
    #expect(mosaic.blocks.filter { $0.kind == .heavy }.map(\.box)
      == [WeatherRadarRectangle(level: .heavy, south: 30, west: -98, north: 31, east: -97.5)])
    #expect(mosaic.blocks.filter { $0.kind == .moderate }.map(\.box)
      == [WeatherRadarRectangle(level: .moderate, south: 30, west: -96.5, north: 31, east: -96)])
  }

  @Test
  func `80 pictures with 20 fine ones merge in under half a second`() {
    var random = SeededRandom(seed: 23)
    func full(_ index: Int, zoom: Int) -> WeatherStoredRadarTile {
      let cells = (0..<1024).map { _ in Int.random(in: 0..<4, using: &random) == 0 ? UInt8.random(in: 1...3, using: &random) : 0 }
      return M.stored(
        MeshWXRadarTile.containing(
          latitude: .random(in: 26...48, using: &random), longitude: .random(in: -122 ... -70, using: &random), zoom: zoom),
        minutesOld: UInt32(index % 5) * 15, cells: cells,
        bounds: index % 4 == 0 ? nil : MeshWXRadarBounds(row0: 3, row1: 29, col0: 2, col1: 30))
    }
    let tiles = (0..<20).map { full($0, zoom: -1) } + (0..<60).map { full($0, zoom: 2) }
    var blocks = 0
    let time = ContinuousClock().measure { blocks = M.mosaic(tiles).blocks.count }
    print("80 pictures, 20 of them fine: \(time), \(blocks) blocks")
    #expect(time < .milliseconds(500))
  }

  // MARK: - The squares

  @Test
  func `the fine squares: round a point, over a point, their middle and their fallback`() {
    #expect(WeatherRadarSquare.round(F.austin, zoom: -1) == Self.fine)
    #expect(WeatherRadarSquare.middle(Self.fine) == Self.middle)
    #expect(WeatherRadarSquare.fallback(of: Self.fine) == Self.fallback)
    #expect(WeatherRadarSquare.fallback(of: Self.fallback) == nil)
    #expect(WeatherRadarSquare.round(F.austin, zoom: -2) == nil)
    let over = WeatherRadarSquare.all(over: F.austin, zoom: -1)
    #expect(over.count == 4 && over.contains(Self.fine) && over.allSatisfy { $0.holds(F.austin) })
    for longitude in [179.9, -179.9] {
      let square = WeatherRadarSquare.round(MeshWXCoordinate(latitude: 10, longitude: longitude), zoom: -1)
      #expect(square.map { $0.isOnMap } == true)
    }
  }

  // MARK: - When it is asked for

  @Test
  func `the four conditions, at both sides of each limit`() {
    #expect(Self.aim().tile == Self.fine && Self.aim().button == .here && Self.aim().isFilled)
    #expect(Self.aim().request?.wireText == ">radar 30.5,-97.5 z-1")
    // 1: the announcement.
    #expect(Self.aim(offersFine: false).tile == Self.fallback)
    // 2: the side. A square view at the equator is as high as it is wide.
    func square(_ side: Double) -> Int? {
      Self.aim(G.view(0.5, -97.5, width: side, size: CGSize(width: 400, height: 400))).tile?.zoom
    }
    #expect(square(0.799) == -1 && square(0.801) == 0)
    // 3: the longer side, across and up.
    func across(_ width: Double) -> Int? {
      Self.aim(G.view(0.5, -97.5, width: width, size: CGSize(width: 800, height: 400))).tile?.zoom
    }
    func up(_ height: Double) -> Int? {
      Self.aim(G.view(0.5, -97.5, width: height / 2, size: CGSize(width: 400, height: 800))).tile?.zoom
    }
    #expect(across(0.879) == -1 && across(0.881) == 0)
    #expect(up(0.879) == -1 && up(0.881) == 0)
    // 4: what is drawn in the middle.
    func over(_ minutes: UInt32, _ product: UInt8, _ tile: MeshWXRadarTile = Self.fallback) -> WeatherRadarAim {
      Self.aim(Self.close, [Self.held(tile, minutes, product: product)])
    }
    #expect(over(10, 1).button == .sharper && over(10, 1).tile == Self.fine)
    #expect(over(29, 0).tile == Self.fallback && over(30, 0).tile == Self.fine)
    for minutes in [UInt32(10), 29, 30, 110] { #expect((over(minutes, 11).tile?.zoom ?? 0) == 0) }
    // A larger patch from those says nothing.
    for product in [UInt8(0), 11] {
      #expect(over(10, product, MeshWXRadarTile(south: 28, west: -100, zoom: 1)).tile == Self.fine)
    }
  }

  /// The limit at Austin on his phone, as the contract has it.
  @Test
  func `at Austin the finest patch is asked for up to 0,75 degrees`() {
    var width = 0.5
    while Self.aim(G.view(F.austin.latitude, F.austin.longitude, width: width)).tile?.zoom == -1 { width += 0.001 }
    #expect(abs(width - 0.78) < 0.03, "\(width)")
  }

  static let shapes = [
    CGSize(width: 430, height: 563), CGSize(width: 393, height: 480), CGSize(width: 375, height: 300),
    CGSize(width: 320, height: 640), CGSize(width: 852, height: 250), CGSize(width: 1024, height: 900),
    CGSize(width: 1300, height: 500), CGSize(width: 600, height: 600)
  ]

  @Test
  func `the home view never asks for 1 degree, nor for its last hour`() throws {
    for place in G.places(500, seed: 24) {
      let own = try #require(WeatherRadarSquare.round(place, zoom: -1))
      let wide = try #require(WeatherRadarSquare.round(place, zoom: 0))
      let stacks = [[], [Self.held(own)], [Self.held(own), Self.held(wide)], [Self.held(own, 20)]].map {
        ($0, WeatherRadarMosaic.make(tiles: $0, now: Self.now))
      }
      for size in Self.shapes {
        let home = G.home(place, size: size)
        for (tiles, mosaic) in stacks {
          let aim = WeatherRadarAim.make(ground: home, mosaic: mosaic, tiles: tiles, offersFine: true, now: Self.now)
          let hour = WeatherRadarPage.hour(on: home, mosaic: mosaic, tiles: tiles, offersFine: true, now: Self.now)
          guard aim.tile?.zoom ?? 0 >= 0, hour?.tile.zoom ?? 0 >= 0 else {
            Issue.record("\(place) \(size)")
            return
          }
        }
      }
    }
  }

  /// Each path that could keep or try a fine patch, with a fine picture drawn and the gate shut by each rule.
  @Test
  func `with the gate shut no path asks for it, whatever is drawn`() {
    let tall = G.view(30.5, -97.5, width: 0.42, size: CGSize(width: 300, height: 760))
    let wide = G.view(30.5, -97.5, width: 0.82, size: CGSize(width: 500, height: 560))
    #expect(max(tall.width, tall.height) > 0.88 && tall.side <= 0.8)
    #expect(max(wide.width, wide.height) <= 0.88 && wide.side > 0.8)
    for (view, offersFine) in [(Self.close, false), (tall, true), (wide, true)] {
      #expect(!WeatherRadarAim.isFineOpen(for: view, offersFine: offersFine))
      for minutes in [UInt32(0), 20, 40] {
        // Under it, beside it, and beside it with old ground on the other side.
        for tiles in [
          [Self.held(Self.fine, minutes)],
          [Self.held(MeshWXRadarTile(south: 30, west: -97.5, zoom: -1), minutes)],
          [Self.held(Self.fine), Self.held(MeshWXRadarTile(south: 30, west: -97.5, zoom: -1), minutes)]
        ] {
          let aim = Self.aim(view, tiles, offersFine: offersFine)
          #expect(aim.tile?.zoom ?? 0 == 0)
          #expect(Self.hour(view, tiles, offersFine: offersFine)?.tile.zoom ?? 0 == 0)
        }
      }
    }
    // The titles stay those of the pictures.
    #expect(Self.aim(Self.close, [Self.held(Self.fine)], offersFine: false).button == .upToDate)
    #expect(Self.aim(Self.close, [Self.held(Self.fine, 20)], offersFine: false).button == .newer)
  }

  @Test
  func `without the announcement no stack of pictures gives a fine patch`() {
    var random = SeededRandom(seed: 25)
    var asked = 0
    for _ in 0..<4000 {
      let tiles = M.randomTiles(.random(in: 1...8, using: &random), using: &random, zooms: -1...2)
      let view = G.view(
        .random(in: 28...32, using: &random), .random(in: -100 ... -95, using: &random),
        width: exp(.random(in: log(0.2)...log(6), using: &random)))
      let mosaic = M.mosaic(tiles)
      let aim = WeatherRadarAim.make(ground: view, mosaic: mosaic, tiles: tiles, now: M.now)
      let hour = WeatherRadarPage.hour(on: view, mosaic: mosaic, tiles: tiles, now: M.now)
      if aim.tile != nil { asked += 1 }
      if aim.tile?.zoom ?? 0 < 0 || hour?.tile.zoom ?? 0 < 0 { Issue.record("\(view.middle) \(view.width)") }
    }
    #expect(asked > 2000)
  }

  // MARK: - The rows

  @Test
  func `each row with the finest size`() {
    let sharp = Self.held(Self.fine)
    // 2 and 3.
    #expect(Self.aim().button == .here)
    for zoom in 0...2 {
      let tile = MeshWXRadarTile.containing(latitude: 30.5, longitude: -97.5, zoom: zoom)
      let aim = Self.aim(Self.close, [Self.held(tile, 5)])
      #expect(aim.button == .sharper && aim.tile == Self.fine && aim.isFilled && aim.isMiddleCoarse)
    }
    // 4 and 6.
    for minutes in [UInt32(20), 40] {
      let aim = Self.aim(Self.close, [Self.held(Self.fine, minutes)])
      #expect(aim.button == .newer && aim.tile == Self.fine && !aim.isMiddleCoarse)
    }
    // 5: gray beside it, filled with another fine one.
    let east = G.view(30.5, -97.2, width: 0.6)
    let gray = Self.aim(east, [sharp])
    #expect(gray.button == .here && gray.tile?.zoom == -1 && gray.tile != Self.fine)
    #expect(gray.tile.map { $0.holds(MeshWXCoordinate(latitude: 30.5, longitude: -96.95)) } == true)
    // 5a: old ground beside it.
    let old = Self.aim(G.view(30.5, -97.1, width: 0.6), [sharp, Self.held(MeshWXRadarTile(south: 30, west: -97, zoom: -1), 40)])
    #expect(old.button == .newer && old.tile?.zoom == -1 && old.oldShare >= 0.25)
    // 7.
    #expect(Self.aim(Self.close, [sharp]).button == .upToDate)
  }

  @Test
  func `national 2 degrees: nothing sharper at 10 minutes, and a newer one at 40`() {
    let ten = Self.aim(Self.close, [Self.held(Self.fallback, 10, product: 0)])
    #expect(ten.button == .upToDate && ten.tile == nil && !ten.isMiddleCoarse)
    let forty = Self.aim(Self.close, [Self.held(Self.fallback, 40, product: 0)])
    #expect(forty.button == .newer && forty.tile == Self.fine)
    // A regional one of that age may have a sharper one beside it.
    #expect(Self.aim(Self.close, [Self.held(Self.fallback, 40)]).button == .sharper)
    let alaska = Self.aim(Self.close, [Self.held(Self.fallback, 40, product: 11)])
    #expect(alaska.button == .newer && alaska.tile?.zoom == 0)
  }

  @Test
  func `after a fallback the patch is left out for 15 minutes`() {
    let answers = [A.answer(Self.fine, 14, isNoPicture: true)]
    // A fresh one is up to date, and a newer one is that of the patch that came.
    #expect(Self.aim(Self.close, [Self.held(Self.fallback, 10)], answers: answers).button == .upToDate)
    for product in [UInt8(0), 1] {
      for minutes in [UInt32(20), 40] {
        let newer = Self.aim(Self.close, [Self.held(Self.fallback, minutes, product: product)], answers: answers)
        #expect(newer.button == .newer && newer.tile == Self.fallback, "\(product) \(minutes)")
      }
    }
    #expect(Self.aim(Self.close, answers: answers).tile == Self.fallback)
    // Then it is offered again. An answer with the patch itself leaves nothing out.
    #expect(Self.aim(Self.close, [Self.held(Self.fallback, 10)], answers: [A.answer(Self.fine, 15, isNoPicture: true)]).tile
      == Self.fine)
    #expect(Self.aim(Self.close, [Self.held(Self.fallback, 10)], answers: [A.answer(Self.fine, 1)]).tile == Self.fine)
  }

  @Test
  func `after a refusal for want of a picture the button is plain for 5 minutes, also for the 2 degree patch`() {
    let old = Self.held(Self.fallback, 40)
    for tiles in [[], [old]] {
      #expect(Self.aim(Self.close, tiles).isFilled)
      for (minutes, isFilled) in [(0.0, false), (1, false), (4, false), (5, true), (14, true)] {
        let aim = Self.aim(Self.close, tiles, answers: [A.answer(Self.fine, minutes, isNoPicture: true)])
        #expect(aim.tile == Self.fallback && aim.isFilled == isFilled, "\(tiles.count) \(minutes)")
      }
    }
    // An answer for the 1 degree patch with that patch says nothing of the 2 degree one.
    let shut = Self.aim(Self.close, answers: [A.answer(Self.fine, 1)], offersFine: false)
    #expect(shut.tile == Self.fallback && shut.isFilled)
  }

  @Test
  func `out of reach by a partial 2 degree picture, which is what the radio sends`() {
    // The northern quarter of the fallback patch.
    let partial = Self.held(Self.fallback, 5, bounds: MeshWXRadarBounds(row0: 0, row1: 7, col0: 0, col1: 31))
    let aim = Self.aim(Self.close, [partial])
    #expect(aim.isOutOfReach && aim.grayShare == 0 && aim.button == .upToDate)
    #expect(!Self.aim(Self.close, [Self.held(Self.fallback, 30, bounds: partial.radar.bounds)]).isOutOfReach)
  }

  /// 3,000 views from 0.4 degrees wide up to the limit: how much one tap and then a second leave gray.
  @Test
  func `one tap on an empty close view leaves at most a third gray, and two at most a tenth`() throws {
    var random = SeededRandom(seed: 26)
    var first: [Double] = []
    var second: [Double] = []
    while first.count < 3000 {
      let view = G.view(
        .random(in: 25...49, using: &random), .random(in: -125 ... -67, using: &random),
        width: .random(in: 0.4...0.88, using: &random))
      guard WeatherRadarAim.isFineOpen(for: view, offersFine: true) else { continue }
      let tile = try #require(Self.aim(view).tile)
      #expect(tile.zoom == -1)
      // By area, on the map as it is drawn.
      let up = WeatherRadarMercator.up
      let across = (min(view.box.east, tile.east) - max(view.box.west, tile.west)) / (view.box.east - view.box.west)
      let high = (up(min(view.box.north, tile.north)) - up(max(view.box.south, tile.south)))
        / (up(view.box.north) - up(view.box.south))
      first.append(1 - across * high)
      let next = Self.aim(view, [Self.held(tile)]).tile
      second.append(view.share { !tile.holds($0) && next?.holds($0) != true })
    }
    func share(_ holds: (Double) -> Bool) -> Double { Double(first.count(where: holds)) / Double(first.count) }
    let worst = (first.max() ?? 1, second.max() ?? 1)
    print("fine, one tap: none gray \(share { $0 < 1e-9 }), under a tenth \(share { $0 < 0.1 }), over a quarter \(share { $0 > 0.25 }), worst \(worst.0); two taps: worst \(worst.1)")
    #expect(worst.0 <= 1.0 / 3 && worst.1 <= 0.1)
    #expect(share { $0 > 0.25 } < 0.01)
    #expect(abs(share { $0 < 1e-9 } - 0.63) < 0.03 && abs(share { $0 < 0.1 } - 0.86) < 0.03)
  }

  // MARK: - The last hour

  @Test
  func `the last hour is that of the fine patch with the gate open, else of the 2 degree one`() throws {
    let tiles = [Self.held(Self.fine), Self.held(Self.fine, 15)]
    let open = try #require(Self.hour(Self.close, tiles))
    #expect(open.tile == Self.fine && open.loop.held.count == 2)
    #expect(open.loop.ask(square: open.tile).wireText == ">radar 30.5,-97.5 z-1 loop 2338 2323")
    #expect(open.loop.packetCost(square: open.tile, sourceTiles: tiles, now: Self.now) == 3)
    let answers = [A.answer(Self.fine, 14, isNoPicture: true)]
    for shut in [Self.hour(Self.close, tiles, offersFine: false), Self.hour(Self.close, tiles, answers: answers)] {
      let shut = try #require(shut)
      #expect(shut.tile == Self.fallback && shut.loop == .empty)
      #expect(shut.loop.ask(square: shut.tile).wireText == ">radar 31,-97 loop")
      #expect(shut.loop.packetCost(square: shut.tile, sourceTiles: tiles, now: Self.now) == 5)
    }
    // With what is held of it.
    let both = tiles + [Self.held(Self.fallback, 15)]
    #expect(Self.hour(Self.close, both, offersFine: false)?.loop.held.count == 1)
    #expect(Self.hour(Self.close, tiles, answers: [A.answer(Self.fine, 15, isNoPicture: true)])?.tile == Self.fine)
    // The page hands both on.
    func page(_ offersFine: Bool, _ answers: [WeatherRadarAim.Answer] = []) -> WeatherRadarPage {
      .make(
        ground: Self.close, mosaic: .make(tiles: tiles, now: Self.now), tiles: tiles, place: nil, spot: nil,
        hasUSPlace: nil, answers: answers, offersFine: offersFine, now: Self.now)
    }
    #expect(page(true).hourTile == Self.fine && page(false).hourTile == Self.fallback)
    #expect(page(true, answers).hourTile == Self.fallback)
  }

  @Test
  func `a run over fine and 2 degree pictures keeps one patch to a piece of ground`() throws {
    let wide = WeatherRadarRunTests.hour(Self.fallback, [-29, -14, 1, 16])
    // One fine picture loses to an hour of history, and a whole fine hour wins.
    let one = try #require(WeatherRadarRunTests.run(wide + [M.picture(Self.fine, 16)], Self.close))
    let all = try #require(WeatherRadarRunTests.run(wide + WeatherRadarRunTests.hour(Self.fine, [-29, -14, 1, 16]), Self.close))
    let outside = MeshWXCoordinate(latitude: 31.5, longitude: -96.5)
    for mark in 0..<4 {
      #expect(one.mosaic(at: mark).picture(at: Self.middle)?.tile == Self.fallback)
      #expect(all.mosaic(at: mark).picture(at: Self.middle)?.tile == Self.fine)
      #expect(all.mosaic(at: mark).picture(at: outside)?.tile == Self.fallback)
    }
  }

  // MARK: - The line

  static func asked(loop: Bool = false) -> WeatherRadarAsked {
    var asked = L.asked(fine, name: "Austin")
    if loop { asked.request = WeatherRadarLoop.empty.ask(square: fine) }
    return asked
  }

  static func came(_ tile: MeshWXRadarTile, madeMinutesBefore minutes: UInt32 = 2, secondsAgo: Double = 0) -> WeatherStoredRadarTile {
    var stored = P.held(tile, receivedAt: L.now.addingTimeInterval(-secondsAgo))
    stored.radar.takenMinutes = MeshWXPresentation.unixMinutes(for: L.now) - minutes
    return stored
  }

  @Test
  func `an ask knows its fallback, and whether it was answered with it`() {
    let asked = Self.asked()
    #expect(asked.fallback == Self.fallback && L.asked().fallback == nil)
    #expect(asked.isAnswered(by: Self.fine) && asked.isAnswered(by: Self.fallback) && !asked.isAnswered(by: P.closest))
    #expect(L.asked().isAnswered(by: L.houston) && !L.asked().isAnswered(by: P.houstons[1]))
    let (sharp, wide) = (Self.came(Self.fine), Self.came(Self.fallback))
    let before = [Self.came(Self.fine, secondsAgo: 61), Self.came(Self.fallback, secondsAgo: 61)]
    #expect(asked.hasCome(in: [wide]) && asked.hasCome(in: [sharp]) && !asked.hasCome(in: before))
    #expect(asked.fellBack(in: before + [wide]) && !asked.fellBack(in: [wide, sharp]) && !asked.fellBack(in: before))
    // Passed on to a radio without the announcement, the ask is for the 2 degree patch.
    var other = asked
    other.request = WeatherRadarCard.ask(square: Self.fallback)
    #expect(!other.fellBack(in: [wide]) && other.hasCome(in: [wide]))
  }

  @Test
  func `a fallback that comes says nothing, or that it is the newest there is`() {
    func brought(_ tiles: [WeatherStoredRadarTile], loop: Bool = false) -> WeatherRadarAskLine.Brought? {
      WeatherRadarAskLine.brought(
        by: Self.asked(loop: loop), status: L.settled(), isUnchanged: false, tiles: tiles,
        mosaic: .make(tiles: tiles, now: L.now), on: Self.close)
    }
    #expect(brought([Self.came(Self.fallback)]) == .fresh)
    #expect(brought([Self.came(Self.fallback, madeMinutesBefore: 12)]) == .newest)
    // The patch itself comes before it.
    #expect(brought([Self.came(Self.fallback, madeMinutesBefore: 12), Self.came(Self.fine)]) == .fresh)
    #expect(brought([Self.came(Self.fallback, madeMinutesBefore: 12)], loop: true) == .newest)
    #expect(brought([Self.came(P.closest)]) == nil)
    #expect(L.line(Self.close, asked: Self.asked(), L.settled(), brought: .fresh) == .idle)
    #expect(L.line(Self.close, asked: Self.asked(), L.settled(), brought: .newest) == .newest)
  }

  @Test
  func `reason 1 to a fine ask has no line of its own on screen, and no radar came off it`() {
    let refused = L.settled(.notAvailable(.unknownLocation))
    for loop in [false, true] {
      #expect(L.line(Self.close, asked: Self.asked(loop: loop), refused, isMiddleGray: true) == .gray)
      #expect(L.line(Self.close, asked: Self.asked(loop: loop), refused) == .idle)
      #expect(L.line(L.overHouston, title: "Houston", asked: Self.asked(loop: loop), refused) == .elsewhereMissing(name: "Austin"))
    }
    // Other reasons keep their sentence, and so does reason 1 to another ask.
    let none = L.settled(.notAvailable(.noData))
    #expect(L.line(Self.close, asked: Self.asked(), none) == .own(none))
    #expect(L.line(L.overHouston, asked: L.asked(), refused) == .own(refused))
  }
}
