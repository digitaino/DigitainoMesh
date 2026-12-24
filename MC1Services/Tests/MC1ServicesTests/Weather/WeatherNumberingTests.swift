import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// Which numbers of a bot's run are missing, and what its alert count says about them (spec §17.2,
/// §17.4, §17.8). The web client's `WeatherNumberingTests` runs the same ones.
@Suite("Weather numbering")
struct WeatherNumberingTests {
  private typealias F = WeatherFixture

  /// One bot heard over time, live unless said otherwise.
  private struct Feed {
    var state = WeatherBotState(botID: F.botID)
    /// Seconds since `F.t0`.
    var clock: TimeInterval = 0

    var numbering: WeatherNumbering { state.numbering }
    var hasDoubt: Bool { numbering.hasDoubt }
    var open: [Int] { numbering.openNumbers.map(\.position) }
    var verdicts: [WeatherNumbering.Verdict] { numbering.pairs.map(\.verdict) }

    @discardableResult
    mutating func hear(
      _ message: MeshWXMessage, after seconds: TimeInterval = 2, isBacklog: Bool = false
    ) -> [WeatherStateChange] {
      clock += seconds
      let receivedAt = F.t0.addingTimeInterval(clock)
      let changes = WeatherStateReducer.apply(message, to: &state, receivedAt: receivedAt, isBacklog: isBacklog)
      if !isBacklog, !changes.contains(where: { if case .duplicate = $0 { true } else { false } }) {
        state.lastLiveHeardAt = receivedAt
      }
      return changes
    }

    @discardableResult
    mutating func readings(
      _ seq: UInt8, _ count: UInt8? = nil, after seconds: TimeInterval = 2, ts: UInt32? = nil,
      isBacklog: Bool = false
    ) -> [WeatherStateChange] {
      hear(
        F.observations(
          seq: seq, timestampMinutes: ts ?? UInt32((F.t0.timeIntervalSince1970 + clock + seconds) / 60),
          stations: [(202, 88)], alertsSent: count),
        after: seconds, isBacklog: isBacklog)
    }

    /// A message that neither states a count nor could have stated one.
    @discardableResult
    mutating func forecast(_ seq: UInt8, after seconds: TimeInterval = 2) -> [WeatherStateChange] {
      hear(F.forecast(seq: seq), after: seconds)
    }

    @discardableResult
    mutating func list(
      _ seq: UInt8, _ count: UInt8? = nil, after seconds: TimeInterval = 2, built: UInt32? = nil,
      entries: [(MeshWXWarningIdentity, UInt16)] = [], isBacklog: Bool = false
    ) -> [WeatherStateChange] {
      hear(
        F.digest(
          seq: seq, nowMinutes: built ?? UInt32((F.t0.timeIntervalSince1970 + clock + seconds) / 60),
          entries: entries, alertsSent: count),
        after: seconds, isBacklog: isBacklog)
    }

    @discardableResult
    mutating func alert(
      _ seq: UInt8, etn: UInt16 = 42, after seconds: TimeInterval = 2, isBacklog: Bool = false
    ) -> [WeatherStateChange] {
      hear(
        F.warning(seq: seq, identity: MeshWXWarningIdentity(event: 3, office: 35, etn: etn), windMph: seq),
        after: seconds, isBacklog: isBacklog)
    }
  }

  // MARK: - Which numbers

  @Test
  func `a gap records each skipped number, and one arriving late is crossed off`() {
    var feed = Feed()
    feed.readings(1)
    #expect(!feed.hasDoubt)
    #expect(feed.readings(4).first == .sequenceGap(expected: 2, received: 4))
    #expect(feed.open == [2, 3])
    #expect(feed.alert(3).first == .lateArrival(seq: 3))
    #expect(feed.state.warnings.count == 1)
    #expect(feed.open == [2])
    #expect(feed.state.needsDigest)
    feed.readings(2)
    #expect(!feed.hasDoubt)
    #expect(!feed.state.needsDigest)
    #expect(feed.state.gapDetectedAt == nil)
    #expect(feed.state.lastSeq == 4)
  }

