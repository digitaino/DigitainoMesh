import CoreGraphics
import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// What a tap on Get brings, and what the button says (docs/MESHWX_UI.md §18.2).
// One at a time: the long ones would keep the cores from the tests that wait on short timers.
@Suite("Weather radar aim", .serialized)
struct WeatherRadarAimTests {
  typealias F = WeatherRadarScreenTests
  typealias P = WeatherRadarPageTests
  typealias G = WeatherRadarGroundTests

  /// The minute the pictures of age 0 are printed at.
  static let now = F.taken

  static func aim(
    _ ground: WeatherRadarGround, _ tiles: [WeatherStoredRadarTile] = [], pending: [MeshWXRadarTile] = [],
    answers: [WeatherRadarAim.Answer] = [], now: Date = now
  ) -> WeatherRadarAim {
    .make(
      ground: ground, mosaic: .make(tiles: tiles, now: now), tiles: tiles, pending: pending, answers: answers, now: now)
  }

  static func gray(_ ground: WeatherRadarGround, _ tiles: [WeatherStoredRadarTile], now: Date = now) -> Double {
    let mosaic = WeatherRadarMosaic.make(tiles: tiles, now: now)
    return ground.share { mosaic.picture(at: $0) == nil }
  }

  /// A picture this many minutes old that also came that long ago.
  static func held(
    _ tile: MeshWXRadarTile, _ minutes: UInt32 = 0, bounds: MeshWXRadarBounds? = nil
  ) -> WeatherStoredRadarTile {
    P.held(tile, minutesOld: minutes, bounds: bounds, receivedAt: now.addingTimeInterval(Double(minutes) * -60))
  }

  static func answer(_ tile: MeshWXRadarTile, _ minutesAgo: Double, isNoPicture: Bool = false) -> WeatherRadarAim.Answer {
    .init(tile: tile, at: now.addingTimeInterval(-minutesAgo * 60), isNoPicture: isNoPicture)
  }

  /// The widest view at a latitude that is not too wide, by halving.
  static func limit(_ latitude: Double, size: CGSize = G.size) -> Double {
    var (fits, over) = (0.1, 30.0)
    for _ in 0..<40 {
      let width = (fits + over) / 2
      if WeatherRadarAim.size(for: G.view(latitude, -98, width: width, size: size)) != nil { fits = width } else { over = width }
    }
    return fits
  }

  static let home = G.home()
  static let homePatch = P.closest

  // MARK: - The size

  @Test
  func `on an empty map one scale gives one size wherever the grid falls`() throws {
    for (width, size) in [(0.05, 0), (1, 0), (1.45, 0), (1.6, 1), (2.9, 1), (3.1, 2), (5.9, 2)] {
      for north in 0..<9 {
        for east in 0..<9 {
          let view = G.view(30 + Double(north) / 16, -98 + Double(east) / 2, width: width)
          let aim = Self.aim(view)
          #expect(aim.tile?.zoom == size, "\(width)")
          #expect(aim.button == .here && aim.isFilled)
          #expect(try #require(aim.tile).holds(view.middle))
        }
      }
    }
  }

  @Test
  func `the steps are at 0,8 of the span`() {
    // The side of a view of 1.5 degrees across his phone at 30 north is 0.8 of 2.
    for (side, size) in [(1.6, 0), (1.601, 1), (3.2, 1), (3.201, 2), (6.4, 2)] {
      #expect(WeatherRadarAim.size(side: side) == size)
    }
    #expect(WeatherRadarAim.size(side: 6.401) == nil)
    // The widths of the contract.
    #expect(abs(Self.limit(30) - 6) < 0.1 && abs(Self.limit(49) - 6.9) < 0.1)
    #expect(WeatherRadarAim.size(for: G.view(30, -98, width: 1.49)) == 0)
    #expect(WeatherRadarAim.size(for: G.view(30, -98, width: 1.53)) == 1)
    #expect(WeatherRadarAim.size(for: G.view(30, -98, width: 2.98)) == 1)
    #expect(WeatherRadarAim.size(for: G.view(30, -98, width: 3.05)) == 2)
  }

