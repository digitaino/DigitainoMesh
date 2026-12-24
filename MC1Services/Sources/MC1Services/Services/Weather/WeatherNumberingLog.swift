import Foundation
import MeshWX

/// The debug log's lines about a bot's numbering: every gap, restart, late and out-of-order packet,
/// what a piece of an answer and the alert count explained, and what each alert list did about what
/// was missing. Pure, so the lines are tested as text.
enum WeatherNumberingLog {
  /// The lines for one message the reducer has just applied, a detection before a list's.
  ///
  /// - Parameters:
  ///   - before: the bot's state as it was before the message.
  ///   - after: the state the reducer left.
  ///   - hasOwnRequest: the message is a list that answers a request of this phone's.
  ///   - answersOwnRequest: what the reducer was told: no gap was noticed since that request.
  static func lines(
    before: WeatherBotState,
    after: WeatherBotState,
    message: MeshWXMessage,
    changes: [WeatherStateChange],
    receivedAt: Date,
    isBacklog: Bool,
    hasOwnRequest: Bool,
    answersOwnRequest: Bool
  ) -> [String] {
    let bot = "Bot \(message.header.bot):"
    let packet = "(type \(message.header.rawType))\(isBacklog ? " from backlog" : "")"
    var lines: [String] = []
    var noticedGap = false
    /// The numbering went on from where it stood: no restart, long silence or unplaced packet.
    var isContinued = true
    var isUnplaced = false
    var isRestart = false
    var isLate = false
    var wasApplied = false
    var isOlder = false
    var isFuture = false
    for change in changes {
      switch change {
      case .duplicate:
        return []
      case let .sequenceGap(expected, received):
        noticedGap = true
        isContinued = !WeatherStateReducer.isLongSilence(before, at: receivedAt)
        lines.append("\(bot) gap, expected \(expected), got \(received) \(packet), \(received &- expected) missed")
      case let .sequenceRestart(last, received):
        noticedGap = true
        isRestart = true
        isContinued = false
        lines.append("\(bot) numbering restarted, last was \(last), got \(received) \(packet)")
      case let .outOfOrder(seq):
        noticedGap = true
        isUnplaced = true
        isContinued = false
        let newest = before.lastSeq.map { String($0) } ?? "none"
        lines.append("\(bot) out of order, newest is \(newest), got \(seq) \(packet)")
      case let .lateArrival(seq):
        isLate = true
        lines.append("\(bot) late \(seq) \(packet), no longer missing")
      case .digestApplied: wasApplied = true
      case .digestIgnoredOlder: isOlder = true
      case .futureTimeRejected: isFuture = true
      default: break
      }
    }

    let place = place(of: message, before: before, after: after, isLate: isLate, isUnplaced: isUnplaced)
    let settled = settledPlaces(before: before.numbering, after: after.numbering)
    if let place, let (group, index) = piece(message.payload) {
      let excused = settled.filter { $0 >= place - Int(index) && $0 < place }
      if !excused.isEmpty { lines.append("\(bot) \(runs(excused)) excused, a piece of the answer \(group)") }
    }
    if isContinued {
      lines += countLines(bot: bot, before: before.numbering, after: after.numbering, place: place, isLate: isLate)
    }
    if isContinued, let unknown = after.numbering.unknown, unknown.before != before.numbering.unknown?.before {
      lines.append(
        "\(bot) nothing before \(UInt8(truncatingIfNeeded: unknown.before)) is tracked any more, only a list can settle it")
    }

    guard case let .digest(digest) = message.payload else { return lines }
    if wasApplied, !settled.isEmpty { lines.append("\(bot) \(runs(settled)) settled by the list") }
    let list = "by the list built at \(digest.nowMinutes) (\(digest.entries.count) entries)"
    let hasCount = digest.alertsSent != nil
    if after.numbering.hasDoubt {
      let reason = if isFuture {
        "its time is in the future"
      } else if isOlder {
        "older than the list held"
      } else if digest.entries.count >= MeshWXWire.digestMayBeCutAt {
        "it may have been cut"
      } else if hasCount, isRestart || isUnplaced {
        "its place in the numbering is not known"
      } else if hasCount, let place, after.numbering.openNumbers.contains(where: { $0.position > place }) {
        "something was missed after it"
      } else if hasOwnRequest, !answersOwnRequest || noticedGap {
        "something was missed after this phone's request"
      } else if hasOwnRequest || hasCount {
        "it leaves out a warning heard just before it"
      } else {
        "not built more than 2 minutes after the gap"
      }
      lines.append("\(bot) gap kept \(list): \(reason)")
    } else if wasApplied, before.numbering.hasDoubt || noticedGap {
      let heldAt = before.numbering.newestDoubtAt
      let gapAt = noticedGap ? max(heldAt ?? receivedAt, receivedAt) : heldAt
      let speaksBefore = Date(unixMinutes: digest.nowMinutes)
        .addingTimeInterval(-WeatherStateReducer.digestMargin)
      let reason = if let gapAt, gapAt < speaksBefore {
        "built more than 2 minutes after the gap"
      } else if gapAt == nil {
        "the gap had no time"
      } else if answersOwnRequest, !noticedGap {
        "it answers this phone's request"
      } else {
        "it states the alert count"
      }
      lines.append("\(bot) gap cleared \(list): \(reason)")
    }
    return lines
  }