  @Test
  func `a late packet is believed only live and within two minutes`() {
    for (seconds, isBacklog, isLate) in [(119.0, false, true), (120, false, true), (121, false, false), (10, true, false)] {
      var feed = Feed()
      feed.readings(1)
      feed.readings(3)
      let changes = feed.readings(2, after: seconds, isBacklog: isBacklog)
      #expect(changes.first == (isLate ? .lateArrival(seq: 2) : .outOfOrder(seq: 2)), "\(seconds) s, backlog \(isBacklog)")
      #expect(feed.hasDoubt == !isLate)
    }
    var never = Feed()
    never.readings(1, isBacklog: true)
    never.readings(3, isBacklog: true)
    #expect(never.readings(2).first == .outOfOrder(seq: 2))
    #expect(never.hasDoubt)
  }

  @Test
  func `a late packet that fits no hole is a doubt only a list settles`() {
    var feed = Feed()
    for seq: UInt8 in 40...74 { feed.forecast(seq) }
    #expect(feed.forecast(42) == [.duplicate(seq: 42)], "32 places back is still a copy")
    #expect(!feed.hasDoubt)
    #expect(feed.alert(60).first == .outOfOrder(seq: 60), "another message under a number already heard")
    #expect(feed.numbering.unknown?.before == 75)
    feed.readings(75, 5)
    feed.readings(76, 5)
    #expect(feed.hasDoubt, "an equal count says nothing of it")
    feed.list(77, after: 300)
    #expect(!feed.hasDoubt)
  }

  @Test
  func `a restart and a long silence leave one unknown`() {
    var restart = Feed()
    restart.readings(1)
    restart.readings(4)
    #expect(restart.readings(200).first == .sequenceRestart(last: 4, received: 200))
    #expect(restart.numbering.missing.isEmpty)
    #expect(restart.numbering.unknown?.before == 200)
    #expect(restart.numbering.position == 200)
    restart.alert(200)
    #expect(restart.numbering.position == 456, "the newest number again, with something new in it")
    #expect(restart.numbering.unknown?.before == 456)

    var silence = Feed()
    silence.readings(1)
    silence.readings(4)
    silence.readings(9, after: 7 * 3600)
    #expect(silence.numbering.missing.isEmpty)
    #expect(silence.numbering.unknown?.before == 9)

    var next = Feed()
    next.readings(1)
    next.readings(2, after: 7 * 3600)
    #expect(!next.hasDoubt)
  }

  @Test
  func `numbers more than 128 back become one unknown, never nothing`() {
    var feed = Feed()
    feed.readings(1, 5)
    feed.forecast(3)
    for seq: UInt8 in 4...130 { feed.forecast(seq) }
    #expect(feed.open == [2])
    #expect(feed.numbering.unknown == nil)
    feed.forecast(131)
    #expect(feed.numbering.missing.isEmpty)
    #expect(feed.numbering.unknown == WeatherNumbering.Unknown(before: 3, noticedAt: F.t0.addingTimeInterval(4)))
    feed.readings(132, 5)
    #expect(feed.verdicts == [.equal])
    #expect(feed.hasDoubt)
    feed.list(133, 5)
    #expect(!feed.hasDoubt)
  }

  @Test
  func `the bounds hold`() {
    var feed = Feed()
    for step in 0..<1000 where step % 3 != 1 {
      let seq = UInt8(truncatingIfNeeded: step)
      if step % 3 == 0 { feed.readings(seq, UInt8(truncatingIfNeeded: step / 7)) } else { feed.alert(seq) }
      #expect(feed.numbering.missing.count <= 128)
      #expect(feed.numbering.alerts.count <= 256)
      #expect(feed.numbering.carriers.count <= 130)
      #expect(feed.state.recentMessages.count <= 33)
      #expect(UInt8(truncatingIfNeeded: feed.numbering.position ?? -1) == feed.state.lastSeq)
    }
    #expect(feed.hasDoubt)

    // Alerts alone after one count: past the limit the comparison is given up, the numbers are not.
    var alerts = Feed()
    alerts.readings(0, 0)
    for step in 1...300 where step != 250 { alerts.alert(UInt8(truncatingIfNeeded: step)) }
    #expect(alerts.numbering.alerts.isEmpty)
    #expect(alerts.numbering.carriers.isEmpty)
    #expect(alerts.open == [250])
  }

  // MARK: - Pieces of an answer

  private enum Answer: CaseIterable {
    case text, packed, unreadable, sweep