  /// 3,000 views up to the limit, the scales spread as a pinch spreads them, each doubling as likely as the
  /// next: how much one tap and then a second leave gray.
  @Test
  func `one tap on an empty view leaves at most a third gray, over a quarter in under 1 of 100, and two taps at most a tenth`() throws {
    var random = SeededRandom(seed: 7)
    let empty = WeatherRadarMosaic.make(tiles: [], now: Self.now)
    let limits = (25...49).map { Self.limit(Double($0)) }
    var first: [Double] = []
    var second: [Double] = []
    for _ in 0..<3000 {
      let latitude = Double.random(in: 25...49, using: &random)
      let widest = limits[min(Int(latitude) - 25, 23)]
      let view = G.view(
        latitude, .random(in: -125 ... -67, using: &random), width: exp(.random(in: log(0.2)...log(widest), using: &random)))
      let tile = try #require(WeatherRadarAim.make(ground: view, mosaic: empty, tiles: [], now: Self.now).tile)
      first.append(1 - view.share(of: tile))
      if let next = Self.aim(view, [Self.held(tile)]).tile {
        second.append(view.share { !tile.holds($0) && !next.holds($0) })
      } else {
        second.append(1 - view.share(of: tile))
      }
    }
    func share(_ holds: (Double) -> Bool) -> Double { Double(first.count(where: holds)) / Double(first.count) }
    let worst = (first.max() ?? 1, second.max() ?? 1)
    print("one tap: none gray \(share { $0 == 0 }), under a tenth \(share { $0 < 0.1 }), over a quarter \(share { $0 > 0.25 }), worst \(worst.0); two taps: worst \(worst.1)")
    #expect(worst.0 <= 1.0 / 3)
    #expect(share { $0 > 0.25 } < 0.01)
    #expect(worst.1 <= 0.1)
    // By area 81 % and 93 %. The points do not see a strip thinner than half their distance.
    #expect(abs(share { $0 == 0 } - 0.81) < 0.035 && abs(share { $0 < 0.1 } - 0.93) < 0.025)
  }

  @Test
  func `no view asks for 16 degrees, and past 0,8 of 8 degrees nothing is asked`() {
    let sixteen = MeshWXRadarTile.containing(latitude: 30, longitude: -98, zoom: 3)
    for width in [6.2, 8, 13, 21, 60, 200] {
      let view = G.view(30, -98, width: width)
      for tiles in [[], [Self.held(P.closest, 40)], [Self.held(sixteen, 20)]] {
        let aim = Self.aim(view, tiles)
        #expect(aim.button == .zoomIn && aim.tile == nil && aim.request == nil && !aim.isFilled)
      }
    }
    for width in [0.5, 2, 5.9] {
      #expect((Self.aim(G.view(30, -98, width: width), [Self.held(sixteen, 20)]).tile?.zoom ?? 9) <= 2)
    }
  }

  // MARK: - What keeps the detail

  /// The home view, and views that show less and less of Austin's own patch at the next size.
  @Test
  func `a newer picture keeps the detail while it covers three quarters`() {
    for minutes in [UInt32(20), 45] {
      let sharp = Self.held(Self.homePatch, minutes)
      let near = G.view(30, -98, width: 1.8)
      #expect(WeatherRadarAim.size(for: near) == 1 && near.share(of: Self.homePatch) >= 0.75)
      let aim = Self.aim(near, [sharp, Self.held(P.middle, minutes + 11)])
      #expect(aim.button == .newer && aim.tile == Self.homePatch)
      let far = G.view(30, -98, width: 2.6)
      #expect(far.share(of: Self.homePatch) < 0.75)
      let wide = Self.aim(far, [sharp, Self.held(P.middle, minutes + 11)])
      #expect(wide.button == .newer && wide.tile?.zoom == 1)
    }
  }

