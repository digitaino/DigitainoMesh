import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The last hour of everything on screen (docs/MESHWX_UI.md §18.5).
// One at a time: the long ones would keep the cores from the tests that wait on short timers.
@Suite("Weather radar run", .serialized)
struct WeatherRadarRunTests {
  typealias M = WeatherRadarMosaicTests
  typealias P = WeatherRadarPageTests
  typealias G = WeatherRadarGroundTests

  static let austin = P.closest
  static let houston = P.houstons[0]
  /// Both patches side by side: 99 to 97 and 96 to 94 west.
  static let both = G.view(30, -96.5, width: 4)
  static let inAustin = MeshWXCoordinate(latitude: 30.1, longitude: -98.1)
  static let inHouston = MeshWXCoordinate(latitude: 30.1, longitude: -95.1)

  static func run(_ tiles: [WeatherStoredRadarTile], _ ground: WeatherRadarGround = both) -> WeatherRadarRun? {
    .make(ground: ground, tiles: tiles, now: M.now)
  }

  /// The minutes past 12 of a run's marks, nil for a hollow one.
  static func marks(_ run: WeatherRadarRun?) -> [Int?]? {
    run?.marks.map { $0.isHeld ? minute($0.minute) : nil }
  }

  static func minute(_ minute: UInt32) -> Int { Int(minute) - Int(M.quarterPast) + 16 }

  /// Pictures of one patch at these minutes past 12.
  static func hour(_ tile: MeshWXRadarTile, _ minutes: [Int], level: UInt8 = 1, bounds: MeshWXRadarBounds? = nil)
    -> [WeatherStoredRadarTile] {
    minutes.map { M.picture(tile, $0, level: level, bounds: bounds) }
  }

  // MARK: - The clock

  @Test
  func `one clock for pictures printed 12:14 and 12:16`() throws {
    let tiles = Self.hour(Self.austin, [-31, -16, -1, 14]) + Self.hour(Self.houston, [-29, -14, 1, 16])
    let run = try #require(Self.run(tiles))
    #expect(Self.marks(run) == [-29, -14, 1, 16])
    for (mark, times) in zip(run.marks.indices, [(-31, -29), (-16, -14), (-1, 1), (14, 16)]) {
      let mosaic = run.mosaic(at: mark)
      #expect(mosaic.picture(at: Self.inAustin).map { Self.minute($0.takenMinutes) } == times.0)
      #expect(mosaic.picture(at: Self.inHouston).map { Self.minute($0.takenMinutes) } == times.1)
      #expect(mosaic.isFaint(at: Self.inAustin) == false && mosaic.isFaint(at: Self.inHouston) == false)
    }
  }

  @Test
  func `two to five marks, the first with a picture`() {
    #expect(Self.marks(Self.run(Self.hour(Self.austin, [-44, -29, -14, 1, 16]))) == [-44, -29, -14, 1, 16])
    #expect(Self.marks(Self.run(Self.hour(Self.austin, [1, 16]))) == [1, 16])
    // 12:01 is missing.
    #expect(Self.marks(Self.run(Self.hour(Self.austin, [-29, -14, 16]))) == [-29, -14, nil, 16])
    #expect(Self.run(Self.hour(Self.austin, [-29, -14, 16]))?.isMissingAny == true)
    // More than five are the newest five.
    #expect(Self.marks(Self.run(Self.hour(Self.austin, [-59, -44, -29, -14, 1, 16])))?.count == 5)
    // Whatever the times, a history is at least two marks and at most five.
    for apart in 0...80 {
      let run = Self.run(Self.hour(Self.austin, [16 - apart, 16]))
      #expect((run != nil) == (8...67).contains(apart), "\(apart)")
      if let run {
        #expect((2...5).contains(run.marks.count))
        #expect(run.marks.first?.isHeld == true && run.marks.last?.isHeld == true)
      }
    }
  }

  @Test
  func `12:14 and 12:16 of one patch offer no Play, and 8 minutes apart offers it`() {
    func offers(_ minutes: [Int]) -> Bool {
      Self.run(Self.hour(Self.austin, minutes)) != nil
    }
    #expect(!offers([16]) && !offers([14, 16]) && !offers([9, 16]) && offers([8, 16]))
    // Two patches with one picture each have no history between them.
    #expect(Self.run(Self.hour(Self.austin, [1]) + Self.hour(Self.houston, [16])) == nil)
  }