    func piece(_ seq: UInt8, group: UInt8, index: UInt8, total: UInt8) -> MeshWXMessage {
      let tag = MeshWXRequestTag(asker: 0x0201, ask: 9)
      return switch self {
      case .text: F.text(seq: seq, group: group, index: index, total: total, text: "part \(index)")
      case .packed: F.packedText(seq: seq, group: group, index: index, total: total, text: "part \(index)", tag: tag)
      case .unreadable:
        F.packedText(seq: seq, group: group, index: index, total: total, text: "part \(index)", tag: tag, table: 9)
      case .sweep: F.areaSweep(seq: seq, group: group, index: index, total: total, entries: [F.texasSweepEntry])
      }
    }
  }

  @Test
  func `a later piece excuses the one number missing before it`() {
    for answer in Answer.allCases {
      for start: UInt8 in [10, 254] {
        func heard(_ indexes: [UInt8]) -> Feed {
          var feed = Feed()
          feed.readings(start &- 1)
          for index in indexes { feed.hear(answer.piece(start &+ index, group: start, index: index, total: 4)) }
          return feed
        }
        #expect(!heard([1, 2, 3]).hasDoubt, "the first lost, \(answer)")
        #expect(!heard([0, 2, 3]).hasDoubt, "the second lost, \(answer)")
        #expect(heard([0, 2]).numbering.missing.map(\.isSettled) == [true])
        #expect(heard([0, 3]).open.count == 2, "two lost in a row, \(answer)")
        #expect(heard([2, 3]).open.count == 2)
      }
      var twice = Feed()
      twice.readings(9)
      for index: UInt8 in [0, 2, 4] { twice.hear(answer.piece(10 + index, group: 10, index: index, total: 5)) }
      #expect(!twice.hasDoubt, "1 and then 3 lost, each excused by the next, \(answer)")
    }
  }

  @Test
  func `a lost last piece is not excused`() {
    var feed = Feed()
    feed.readings(9)
    feed.hear(Answer.text.piece(10, group: 10, index: 0, total: 3))
    feed.hear(Answer.text.piece(11, group: 10, index: 1, total: 3))
    feed.readings(13)
    #expect(feed.open == [12])
  }

  @Test
  func `a refused piece excuses nothing`() {
    var feed = Feed()
    feed.readings(9)
    feed.hear(Answer.text.piece(11, group: 10, index: 2, total: 4))
    #expect(feed.open == [10])
  }

  @Test
  func `a resent piece does not excuse an alert sent before it`() {
    for firstCopyArrives in [false, true] {
      var feed = Feed()
      feed.readings(9)
      feed.hear(Answer.text.piece(10, group: 10, index: 0, total: 4))
      if firstCopyArrives { feed.hear(Answer.text.piece(11, group: 10, index: 3, total: 4)) }
      // 12 was a Warning.
      feed.hear(Answer.text.piece(13, group: 10, index: 3, total: 4))
      #expect(feed.open == (firstCopyArrives ? [12] : [11, 12]))
    }
  }

  @Test
  func `an alert just before an answer is not excused`() {
    var feed = Feed()
    feed.readings(9)
    feed.hear(Answer.text.piece(11, group: 11, index: 0, total: 2))
    feed.hear(Answer.text.piece(12, group: 11, index: 1, total: 2))
    #expect(feed.open == [10])
  }

  @Test
  func `a number already settled arrives late without raising anything`() {
    var feed = Feed()
    feed.readings(9)
    feed.hear(Answer.text.piece(11, group: 10, index: 1, total: 3))
    #expect(!feed.hasDoubt)
    #expect(feed.hear(Answer.text.piece(10, group: 10, index: 0, total: 3)).first == .lateArrival(seq: 10))
    #expect(!feed.hasDoubt)
    #expect(feed.numbering.missing.isEmpty)
  }

  // MARK: - The count

  @Test
  func `an equal count settles the numbers between two carriers`() {
    var feed = Feed()
    feed.readings(10, 5)
    feed.readings(13, 5)
    #expect(feed.verdicts == [.equal])
    #expect(!feed.hasDoubt)
    feed.readings(15)
    #expect(feed.open == [14])
  }

  @Test
  func `a higher count says an alert was lost`() {
    var feed = Feed()
    feed.readings(10, 5)
    feed.readings(13, 6)
    #expect(feed.open == [11, 12])
    #expect(feed.numbering.lostFacts == [.init(before: 13, noticedAt: F.t0.addingTimeInterval(4))])

    var inOrder = Feed()
    inOrder.readings(10, 5)
    inOrder.readings(11, 6)
    #expect(inOrder.open.isEmpty)
    #expect(inOrder.state.hasLostAlert(at: F.t0.addingTimeInterval(4)), "no number is missing that could still arrive")
  }

