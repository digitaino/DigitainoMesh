import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The debug log's lines about a bot's numbering, as whole strings: the web client writes the same.
@Suite("Weather numbering log")
struct WeatherNumberingLogTests {
  private typealias F = WeatherFixture
  private let built = F.t0Minutes

  private func apply(
    _ message: MeshWXMessage, to state: inout WeatherBotState, after seconds: TimeInterval = 0,
    isBacklog: Bool = false, hasOwnRequest: Bool = false, answersOwnRequest: Bool = false
  ) -> [String] {
    let before = state
    let receivedAt = F.t0.addingTimeInterval(seconds)
    let changes = WeatherStateReducer.apply(
      message, to: &state, receivedAt: receivedAt, answersOwnRequest: answersOwnRequest, isBacklog: isBacklog)
    return WeatherNumberingLog.lines(
      before: before, after: state, message: message, changes: changes, receivedAt: receivedAt,
      isBacklog: isBacklog, hasOwnRequest: hasOwnRequest, answersOwnRequest: answersOwnRequest)
  }

  private func observations(_ seq: UInt8) -> MeshWXMessage { F.observations(seq: seq, stations: [(202, 88)]) }

  private func gapped() -> WeatherBotState {
    var state = WeatherBotState(botID: F.botID)
    _ = apply(observations(1), to: &state)
    _ = apply(observations(3), to: &state)
    return state
  }

