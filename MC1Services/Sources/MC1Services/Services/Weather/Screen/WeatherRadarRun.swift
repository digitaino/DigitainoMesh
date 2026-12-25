import Foundation
import MeshWX

/// The last hour of everything on screen that has one, as Play shows it (docs/MESHWX_UI.md §18.5).
///
/// One clock for all pictures, and fixed from the first mark to the end: moving the map changes neither the
/// marks nor what is drawn at one.
public struct WeatherRadarRun: Sendable, Hashable {
  public struct Mark: Sendable, Hashable {
    public var minute: UInt32
    /// One of the patches in the view has a picture of about this time.
    public var isHeld: Bool

    public init(minute: UInt32, isHeld: Bool) {
      self.minute = minute
      self.isHeld = isHeld
    }

    public var time: Date { Date(unixMinutes: minute) }
  }

  /// Two runs with the same key look the same, so an equal one need not be prepared again.
  public typealias Key = WeatherRadarMosaic.Key

  /// The part of the view that has to have a history before Play is offered.
  public static let leastShare = 0.1
  public static let markMinutes: UInt32 = 15
  /// A picture belongs to a mark at most this many minutes away.
  public static let nearMinutes: UInt32 = 7
  /// Two pictures of one patch closer than this are no history.
  public static let apartMinutes: UInt32 = 8
  /// How long a mark stays up, and the last one.
  public static let stepSeconds = 0.8
  public static let newestSeconds = 2.0
  /// From the tap to the first mark: the map says to nobody when it has the shapes.
  public static let startSeconds = 0.4
  /// The most marks: an hour of steps, the last included.
  static let mostMarks = WeatherRadarLoop.maxFrames
  /// How far back from a patch's newest picture its history goes: the hour, and what belongs to its first mark.
  static let historyMinutes = UInt32(WeatherRadarLoop.windowMinutes) + nearMinutes

  /// Two to five, oldest first.
  public let marks: [Mark]
  public let key: Key
  private let pictures: [WeatherRadarMosaic.Picture]

  public static func == (lhs: WeatherRadarRun, rhs: WeatherRadarRun) -> Bool {
    lhs.key == rhs.key && lhs.marks == rhs.marks
  }

  public func hash(into hasher: inout Hasher) { hasher.combine(key) }

  /// Nil when too little of the view has a history. Play is offered exactly when there is a run.
  public static func make(
    ground: WeatherRadarGround, tiles: [WeatherStoredRadarTile], now: Date
  ) -> WeatherRadarRun? {
    let usable = WeatherRadarMosaic.usable(tiles, now: now)
    guard let minutes = history(of: usable, on: ground), let last = minutes.max() else { return nil }
    func isHeld(_ minute: UInt32) -> Bool { minutes.contains { distance($0, minute) <= nearMinutes } }
    let steps = (0..<mostMarks).map { last - min(last, UInt32($0) * markMinutes) }
    guard let first = steps.lastIndex(where: isHeld), first > 0 else { return nil }
    let marks = steps[...first].reversed().map { Mark(minute: $0, isHeld: isHeld($0)) }
    return WeatherRadarRun(
      marks: marks,
      key: Key(pictures: usable.map { Key.Picture($0, isOld: false) }, marks: marks.map(\.minute)),
      pictures: usable.map { WeatherRadarMosaic.Picture($0, isOld: false) })
  }

  /// The minutes printed on the pictures that make up the view's history, or nil when it is too little of the
  /// view. Judged point by point: a picture counts only where the radar reached.
  private static func history(
    of usable: [WeatherStoredRadarTile], on ground: WeatherRadarGround
  ) -> Set<UInt32>? {
    let patches = Dictionary(grouping: usable, by: \.tile).values.filter { $0.count > 1 }
    guard !patches.isEmpty else { return nil }
    var minutes = Set<UInt32>()
    let share = ground.share { point in
      var hasOne = false
      for patch in patches where patch[0].tile.holds(point) {
        // The newest first (``WeatherRadarMosaic/usable(_:now:)``).
        let there = patch.filter { $0.knownGround.holds(point) }.map(\.takenMinutes)
        guard let newest = there.first,
              there.contains(where: { (apartMinutes...historyMinutes).contains(newest - $0) }) else { continue }
        hasOne = true
        minutes.formUnion(there)
      }
      return hasOne
    }
    return share >= leastShare ? minutes : nil
  }