  @Test
  func `a repeated alert does not hide a lost one`() {
    var feed = Feed()
    feed.readings(10, 5)
    feed.alert(11)
    feed.alert(13)
    feed.readings(14, 8)
    #expect(feed.verdicts == [.fewer])
    #expect(feed.numbering.pairs.first?.held == 2)
  }

  @Test
  func `an echo copy adds nothing to the count`() {
    var feed = Feed()
    feed.readings(10, 5)
    let warning = F.warning(seq: 11)
    feed.hear(warning)
    #expect(feed.hear(warning, after: 9) == [.duplicate(seq: 11)])
    feed.readings(13, 7)
    #expect(feed.numbering.alerts == [11])
    #expect(feed.verdicts == [.fewer])
  }

  @Test
  func `a late alert makes the count equal and withdraws the loss`() {
    var feed = Feed()
    feed.readings(10, 5)
    feed.readings(13, 6)
    #expect(feed.verdicts == [.fewer])
    feed.alert(12, after: 9)
    #expect(feed.verdicts == [.equal])
    #expect(!feed.hasDoubt, "11 was no alert either")
  }

  @Test
  func `more alerts than the count allows settles nothing`() {
    var feed = Feed()
    feed.readings(10, 5)
    feed.alert(11)
    feed.readings(13, 5)
    #expect(feed.verdicts == [.more])
    #expect(feed.open == [12])
    feed.readings(15, 5)
    #expect(feed.verdicts == [.more, .equal])
    #expect(feed.open == [12])

    var late = Feed()
    late.readings(10, 5)
    late.readings(13, 5)
    #expect(!late.hasDoubt)
    late.alert(12)
    #expect(late.verdicts == [.more])
    #expect(late.open == [11])
  }

  @Test
  func `counts six hours apart are not compared`() {
    let sixHours: TimeInterval = 6 * 3600
    for (apart, verdict) in [(sixHours - 1, WeatherNumbering.Verdict.equal), (sixHours, .none)] {
      var feed = Feed()
      feed.readings(10, 5, after: 0)
      feed.forecast(11, after: sixHours / 2)
      feed.readings(13, 5, after: apart - sixHours / 2)
      #expect(feed.verdicts == [verdict])
      #expect(feed.hasDoubt == (verdict == .none))
    }

    // Its own time says how old it is, whenever it arrived.
    var old = Feed()
    old.readings(10, 5, ts: F.t0Minutes - 5 * 60)
    old.readings(12, 5, after: 3600)
    #expect(old.verdicts == [.none])

    // One ahead of its arrival counts from its arrival.
    var ahead = Feed()
    ahead.readings(10, 5, after: 0, ts: F.t0Minutes + 10)
    #expect(ahead.numbering.carriers.first?.time == F.t0)
    ahead.readings(12, 5, after: 60)
    #expect(ahead.verdicts == [.equal])

    // Received before the first one's time: this phone's clock was set back.
    var back = Feed()
    back.readings(10, 5, after: 0)
    back.readings(12, 5, after: -60)
    #expect(back.verdicts == [.none])
    #expect(back.hasDoubt)
  }

  @Test
  func `a restart, a carrier without a count, a future time and an unplaced packet each break the chain`() {
    var restart = Feed()
    restart.readings(10, 5)
    restart.readings(200, 5)
    #expect(restart.verdicts.isEmpty)
    restart.readings(202, 5)
    #expect(restart.verdicts == [.equal])
    #expect(restart.open.isEmpty)
    #expect(restart.numbering.unknown != nil)

    var unplaced = Feed()
    unplaced.readings(10, 5)
    unplaced.forecast(11)
    unplaced.alert(10)
    #expect(unplaced.numbering.carriers.isEmpty)
    unplaced.readings(12, 5)
    unplaced.readings(14, 5)
    #expect(unplaced.verdicts == [.equal])

    for future in [false, true] {
      var feed = Feed()
      feed.readings(10, 5)
      feed.readings(12, future ? 5 : nil, ts: future ? F.t0Minutes + 60 : nil)
      feed.readings(14, 5)
      #expect(feed.verdicts == [.none])
      #expect(feed.open == [11, 13])
      feed.readings(16, 5)
      #expect(feed.verdicts == [.none, .equal])
      #expect(feed.open == [11, 13])
    }
  }