  @Test
  func `each kind of break writes its line`() {
    var state = WeatherBotState(botID: F.botID)
    #expect(apply(observations(250), to: &state).isEmpty)
    #expect(apply(observations(251), to: &state).isEmpty)
    #expect(apply(observations(2), to: &state) == ["Bot 19578: gap, expected 252, got 2 (type 4), 6 missed"])
    #expect(apply(observations(254), to: &state, isBacklog: true)
      == ["Bot 19578: out of order, newest is 2, got 254 (type 4) from backlog"])
    #expect(apply(observations(150), to: &state)
      == ["Bot 19578: numbering restarted, last was 2, got 150 (type 4)"])
  }

  @Test
  func `a list says why it cleared or kept a gap`() {
    let entries = (1...24).map { (MeshWXWarningIdentity(event: 14, office: 35, etn: UInt16($0)), UInt16(60)) }

    var state = gapped()
    #expect(apply(F.digest(seq: 4, nowMinutes: built + 3, entries: []), to: &state, after: 180)
      == [
        "Bot 19578: 2 settled by the list",
        "Bot 19578: gap cleared by the list built at \(built + 3) (0 entries): built more than 2 minutes after the gap"
      ])
    #expect(apply(F.digest(seq: 5, nowMinutes: built + 3, entries: []), to: &state, after: 181).isEmpty,
      "no gap was open")

    state = gapped()
    state.raiseUnknown(at: nil)
    state.numbering.missing = []
    #expect(apply(F.digest(seq: 4, entries: []), to: &state)
      == ["Bot 19578: gap cleared by the list built at \(built) (0 entries): the gap had no time"])

    state = gapped()
    #expect(apply(F.digest(seq: 4, entries: []), to: &state, after: 8, hasOwnRequest: true, answersOwnRequest: true)
      == [
        "Bot 19578: 2 settled by the list",
        "Bot 19578: gap cleared by the list built at \(built) (0 entries): it answers this phone's request"
      ])

    state = gapped()
    #expect(apply(F.digest(seq: 4, nowMinutes: built + 60, entries: []), to: &state)
      == ["Bot 19578: gap kept by the list built at \(built + 60) (0 entries): its time is in the future"])
    #expect(apply(F.digest(seq: 5, entries: []), to: &state)
      == ["Bot 19578: gap kept by the list built at \(built) (0 entries): not built more than 2 minutes after the gap"])
    #expect(apply(F.digest(seq: 6, nowMinutes: built - 1, entries: []), to: &state)
      == ["Bot 19578: gap kept by the list built at \(built - 1) (0 entries): older than the list held"])
    #expect(apply(F.digest(seq: 7, entries: entries), to: &state, hasOwnRequest: true, answersOwnRequest: true)
      == ["Bot 19578: gap kept by the list built at \(built) (24 entries): it may have been cut"])
    #expect(apply(F.digest(seq: 8, feedHealth: 8, entries: []), to: &state, hasOwnRequest: true)
      == ["Bot 19578: gap kept by the list built at \(built) (0 entries): something was missed after this phone's request"])
    #expect(apply(F.digest(seq: 10, entries: []), to: &state, hasOwnRequest: true, answersOwnRequest: true)
      == [
        "Bot 19578: gap, expected 9, got 10 (type 3), 1 missed",
        "Bot 19578: gap kept by the list built at \(built) (0 entries): something was missed after this phone's request"
      ])

    state = WeatherBotState(botID: F.botID)
    _ = apply(F.warning(seq: 1), to: &state)
    _ = apply(observations(3), to: &state)
    #expect(apply(F.digest(seq: 4, entries: []), to: &state, after: 8, hasOwnRequest: true, answersOwnRequest: true)
      == ["Bot 19578: gap kept by the list built at \(built) (0 entries): it leaves out a warning heard just before it"])
  }

  @Test
  func `a copy writes nothing`() {
    var state = gapped()
    let list = F.digest(seq: 4, entries: [])
    #expect(apply(list, to: &state).count == 1)
    #expect(apply(list, to: &state).isEmpty)
    #expect(apply(observations(3), to: &state).isEmpty)
  }

  // MARK: - Late packets, answers and the count

  private func counted(_ seq: UInt8, _ count: UInt8) -> MeshWXMessage {
    F.observations(seq: seq, stations: [(202, 88)], alertsSent: count)
  }

  /// Applies live messages, and returns the lines of the last.
  private func last(_ messages: [MeshWXMessage], in state: inout WeatherBotState) -> [String] {
    var lines: [String] = []
    for message in messages {
      lines = apply(message, to: &state)
      state.lastLiveHeardAt = F.t0
    }
    return lines
  }

  private func last(_ messages: [MeshWXMessage]) -> [String] {
    var state = WeatherBotState(botID: F.botID)
    return last(messages, in: &state)
  }

  @Test
  func `each new line, as text`() {
    #expect(last([observations(1), observations(3), F.warning(seq: 2)])
      == ["Bot 19578: late 2 (type 1), no longer missing"])

    #expect(last([observations(9), F.text(seq: 11, group: 10, index: 1, total: 2, text: "x")]) == [
      "Bot 19578: gap, expected 10, got 11 (type 6), 1 missed",
      "Bot 19578: 10 excused, a piece of the answer 10"
    ])

    #expect(last([counted(10, 5), counted(14, 5)]) == [
      "Bot 19578: gap, expected 11, got 14 (type 4), 3 missed",
      "Bot 19578: alert count 10 to 14: 0 sent, 0 received, none of 11-13 was an alert"
    ])
    #expect(last([counted(10, 5), F.forecast(seq: 12), F.forecast(seq: 13), counted(15, 5)]).last
      == "Bot 19578: alert count 10 to 15: 0 sent, 0 received, none of 11, 14 was an alert")
    #expect(last([counted(10, 5), counted(11, 5)]).isEmpty, "nothing was missing")
    #expect(last([counted(10, 5), counted(12, 6)]).last
      == "Bot 19578: alert count 10 to 12: 1 sent, 0 received, an alert was missed")
    #expect(last([counted(10, 5), counted(12, 6), F.warning(seq: 11)]) == [
      "Bot 19578: late 11 (type 1), no longer missing",
      "Bot 19578: alert count 10 to 12: 1 sent, 1 received"
    ])
    #expect(last([counted(10, 5), F.warning(seq: 11), counted(12, 5)])
      == ["Bot 19578: alert count 10 to 12: 0 sent, 1 received, not understood"])
    #expect(last([counted(10, 5), observations(11), counted(12, 5)])
      == ["Bot 19578: alert counts at 10 and 12 cannot be compared"])
    #expect(last([counted(10, 5), observations(11), counted(12, 5), F.forecast(seq: 13)]).isEmpty)

    #expect(last([observations(1), observations(3)] + (4...131).map { F.forecast(seq: $0) })
      == ["Bot 19578: nothing before 3 is tracked any more, only a list can settle it"])
  }

  @Test
  func `a list with a count says what it settled, or why not`() {
    let cleared = "gap cleared by the list built at \(built) (0 entries)"
    let kept = "gap kept by the list built at \(built)"
    let list = F.digest(seq: 14, entries: [], alertsSent: 5)
    #expect(last([counted(10, 5), counted(12, 6), list]) == [
      "Bot 19578: gap, expected 13, got 14 (type 3), 1 missed",
      "Bot 19578: alert count 12 to 14: 255 sent, 0 received, an alert was missed",
      "Bot 19578: 11, 13 settled by the list",
      "Bot 19578: \(cleared): it states the alert count"
    ])

    #expect(last([observations(10), observations(12), F.digest(seq: 200, entries: [], alertsSent: 5)]).last
      == "Bot 19578: \(kept) (0 entries): its place in the numbering is not known")
    #expect(last([observations(10), observations(16), list]).suffix(2) == [
      "Bot 19578: 11-13 settled by the list",
      "Bot 19578: \(kept) (0 entries): something was missed after it"
    ])
    #expect(last([F.warning(seq: 10), observations(12), F.digest(seq: 13, entries: [], alertsSent: 6)]).last
      == "Bot 19578: \(kept) (0 entries): it leaves out a warning heard just before it")
  }
}
