import Foundation

/// This phone's own requests whose answer contains an alert list (`>d` and a bare `>w`), while
/// their list is awaited.
///
/// A bot builds its answer after it receives the request, so everything this phone noticed missing
/// before it sent the request went out before the list was built, and the list accounts for it. That
/// rests on the order of events: the phone's clock and the bot's are not compared to the minute, and
/// `gapDetectedAt` holds only the newest gap, so each ask records whether a gap was noticed since it
/// was first sent. Kept in memory only.
struct WeatherListAsks: Sendable {
  struct Ask: Sendable, Hashable {
    /// The pending request's id.
    let id: UUID
    let botID: UInt16
    /// The first send, for the build-time test alone.
    let sentAt: Date
    /// The newest transmission, for the lifetime alone.
    var lastSentAt: Date
    /// True once a transmission has been handed to the radio. A list that arrives before that
    /// answers somebody else.
    var isOnAir = false
    var gapSinceSend = false
  }

  /// How long after its last transmission an ask still waits for its list.
  static let lifetime: TimeInterval = 2 * 60
  /// How long before the first send an answer may say it was built: the margin between the two
  /// clocks, and the minute a list's `now` is cut to.
  static let builtTolerance: TimeInterval = WeatherStateReducer.digestMargin + 60

  /// Oldest first.
  private(set) var asks: [Ask] = []

  mutating func open(id: UUID, botID: UInt16, at date: Date) {
    asks.append(Ask(id: id, botID: botID, sentAt: date, lastSentAt: date))
  }

  /// A transmission was handed to the radio. Nothing for an id no longer held.
  mutating func sent(id: UUID, at date: Date) {
    guard let index = asks.firstIndex(where: { $0.id == id }) else { return }
    asks[index].isOnAir = true
    asks[index].lastSentAt = date
  }

  mutating func close(id: UUID) {
    asks.removeAll { $0.id == id }
  }

  /// Marks every ask of that bot, on the air or not.
  mutating func gapNoticed(botID: UInt16) {
    for index in asks.indices where asks[index].botID == botID {
      asks[index].gapSinceSend = true
    }
  }

  mutating func forget(botID: UInt16) {
    asks.removeAll { $0.botID == botID }
  }

  /// The ask a list from `botID` answers: the oldest of that bot's on the air that the list was
  /// not built too long before. Drops the asks that have stopped waiting.
  mutating func answering(botID: UInt16, builtAt: Date, at date: Date) -> Ask? {
    asks.removeAll { abs(date.timeIntervalSince($0.lastSentAt)) > Self.lifetime }
    return asks.first {
      $0.botID == botID && $0.isOnAir && builtAt >= $0.sentAt.addingTimeInterval(-Self.builtTolerance)
    }
  }
}