  @Test
  func `the count wraps`() {
    var feed = Feed()
    feed.readings(250, 254)
    for step in 0..<4 where step != 1 { feed.alert(251 &+ UInt8(step)) }
    feed.readings(0, 1)
    #expect(feed.numbering.position == 256)
    #expect(feed.verdicts == [.equal])
    #expect(!feed.hasDoubt)

    // Two carriers whose places lie on both sides of 256, an alert lost between them.
    var lost = Feed()
    lost.readings(254, 255)
    lost.readings(3, 0)
    #expect(lost.numbering.position == 259)
    #expect(lost.verdicts == [.fewer])
  }

  @Test
  func `a late carrier takes its place in the chain`() {
    var feed = Feed()
    feed.readings(10, 5)
    feed.readings(14, 6)
    #expect(feed.verdicts == [.fewer])
    feed.readings(12, 5, after: 9)
    #expect(feed.verdicts == [.equal, .fewer])
    #expect(feed.open == [13])

    // Behind the newest packet and ahead of every carrier.
    var newest = Feed()
    newest.readings(10, 5)
    newest.forecast(13)
    newest.readings(12, 5)
    #expect(newest.verdicts == [.equal])
    #expect(!newest.hasDoubt)

    // With no carrier before it there is nothing it can be compared with.
    var first = Feed()
    first.readings(10)
    first.readings(12, 5)
    first.readings(11, 5)
    #expect(first.numbering.carriers.map(\.position) == [12])
  }

  @Test
  func `a list of 24 settles nothing as a list and still carries a count`() {
    let entries = (1...24).map { (MeshWXWarningIdentity(event: 14, office: 35, etn: UInt16($0)), UInt16(60)) }
    var equal = Feed()
    equal.readings(8)
    equal.readings(10, 5)
    equal.list(12, 5, entries: entries)
    #expect(equal.open == [9], "11 is explained by the count, 9 is from before it")
    var fewer = Feed()
    fewer.readings(10, 5)
    fewer.list(12, 6, entries: entries)
    #expect(fewer.verdicts == [.fewer])
    #expect(fewer.open == [11])
  }

  @Test
  func `a loss stays known after its carriers are trimmed`() {
    var feed = Feed()
    feed.readings(1, 5)
    feed.readings(2, 6)
    for step in 3...200 {
      if step % 20 == 0 { feed.readings(UInt8(step), 6) } else { feed.forecast(UInt8(step)) }
    }
    #expect(feed.numbering.carriers.allSatisfy { $0.position > 2 })
    #expect(feed.numbering.lost == .init(before: 2, noticedAt: F.t0.addingTimeInterval(4)))
    #expect(feed.state.hasLostAlert(at: F.t0.addingTimeInterval(feed.clock)))
    feed.list(201, 6)
    #expect(!feed.hasDoubt)
  }

  @Test
  func `a queue from another radio settles nothing by count`() {
    /// Heard live to 60 minutes after `t0`, with number 11 open.
    func disconnected() -> Feed {
      var feed = Feed()
      feed.readings(10, 5, after: 3590)
      feed.alert(12, after: 10)
      #expect(feed.open == [11])
      return feed
    }
    var stale = disconnected()
    stale.list(13, 6, after: 600, built: F.t0Minutes, isBacklog: true)
    stale.readings(14, 6, ts: F.t0Minutes, isBacklog: true)
    #expect(stale.open == [11])

    // The readings alone, so that no list has broken the chain before them.
    var readings = disconnected()
    readings.readings(14, 6, after: 600, ts: F.t0Minutes + 61, isBacklog: true)
    #expect(readings.verdicts.isEmpty)
    #expect(readings.open == [11, 13])

    var fresh = disconnected()
    fresh.list(13, 6, after: 600, built: F.t0Minutes + 63, isBacklog: true)
    #expect(!fresh.hasDoubt)

    var alert = disconnected()
    alert.readings(13, 6)
    #expect(alert.verdicts == [.equal])
    alert.readings(15, after: 600, isBacklog: true)
    alert.alert(16, etn: 50, isBacklog: true)
    alert.readings(17, 7, isBacklog: true)
    #expect(alert.verdicts == [.equal, .none])
    #expect(alert.open == [14])
  }
}