  /// The message's place in the bot's run, or nil when it has none.
  private static func place(
    of message: MeshWXMessage, before: WeatherBotState, after: WeatherBotState, isLate: Bool, isUnplaced: Bool
  ) -> Int? {
    if isUnplaced { return nil }
    guard isLate else { return after.numbering.position }
    return before.numbering.position.map { $0 - Int((before.lastSeq ?? 0) &- message.header.seq) }
  }

  /// The group and index of a piece of a multi-packet answer.
  private static func piece(_ payload: MeshWXPayload) -> (group: UInt8, index: UInt8)? {
    switch payload {
    case let .text(chunk), let .unreadableText(chunk): (chunk.group, chunk.index)
    case let .areaSweep(sweep): (sweep.group, sweep.index)
    default: nil
    }
  }

  /// The missing places this message settled, those it revealed itself included.
  private static func settledPlaces(before: WeatherNumbering, after: WeatherNumbering) -> [Int] {
    let already = Set(before.missing.filter(\.isSettled).map(\.position))
    return after.missing.filter { $0.isSettled && !already.contains($0.position) }.map(\.position)
  }

  /// One line for each two consecutive carriers whose comparison is new or came out differently.
  private static func countLines(
    bot: String, before: WeatherNumbering, after: WeatherNumbering, place: Int?, isLate: Bool
  ) -> [String] {
    var pairs = after.pairs
    // A list that settles what is before it drops the carriers there, so its own comparison is made
    // with what was held.
    if let place, let own = after.carriers.first, own.position == place,
       let last = before.carriers.last(where: { $0.position < place }) {
      let held = before.alerts.filter { $0 > last.position && $0 < place }.count
      pairs.insert(WeatherNumbering.compare(last, own, held: held), at: 0)
    }
    let known = before.pairs
    let open = Set(before.openNumbers.map(\.position))
    return pairs.compactMap { pair in
      let old = known.first {
        $0.first.position == pair.first.position && $0.second.position == pair.second.position
      }
      if let old, old.verdict == pair.verdict, old.sent == pair.sent, old.held == pair.held { return nil }
      let from = UInt8(truncatingIfNeeded: pair.first.position)
      let to = UInt8(truncatingIfNeeded: pair.second.position)
      let count = "\(bot) alert count \(from) to \(to): \(pair.sent) sent, \(pair.held) received"
      switch pair.verdict {
      case .none:
        return old == nil ? "\(bot) alert counts at \(from) and \(to) cannot be compared" : nil
      case .fewer:
        return "\(count), an alert was missed"
      case .more:
        return "\(count), not understood"
      case .equal:
        // What was open before the message, and what it revealed; its own number is no longer missing.
        let explained = (pair.first.position + 1..<max(pair.second.position, pair.first.position + 1)).filter {
          $0 != place && (open.contains($0) || (!isLate && $0 > (before.position ?? .max)))
        }
        if explained.isEmpty { return old.map { $0.verdict != .equal } ?? false ? count : nil }
        return "\(count), none of \(runs(explained)) was an alert"
      }
    }
  }

  /// Places as the numbers on the wire, consecutive ones joined: `12-15, 18`.
  private static func runs(_ places: [Int]) -> String {
    var spans: [ClosedRange<Int>] = []
    for place in places.sorted() {
      if let last = spans.last, last.upperBound + 1 == place {
        spans[spans.count - 1] = last.lowerBound...place
      } else {
        spans.append(place...place)
      }
    }
    return spans.map { span in
      let first = UInt8(truncatingIfNeeded: span.lowerBound)
      return span.count == 1 ? "\(first)" : "\(first)-\(UInt8(truncatingIfNeeded: span.upperBound))"
    }.joined(separator: ", ")
  }
}
