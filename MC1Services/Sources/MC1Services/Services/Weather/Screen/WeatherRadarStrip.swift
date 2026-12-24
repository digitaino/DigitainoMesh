import Foundation
import MeshWX

/// The last hour of one square as five marks a quarter of an hour apart, and how it plays
/// (docs/MESHWX_UI.md §18.5).
///
/// The times printed on the pictures are uneven, so a picture stands at the mark nearest its time, in
/// order, one to a mark. A mark with none is a picture of the hour this phone does not hold.
public struct WeatherRadarStrip: Sendable, Hashable {
  public struct Mark: Sendable, Hashable {
    /// The picture's own time; for a missing one, about when it was made.
    public var time: Date
    /// The minute printed on the picture, or nil when it is missing.
    public var taken: UInt32?

    public init(time: Date, taken: UInt32?) {
      self.time = time
      self.taken = taken
    }
  }

  /// Always five, oldest first. The last is the newest picture held.
  public var marks: [Mark]

  /// How long a picture stays up, and the newest.
  public static let stepSeconds = 0.8
  public static let newestSeconds = 2.0
  private static let minutesApart = WeatherRadarLoop.windowMinutes / (WeatherRadarLoop.maxFrames - 1)

  /// Nil under two pictures: one picture is not a loop.
  public init?(loop: WeatherRadarLoop) {
    guard loop.canPlay, let newest = loop.newest?.takenMinutes else { return nil }
    let last = WeatherRadarLoop.maxFrames - 1
    var held: [Int: WeatherStoredRadarTile] = [:]
    var next = last + 1
    for (index, frame) in loop.frames.enumerated().reversed() {
      let steps = Double(newest - frame.takenMinutes) / Double(Self.minutesApart)
      next = max(index, min(last - Int(steps.rounded()), next - 1))
      held[next] = frame
    }
    marks = (0...last).map { slot in
      if let frame = held[slot] { return Mark(time: frame.takenAt, taken: frame.takenMinutes) }
      return Mark(time: Date(unixMinutes: newest - UInt32((last - slot) * Self.minutesApart)), taken: nil)
    }
  }

  public var isMissingAny: Bool { marks.contains { $0.taken == nil } }

  /// How long a picture stays up while the loop plays. It also stands in for the missing ones right after
  /// it, so that a storm does not seem to jump.
  public func seconds(for taken: UInt32) -> Double {
    guard let index = marks.firstIndex(where: { $0.taken == taken }), index < marks.count - 1 else {
      return Self.newestSeconds
    }
    let missing = marks[(index + 1)...].prefix { $0.taken == nil }.count
    return Self.stepSeconds * Double(1 + missing)
  }

  /// The picture after this one, and the oldest after the newest.
  public func next(after taken: UInt32) -> UInt32 {
    held.first { $0 > taken } ?? held[0]
  }

  /// The picture held `step` places later, or earlier for a negative `step`; nil past either end.
  public func neighbour(of taken: UInt32, by step: Int) -> UInt32? {
    guard let index = held.firstIndex(of: taken), held.indices.contains(index + step) else { return nil }
    return held[index + step]
  }

  /// The minutes of the pictures held, oldest first. Never empty.
  private var held: [UInt32] { marks.compactMap(\.taken) }
}