  private static func distance(_ lhs: UInt32, _ rhs: UInt32) -> UInt32 { max(lhs, rhs) - min(lhs, rhs) }

  // MARK: - Showing it

  /// How long a mark stays up.
  public func seconds(for mark: Int) -> Double { mark < marks.count - 1 ? Self.stepSeconds : Self.newestSeconds }

  /// The last mark is so old that nothing of its time is drawn any more: the run ends.
  public func isOver(now: Date) -> Bool {
    marks.last.map { WeatherRadarAge.make(takenMinutes: $0.minute, now: now).isTooOldToDraw } ?? true
  }

  /// A mark is missing: a picture of the hour this phone does not hold.
  public var isMissingAny: Bool { marks.contains { !$0.isHeld } }

  /// What is drawn at a mark, by its place in ``marks``. Work for a background task.
  public func mosaic(at mark: Int) -> WeatherRadarMosaic {
    let mark = min(max(mark, 0), marks.count - 1)
    let minutes = marks.map(\.minute)
    var key = key
    key.mark = minutes[mark]
    return WeatherRadarMosaic(key: key, pictures: pictures) { candidates in
      Self.shown(of: candidates, in: pictures, marks: minutes, at: mark)
    }
  }

  /// The one patch a piece of ground belongs to for the whole run, and its picture at a mark.
  private static func shown(
    of candidates: [Int], in pictures: [WeatherRadarMosaic.Picture], marks: [UInt32], at mark: Int
  ) -> WeatherRadarMosaic.Choice? {
    // The pictures of one patch stand together, the newest first.
    var patches: [[Int]] = []
    for index in candidates {
      if let last = patches.last?.last, pictures[last].stored.tile == pictures[index].stored.tile {
        patches[patches.count - 1].append(index)
      } else {
        patches.append([index])
      }
    }
    func minute(_ index: Int) -> UInt32 { pictures[index].stored.takenMinutes }
    func onTime(_ patch: [Int]) -> Int {
      marks.count { mark in patch.contains { distance(minute($0), mark) <= nearMinutes } }
    }
    let ranked = patches.map { (patch: $0, onTime: onTime($0)) }
    let chosen = ranked.min { lhs, rhs in
      if lhs.onTime != rhs.onTime { return lhs.onTime > rhs.onTime }
      let (left, right) = (pictures[lhs.patch[0]].stored, pictures[rhs.patch[0]].stored)
      if left.tile.zoom != right.tile.zoom { return left.tile.zoom < right.tile.zoom }
      if left.takenMinutes != right.takenMinutes { return left.takenMinutes > right.takenMinutes }
      return (left.tile.south, left.tile.west) < (right.tile.south, right.tile.west)
    }?.patch
    guard let chosen, let oldest = chosen.last else { return nil }
    /// The newest taken by then; before the patch's first picture, that one.
    func picture(at mark: UInt32) -> Int { chosen.first { minute($0) <= mark + nearMinutes } ?? oldest }

    let shown = marks.map(picture)
    let taken = minute(shown[mark])
    // What does not move does not pulse: it is no part of the film.
    let isStill = shown.allSatisfy { $0 == shown[mark] }
    let isOfAnotherTime = taken > marks[mark] + nearMinutes
      || taken + UInt32(WeatherRadarAge.oldFromMinutes) <= marks[mark]
    return WeatherRadarMosaic.Choice(picture: shown[mark], isFaint: isStill || isOfAnotherTime)
  }
}
