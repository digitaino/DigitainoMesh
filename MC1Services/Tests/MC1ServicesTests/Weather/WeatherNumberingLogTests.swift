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
      message, to: &state, receivedAt: receivedAt, answersOwnRequest: answersOwnRequest)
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
      == ["Bot 19578: gap cleared by the list built at \(built + 3) (0 entries): built more than 2 minutes after the gap"])
    #expect(apply(F.digest(seq: 5, nowMinutes: built + 3, entries: []), to: &state, after: 181).isEmpty,
      "no gap was open")

    state = gapped()
    state.gapDetectedAt = nil
    #expect(apply(F.digest(seq: 4, entries: []), to: &state)
      == ["Bot 19578: gap cleared by the list built at \(built) (0 entries): the gap had no time"])

    state = gapped()
    #expect(apply(F.digest(seq: 4, entries: []), to: &state, after: 8, hasOwnRequest: true, answersOwnRequest: true)
      == ["Bot 19578: gap cleared by the list built at \(built) (0 entries): it answers this phone's request"])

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
}
