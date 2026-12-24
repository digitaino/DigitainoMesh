import Foundation
import MeshWX

/// The debug log's lines about a bot's numbering: every gap, restart and out-of-order packet, and
/// what each alert list did about an open gap. Pure, so the lines are tested as text.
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
    var wasApplied = false
    var isOlder = false
    var isFuture = false
    for change in changes {
      switch change {
      case .duplicate:
        return []
      case let .sequenceGap(expected, received):
        noticedGap = true
        lines.append("\(bot) gap, expected \(expected), got \(received) \(packet), \(received &- expected) missed")
      case let .sequenceRestart(last, received):
        noticedGap = true
        lines.append("\(bot) numbering restarted, last was \(last), got \(received) \(packet)")
      case let .outOfOrder(seq):
        noticedGap = true
        let newest = before.lastSeq.map { String($0) } ?? "none"
        lines.append("\(bot) out of order, newest is \(newest), got \(seq) \(packet)")
      case .digestApplied: wasApplied = true
      case .digestIgnoredOlder: isOlder = true
      case .futureTimeRejected: isFuture = true
      default: break
      }
    }

    guard case let .digest(digest) = message.payload else { return lines }
    let list = "by the list built at \(digest.nowMinutes) (\(digest.entries.count) entries)"
    if after.needsDigest {
      let reason = if isFuture {
        "its time is in the future"
      } else if isOlder {
        "older than the list held"
      } else if digest.entries.count >= MeshWXWire.digestMayBeCutAt {
        "it may have been cut"
      } else if hasOwnRequest, !answersOwnRequest || noticedGap {
        "something was missed after this phone's request"
      } else if hasOwnRequest {
        "it leaves out a warning heard just before it"
      } else {
        "not built more than 2 minutes after the gap"
      }
      lines.append("\(bot) gap kept \(list): \(reason)")
    } else if wasApplied, before.needsDigest || noticedGap {
      let gapAt = noticedGap
        ? max(before.gapDetectedAt ?? receivedAt, receivedAt) : before.gapDetectedAt
      let speaksBefore = Date(unixMinutes: digest.nowMinutes)
        .addingTimeInterval(-WeatherStateReducer.digestMargin)
      let reason = if let gapAt, gapAt < speaksBefore {
        "built more than 2 minutes after the gap"
      } else if gapAt == nil {
        "the gap had no time"
      } else {
        "it answers this phone's request"
      }
      lines.append("\(bot) gap cleared \(list): \(reason)")
    }
    return lines
  }
}