  /// His second complaint, the package's half (5.1 b): Austin with its sharp picture of 10:52, zoomed out to
  /// 1.7 degrees, a tap, and the answer stamped 11:07.
  @Test
  func `filling the gray after a small zoom out leaves the sharp middle sharp`() throws {
    let austin = MeshWXCoordinate(latitude: 30.267, longitude: -97.743)
    let view = G.view(austin.latitude, austin.longitude, width: 1.7)
    let sharp = P.held(Self.homePatch, minutesOld: 15, wet: P.everyCell)
    #expect(WeatherRadarAim.size(for: view) == 1)
    let before = Self.gray(view, [sharp])
    #expect(abs(before - 0.2) < 0.03, "\(before)")
    let aim = Self.aim(view, [sharp])
    #expect(aim.button == .here && !aim.isFilled)
    let asked = try #require(aim.tile)
    #expect(asked.zoom == 0 && asked != Self.homePatch)
    let after = [sharp, Self.held(asked)]
    let left = Self.gray(view, after)
    #expect(left < 0.1 && abs(left - 0.07) < 0.03, "\(left)")
    print("Austin at 1.7 degrees: gray \(before), after the tap \(left)")
    // Every cell of the first picture outside the new one is as before, and the rest is no larger.
    let mosaic = WeatherRadarMosaic.make(tiles: after, now: Self.now)
    for cell in mosaic.cells(in: WeatherRadarRectangle(Self.homePatch)) {
      #expect(abs(cell.box.east - cell.box.west - 1.0 / 16) < 1e-9)
    }
    for point in view.points where Self.homePatch.holds(point) {
      let drawn = try #require(mosaic.picture(at: point))
      #expect(drawn == sharp || drawn.tile == asked)
      #expect(drawn.tile.zoom == 0)
    }
    #expect(mosaic.picture(at: austin)?.tile.zoom == 0)
  }

  @Test
  func `filling takes the sharper size while at most a quarter stays gray, else the size of the scale`() {
    let sharp = Self.held(Self.homePatch)
    var sizes = Set<Int>()
    for step in 0...20 {
      let view = G.view(F.austin.latitude, F.austin.longitude, width: 1.55 + Double(step) / 10)
      guard WeatherRadarAim.size(for: view) == 1 else { continue }
      let aim = Self.aim(view, [sharp])
      guard let tile = aim.tile else { Issue.record("nothing asked"); continue }
      sizes.insert(tile.zoom)
      let left = Self.gray(view, [sharp, Self.held(tile)])
      if tile.zoom == 0 {
        #expect(left <= 0.25)
      } else {
        // No neighbor of the sharp size would have done.
        let neighbors = (-4...4).flatMap { south in
          (-4...4).map { MeshWXRadarTile(south: 29 + Double(south), west: -99 + Double($0), zoom: 0) }
        }
        #expect(neighbors.allSatisfy { Self.gray(view, [sharp, Self.held($0)]) > 0.25 - 1e-9 || aim.grayShare < 0.02 })
      }
    }
    #expect(sizes == [0, 1])
    // An old picture keeps nothing.
    let old = Self.aim(G.view(30.9, -98, width: 1.7), [Self.held(Self.homePatch, 35)])
    #expect(old.tile?.zoom == 1)
  }