  @Test
  func `history under a tenth offers no Play`() {
    let tiles = Self.hour(Self.austin, [1, 16])
    var offered: [Double: Bool] = [:]
    for step in 0...30 {
      let view = G.view(30, -97 + Double(step) / 20, width: 2)
      offered[view.share { Self.austin.holds($0) }] = Self.run(tiles, view) != nil
    }
    #expect(offered.allSatisfy { $0.value == ($0.key >= 0.1) })
    #expect(Set(offered.values) == [true, false])
  }

  @Test
  func `the marks play evenly and the last stays longest`() throws {
    let run = try #require(Self.run(Self.hour(Self.austin, [-29, -14, 16])))
    #expect(run.marks.indices.map(run.seconds) == [0.8, 0.8, 0.8, 2])
    #expect(!run.isOver(now: M.now) && !run.isOver(now: Date(unixMinutes: M.quarterPast + 120)))
    #expect(run.isOver(now: Date(unixMinutes: M.quarterPast + 121)))
  }

  // MARK: - What is drawn

  @Test
  func `a missing step keeps the picture before it`() throws {
    let run = try #require(Self.run(Self.hour(Self.austin, [-29, -14, 16])))
    let missing = run.mosaic(at: 2)
    #expect(missing.picture(at: Self.inAustin).map { Self.minute($0.takenMinutes) } == -14)
    #expect(missing.isFaint(at: Self.inAustin) == false, "15 minutes before the mark")
  }

  @Test
  func `a picture 30 minutes before the mark is faint, however old it is by the clock`() throws {
    let run = try #require(Self.run(Self.hour(Self.austin, [-44, 16])))
    #expect(run.marks.count == 5)
    #expect(run.marks.indices.map { run.mosaic(at: $0).isFaint(at: Self.inAustin) } == [false, false, true, true, false])
  }

  @Test
  func `before its first picture a patch shows it faint`() throws {
    let run = try #require(Self.run(Self.hour(Self.austin, [-29, -14, 1, 16]) + Self.hour(Self.houston, [1, 16])))
    let first = run.mosaic(at: 0)
    #expect(first.picture(at: Self.inHouston).map { Self.minute($0.takenMinutes) } == 1)
    #expect(first.isFaint(at: Self.inHouston) == true && first.isFaint(at: Self.inAustin) == false)
    #expect(run.mosaic(at: 2).isFaint(at: Self.inHouston) == false)
  }

  @Test
  func `ground with the same picture at every mark has the same shape and strength at every mark`() throws {
    for minute in [-60, -14, 16] {
      let still = M.picture(Self.houston, minute, level: 2)
      let run = try #require(Self.run(Self.hour(Self.austin, [-29, -14, 1, 16]) + [still]))
      for mark in run.marks.indices {
        let mosaic = run.mosaic(at: mark)
        #expect(mosaic.picture(at: Self.inHouston) == still && mosaic.isFaint(at: Self.inHouston) == true)
      }
      let shapes = run.marks.indices.map { mark in
        Set(run.mosaic(at: mark).blocks.filter { $0.kind == .moderate })
      }
      #expect(Set(shapes).count == 1 && shapes[0].allSatisfy(\.isFaint))
    }
  }

