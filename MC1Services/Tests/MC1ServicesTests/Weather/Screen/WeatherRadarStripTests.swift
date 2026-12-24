import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The five marks of the last hour and how they play (docs/MESHWX_UI.md §18.5).
@Suite("Weather radar strip")
struct WeatherRadarStripTests {
  typealias R = WeatherRadarScreenTests

  /// The strip of pictures taken so many minutes before the newest.
  private func strip(_ before: [UInt32]) -> WeatherRadarStrip? {
    let tiles = before.map { R.tile(takenMinutes: R.takenMinutes - $0) }
    return WeatherRadarStrip(loop: WeatherRadarLoop.make(tile: R.tile().tile, tiles: tiles, now: R.taken))
  }

  /// The minutes before the newest at each mark, nil for a hollow one.
  private func marks(_ before: [UInt32]) -> [Int?]? {
    strip(before)?.marks.map { mark in mark.taken.map { Int(R.takenMinutes) - Int($0) } }
  }

  @Test
  func `five pictures on time fill the five marks`() throws {
    let hour = try #require(strip([60, 45, 30, 15, 0]))
    #expect(!hour.isMissingAny)
    #expect(marks([60, 45, 30, 15, 0]) == [60, 45, 30, 15, 0])
    #expect(hour.marks.last?.time == R.taken)
  }

  /// 5:38, 6:08, 6:23 and 6:38, with 5:53 missing.
  @Test
  func `a missing picture is a hollow mark with the time it should have`() throws {
    let hour = try #require(strip([60, 30, 15, 0]))
    #expect(marks([60, 30, 15, 0]) == [60, nil, 30, 15, 0])
    #expect(hour.isMissingAny)
    #expect(hour.marks[1].time == R.taken.addingTimeInterval(-45 * 60))
  }

  @Test
  func `uneven times keep their order, one to a mark`() {
    // 00:22, 00:58 and 01:08.
    #expect(marks([46, 10, 0]) == [nil, 46, nil, 10, 0])
    #expect(marks([40, 30, 20, 10, 0]) == [40, 30, 20, 10, 0])
    #expect(marks([5, 0]) == [nil, nil, nil, 5, 0])
    #expect(marks([60, 58, 0]) == [60, 58, nil, nil, 0])
  }

  @Test
  func `there is no strip under two pictures`() {
    #expect(strip([]) == nil)
    #expect(strip([0]) == nil)
    #expect(strip([60, 0])?.marks.count == 5)
  }

  @Test
  func `a picture stands in for the missing ones after it, and the newest stays longest`() throws {
    let hour = try #require(strip([60, 30, 15, 0]))
    #expect(hour.seconds(for: R.takenMinutes - 60) == 1.6)
    #expect(hour.seconds(for: R.takenMinutes - 30) == 0.8)
    #expect(hour.seconds(for: R.takenMinutes) == 2)
  }

  @Test
  func `playing goes round, and stepping stops at both ends`() throws {
    let newest = R.takenMinutes
    let hour = try #require(strip([60, 30, 0]))
    #expect(hour.next(after: newest - 60) == newest - 30)
    #expect(hour.next(after: newest - 30) == newest)
    #expect(hour.next(after: newest) == newest - 60)
    #expect(hour.neighbour(of: newest - 60, by: 1) == newest - 30)
    #expect(hour.neighbour(of: newest, by: -1) == newest - 30)
    #expect(hour.neighbour(of: newest, by: 1) == nil)
    #expect(hour.neighbour(of: newest - 60, by: -1) == nil)
  }
}