  @Test
  func `from home filling keeps the sharp size up to 1,7 times further out`() throws {
    for place in G.places(200, seed: 8) {
      let home = G.home(place)
      let tiles = [Self.held(try #require(WeatherRadarSquare.round(place, zoom: 0)))]
      for factor in [1.2, 1.4, 1.55, 1.69] {
        let view = G.view(place.latitude, place.longitude, width: home.width * factor)
        let aim = Self.aim(view, tiles)
        #expect(aim.tile.map { $0.zoom == 0 } ?? true, "\(place) \(factor)")
      }
    }
  }

  @Test
  func `every patch asked for comes back as the same patch`() {
    for zoom in 0...2 {
      let step = Double(1 << zoom)
      for south in stride(from: -84.0, through: 84 - 2 * step, by: step) {
        for west in stride(from: -180.0, through: 180 - 2 * step, by: step) {
          let patch = MeshWXRadarTile(south: south, west: west, zoom: zoom)
          let middle = WeatherRadarSquare.middle(patch)
          guard WeatherRadarSquare.round(middle, zoom: zoom) == patch,
                WeatherRadarCard.ask(square: patch).expectedReply == .radar(tile: patch) else {
            Issue.record("\(patch)")
            return
          }
        }
      }
    }
  }

  @Test
  func `at 179,9 and −179,9 the patch is whole`() throws {
    for longitude in [179.9, -179.9, 180, -180] {
      for (width, size) in [(1.2, 0), (2.5, 1), (5.0, 2)] {
        let aim = Self.aim(G.view(10, longitude, width: width))
        let patch = try #require(aim.tile)
        #expect(patch.zoom == size && patch.west >= -180 && patch.east <= 180)
        #expect(patch.holds(MeshWXCoordinate(latitude: 10, longitude: longitude == 180 ? -180 : longitude)))
        // The other side of the line is the next one.
        let next = try #require(Self.aim(G.view(10, longitude, width: width), [Self.held(patch)]).tile)
        #expect(next.west >= -180 && next.east <= 180 && (next.west < 0) != (patch.west < 0))
      }
    }
  }

  @Test
  func `past 85 degrees there is none`() {
    for latitude in [85.02, 88, -86] {
      let aim = Self.aim(G.view(latitude, -98, width: 1))
      #expect(aim.tile == nil && aim.request == nil)
    }
    for latitude in [84.9, -84.9] {
      let patch = Self.aim(G.view(latitude, -98, width: 1)).tile
      #expect(patch.map { $0.north <= 90 && $0.south >= -90 } == true)
    }
    #expect(WeatherRadarSquare.round(MeshWXCoordinate(latitude: .nan, longitude: 0), zoom: 0) == nil)
    #expect(WeatherRadarSquare.round(F.austin, zoom: 3) == nil)
  }

  // MARK: - The rows

  @Test
  func `row 1: too wide a view says zoom in`() {
    #expect(Self.aim(G.view(30, -98, width: 7)).button == .zoomIn)
  }

  @Test
  func `row 2: a gray middle gets radar here`() {
    let aim = Self.aim(Self.home)
    #expect(aim.button == .here && aim.tile == Self.homePatch && aim.isFilled && aim.grayShare == 1)
    #expect(aim.request?.wireText == ">radar 30,-98")
  }

  @Test
  func `row 3: a larger patch in the middle offers a sharper picture`() {
    for minutes in [UInt32(0), 20, 40] {
      let aim = Self.aim(Self.home, [Self.held(P.middle, minutes)])
      #expect(aim.button == .sharper && aim.tile == Self.homePatch && aim.isFilled && aim.isMiddleCoarse)
    }
  }

  @Test
  func `row 4: an old middle gets a newer picture, before the gray round it`() {
    let view = G.view(30.3, -98, width: 1.45)
    let aim = Self.aim(view, [Self.held(Self.homePatch, 30)])
    #expect(aim.button == .newer && aim.tile == Self.homePatch && aim.isFilled)
    #expect(aim.grayShare > 0.02)
  }

  @Test
  func `row 5: gray at the edge gets radar here, before a middle of 20 minutes`() {
    let view = G.view(30.3, -98, width: 1.45)
    let aim = Self.aim(view, [Self.held(Self.homePatch, 20)])
    #expect(aim.button == .here && aim.tile == P.neighbour && !aim.isFilled)
  }

  @Test
  func `row 5a: a quarter of old ground gives a newer picture of that ground, beside a fresh middle`() {
    let east = MeshWXRadarTile(south: 29, west: -97, zoom: 0)
    let tiles = [Self.held(Self.homePatch, 5), Self.held(east, 40)]
    let aim = Self.aim(G.view(30, -97.3, width: 1.4), tiles)
    #expect(aim.button == .newer && aim.isFilled && aim.oldShare > 0.25)
    #expect(aim.tile.map { $0.zoom == 0 && $0.holds(MeshWXCoordinate(latitude: 30, longitude: -96.7)) } == true)
    // Under a quarter it is left alone.
    #expect(Self.aim(G.view(30, -97.5, width: 1.4), tiles).button == .upToDate)
  }

  @Test
  func `rows 6 and 7: a newer picture from 15 minutes, and up to date before`() {
    for (minutes, button) in [(UInt32(0), WeatherRadarAim.Button.upToDate), (14, .upToDate), (15, .newer), (29, .newer)] {
      let aim = Self.aim(Self.home, [Self.held(Self.homePatch, minutes)])
      #expect(aim.button == button, "\(minutes)")
      #expect((aim.request != nil) == (button == .newer))
    }
    #expect(!Self.aim(Self.home, [Self.held(Self.homePatch)]).isFilled)
  }

  // MARK: - Taps after a pan

  /// Decision 2: "pan there and tap again" brings the empty part.
  @Test
  func `pan to the gray edge and tap: another patch, which holds most of the gray`() throws {
    for place in G.places(60, seed: 9) {
      let home = G.home(place)
      let first = try #require(Self.aim(home).tile)
      for (right, down) in [(120.0, 0.0), (-120, 0), (0, 150), (0, -150), (200, 200), (300, 0), (0, -400)] {
        let view = G.panned(home, right: right, down: down)
        let tiles = [Self.held(first)]
        let gray = Self.gray(view, tiles)
        guard gray >= 0.02 else { continue }
        let aim = Self.aim(view, tiles)
        let second = try #require(aim.tile)
        #expect(aim.button == .here && second != first && second.zoom == 0)
        #expect(Self.gray(view, tiles + [Self.held(second)]) <= gray / 2)
      }
    }
  }

  @Test
  func `a strip of 45 points at home gives a working button`() {
    let tiles = [Self.held(Self.homePatch)]
    for (right, down) in [(1.0, 0.0), (-1, 0), (0, 1), (0, -1)] {
      // As far as it takes to have 45 points of gray at one edge.
      var points = 0.0
      while points < 600, Self.gray(G.panned(Self.home, right: right * points, down: down * points), tiles)
        < 45 / (right == 0 ? 563.0 : 430) { points += 5 }
      let aim = Self.aim(G.panned(Self.home, right: right * points, down: down * points), tiles)
      #expect(aim.button == .here && aim.tile != nil && aim.tile != Self.homePatch)
      #expect(!aim.isFilled)
    }
  }

  @Test
  func `a pan over the grid's lines changes no title while pictures cover all`() {
    for (width, zoom) in [(1.2, 0), (2.4, 1), (5.0, 2)] {
      let step = Double(1 << zoom)
      let tiles = (-6...6).flatMap { south in
        (-6...6).map { MeshWXRadarTile(south: 28 + Double(south) * step, west: -100 + Double($0) * step, zoom: zoom) }
      }
      for (minutes, button) in [(UInt32(5), WeatherRadarAim.Button.upToDate), (20, .newer), (40, .newer)] {
        let held = tiles.map { Self.held($0, minutes) }
        let mosaic = WeatherRadarMosaic.make(tiles: held, now: Self.now)
        var seen = Set<WeatherRadarAim.Button>()
        var filled = Set<Bool>()
        for move in 0...24 {
          let view = G.view(29 + Double(move) * step / 20, -99 + Double(move) * step / 12, width: width)
          let aim = WeatherRadarAim.make(ground: view, mosaic: mosaic, tiles: held, now: Self.now)
          seen.insert(aim.button)
          filled.insert(aim.isFilled)
        }
        #expect(seen == [button] && filled.count == 1, "\(width) \(minutes)")
      }
    }
  }

  /// 800 random stacks of pictures, each under five views.
  @Test
  func `where a sharper picture is offered, one as new as the drawn one would be drawn, and here always brings gray`() throws {
    var random = SeededRandom(seed: 10)
    var counts: [WeatherRadarAim.Button: Int] = [:]
    let now = WeatherRadarMosaicTests.now
    for _ in 0..<800 {
      let tiles = WeatherRadarMosaicTests.randomTiles(.random(in: 0...6, using: &random), using: &random)
      let mosaic = WeatherRadarMosaic.make(tiles: tiles, now: now)
      for _ in 0..<5 {
        let view = G.view(
          .random(in: 28...32, using: &random), .random(in: -100 ... -95, using: &random), width: .random(in: 0.3...6.5, using: &random))
        let aim = WeatherRadarAim.make(ground: view, mosaic: mosaic, tiles: tiles, now: now)
        counts[aim.button, default: 0] += 1
        #expect((aim.tile == nil) == (aim.button == .zoomIn || aim.button == .upToDate))
        switch aim.button {
        case .sharper:
          let (drawn, patch) = (try #require(mosaic.picture(at: view.middle)), try #require(aim.tile))
          var answer = P.held(patch)
          answer.radar.takenMinutes = drawn.takenMinutes
          answer.receivedAt = now
          #expect(WeatherRadarMosaic.make(tiles: tiles + [answer], now: now).picture(at: view.middle) == answer)
        case .here:
          let patch = try #require(aim.tile)
          #expect(patch.holds(view.middle) && mosaic.picture(at: view.middle) == nil
            || view.points.contains { patch.holds($0) && mosaic.picture(at: $0) == nil })
        case .newer, .upToDate, .zoomIn: break
        }
      }
    }
    #expect(counts.count == 5, "\(counts)")
  }

  // MARK: - Left out, and out of reach

  @Test
  func `a sharp 12:05 under a coarse 12:16 is not asked for again until it is 15 minutes old`() {
    typealias M = WeatherRadarMosaicTests
    let tiles = [M.picture(M.sharp, 5), M.picture(M.wide, 16)]
    func aim(_ minute: Double) -> WeatherRadarAim {
      Self.aim(Self.home, tiles, now: Date(unixMinutes: M.quarterPast - 16).addingTimeInterval(minute * 60))
    }
    for minute in [16.0, 18, 19] {
      #expect(aim(minute).button == .upToDate && aim(minute).isMiddleCoarse, "\(minute)")
    }
    #expect(aim(20).button == .sharper && aim(20).tile == M.sharp)
  }

  @Test
  func `a patch held, asked for or refused is not asked for again`() throws {
    let view = G.panned(Self.home, right: 200)
    let fresh = Self.held(Self.homePatch)
    let first = try #require(Self.aim(view, [fresh]).tile)
    #expect(Self.aim(view, [fresh], pending: [first]).tile != first)
    #expect(Self.aim(view, [fresh], answers: [Self.answer(first, 14, isNoPicture: true)]).tile != first)
    #expect(Self.aim(view, [fresh], answers: [Self.answer(first, 15, isNoPicture: true)]).tile == first)
    // Another refusal, and an answer, do not take it off the list.
    #expect(Self.aim(view, [fresh], answers: [Self.answer(first, 1)]).tile == first)
    // A partial picture of it, under 15 minutes old and without that ground.
    let partial = Self.held(first, 5, bounds: MeshWXRadarBounds(row0: 0, row1: 1, col0: 0, col1: 1))
    #expect(Self.aim(view, [fresh, partial]).tile != first)
    // With every patch refused nothing is left to get.
    let around = (-3...3).flatMap { south in
      (-3...3).map { Self.answer(MeshWXRadarTile(south: 29 + Double(south), west: -99 + Double($0), zoom: 0), 10, isNoPicture: true) }
    }
    #expect(Self.aim(view, [fresh], answers: around).button == .upToDate)
    // The same for a sharper picture.
    let wide = Self.held(P.middle)
    #expect(Self.aim(Self.home, [wide], pending: [Self.homePatch]).button == .upToDate)
    #expect(Self.aim(Self.home, [wide], answers: [Self.answer(Self.homePatch, 10, isNoPicture: true)]).button == .upToDate)
  }

  @Test
  func `ground out of reach is not gray`() {
    // Austin's patch, of which the radar reached the northern half and not the middle of this view.
    let bounds = MeshWXRadarBounds(row0: 0, row1: 15, col0: 0, col1: 31)
    let view = G.view(29.7, -98, width: 1)
    func aim(_ minutes: UInt32) -> WeatherRadarAim { Self.aim(view, [Self.held(Self.homePatch, minutes, bounds: bounds)]) }
    #expect(aim(5).isOutOfReach && aim(5).grayShare == 0 && aim(5).button == .upToDate && aim(5).tile == nil)
    #expect(aim(20).isOutOfReach && aim(20).button == .newer && aim(20).tile == Self.homePatch)
    // From half an hour it says nothing about the reach any more.
    #expect(!aim(30).isOutOfReach && aim(30).button == .here)
    // At another size neither.
    let further = Self.aim(G.view(29.7, -98, width: 2.5), [Self.held(Self.homePatch, 5, bounds: bounds)])
    #expect(!further.isOutOfReach && further.button == .here)
  }

  // MARK: - Filled or plain

  @Test
  func `filled and plain`() {
    func aim(taken: UInt32, receivedMinutesAgo: Double) -> WeatherRadarAim {
      Self.aim(Self.home, [P.held(
        Self.homePatch, minutesOld: taken, receivedAt: Self.now.addingTimeInterval(-receivedMinutesAgo * 60))])
    }
    #expect(!aim(taken: 18, receivedMinutesAgo: 1).isFilled && aim(taken: 18, receivedMinutesAgo: 15).isFilled)
    #expect(!aim(taken: 40, receivedMinutesAgo: 14).isFilled && aim(taken: 40, receivedMinutesAgo: 40).isFilled)
    #expect(aim(taken: 18, receivedMinutesAgo: 1).request != nil)
    // Gray is filled from a quarter of the view.
    for (right, isFilled) in [(80.0, false), (300, true)] {
      let aim = Self.aim(G.panned(Self.home, right: right), [Self.held(Self.homePatch)])
      #expect(aim.button == .here && aim.isFilled == isFilled && (aim.grayShare >= 0.25) == isFilled)
    }
  }

  @Test
  func `plain only for the very patch just answered or refused`() {
    for isNoPicture in [false, true] {
      let just = Self.aim(Self.home, answers: [Self.answer(Self.homePatch, 4.9, isNoPicture: isNoPicture)])
      #expect(just.button == .here && just.tile == Self.homePatch && !just.isFilled)
      #expect(Self.aim(Self.home, answers: [Self.answer(Self.homePatch, 5, isNoPicture: isNoPicture)]).isFilled)
      #expect(Self.aim(Self.home, answers: [Self.answer(P.neighbour, 1, isNoPicture: isNoPicture)]).isFilled)
    }
  }

  @Test
  func `after a first picture, panning to 60 % gray is filled, and so is zooming in on a wide one`() {
    let tiles = [Self.held(Self.homePatch)]
    let answers = [Self.answer(Self.homePatch, 1)]
    var right = 0.0
    while Self.gray(G.panned(Self.home, right: right), tiles) < 0.6 { right += 10 }
    let panned = Self.aim(G.panned(Self.home, right: right), tiles, answers: answers)
    #expect(panned.button == .here && panned.isFilled)
    let zoomed = Self.aim(Self.home, [Self.held(P.middle)], answers: [Self.answer(P.middle, 1)])
    #expect(zoomed.button == .sharper && zoomed.isFilled)
  }
}