  @Test
  func `the veil is the same at every mark, with a partial picture among whole ones`() throws {
    let half = MeshWXRadarBounds(row0: 0, row1: 15, col0: 0, col1: 31)
    let tiles = Self.hour(Self.austin, [-29, -14]) + Self.hour(Self.austin, [1, 16], bounds: half)
      + Self.hour(Self.houston, [1, 16], bounds: half)
    let run = try #require(Self.run(tiles))
    let veils = run.marks.indices.map { mark in run.mosaic(at: mark).blocks.filter { $0.kind == .veil } }
    #expect(Set(veils).count == 1)
    // The south of Austin is known to the first two pictures, and shows one of them at every mark.
    let south = MeshWXCoordinate(latitude: 29.4, longitude: -98.1)
    #expect(run.marks.indices.map { run.mosaic(at: $0).picture(at: south).map { Self.minute($0.takenMinutes) } }
      == [-29, -14, -14, -14])
    #expect(M.seen(run.mosaic(at: 0), MeshWXCoordinate(latitude: 29.4, longitude: -95.1)) == .veil)
  }

  @Test
  func `no ground changes its patch within a run`() throws {
    var random = SeededRandom(seed: 11)
    var runs = 0
    for _ in 0..<40 {
      let patches = (0..<5).map { _ in
        MeshWXRadarTile.containing(
          latitude: .random(in: 29...31, using: &random), longitude: .random(in: -99 ... -94, using: &random),
          zoom: .random(in: 0...2, using: &random))
      }
      let tiles = patches.flatMap { patch in
        Self.hour(patch, (0..<Int.random(in: 1...5, using: &random)).map { 16 - $0 * 15 - Int.random(in: 0...3, using: &random) })
      }
      guard let run = Self.run(tiles) else { continue }
      runs += 1
      let mosaics = run.marks.indices.map { run.mosaic(at: $0) }
      for point in Self.both.points.enumerated().filter({ $0.offset % 7 == 0 }).map(\.element) {
        #expect(Set(mosaics.map { $0.picture(at: point)?.tile }).count == 1)
      }
    }
    #expect(runs > 30)
  }

  @Test
  func `a sharp single picture does not take over at the last mark`() throws {
    let sharp = M.picture(Self.austin, 16, level: 3)
    let run = try #require(Self.run(Self.hour(P.middle, [-29, -14, 1, 16]) + [sharp]))
    for mark in run.marks.indices {
      #expect(run.mosaic(at: mark).picture(at: Self.inAustin)?.tile == P.middle)
    }
    // At rest it is the one drawn.
    #expect(M.mosaic(Self.hour(P.middle, [16]) + [sharp]).picture(at: Self.inAustin) == sharp)
  }

  // MARK: - One run

  @Test
  func `a pan changes neither marks nor count`() throws {
    // A run is fixed from its start; the ground it was made on is no part of it, so what comes into view plays.
    let tiles = Self.hour(Self.austin, [-14, 1, 16]) + Self.hour(Self.houston, [-13, 2, 15])
    let run = try #require(Self.run(tiles, G.view(30, -98, width: 1.5)))
    #expect(run.marks.count == 3)
    #expect(run.marks.indices.map { run.mosaic(at: $0).picture(at: Self.inHouston).map { Self.minute($0.takenMinutes) } }
      == [-13, 2, 15])
    // Another view of the same history gives an equal run, which need not be prepared again.
    #expect(Self.run(tiles, G.view(30.2, -98.1, width: 1.5)) == run)
    #expect(Self.run(tiles, G.view(30.2, -98.1, width: 1.5))?.key == run.key)
    #expect(Self.run(tiles + Self.hour(Self.houston, [-29]), G.view(30, -98, width: 1.5)) != run)
    #expect(run.mosaic(at: 0) != run.mosaic(at: 1) && run.mosaic(at: 1) == run.mosaic(at: 1))
  }

  /// Five mosaics of a full store, ready before the first is shown.
  @Test
  func `a run of 80 pictures is ready in time`() throws {
    var random = SeededRandom(seed: 12)
    let tiles = (0..<16).flatMap { index in
      let patch = MeshWXRadarTile(south: 24 + Double(index / 4) * 4, west: -104 + Double(index % 4) * 4, zoom: 2)
      return (0..<5).map { step in
        M.stored(patch, minutesOld: UInt32(step) * 15, cells: (0..<1024).map { _ in
          Int.random(in: 0..<4, using: &random) == 0 ? UInt8.random(in: 1...3, using: &random) : 0
        })
      }
    }
    var run: WeatherRadarRun?
    let making = ContinuousClock().measure { run = Self.run(tiles) }
    let made = try #require(run)
    #expect(made.marks.count == 5)
    let drawing = ContinuousClock().measure { for mark in made.marks.indices { _ = made.mosaic(at: mark) } }
    print("a run of 80 pictures: \(making), its five mosaics \(drawing)")
    #expect(making < .milliseconds(500) && drawing < .milliseconds(2500))
  }
}
