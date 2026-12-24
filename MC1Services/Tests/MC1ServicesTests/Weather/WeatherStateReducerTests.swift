import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// Every rule in spec §2.4 (duplicates, gaps), §3–§5 (warnings, cancel, digest), §6–§7
/// (newest wins) and §8 (text reassembly), one test each.
@Suite("WeatherStateReducer")
struct WeatherStateReducerTests {
  private typealias F = WeatherFixture

  private func fresh() -> WeatherBotState { WeatherBotState(botID: F.botID) }

  // MARK: - Sequence

  @Test
  func `the first message is accepted without a gap`() {
    var state = fresh()
    let changes = WeatherStateReducer.apply(F.warning(seq: 17), to: &state, receivedAt: F.t0)
    #expect(changes == [.warningStored(F.svw42, replacedExisting: false)])
    #expect(state.lastSeq == 17)
    #expect(state.lastHeardAt == F.t0)
    #expect(!state.needsDigest)
  }

  @Test
  func `the same message twice is a duplicate and changes nothing`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 17), to: &state, receivedAt: F.t0)
    let before = state
    // The bot's resend of an unechoed packet, 9 s later.
    let changes = WeatherStateReducer.apply(F.warning(seq: 17), to: &state, receivedAt: F.t0.addingTimeInterval(9))
    #expect(changes == [.duplicate(seq: 17)])
    #expect(state == before)
  }

  @Test
  func `a skipped seq is a gap that asks for the digest, and wrapping 255 to 0 is not`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 255), to: &state, receivedAt: F.t0)
    var changes = WeatherStateReducer.apply(F.warning(seq: 0, identity: F.svw43), to: &state, receivedAt: F.t0)
    #expect(changes == [.warningStored(F.svw43, replacedExisting: false)])
    #expect(!state.needsDigest)

    changes = WeatherStateReducer.apply(F.warning(seq: 3, identity: F.wsw7), to: &state, receivedAt: F.t0)
    #expect(changes.first == .sequenceGap(expected: 1, received: 3))
    #expect(state.needsDigest)
    #expect(state.lastSeq == 3)
  }

  // MARK: - Warnings

  @Test
  func `a warning with a known identity replaces the stored one whatever the flag says`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, windMph: 60), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(
      F.warning(seq: 2, expiresMinutes: F.t0Minutes + 90, isUpdate: false, windMph: 70),
      to: &state,
      receivedAt: F.t0.addingTimeInterval(60)
    )
    #expect(changes == [.warningStored(F.svw42, replacedExisting: true)])
    #expect(state.warnings.count == 1)
    let stored = try! #require(state.warnings[F.svw42])
    #expect(stored.warning.windMph == 70)
    #expect(stored.warning.expiresMinutes == F.t0Minutes + 90)
    #expect(stored.updateCount == 1)
    #expect(stored.receivedAt == F.t0.addingTimeInterval(60))
  }

  /// Spec §3 and §18.1: a warning says when NWS issued it, and that is not when the packet
  /// arrived. A replacement carries its own; one that carries none — an older bot — leaves the
  /// known time alone, since an identity's issuance never moves.
  @Test
  func `a warning's issue time is stored, replaced, and never erased by a message without one`() {
    var state = fresh()
    // Heard 21 minutes after NWS issued it, which is the line the phone must show.
    _ = WeatherStateReducer.apply(
      F.warning(seq: 1, issuedMinutes: F.t0Minutes - 21), to: &state,
      receivedAt: F.t0.addingTimeInterval(180 * 60)
    )
    var stored = try! #require(state.warnings[F.svw42])
    #expect(stored.issuedAt == Date(unixMinutes: F.t0Minutes - 21))
    #expect(stored.issuedAt != stored.receivedAt, "three hours out of range does not restamp it")
    #expect(stored.warning.isIssueTimeSaturated == false)

    // A re-issued product under the same identity brings its own time.
    _ = WeatherStateReducer.apply(
      F.warning(seq: 2, isUpdate: true, issuedMinutes: F.t0Minutes - 5), to: &state,
      receivedAt: F.t0.addingTimeInterval(181 * 60)
    )
    stored = try! #require(state.warnings[F.svw42])
    #expect(stored.issuedAt == Date(unixMinutes: F.t0Minutes - 5))

    // The revision 4 form of the same warning: no issue time on the wire, and the one already
    // known stands rather than being wiped.
    _ = WeatherStateReducer.apply(
      F.warning(seq: 3, isUpdate: true), to: &state, receivedAt: F.t0.addingTimeInterval(182 * 60)
    )
    stored = try! #require(state.warnings[F.svw42])
    #expect(stored.issuedAt == Date(unixMinutes: F.t0Minutes - 5))
    #expect(stored.warning.issuedMinutes == nil, "the message itself carried none")
  }

  /// The wire states the issue time as minutes *before the expiry*, and a digest may extend that
  /// expiry — so the stored instant is resolved once, on arrival, and does not walk forward with
  /// it.
  @Test
  func `a digest extending the expiry leaves the issue time where it was`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.warning(seq: 1, expiresMinutes: F.t0Minutes + 45, issuedMinutes: F.t0Minutes - 21),
      to: &state, receivedAt: F.t0
    )
    _ = WeatherStateReducer.apply(
      F.digest(seq: 2, nowMinutes: F.t0Minutes, entries: [(F.svw42, 120)]), to: &state,
      receivedAt: F.t0
    )
    let stored = try! #require(state.warnings[F.svw42])
    #expect(stored.warning.expiresMinutes == F.t0Minutes + 120, "the digest extended it")
    #expect(stored.issuedAt == Date(unixMinutes: F.t0Minutes - 21))
    // Recomputed from the wire's relative field it would now be 75 minutes late, which is exactly
    // why the resolved instant is the one kept.
    #expect(stored.warning.issuedMinutes == F.t0Minutes + 54)
  }

  /// Spec §3, revision 12: a watch issued before it takes effect says when it starts, and the
  /// start is resolved once on arrival, like the issue time. A later copy without one — a second,
  /// older bot, or a message from before the bot spoke revision 12 — leaves it alone; a copy with
  /// a moved start replaces it; and a digest extending the expiry does not walk it forward.
  @Test
  func `a warning's start is stored, kept across a copy without one, and not moved by a digest`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.warning(
        seq: 1, expiresMinutes: F.t0Minutes + 4896, issuedMinutes: F.t0Minutes,
        beginsMinutes: F.t0Minutes + 2016),
      to: &state, receivedAt: F.t0)
    var stored = try! #require(state.warnings[F.svw42])
    #expect(stored.beginsAt == Date(unixMinutes: F.t0Minutes + 2016))
    #expect(stored.issuedAt == Date(unixMinutes: F.t0Minutes))

    // The same watch from a bot that does not send the start.
    _ = WeatherStateReducer.apply(
      F.warning(seq: 2, expiresMinutes: F.t0Minutes + 4896, isUpdate: true, issuedMinutes: F.t0Minutes),
      to: &state, receivedAt: F.t0.addingTimeInterval(60))
    stored = try! #require(state.warnings[F.svw42])
    #expect(stored.beginsAt == Date(unixMinutes: F.t0Minutes + 2016), "not erased by a copy without one")
    #expect(stored.warning.beginsMinutes == nil, "the message itself carried none")

    // A moved start is a material change, and the newer copy's start is the one kept.
    _ = WeatherStateReducer.apply(
      F.warning(
        seq: 3, expiresMinutes: F.t0Minutes + 4896, isUpdate: true, issuedMinutes: F.t0Minutes,
        beginsMinutes: F.t0Minutes + 1800),
      to: &state, receivedAt: F.t0.addingTimeInterval(120))
    stored = try! #require(state.warnings[F.svw42])
    #expect(stored.beginsAt == Date(unixMinutes: F.t0Minutes + 1800))

    // A digest extends the expiry by two hours: the start stays where it was.
    _ = WeatherStateReducer.apply(
      F.digest(seq: 4, nowMinutes: F.t0Minutes, entries: [(F.svw42, 4896 + 120)]), to: &state,
      receivedAt: F.t0.addingTimeInterval(180))
    stored = try! #require(state.warnings[F.svw42])
    #expect(stored.warning.expiresMinutes == F.t0Minutes + 4896 + 120, "the digest extended it")
    #expect(stored.beginsAt == Date(unixMinutes: F.t0Minutes + 1800))
    // Recomputed from the wire's expiry-relative field it would now be two hours late, which is
    // why the resolved instant is the one kept.
    #expect(stored.warning.beginsMinutes == F.t0Minutes + 1920)
  }

  /// A warning in effect from issuance — every warning before revision 12 — has no start.
  @Test
  func `a warning without a start stores none`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.warning(seq: 1, issuedMinutes: F.t0Minutes - 21), to: &state, receivedAt: F.t0)
    #expect(state.warnings[F.svw42]?.beginsAt == nil)
  }

  @Test
  func `a cancel removes the identity and says why`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(F.cancel(seq: 2, reason: .upgraded), to: &state, receivedAt: F.t0)
    #expect(changes == [.warningRemoved(F.svw42, reason: .upgraded)])
    #expect(state.warnings.isEmpty)
  }

  @Test
  func `a cancel for an unknown identity is reported and harmless`() {
    var state = fresh()
    let changes = WeatherStateReducer.apply(F.cancel(seq: 1, identity: F.wsw7), to: &state, receivedAt: F.t0)
    #expect(changes == [.cancelForUnknown(F.wsw7)])
  }

  @Test
  func `expiry is judged by the phone's clock`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, expiresMinutes: F.t0Minutes + 45), to: &state, receivedAt: F.t0)
    let stored = try! #require(state.warnings[F.svw42])
    #expect(!stored.isExpired(at: F.t0.addingTimeInterval(44 * 60)))
    #expect(stored.isExpired(at: F.t0.addingTimeInterval(45 * 60)))
    #expect(state.activeWarnings(at: F.t0, severity: { _ in nil }).count == 1)
    #expect(state.activeWarnings(at: F.t0.addingTimeInterval(3600), severity: { _ in nil }).isEmpty)
  }

  @Test
  func `active warnings sort by severity then soonest expiry`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, identity: F.svw42, expiresMinutes: F.t0Minutes + 45), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.warning(seq: 2, identity: F.svw43, expiresMinutes: F.t0Minutes + 20), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.warning(seq: 3, identity: F.wsw7, expiresMinutes: F.t0Minutes + 5), to: &state, receivedAt: F.t0)
    // Pretend the winter storm (event 24) is a lower severity than the thunderstorms (event 3).
    let ordered = state.activeWarnings(at: F.t0) { event in event == 3 ? .warning : .advisory }
    #expect(ordered.map(\.identity) == [F.svw43, F.svw42, F.wsw7])
  }

  @Test
  func `pruning drops only warnings expired before the cutoff`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, identity: F.svw42, expiresMinutes: F.t0Minutes + 45), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.warning(seq: 2, identity: F.svw43, expiresMinutes: F.t0Minutes + 200), to: &state, receivedAt: F.t0)
    let pruned = WeatherStateReducer.pruneExpired(&state, expiredBefore: F.t0.addingTimeInterval(100 * 60))
    #expect(pruned == [F.svw42])
    #expect(state.warnings.keys.contains(F.svw43))
  }

  // MARK: - Digest

  @Test
  func `a digest removes what it omits, lists what the app lacks, and clears the gap flag`() {
    var state = fresh()
    // An hour before the list was built, so the list speaks for both.
    let earlier = F.t0.addingTimeInterval(-3600)
    _ = WeatherStateReducer.apply(F.warning(seq: 1, identity: F.svw42), to: &state, receivedAt: earlier)
    _ = WeatherStateReducer.apply(F.warning(seq: 5, identity: F.wsw7), to: &state, receivedAt: earlier)
    #expect(state.needsDigest)

    let changes = WeatherStateReducer.apply(
      F.digest(seq: 6, entries: [(F.svw42, 45), (F.svw43, 20)]),
      to: &state,
      receivedAt: F.t0
    )
    #expect(changes == [.digestApplied(missing: [F.svw43], removed: [F.wsw7])])
    #expect(Set(state.warnings.keys) == [F.svw42])
    #expect(state.missingFromDigest == [F.svw43])
    #expect(!state.needsDigest)
    #expect(state.digest?.digest.feedHealth == 7)
    #expect(state.digest?.receivedAt == F.t0)
  }

  @Test
  func `a digest refreshes a held warning's expiry from its absolute entry`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, expiresMinutes: F.t0Minutes + 45), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.digest(seq: 2, nowMinutes: F.t0Minutes + 10, entries: [(F.svw42, 50)]), to: &state, receivedAt: F.t0)
    #expect(state.warnings[F.svw42]?.warning.expiresMinutes == F.t0Minutes + 60)
  }

  @Test
  func `a warning that arrives after the digest clears its missing entry`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.digest(seq: 1, entries: [(F.svw43, 20)]), to: &state, receivedAt: F.t0)
    #expect(state.missingFromDigest == [F.svw43])
    _ = WeatherStateReducer.apply(F.warning(seq: 2, identity: F.svw43), to: &state, receivedAt: F.t0)
    #expect(state.missingFromDigest.isEmpty)
  }

  @Test
  func `feed staleness follows the four-hour threshold, and 255 is never received`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.digest(seq: 1, feedHealth: 60, entries: []), to: &state, receivedAt: F.t0)
    #expect(state.digest?.isFeedStale == false)
    #expect(state.digest?.feed == .recent(minutes: 240))
    _ = WeatherStateReducer.apply(F.digest(seq: 2, feedHealth: 61, entries: []), to: &state, receivedAt: F.t0)
    #expect(state.digest?.isFeedStale == true)
    #expect(state.digest?.feed == .quiet(minutes: 244))
    _ = WeatherStateReducer.apply(F.digest(seq: 3, feedHealth: 255, entries: []), to: &state, receivedAt: F.t0)
    #expect(state.digest?.isFeedStale == true)
    #expect(state.digest?.feed == .neverReceived)
  }

  @Test
  func `a list removes an omitted warning received over two minutes before it was built, not one received since`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, identity: F.svw42), to: &state, receivedAt: F.t0.addingTimeInterval(-3 * 60))
    _ = WeatherStateReducer.apply(F.warning(seq: 2, identity: F.svw43), to: &state, receivedAt: F.t0.addingTimeInterval(-60))
    let changes = WeatherStateReducer.apply(F.digest(seq: 3, entries: []), to: &state, receivedAt: F.t0)
    #expect(changes == [.digestApplied(missing: [], removed: [F.svw42])])
    #expect(Set(state.warnings.keys) == [F.svw43])
  }

  @Test
  func `a list with the alert count leaves the same state as one without it, apart from the count`() {
    func applied(_ alertsSent: UInt8?) -> (state: WeatherBotState, changes: [WeatherStateChange]) {
      var state = fresh()
      _ = WeatherStateReducer.apply(
        F.warning(seq: 1, identity: F.svw42), to: &state, receivedAt: F.t0.addingTimeInterval(-600))
      _ = WeatherStateReducer.apply(
        F.warning(seq: 3, identity: F.wsw7), to: &state, receivedAt: F.t0.addingTimeInterval(-300))
      let changes = WeatherStateReducer.apply(
        F.digest(seq: 4, entries: [(F.svw42, 60), (F.svw43, 30)], alertsSent: alertsSent),
        to: &state, receivedAt: F.t0)
      return (state, changes)
    }
    let without = applied(nil)
    var with = applied(37)
    #expect(with.changes == without.changes)
    #expect(with.state.digest?.digest.alertsSent == 37)
    #expect(without.state.digest?.digest.alertsSent == nil)

    // The count is in the content a copy is recognised by, so the last fingerprint differs too.
    #expect(with.state.recentMessages.last != without.state.recentMessages.last)
    with.state.recentMessages = without.state.recentMessages
    with.state.digest?.digest.alertsSent = nil
    // The numbering remembers the count itself.
    #expect(with.state.numbering.carriers.map(\.count) == [37])
    with.state.numbering.carriers = without.state.numbering.carriers
    with.state.numbering.isChainBroken = without.state.numbering.isChainBroken
    #expect(with.state == without.state)
  }

  @Test
  func `a full list says nothing about a warning expiring after its last entry`() {
    let earlier = F.t0.addingTimeInterval(-3600)
    let late = MeshWXWarningIdentity(event: 3, office: 35, etn: 900)
    let soon = MeshWXWarningIdentity(event: 3, office: 35, etn: 901)
    // Twenty-five heat advisories expiring 61 to 85 minutes after the list, soonest first.
    let entries = (1...MeshWXWire.maxDigestEntries).map { (MeshWXWarningIdentity(event: 14, office: 35, etn: UInt16($0)), UInt16(60 + $0)) }

    func held() -> WeatherBotState {
      var state = WeatherBotState(botID: F.botID)
      _ = WeatherStateReducer.apply(F.warning(seq: 1, identity: late, expiresMinutes: F.t0Minutes + 600), to: &state, receivedAt: earlier)
      _ = WeatherStateReducer.apply(F.warning(seq: 2, identity: soon, expiresMinutes: F.t0Minutes + 30), to: &state, receivedAt: earlier)
      return state
    }

    // 25 is a list an older bot cut; 24 is one cut under the 157-byte send limit.
    for count in [MeshWXWire.maxDigestEntries, MeshWXWire.digestMayBeCutAt] {
      var full = held()
      let listed = Array(entries.prefix(count))
      let changes = WeatherStateReducer.apply(F.digest(seq: 3, entries: listed), to: &full, receivedAt: F.t0)
      // The one expiring before the last entry would have been listed; the later one may have been cut.
      #expect(changes == [.digestApplied(missing: listed.map(\.0), removed: [soon])], "\(count) entries")
      #expect(full.warnings[late] != nil, "\(count) entries")
    }

    var short = held()
    let whole = Array(entries.prefix(MeshWXWire.digestMayBeCutAt - 1))
    _ = WeatherStateReducer.apply(F.digest(seq: 3, entries: whole), to: &short, receivedAt: F.t0)
    #expect(short.warnings.isEmpty, "a list with room to spare speaks for everything")
  }

  // MARK: - Observations and forecasts

  @Test
  func `observations merge per station and an older batch never rolls one back`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.observations(seq: 1, timestampMinutes: F.t0Minutes, stations: [(202, 88), (860, 84)]),
      to: &state, receivedAt: F.t0
    )
    // A single-station answer for KAUS from a newer batch, heard when it was made.
    var changes = WeatherStateReducer.apply(
      F.observations(seq: 2, timestampMinutes: F.t0Minutes + 30, stations: [(202, 90)]),
      to: &state, receivedAt: F.t0.addingTimeInterval(30 * 60)
    )
    #expect(changes == [.observationsStored(stations: [202])])
    #expect(state.observations[202]?.observation.tempF == 90)
    #expect(state.observations[860]?.observation.tempF == 84)

    // A cached re-send of the first batch, older than what is held for 202.
    changes = WeatherStateReducer.apply(
      F.observations(seq: 3, timestampMinutes: F.t0Minutes, stations: [(202, 88), (976, 70)]),
      to: &state, receivedAt: F.t0.addingTimeInterval(31 * 60)
    )
    #expect(changes == [.observationsStored(stations: [976])])
    #expect(state.observations[202]?.observation.tempF == 90)
    #expect(state.latestObservationMinutes == F.t0Minutes + 30)
  }

  @Test
  func `observation staleness is two hours from the batch time`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.observations(seq: 1, timestampMinutes: F.t0Minutes, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    let held = try! #require(state.observations[202])
    #expect(!held.isStale(at: F.t0.addingTimeInterval(119 * 60)))
    #expect(held.isStale(at: F.t0.addingTimeInterval(121 * 60)))
  }

  /// Spec §6.1: `ts` is the newest station's time and the rest say how far behind they are, so a
  /// reading is stored at the time its own station measured it. Everything a screen asks a
  /// reading — "as of", stale, which copy is newer — reads that one field, so all of it becomes
  /// per station at once.
  @Test
  func `each station is stored at its own report time, and the batch time stays on the row`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.observations(
        seq: 1, timestampMinutes: F.t0Minutes, stations: [(202, 88), (860, 84), (976, 70)],
        ages: [0, 20, 110]),
      to: &state, receivedAt: F.t0
    )
    #expect(state.observations[202]?.timestampMinutes == F.t0Minutes, "the newest reads the batch time")
    #expect(state.observations[860]?.timestampMinutes == F.t0Minutes - 20)
    #expect(state.observations[976]?.timestampMinutes == F.t0Minutes - 110)
    #expect(state.observations[976]?.observedAt == Date(unixMinutes: F.t0Minutes - 110))
    // The batch time is not lost with them: it is what says these three arrived in one scheduled
    // broadcast, which is what the bot's area is read from.
    #expect(state.observations.values.allSatisfy { $0.lastBatchMinutes == F.t0Minutes })
    #expect(state.latestObservationMinutes == F.t0Minutes)

    // Without the ages a batch states only its `ts`, and every station in it still reads that.
    var old = fresh()
    _ = WeatherStateReducer.apply(
      F.observations(seq: 1, timestampMinutes: F.t0Minutes, stations: [(202, 88), (860, 84)]),
      to: &old, receivedAt: F.t0
    )
    #expect(old.observations.values.allSatisfy { $0.timestampMinutes == F.t0Minutes })
    #expect(old.observations[860]?.observation.ageMinutes == nil)
  }

  /// A station two hours behind its batch is stale two hours before the batch is. Until the ages
  /// it did not look stale until two hours after a time that was never its own.
  @Test
  func `a station far behind its batch goes stale ahead of the rest of it`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.observations(
        seq: 1, timestampMinutes: F.t0Minutes, stations: [(202, 88), (860, 84)], ages: [0, 120]),
      to: &state, receivedAt: F.t0
    )
    let newest = try! #require(state.observations[202])
    let behind = try! #require(state.observations[860])
    // Two hours is the threshold, measured from each station's own reading.
    #expect(!behind.isStale(at: F.t0))
    #expect(behind.isStale(at: F.t0.addingTimeInterval(2 * 60)))
    #expect(!newest.isStale(at: F.t0.addingTimeInterval(119 * 60)))
    #expect(newest.isStale(at: F.t0.addingTimeInterval(121 * 60)))
  }

  /// Newest wins per station, and "newest" is the station's own time: a later batch whose copy of
  /// a station's report is older than the one held must not roll that row back — though the row
  /// was still named by that batch, which is what the bot's area is read from.
  @Test
  func `a newer batch carrying an older report for one station does not roll it back`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.observations(
        seq: 1, timestampMinutes: F.t0Minutes, stations: [(202, 88), (860, 84)], ages: [0, 0]),
      to: &state, receivedAt: F.t0
    )
    // The next hour: KAUS filed again, KGTU's newest METAR is now 90 minutes behind the batch —
    // older than the copy already held.
    let changes = WeatherStateReducer.apply(
      F.observations(
        seq: 2, timestampMinutes: F.t0Minutes + 60, stations: [(202, 90), (860, 70)],
        ages: [0, 90]),
      to: &state, receivedAt: F.t0.addingTimeInterval(60 * 60)
    )
    #expect(changes == [.observationsStored(stations: [202])])
    #expect(state.observations[202]?.observation.tempF == 90)
    #expect(state.observations[202]?.timestampMinutes == F.t0Minutes + 60)
    #expect(state.observations[860]?.observation.tempF == 84, "the reading held is the newer one")
    #expect(state.observations[860]?.timestampMinutes == F.t0Minutes)
    #expect(state.observations[860]?.lastBatchMinutes == F.t0Minutes + 60, "it was in that batch all the same")
  }

  @Test
  func `forecasts are keyed by point and an older issue is ignored`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.forecast(seq: 1, point: 102, issuedMinutes: F.t0Minutes), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.forecast(seq: 2, point: 0xFFFF, issuedMinutes: F.t0Minutes), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(F.forecast(seq: 3, point: 102, issuedMinutes: F.t0Minutes - 60), to: &state, receivedAt: F.t0)
    #expect(changes == [.forecastIgnoredOlder(point: 102)])
    #expect(state.forecasts[102]?.forecast.issuedMinutes == F.t0Minutes)
    #expect(state.forecasts[0xFFFF]?.forecast.isUnbundledPoint == true)
    #expect(state.forecasts.count == 2)
  }

  // MARK: - Text

  @Test
  func `text chunks assemble by group in index order and report the missing part`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.text(seq: 23, group: 23, index: 0, total: 3, text: "SEVERE "), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(F.text(seq: 25, group: 23, index: 2, total: 3, text: "indicated."), to: &state, receivedAt: F.t0)
    #expect(changes.contains(.textChunkStored(group: 23, index: 2, isComplete: false)))
    let assembly = try! #require(state.texts[23])
    #expect(assembly.missingIndexes == [1])
    #expect(assembly.orderedChunks == ["SEVERE ", nil, "indicated."])
    #expect(!assembly.isComplete)

    // The re-sent reply carries the original group byte and fills the hole.
    _ = WeatherStateReducer.apply(F.text(seq: 30, group: 23, index: 1, total: 3, text: "THUNDERSTORM "), to: &state, receivedAt: F.t0)
    let complete = try! #require(state.texts[23])
    #expect(complete.isComplete)
    #expect(complete.orderedChunks.compactMap { $0 }.joined() == "SEVERE THUNDERSTORM indicated.")
  }

  @Test
  func `a new subject under a reused group byte starts a fresh assembly`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.text(seq: 1, subject: .warningNarrative, group: 9, index: 0, total: 2, text: "old"), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.text(seq: 2, subject: .forecastDiscussion, group: 9, index: 0, total: 1, text: "new"), to: &state, receivedAt: F.t0)
    let assembly = try! #require(state.texts[9])
    #expect(assembly.subject == .forecastDiscussion)
    #expect(assembly.isComplete)
    #expect(assembly.orderedChunks == ["new"])
  }

  // MARK: - Where the data came from (spec §2.2, revision 7)

  @Test
  func `the source rides from each message's header into the record the screen reads`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, source: .goesSatellite), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 2, stations: [(202, 88)], source: .internet), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.forecast(seq: 3, source: .mixed), to: &state, receivedAt: F.t0)
    #expect(state.warnings[F.svw42]?.source == .goesSatellite)
    #expect(state.observations[202]?.source == .internet)
    #expect(state.forecasts[102]?.source == .mixed)
  }

  /// A bot older than revision 7 states nothing, and nothing is what the record holds: unstated
  /// is not a fourth source, and no screen may read it as one.
  @Test
  func `a bot that states no source leaves every record unstated`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 2, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.forecast(seq: 3), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.text(seq: 4, group: 4, index: 0, total: 1, text: "x"), to: &state, receivedAt: F.t0)
    #expect(state.warnings[F.svw42]?.source == .unstated)
    #expect(state.observations[202]?.source == .unstated)
    #expect(state.forecasts[102]?.source == .unstated)
    #expect(state.texts[4]?.source == .unstated)
    #expect(state.texts[4]?.wasCut == false)
  }

  /// A Cancel's nibble is its reason (spec §4), so nothing about it is a source — and the reason
  /// still decodes as it always did whatever the value.
  @Test
  func `a cancel whose reason fills the source bits is still only a reason`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1), to: &state, receivedAt: F.t0)
    // Reason 12 has bits 3-2 set: read as a source it would say "mixed".
    let cancel = F.cancel(seq: 2, reason: .other(12))
    #expect(cancel.header.dataSource == .unstated)
    let changes = WeatherStateReducer.apply(cancel, to: &state, receivedAt: F.t0)
    #expect(changes == [.warningRemoved(F.svw42, reason: .other(12))])
  }

  @Test
  func `an assembly takes the source from its chunks and is cut if any chunk says so`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.text(seq: 7, group: 7, index: 0, total: 3, text: "SEVERE ", wasCut: true, source: .goesSatellite),
      to: &state, receivedAt: F.t0)
    #expect(state.texts[7]?.source == .goesSatellite)
    #expect(state.texts[7]?.wasCut == true)

    // The cut mark is the reply's, not one chunk's: a later chunk without the flag — which the
    // bot never sends, but a lost-and-resent packet could look like — does not unmark it.
    _ = WeatherStateReducer.apply(
      F.text(seq: 8, group: 7, index: 1, total: 3, text: "THUNDERSTORM ", source: .goesSatellite),
      to: &state, receivedAt: F.t0)
    #expect(state.texts[7]?.wasCut == true)

    // A chunk that states nothing never erases a source already stated; one that states
    // something disagreeing is the newest word on it.
    _ = WeatherStateReducer.apply(
      F.text(seq: 9, group: 7, index: 2, total: 3, text: "indicated."), to: &state, receivedAt: F.t0)
    #expect(state.texts[7]?.source == .goesSatellite)
    _ = WeatherStateReducer.apply(
      F.text(seq: 10, group: 7, index: 2, total: 3, text: "indicated.", source: .mixed),
      to: &state, receivedAt: F.t0)
    #expect(state.texts[7]?.source == .mixed)
    #expect(state.texts[7]?.isComplete == true)
  }

  // MARK: - Other types

  @Test
  func `not-available and unknown types touch nothing but the sequence`() {
    var state = fresh()
    var changes = WeatherStateReducer.apply(F.notAvailable(seq: 1, letter: "f", reason: .unknownLocation), to: &state, receivedAt: F.t0)
    #expect(changes == [.notAvailable(MeshWXNotAvailable(requestCode: 102, reason: .unknownLocation))])

    let unknown = MeshWXMessage(header: MeshWXHeader(seq: 2, bot: F.botID, rawType: 13, flags: 0), payload: .unknown)
    changes = WeatherStateReducer.apply(unknown, to: &state, receivedAt: F.t0)
    #expect(changes == [.unknownType(rawType: 13)])
    #expect(state.lastSeq == 2)
    #expect(state.warnings.isEmpty)
  }

  // MARK: - Persistence shape

  @Test
  func `state round-trips through the file store`() async throws {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.digest(seq: 2, entries: [(F.svw42, 45), (F.svw43, 20)]), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 3, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.forecast(seq: 4), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.text(seq: 5, group: 5, index: 0, total: 1, text: "Ünïcode ✓"), to: &state, receivedAt: F.t0)

    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent("weather-\(UUID().uuidString)/state.json")
    let store = FileWeatherStateStore(url: url)
    try await store.save([F.botID: state])
    let loaded = try await store.load()
    #expect(loaded == [F.botID: state])
    try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
  }

  @Test
  func `a missing or unreadable file loads as empty`() async throws {
    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent("weather-\(UUID().uuidString)/state.json")
    let store = FileWeatherStateStore(url: url)
    #expect(try await store.load().isEmpty)
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try Data("not json".utf8).write(to: url)
    #expect(try await store.load().isEmpty)
    try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
  }
}

/// Ordering on a shared, lossy channel: late copies, a bot that restarts its counter, lists
/// drained from the radio's queue hours late, and upgrades whose replacement never arrives. Every
/// case here is a way the phone could otherwise report calm while something is active.
/// Spec §10: the bot's own statement of what it carries, which has no time of its own.
@Suite("WeatherStateReducer coverage")
struct WeatherStateReducerCoverageTests {
  private typealias F = WeatherFixture

  @Test
  func `a statement is stored with when it arrived`() {
    var state = WeatherBotState(botID: F.botID)
    let changes = WeatherStateReducer.apply(F.coverage(seq: 1), to: &state, receivedAt: F.t0)
    #expect(changes == [.coverageStored])
    #expect(state.coverage?.coverage == F.austinCoverage)
    #expect(state.coverage?.receivedAt == F.t0)
  }

  @Test
  func `the newest statement replaces the one held`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.coverage(seq: 1), to: &state, receivedAt: F.t0)

    var widened = F.austinCoverage
    widened.radiusKilometres = 200
    let changes = WeatherStateReducer.apply(
      F.coverage(seq: 2, widened), to: &state, receivedAt: F.t0.addingTimeInterval(3 * 3600))
    #expect(changes == [.coverageStored])
    #expect(state.coverage?.coverage.radiusKilometres == 200)
    #expect(state.coverage?.receivedAt == F.t0.addingTimeInterval(3 * 3600))
  }

  /// A late resend arriving behind a newer statement was sent first; the held one stands.
  @Test
  func `a statement arriving out of order leaves the newer one alone`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.coverage(seq: 40), to: &state, receivedAt: F.t0)

    var older = F.austinCoverage
    older.radiusKilometres = 80
    let changes = WeatherStateReducer.apply(
      F.coverage(seq: 20, older), to: &state, receivedAt: F.t0.addingTimeInterval(10))
    #expect(changes.contains(.outOfOrder(seq: 20)))
    #expect(changes.contains(.coverageIgnoredOlder))
    #expect(state.coverage?.coverage.radiusKilometres == 120)
  }

  /// The same bytes twice — the bot's resend of an unechoed packet — change nothing.
  @Test
  func `a copy of a statement is a duplicate`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.coverage(seq: 1), to: &state, receivedAt: F.t0)
    let before = state
    let changes = WeatherStateReducer.apply(
      F.coverage(seq: 1), to: &state, receivedAt: F.t0.addingTimeInterval(9))
    #expect(changes == [.duplicate(seq: 1)])
    #expect(state == before)
  }
}

@Suite("WeatherStateReducer ordering")
struct WeatherStateReducerOrderingTests {
  private typealias F = WeatherFixture

  private func minutes(_ value: Double) -> TimeInterval { value * 60 }

  private func warning(
    seq: UInt8, identity: MeshWXWarningIdentity, areas: [MeshWXAreaRun], polygon: [MeshWXCoordinate]? = nil
  ) -> MeshWXMessage {
    MeshWXMessage(
      header: F.header(seq: seq, type: .warning),
      payload: .warning(MeshWXWarning(
        identity: identity, expiresMinutes: F.t0Minutes + 120, polygon: polygon, areas: areas)))
  }

  @Test
  func `an empty list built before a new warning arrived does not remove it, however late it comes`() {
    var state = WeatherBotState(botID: F.botID)
    // 23:00 list, empty. 23:02 tornado warning. 23:04 a copy of the 23:00 list arrives late.
    _ = WeatherStateReducer.apply(F.digest(seq: 1, nowMinutes: F.t0Minutes, entries: []), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.warning(seq: 2, identity: F.svw43), to: &state, receivedAt: F.t0.addingTimeInterval(minutes(2)))
    let changes = WeatherStateReducer.apply(
      F.digest(seq: 3, nowMinutes: F.t0Minutes, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(minutes(4)))
    #expect(changes == [.digestApplied(missing: [], removed: [])])
    #expect(state.warnings[F.svw43] != nil)
  }

  @Test
  func `a list built before the one held changes nothing`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 1, identity: F.svw42), to: &state, receivedAt: F.t0.addingTimeInterval(-minutes(60)))
    _ = WeatherStateReducer.apply(F.digest(seq: 2, nowMinutes: F.t0Minutes, entries: [(F.svw42, 45)]), to: &state, receivedAt: F.t0)
    // An eight-hour-old list drained late from the radio's queue.
    let changes = WeatherStateReducer.apply(
      F.digest(seq: 3, nowMinutes: F.t0Minutes - 480, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(60))
    #expect(changes == [.digestIgnoredOlder(builtMinutes: F.t0Minutes - 480)])
    #expect(state.warnings[F.svw42] != nil)
    #expect(state.digest?.digest.nowMinutes == F.t0Minutes)
  }

  @Test
  func `a list may extend but not shorten a warning that arrived after it was built`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 1, expiresMinutes: F.t0Minutes + 90), to: &state, receivedAt: F.t0)
    // Built three minutes before that warning arrived, with an earlier expiry.
    _ = WeatherStateReducer.apply(
      F.digest(seq: 2, nowMinutes: F.t0Minutes - 3, entries: [(F.svw42, 30)]), to: &state, receivedAt: F.t0.addingTimeInterval(60))
    #expect(state.warnings[F.svw42]?.warning.expiresMinutes == F.t0Minutes + 90)
  }

  @Test
  func `a list built within two minutes of a gap does not clear it, one built later does`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 1, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    // seq 2 is lost; seq 3 reveals the gap at t0.
    _ = WeatherStateReducer.apply(F.observations(seq: 3, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.digest(seq: 4, nowMinutes: F.t0Minutes + 1, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(60))
    #expect(state.needsDigest, "a minute after the gap, the two clocks could still disagree about the order")
    _ = WeatherStateReducer.apply(F.digest(seq: 5, nowMinutes: F.t0Minutes + 3, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(180))
    #expect(!state.needsDigest)
  }

  @Test
  func `a gap seen after the list was built survives a late copy of it`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.digest(seq: 1, nowMinutes: F.t0Minutes, entries: []), to: &state, receivedAt: F.t0)
    // seq 2 is lost; seq 3 reveals the gap three minutes later.
    _ = WeatherStateReducer.apply(F.observations(seq: 3, stations: [(202, 88)]), to: &state, receivedAt: F.t0.addingTimeInterval(minutes(3)))
    #expect(state.needsDigest)
    _ = WeatherStateReducer.apply(F.digest(seq: 4, nowMinutes: F.t0Minutes, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(minutes(4)))
    #expect(state.needsDigest, "the re-sent list was built before the gap and cannot vouch for it")
    // A list built well after the gap clears it.
    _ = WeatherStateReducer.apply(F.digest(seq: 5, nowMinutes: F.t0Minutes + 180, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(minutes(180)))
    #expect(!state.needsDigest)
  }

  @Test
  func `an upgrade leaves a marker until an overlapping replacement arrives`() {
    var state = WeatherBotState(botID: F.botID)
    let travis = [MeshWXAreaRun(stateIndex: 42, isCounty: true, start: 453, run: 1)]
    _ = WeatherStateReducer.apply(warning(seq: 1, identity: F.svw42, areas: travis), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.cancel(seq: 2, identity: F.svw42, reason: .upgraded), to: &state, receivedAt: F.t0)
    #expect(state.warnings.isEmpty)
    #expect(state.pendingUpgrades[F.svw42] != nil)

    let tornado = MeshWXWarningIdentity(event: 1, office: 35, etn: 9)
    _ = WeatherStateReducer.apply(warning(seq: 3, identity: tornado, areas: travis), to: &state, receivedAt: F.t0)
    #expect(state.pendingUpgrades.isEmpty)
  }

  @Test
  func `a warning elsewhere from the same office does not clear an upgrade marker`() {
    var state = WeatherBotState(botID: F.botID)
    let travis = [MeshWXAreaRun(stateIndex: 42, isCounty: true, start: 453, run: 1)]
    let llano = [MeshWXAreaRun(stateIndex: 42, isCounty: true, start: 299, run: 1)]
    _ = WeatherStateReducer.apply(warning(seq: 1, identity: F.svw42, areas: travis), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.cancel(seq: 2, identity: F.svw42, reason: .upgraded), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(warning(seq: 3, identity: F.svw43, areas: llano), to: &state, receivedAt: F.t0)
    #expect(state.pendingUpgrades[F.svw42] != nil)
  }

  @Test
  func `a cancel that is not an upgrade leaves no marker`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 1), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.cancel(seq: 2, reason: .cancelled), to: &state, receivedAt: F.t0)
    #expect(state.pendingUpgrades.isEmpty)
  }

  @Test
  func `a late copy of a recent message is a duplicate, not a gap`() {
    var state = WeatherBotState(botID: F.botID)
    for seq: UInt8 in 5...7 {
      _ = WeatherStateReducer.apply(F.observations(seq: seq, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    }
    let changes = WeatherStateReducer.apply(F.observations(seq: 6, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    #expect(changes == [.duplicate(seq: 6)])
    #expect(state.lastSeq == 7)
    #expect(!state.needsDigest)
  }

  @Test
  func `a late warning for an identity held from a newer message is not applied, and asks for a list`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 98, windMph: 70), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 100, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(F.warning(seq: 97, windMph: 60), to: &state, receivedAt: F.t0)
    #expect(changes == [.outOfOrder(seq: 97)])
    #expect(state.warnings[F.svw42]?.warning.windMph == 70)
    #expect(state.needsDigest)
    #expect(state.lastSeq == 100)
  }

  @Test
  func `the bot's late resend of an update replaces the older copy it updates`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 95, windMph: 60), to: &state, receivedAt: F.t0)
    // 96, the update, is missed; 97 arrives; 96's resend follows nine seconds later.
    _ = WeatherStateReducer.apply(F.observations(seq: 97, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(
      F.warning(seq: 96, windMph: 70), to: &state, receivedAt: F.t0.addingTimeInterval(9))
    #expect(changes == [.outOfOrder(seq: 96), .warningStored(F.svw42, replacedExisting: true)])
    #expect(state.warnings[F.svw42]?.warning.windMph == 70)
    #expect(state.warnings[F.svw42]?.seq == 96)
    #expect(state.lastSeq == 97)
  }

  @Test
  func `out of order across the wrap from 255 to 0 is still out of order, not a restart`() {
    var state = WeatherBotState(botID: F.botID)
    for seq: UInt8 in [255, 0, 1] {
      _ = WeatherStateReducer.apply(F.observations(seq: seq, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    }
    let changes = WeatherStateReducer.apply(F.warning(seq: 254, identity: F.svw43), to: &state, receivedAt: F.t0)
    #expect(changes == [.outOfOrder(seq: 254), .warningStored(F.svw43, replacedExisting: false)])
    #expect(state.lastSeq == 1)
  }

  @Test
  func `a late warning for an identity not held is stored, since it is the only copy`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 100, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(F.warning(seq: 96, identity: F.svw43), to: &state, receivedAt: F.t0)
    #expect(changes == [.outOfOrder(seq: 96), .warningStored(F.svw43, replacedExisting: false)])
    #expect(state.lastSeq == 100)
  }

  @Test
  func `a late warning for an identity cancelled in the last hour is not brought back`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.cancel(seq: 100, identity: F.svw42), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(F.warning(seq: 98, identity: F.svw42), to: &state, receivedAt: F.t0.addingTimeInterval(10))
    #expect(changes == [.outOfOrder(seq: 98)])
    #expect(state.warnings.isEmpty)
    #expect(state.recentCancels[F.svw42] == F.t0)

    _ = WeatherStateReducer.apply(F.observations(seq: 101, stations: [(202, 88)]), to: &state, receivedAt: F.t0.addingTimeInterval(61 * 60))
    #expect(state.recentCancels.isEmpty, "remembered for an hour")
  }

  @Test
  func `a late cancel still ends its warning`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 10), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 12, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(F.cancel(seq: 11), to: &state, receivedAt: F.t0)
    #expect(changes == [.outOfOrder(seq: 11), .warningRemoved(F.svw42, reason: .expiredEarly)])
    #expect(state.warnings.isEmpty)
  }

  @Test
  func `a late upgrade cancel leaves no marker when its replacement is already held`() {
    var state = WeatherBotState(botID: F.botID)
    let travis = [MeshWXAreaRun(stateIndex: 42, isCounty: true, start: 453, run: 1)]
    let tornado = MeshWXWarningIdentity(event: 1, office: 35, etn: 9)
    _ = WeatherStateReducer.apply(warning(seq: 10, identity: F.svw42, areas: travis), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(warning(seq: 12, identity: tornado, areas: travis), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.cancel(seq: 11, identity: F.svw42, reason: .upgraded), to: &state, receivedAt: F.t0)
    #expect(Set(state.warnings.keys) == [tornado])
    #expect(state.pendingUpgrades.isEmpty)
  }

  @Test
  func `a late list goes through the build-time check like any other`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.digest(seq: 10, entries: []), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 12, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    #expect(WeatherStateReducer.apply(F.digest(seq: 11, nowMinutes: F.t0Minutes - 30, entries: []), to: &state, receivedAt: F.t0)
      == [.outOfOrder(seq: 11), .digestIgnoredOlder(builtMinutes: F.t0Minutes - 30)])
    #expect(WeatherStateReducer.apply(F.digest(seq: 9, nowMinutes: F.t0Minutes + 5, entries: [(F.svw43, 30)]), to: &state, receivedAt: F.t0)
      == [.outOfOrder(seq: 9), .digestApplied(missing: [F.svw43], removed: [])])
  }

  @Test
  func `a seq far behind is a restart: a new stream, applied normally, and a gap`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 100, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(F.warning(seq: 50), to: &state, receivedAt: F.t0.addingTimeInterval(60))
    #expect(changes == [.sequenceRestart(last: 100, received: 50), .warningStored(F.svw42, replacedExisting: false)])
    #expect(state.lastSeq == 50)
    #expect(state.needsDigest)
    #expect(state.recentMessages.map(\.seq) == [50])
    // The new stream goes on from there without another gap.
    #expect(WeatherStateReducer.apply(F.observations(seq: 51, stations: [(202, 88)]), to: &state, receivedAt: F.t0.addingTimeInterval(62))
      == [.observationsStored(stations: [202])])
  }

  @Test
  func `reordering reaches 32 places back, and 33 is a restart`() {
    func after100(_ seq: UInt8) -> WeatherStateChange? {
      var state = WeatherBotState(botID: F.botID)
      _ = WeatherStateReducer.apply(F.observations(seq: 100, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
      return WeatherStateReducer.apply(F.observations(seq: seq, timestampMinutes: F.t0Minutes - 1, stations: [(860, 80)]), to: &state, receivedAt: F.t0).first
    }
    #expect(after100(99) == .outOfOrder(seq: 99))
    #expect(after100(68) == .outOfOrder(seq: 68))
    #expect(after100(67) == .sequenceRestart(last: 100, received: 67))
  }

  @Test
  func `a new message under the newest seq after a restart is not taken for a copy`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 40), to: &state, receivedAt: F.t0)
    // The bot restarts and its counter lands on 40 again.
    let changes = WeatherStateReducer.apply(F.cancel(seq: 40), to: &state, receivedAt: F.t0.addingTimeInterval(120))
    #expect(changes == [.sequenceRestart(last: 40, received: 40), .warningRemoved(F.svw42, reason: .expiredEarly)])
    #expect(state.warnings.isEmpty)
    // The bot's resend of that cancel is a copy.
    #expect(WeatherStateReducer.apply(F.cancel(seq: 40), to: &state, receivedAt: F.t0.addingTimeInterval(129)) == [.duplicate(seq: 40)])
  }

  @Test
  func `after six hours of silence a repeated seq is new, and the silence is a gap`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 10, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(
      F.observations(seq: 10, timestampMinutes: F.t0Minutes + 420, stations: [(202, 80)]),
      to: &state, receivedAt: F.t0.addingTimeInterval(minutes(420)))
    #expect(changes.first == .sequenceGap(expected: 11, received: 10))
    #expect(state.observations[202]?.observation.tempF == 80)
    #expect(state.needsDigest)
  }

  @Test
  func `a list's age is its build time, not its arrival`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.digest(seq: 1, nowMinutes: F.t0Minutes - 480, entries: []), to: &state, receivedAt: F.t0)
    #expect(state.digest?.builtAt == Date(unixMinutes: F.t0Minutes - 480))
    #expect(state.digest?.receivedAt == F.t0)
  }

  @Test
  func `observations remember how many stations their batch carried`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 1, stations: [(202, 88), (860, 84)]), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 2, timestampMinutes: F.t0Minutes + 5, stations: [(976, 80)]), to: &state, receivedAt: F.t0)
    #expect(state.observations[202]?.batchSize == 2)
    #expect(state.observations[976]?.batchSize == 1)
  }

  /// A single-station answer is somebody's `>o KAUS`, broadcast to everyone. The newer reading is
  /// the one to show, but it says nothing about the bot's area, so it must not wipe out the record
  /// that a scheduled batch named the station (docs/MESHWX_UI.md §6).
  @Test
  func `a single-station answer replaces the reading but not the batch it was in`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 1, stations: [(202, 88), (860, 84)]), to: &state, receivedAt: F.t0)
    #expect(state.observations[202]?.lastBatchMinutes == F.t0Minutes)

    _ = WeatherStateReducer.apply(
      F.observations(seq: 2, timestampMinutes: F.t0Minutes + 5, stations: [(202, 90)]), to: &state, receivedAt: F.t0)
    #expect(state.observations[202]?.observation.tempF == 90, "the newer reading is what is shown")
    #expect(state.observations[202]?.batchSize == 1, "and it came in a batch of one")
    #expect(state.observations[202]?.lastBatchMinutes == F.t0Minutes, "it was in the scheduled batch, and still is")

    // A station nothing but a single answer has ever named has no batch behind it.
    _ = WeatherStateReducer.apply(
      F.observations(seq: 3, timestampMinutes: F.t0Minutes + 6, stations: [(976, 70)]), to: &state, receivedAt: F.t0)
    #expect(state.observations[976]?.lastBatchMinutes == nil)

    // A scheduled batch drained late, older than the single answer, is still evidence.
    _ = WeatherStateReducer.apply(
      F.observations(seq: 4, timestampMinutes: F.t0Minutes + 2, stations: [(976, 71), (860, 85)]), to: &state, receivedAt: F.t0)
    #expect(state.observations[976]?.observation.tempF == 70, "the newer single reading stands")
    #expect(state.observations[976]?.lastBatchMinutes == F.t0Minutes + 2)
  }

  /// A state file written before the batch was recorded separately: a reading that came in a batch
  /// is its own evidence, which is exactly what `batchSize` alone used to say.
  @Test
  func `a reading from a file without the batch record keeps its batch`() throws {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 1, stations: [(202, 88), (860, 84)]), to: &state, receivedAt: F.t0)
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    var json = try #require(try JSONSerialization.jsonObject(with: encoder.encode(state)) as? [String: Any])
    var pairs = try #require(json["observations"] as? [Any])
    for index in stride(from: 1, to: pairs.count, by: 2) {
      if var record = pairs[index] as? [String: Any] {
        record.removeValue(forKey: "lastBatchMinutes")
        pairs[index] = record
      }
    }
    json["observations"] = pairs

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970
    let legacy = try decoder.decode(WeatherBotState.self, from: JSONSerialization.data(withJSONObject: json))
    #expect(legacy.observations[202]?.lastBatchMinutes == F.t0Minutes)
    #expect(legacy.observations[202]?.batchSize == 2)
  }

  @Test
  func `a state file written before the new fields still loads`() async throws {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 1, source: .internet), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 2, stations: [(202, 88)], source: .internet), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.forecast(seq: 3, source: .internet), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.text(seq: 4, group: 4, index: 0, total: 1, text: "x", wasCut: true, source: .internet),
      to: &state, receivedAt: F.t0)

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    var json = try #require(try JSONSerialization.jsonObject(with: encoder.encode(state)) as? [String: Any])
    for key in ["numbering", "recentMessages", "gapDetectedAt", "pendingUpgrades", "recentCancels"] { json.removeValue(forKey: key) }
    // Before fingerprints the window was bare seq values.
    json["recentSeqs"] = [3, 4]
    func strip(_ collection: String, _ field: String) {
      guard var pairs = json[collection] as? [Any] else { return }
      for index in stride(from: 1, to: pairs.count, by: 2) {
        if var record = pairs[index] as? [String: Any] {
          record.removeValue(forKey: field)
          pairs[index] = record
        }
      }
      json[collection] = pairs
    }
    strip("observations", "batchSize")
    strip("forecasts", "requestedHere")
    strip("texts", "request")
    // Revision 7 (spec §2.2, §8): a file from Rafael's phone written before the app could read
    // either of these decodes as "the radio didn't say", not as a failure to load the file.
    for collection in ["warnings", "observations", "forecasts", "texts"] {
      strip(collection, "source")
    }
    strip("texts", "wasCut")

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970
    let legacy = try decoder.decode(WeatherBotState.self, from: JSONSerialization.data(withJSONObject: json))
    #expect(legacy.warnings.count == 1)
    #expect(legacy.recentMessages == [WeatherSeenMessage(seq: 3, fingerprint: nil), WeatherSeenMessage(seq: 4, fingerprint: nil)])
    #expect(legacy.recentCancels.isEmpty)
    #expect(legacy.observations[202]?.batchSize == 1)
    #expect(legacy.forecasts[102]?.requestedHere == false)
    #expect(legacy.texts[4]?.request == nil)
    #expect(legacy.warnings[F.svw42]?.source == .unstated)
    #expect(legacy.observations[202]?.source == .unstated)
    #expect(legacy.forecasts[102]?.source == .unstated)
    #expect(legacy.texts[4]?.source == .unstated)
    #expect(legacy.texts[4]?.wasCut == false)

    // An entry without a fingerprint matches on seq alone, as it did.
    var reloaded = legacy
    #expect(WeatherStateReducer.apply(F.observations(seq: 4, stations: [(202, 70)]), to: &reloaded, receivedAt: F.t0) == [.duplicate(seq: 4)])
  }
}

/// Texts and forecasts get the treatment readings have always had: an age and a ceiling, so the
/// answers the channel carries to everybody else cannot pile up for ever. What a screen would
/// still show survives both rules, however old it is (docs/MESHWX_UI.md §12).
@Suite("Weather retention")
struct WeatherRetentionTests {
  private typealias F = WeatherFixture

  private let cutoff = WeatherFixture.t0.addingTimeInterval(-48 * 3600)

  private func reply(
    group: UInt8,
    subject: MeshWXTextSubject = .hazardousOutlook,
    request: WeatherRequest? = nil,
    hoursAgo: Double
  ) -> WeatherTextAssembly {
    let at = F.t0.addingTimeInterval(-hoursAgo * 3600)
    return WeatherTextAssembly(
      subject: subject, group: group, total: 1, chunks: [0: "text"],
      firstReceivedAt: at, lastReceivedAt: at, request: request)
  }

  private func state(texts: [WeatherTextAssembly]) -> WeatherBotState {
    var state = WeatherBotState(botID: F.botID)
    for text in texts { state.texts[text.group] = text }
    return state
  }

  private func forecast(point: UInt16, hoursAgo: Double, requestedHere: Bool = false) -> WeatherStoredForecast {
    WeatherStoredForecast(
      forecast: MeshWXForecast(
        pointIndex: point, issuedMinutes: F.t0Minutes - UInt32(hoursAgo * 60), firstPeriod: 0, periods: []),
      receivedAt: F.t0.addingTimeInterval(-hoursAgo * 3600),
      requestedHere: requestedHere)
  }

  private func state(forecasts: [WeatherStoredForecast]) -> WeatherBotState {
    var state = WeatherBotState(botID: F.botID)
    for forecast in forecasts { state.forecasts[forecast.forecast.pointIndex] = forecast }
    return state
  }

  // MARK: - Texts

  @Test
  func `a reply the channel carried two days ago goes`() {
    var state = state(texts: [
      reply(group: 1, subject: .stormReports, hoursAgo: 49),
      reply(group: 2, subject: .stormReports, hoursAgo: 1)
    ])
    WeatherStateReducer.pruneTexts(&state, receivedBefore: cutoff, limit: 24)
    #expect(state.texts.keys.sorted() == [2])
  }

  /// The product screen shows the newest reply on its subject, whoever asked for it: dropping it
  /// on age would empty a screen that has something to show.
  @Test
  func `the newest reply on a subject stays however old it is`() {
    var state = state(texts: [reply(group: 1, subject: .stormReports, hoursAgo: 200)])
    WeatherStateReducer.pruneTexts(&state, receivedBefore: cutoff, limit: 24)
    #expect(state.texts.keys.sorted() == [1])
  }

  /// A screen shows this phone's own reply first and falls back to the overheard one, so both
  /// survive — and nothing older than either does.
  @Test
  func `this phone's own reply and the newest overheard one both stay`() {
    var state = state(texts: [
      reply(group: 1, subject: .stormReports, request: .stormReports(state: "TX"), hoursAgo: 60),
      reply(group: 2, subject: .stormReports, hoursAgo: 55),
      reply(group: 3, subject: .stormReports, hoursAgo: 70)
    ])
    WeatherStateReducer.pruneTexts(&state, receivedBefore: cutoff, limit: 24)
    #expect(state.texts.keys.sorted() == [1, 2])
  }

  @Test
  func `the ceiling keeps the newest and never drops what is shown`() {
    var state = state(texts: (0..<30).map { reply(group: UInt8($0), subject: .general, hoursAgo: Double($0)) })
    WeatherStateReducer.pruneTexts(&state, receivedBefore: cutoff, limit: 5)
    #expect(state.texts.count == 5)
    #expect(state.texts.keys.sorted() == [0, 1, 2, 3, 4])
  }

  // MARK: - Forecasts

  @Test
  func `a forecast the channel carried two days ago goes`() {
    var state = state(forecasts: [forecast(point: 500, hoursAgo: 49), forecast(point: 501, hoursAgo: 2)])
    WeatherStateReducer.pruneForecasts(&state, receivedBefore: cutoff, limit: 24)
    #expect(state.forecasts.keys.sorted() == [501])
  }

  /// The place's own forecast is what the Forecast card is showing; its age is said on the card,
  /// and forgetting it would empty the card instead.
  @Test
  func `the forecast this phone asked for stays however old it is`() {
    var state = state(forecasts: [forecast(point: 103, hoursAgo: 200, requestedHere: true)])
    WeatherStateReducer.pruneForecasts(&state, receivedBefore: cutoff, limit: 24)
    #expect(state.forecasts.keys.sorted() == [103])
  }

  @Test
  func `under the ceiling this phone's own forecasts outlast the ones it overheard`() {
    var state = state(forecasts:
      (0..<10).map { forecast(point: UInt16(600 + $0), hoursAgo: Double($0)) }
        + [forecast(point: 103, hoursAgo: 20, requestedHere: true), forecast(point: 104, hoursAgo: 30, requestedHere: true)])
    WeatherStateReducer.pruneForecasts(&state, receivedBefore: cutoff, limit: 3)
    #expect(state.forecasts.keys.sorted() == [103, 104, 600])
  }
}

/// Spec §12: the area sweep — packets assembled by `group` the way Text chunks are, and two
/// sweeps of the same ground never merged, because they are two pictures of it. Revision 10's
/// several-sweeps-at-once rules are in `WeatherStateReducerScopedSweepTests` below.
@Suite("WeatherStateReducer area sweep")
struct WeatherStateReducerAreaSweepTests {
  private typealias F = WeatherFixture

  private func fresh() -> WeatherBotState { WeatherBotState(botID: F.botID) }

  @Test
  func `a packet is stored with the sweep's own build time and the arrival time`() {
    var state = fresh()
    let changes = WeatherStateReducer.apply(
      F.areaSweep(seq: 1, group: 1, index: 0, total: 3, entries: [F.texasSweepEntry]),
      to: &state, receivedAt: F.t0)
    #expect(changes == [.areaSweepStored(group: 1, index: 0, isComplete: false)])

    let sweep = state.newestAreaSweep
    #expect(sweep?.builtMinutes == F.t0Minutes)
    #expect(sweep?.builtAt == Date(unixMinutes: F.t0Minutes))
    #expect(sweep?.group == 1)
    #expect(sweep?.total == 3)
    #expect(sweep?.firstReceivedAt == F.t0)
    #expect(sweep?.lastReceivedAt == F.t0)
    #expect(sweep?.entries == [F.texasSweepEntry])
    #expect(sweep?.isComplete == false)
    #expect(sweep?.missingIndexes == [1, 2])
    #expect(sweep?.receivedPacketCount == 1)
  }

  @Test
  func `packets of one group assemble in index order and complete the sweep`() {
    var state = fresh()
    // Out of order, the way the air delivers them: the last packet arrives before the first.
    for (arrival, index, entry) in [
      (0.0, UInt8(2), F.oklahomaSweepEntry), (2.0, UInt8(0), F.texasSweepEntry)
    ] {
      _ = WeatherStateReducer.apply(
        F.areaSweep(seq: 1 + index, group: 1, index: index, total: 3, entries: [entry]),
        to: &state, receivedAt: F.t0.addingTimeInterval(arrival))
    }
    #expect(state.newestAreaSweep?.isComplete == false)
    #expect(state.newestAreaSweep?.missingIndexes == [1])

    let middle = MeshWXAreaSweep.Entry(event: 9, stateIndex: 5, isCounty: false, start: 20, run: 2)
    let changes = WeatherStateReducer.apply(
      F.areaSweep(seq: 4, group: 1, index: 1, total: 3, entries: [middle]),
      to: &state, receivedAt: F.t0.addingTimeInterval(9))
    #expect(changes == [.areaSweepStored(group: 1, index: 1, isComplete: true)])
    #expect(state.newestAreaSweep?.isComplete == true)
    // Packet order, not arrival order: the bot sends most severe first and the map lays its
    // tints down in that order.
    #expect(state.newestAreaSweep?.entries == [F.texasSweepEntry, middle, F.oklahomaSweepEntry])
    #expect(state.newestAreaSweep?.lastReceivedAt == F.t0.addingTimeInterval(9))
    #expect(
      state.newestAreaSweep?.firstReceivedAt == F.t0,
      "the first packet to *arrive* set this, whatever its index was")
  }

  @Test
  func `a newer build replaces the held sweep outright rather than merging into it`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 1, group: 1, index: 0, total: 2, entries: [F.texasSweepEntry]),
      to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 2, group: 1, index: 1, total: 2, entries: [F.oklahomaSweepEntry]),
      to: &state, receivedAt: F.t0)
    #expect(state.newestAreaSweep?.isComplete == true)

    // An hour later the bot builds a fresh one. Merging its first packet into the old assembly
    // would draw this hour's Texas beside last hour's Oklahoma.
    let later = MeshWXAreaSweep.Entry(event: 1, stateIndex: 42, isCounty: true, start: 453, run: 1)
    let changes = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 3, builtMinutes: F.t0Minutes + 60, group: 3, index: 0, total: 2, entries: [later]),
      to: &state, receivedAt: F.t0.addingTimeInterval(3600))
    #expect(changes == [.areaSweepStored(group: 3, index: 0, isComplete: false)])
    #expect(state.newestAreaSweep?.builtMinutes == F.t0Minutes + 60)
    #expect(state.newestAreaSweep?.group == 3)
    #expect(state.newestAreaSweep?.entries == [later], "nothing of the old sweep survives")
    #expect(state.newestAreaSweep?.missingIndexes == [1])
    #expect(state.newestAreaSweep?.firstReceivedAt == F.t0.addingTimeInterval(3600))
  }

  @Test
  func `a sweep built before the one held changes nothing`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 1, builtMinutes: F.t0Minutes, group: 1, index: 0, total: 1,
        entries: [F.texasSweepEntry]),
      to: &state, receivedAt: F.t0)
    let before = state

    // Drained from the radio's queue at connect, an hour after it was built.
    let changes = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 200, builtMinutes: F.t0Minutes - 60, group: 200, index: 0, total: 1,
        entries: [F.oklahomaSweepEntry]),
      to: &state, receivedAt: F.t0.addingTimeInterval(60))
    #expect(changes.last == .areaSweepIgnoredOlder(builtMinutes: F.t0Minutes - 60))
    #expect(state.newestAreaSweep == before.newestAreaSweep)
  }

  @Test
  func `the same build under a new group is a fresh transmission and starts over`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 1, group: 1, index: 0, total: 2, entries: [F.texasSweepEntry]),
      to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 9, group: 9, index: 1, total: 2, entries: [F.oklahomaSweepEntry]),
      to: &state, receivedAt: F.t0.addingTimeInterval(30))
    #expect(state.newestAreaSweep?.group == 9)
    #expect(state.newestAreaSweep?.entries == [F.oklahomaSweepEntry])
    #expect(state.newestAreaSweep?.missingIndexes == [0])
  }

  /// Both flags are set on every packet of a sweep, so one packet saying so is the sweep saying
  /// so — which is what makes the mark survive the packet that never arrived.
  @Test
  func `the cut mark and the advisory scope survive a missing packet`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 1, group: 1, index: 0, total: 3, entries: [F.texasSweepEntry], wasCut: true,
        includesAdvisories: true, source: .goesSatellite),
      to: &state, receivedAt: F.t0)
    // Packet 1 never arrives; packet 2 is from an older bot that states no source.
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 3, group: 1, index: 2, total: 3, entries: [F.oklahomaSweepEntry], wasCut: true,
        includesAdvisories: true),
      to: &state, receivedAt: F.t0.addingTimeInterval(4))
    #expect(state.newestAreaSweep?.wasCut == true)
    #expect(state.newestAreaSweep?.includesAdvisories == true)
    #expect(state.newestAreaSweep?.isComplete == false)
    #expect(state.newestAreaSweep?.source == .goesSatellite, "a silent packet never erases a stated source")
  }

  @Test
  func `a sweep round-trips through the file store`() async throws {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 1, group: 1, index: 0, total: 2, entries: [F.texasSweepEntry, F.oklahomaSweepEntry],
        wasCut: true, includesAdvisories: true, source: .internet),
      to: &state, receivedAt: F.t0)

    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent("weather-\(UUID().uuidString)/state.json")
    let store = FileWeatherStateStore(url: url)
    try await store.save([F.botID: state])
    #expect(try await store.load() == [F.botID: state])
    try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
  }

  /// A state file written before the app could read a sweep still loads: absent decodes as "no
  /// sweep", which is exactly right — nobody had asked for one.
  @Test
  func `a state file without the sweep field still decodes`() throws {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 1), to: &state, receivedAt: F.t0)

    let encoder = JSONEncoder()
    var object = try #require(
      try JSONSerialization.jsonObject(with: encoder.encode(state)) as? [String: Any])
    #expect(object["areaSweep"] == nil, "a state with no sweep writes no key at all")
    object.removeValue(forKey: "areaSweeps")
    let older = try JSONSerialization.data(withJSONObject: object)

    let loaded = try JSONDecoder().decode(WeatherBotState.self, from: older)
    #expect(loaded.areaSweeps.isEmpty)
    #expect(loaded.warnings.count == 1, "everything else in the file is unchanged")
  }
}

/// Spec §12.3 and §14.5: scoped sweeps, several held at once, and the `>part` resend
/// that fills a hole in one of them.
@Suite("WeatherStateReducer scoped sweeps")
struct WeatherStateReducerScopedSweepTests {
  private typealias F = WeatherFixture

  private func fresh() -> WeatherBotState { WeatherBotState(botID: F.botID) }

  /// A national sweep is not scoped and covers every state: `scope` is `[]`, never nil, so a
  /// screen can tell "the country" from "scoped, and which states is not known yet".
  @Test
  func `a national sweep has an empty scope and covers every state`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 1, group: 1, index: 0, total: 1, entries: [F.texasSweepEntry]),
      to: &state, receivedAt: F.t0)
    let sweep = try? #require(state.newestAreaSweep)
    #expect(sweep?.isScoped == false)
    #expect(sweep?.isNational == true)
    #expect(sweep?.scope == [])
    #expect(sweep?.covers(stateIndex: F.montanaState) == true)
  }

  @Test
  func `a scoped sweep carries the states its packet zero named`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 1, group: 4, index: 0, total: 2, entries: [F.texasSweepEntry],
        scope: [F.texasState, F.oklahomaState]),
      to: &state, receivedAt: F.t0)
    let sweep = try? #require(state.newestAreaSweep)
    #expect(sweep?.isScoped == true)
    #expect(sweep?.isNational == false)
    #expect(sweep?.scope == [F.texasState, F.oklahomaState])
    #expect(sweep?.covers(stateIndex: F.texasState) == true)
    #expect(sweep?.covers(stateIndex: F.montanaState) == false)
    // The scope entries are not areas under an alert and never reach the entry list.
    #expect(sweep?.entries == [F.texasSweepEntry])
  }

  /// The case `total` bit 7 exists for. Packet 1 says the sweep is scoped without saying what to,
  /// and a phone in that position must not read it as the country — an unshaded state is unknown,
  /// not clear. When packet 0 turns up the scope is known for good.
  @Test
  func `a scoped sweep whose packet zero is missing knows it is scoped and not which states`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 1, group: 4, index: 1, total: 2, entries: [F.oklahomaSweepEntry], isScoped: true),
      to: &state, receivedAt: F.t0)
    #expect(state.newestAreaSweep?.isScoped == true)
    #expect(state.newestAreaSweep?.scope == nil, "scoped, and what to is not known")
    #expect(state.newestAreaSweep?.covers(stateIndex: F.oklahomaState) == false,
            "it speaks for no state until its scope arrives")

    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 2, group: 4, index: 0, total: 2, entries: [F.texasSweepEntry],
        scope: [F.texasState, F.oklahomaState]),
      to: &state, receivedAt: F.t0.addingTimeInterval(2))
    #expect(state.newestAreaSweep?.scope == [F.texasState, F.oklahomaState])
    #expect(state.newestAreaSweep?.isComplete == true)
    // A later packet that names no states never erases the scope already known.
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 3, group: 4, index: 1, total: 2, entries: [F.oklahomaSweepEntry], isScoped: true),
      to: &state, receivedAt: F.t0.addingTimeInterval(4))
    #expect(state.newestAreaSweep?.scope == [F.texasState, F.oklahomaState])
  }

  // MARK: - Retention

  /// A national sweep is the newest word on every state, so nothing older can add one.
  @Test
  func `a national sweep drops every sweep older than it`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 1, group: 1, index: 0, total: 1, entries: [F.texasSweepEntry], scope: [F.texasState]),
      to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 2, builtMinutes: F.t0Minutes + 5, group: 2, index: 0, total: 1,
        entries: [F.montanaSweepEntry], scope: [F.montanaState]),
      to: &state, receivedAt: F.t0.addingTimeInterval(300))
    #expect(state.areaSweeps.count == 2, "two scopes, two answers")

    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 3, builtMinutes: F.t0Minutes + 10, group: 3, index: 0, total: 4,
        entries: [F.oklahomaSweepEntry]),
      to: &state, receivedAt: F.t0.addingTimeInterval(600))
    #expect(state.areaSweeps.count == 1)
    #expect(state.newestAreaSweep?.group == 3)
    #expect(state.newestAreaSweep?.isNational == true)
  }

  /// A scoped sweep drops older scoped sweeps **whose scope it fully contains**, and touches
  /// nothing else: asking for Texas and Oklahoma replaces last hour's Texas, leaves last hour's
  /// Montana, and leaves the national sweep under it, which still speaks for the other states.
  @Test
  func `a scoped sweep drops only the older scoped sweeps it fully contains`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 1, group: 1, index: 0, total: 1, entries: [F.oklahomaSweepEntry]),
      to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 2, builtMinutes: F.t0Minutes + 5, group: 2, index: 0, total: 1,
        entries: [F.texasSweepEntry], scope: [F.texasState]),
      to: &state, receivedAt: F.t0.addingTimeInterval(300))
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 3, builtMinutes: F.t0Minutes + 6, group: 3, index: 0, total: 1,
        entries: [F.montanaSweepEntry], scope: [F.montanaState]),
      to: &state, receivedAt: F.t0.addingTimeInterval(360))
    #expect(state.areaSweeps.count == 3)

    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 4, builtMinutes: F.t0Minutes + 20, group: 4, index: 0, total: 2,
        entries: [F.texasSweepEntry, F.oklahomaSweepEntry],
        scope: [F.texasState, F.oklahomaState]),
      to: &state, receivedAt: F.t0.addingTimeInterval(1200))
    #expect(state.areaSweeps.map(\.group) == [4, 3, 1], "Texas went, Montana and the country stayed")
  }

  /// Eight is the ceiling, newest kept.
  @Test
  func `at most eight sweeps are held`() {
    var state = fresh()
    for step in 0..<12 {
      _ = WeatherStateReducer.apply(
        F.areaSweep(
          seq: UInt8(step + 1), builtMinutes: F.t0Minutes + UInt32(step), group: UInt8(step + 1),
          index: 0, total: 1, entries: [F.texasSweepEntry], scope: [UInt8(step)]),
        to: &state, receivedAt: F.t0.addingTimeInterval(Double(step) * 60))
    }
    #expect(state.areaSweeps.count == WeatherBotState.areaSweepLimit)
    #expect(state.areaSweeps.map(\.group) == [12, 11, 10, 9, 8, 7, 6, 5])
  }

  // MARK: - `>part` (spec §14.5)

  /// The bot answers `>part` by sending the named packets again: identical bytes except a new
  /// `seq`. It must reach the assembly it belongs to — not be taken for a duplicate (the `seq`
  /// differs, so the fingerprint does), not be turned away as older than a newer sweep, and not
  /// land in the wrong one of two sweeps held.
  @Test
  func `a resent part fills the hole in its own assembly`() {
    var state = fresh()
    // A national sweep of three packets, missing the middle one.
    for index: UInt8 in [0, 2] {
      _ = WeatherStateReducer.apply(
        F.areaSweep(
          seq: 10 + index, group: 7, index: index, total: 3,
          entries: [index == 0 ? F.texasSweepEntry : F.oklahomaSweepEntry]),
        to: &state, receivedAt: F.t0.addingTimeInterval(Double(index)))
    }
    // …and a scoped sweep since, so the national one is no longer the newest thing held.
    _ = WeatherStateReducer.apply(
      F.areaSweep(
        seq: 30, builtMinutes: F.t0Minutes + 3, group: 9, index: 0, total: 1,
        entries: [F.montanaSweepEntry], scope: [F.montanaState]),
      to: &state, receivedAt: F.t0.addingTimeInterval(200))
    #expect(state.areaSweeps.count == 2)

    let middle = MeshWXAreaSweep.Entry(event: 9, stateIndex: 5, isCounty: false, start: 20, run: 2)
    let changes = WeatherStateReducer.apply(
      F.areaSweep(seq: 99, group: 7, index: 1, total: 3, entries: [middle]),
      to: &state, receivedAt: F.t0.addingTimeInterval(240))
    #expect(changes == [.sequenceGap(expected: 31, received: 99),
                        .areaSweepStored(group: 7, index: 1, isComplete: true)])

    let repaired = state.areaSweeps.first { $0.group == 7 }
    #expect(repaired?.isComplete == true)
    #expect(repaired?.entries == [F.texasSweepEntry, middle, F.oklahomaSweepEntry])
    #expect(state.areaSweeps.count == 2, "the scoped sweep beside it is untouched")
  }

  /// A resend that arrives *behind* the bot's newest `seq` — the counter moved on while other
  /// answers went out — is out of order, and out of order is not a reason to drop a packet: it
  /// adds a packet to an assembly and can roll nothing back.
  @Test
  func `a resent part arriving out of order still fills the hole`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 100, group: 7, index: 0, total: 2, entries: [F.texasSweepEntry]),
      to: &state, receivedAt: F.t0)
    // Something else of the bot's, further ahead, so the missing packet's `seq` is behind it.
    _ = WeatherStateReducer.apply(F.digest(seq: 120, entries: []), to: &state, receivedAt: F.t0)

    let changes = WeatherStateReducer.apply(
      F.areaSweep(seq: 110, group: 7, index: 1, total: 2, entries: [F.oklahomaSweepEntry]),
      to: &state, receivedAt: F.t0.addingTimeInterval(30))
    #expect(changes.contains(.outOfOrder(seq: 110)))
    #expect(changes.contains(.areaSweepStored(group: 7, index: 1, isComplete: true)))
    #expect(state.newestAreaSweep?.isComplete == true)
  }

  /// The same bytes under the same `seq` are the bot's own unechoed resend and are still a
  /// duplicate: nothing in revision 10 changes that.
  @Test
  func `the same packet under the same seq is still a duplicate`() {
    var state = fresh()
    let packet = F.areaSweep(seq: 5, group: 7, index: 0, total: 2, entries: [F.texasSweepEntry])
    _ = WeatherStateReducer.apply(packet, to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(packet, to: &state, receivedAt: F.t0.addingTimeInterval(9))
    #expect(changes == [.duplicate(seq: 5)])
    #expect(state.newestAreaSweep?.lastReceivedAt == F.t0)
  }

  // MARK: - Migration

  /// A state file written while the app held one sweep still loads, and the sweep in it survives
  /// the upgrade: it was a national one, because there was no other kind.
  @Test
  func `a state file with a single areaSweep lifts it into the list`() throws {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 1, group: 7, index: 0, total: 2, entries: [F.texasSweepEntry]),
      to: &state, receivedAt: F.t0)
    let held = try #require(state.newestAreaSweep)

    var object = try #require(
      try JSONSerialization.jsonObject(with: try JSONEncoder().encode(state)) as? [String: Any])
    let sweeps = try #require(object["areaSweeps"] as? [Any])
    object.removeValue(forKey: "areaSweeps")
    object["areaSweep"] = sweeps[0]
    // The field the old file wrote did not exist yet, so take it back out of the encoded copy.
    if var single = object["areaSweep"] as? [String: Any] {
      single.removeValue(forKey: "isScoped")
      single.removeValue(forKey: "scope")
      object["areaSweep"] = single
    }

    let loaded = try JSONDecoder().decode(
      WeatherBotState.self, from: try JSONSerialization.data(withJSONObject: object))
    #expect(loaded.areaSweeps.count == 1)
    #expect(loaded.newestAreaSweep?.group == held.group)
    #expect(loaded.newestAreaSweep?.entries == held.entries)
    #expect(loaded.newestAreaSweep?.isScoped == false, "there was no other kind")
    #expect(loaded.newestAreaSweep?.scope == [])
  }
}

/// docs/MESHWX.md "State": forecasts for a coordinate, which come back under point `0xFFFF`
/// because the bundle has no point where the bot found one.
@Suite("WeatherStateReducer unbundled forecasts")
struct WeatherStateReducerUnbundledForecastTests {
  private typealias F = WeatherFixture

  /// The reducer holds no requests, so it cannot know whether this phone asked: every unbundled
  /// forecast lands in the one slot for an answer nobody here asked for, and `WeatherService`
  /// moves it under the coordinate when it settles a request of this phone's.
  @Test
  func `an unbundled forecast lands in the slot for a question nobody here asked`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(
      F.forecast(seq: 1, point: 0xFFFF, issuedMinutes: F.t0Minutes), to: &state, receivedAt: F.t0)
    #expect(state.unbundledForecasts.count == 1)
    #expect(state.unbundledForecasts[WeatherBotState.unbundledAskKey]?.forecast.isUnbundledPoint == true)
    #expect(state.unbundledForecasts[WeatherBotState.unbundledAskKey]?.requestedHere == false)
  }

  /// `0xFFFF` is not a place. Santa Fe's 14:00 forecast followed by Taos's 13:00 one is two
  /// answers, not a stale copy of one, so the older-issue rule must not fire on the sentinel —
  /// it would have made the second `>f <lat>,<lon>` of a session silently do nothing.
  @Test
  func `a second unbundled forecast is not refused for being issued earlier`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(
      F.forecast(seq: 1, point: 0xFFFF, issuedMinutes: F.t0Minutes), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(
      F.forecast(seq: 2, point: 0xFFFF, issuedMinutes: F.t0Minutes - 60),
      to: &state, receivedAt: F.t0.addingTimeInterval(10))
    #expect(changes == [.forecastStored(point: 0xFFFF)])
    #expect(state.forecasts[0xFFFF]?.forecast.issuedMinutes == F.t0Minutes - 60)

    // A bundled point is a place, and there the rule stands.
    _ = WeatherStateReducer.apply(
      F.forecast(seq: 3, point: 102, issuedMinutes: F.t0Minutes), to: &state, receivedAt: F.t0)
    let older = WeatherStateReducer.apply(
      F.forecast(seq: 4, point: 102, issuedMinutes: F.t0Minutes - 60), to: &state, receivedAt: F.t0)
    #expect(older == [.forecastIgnoredOlder(point: 102)])
  }

  /// Twelve, oldest received dropped.
  @Test
  func `at most twelve coordinate forecasts are kept`() {
    var state = WeatherBotState(botID: F.botID)
    for step in 0..<15 {
      state.unbundledForecasts["\(step).000,-100.000"] = WeatherStoredForecast(
        forecast: MeshWXForecast(pointIndex: 0xFFFF, issuedMinutes: F.t0Minutes, firstPeriod: 0, periods: []),
        receivedAt: F.t0.addingTimeInterval(Double(step)))
    }
    WeatherStateReducer.pruneUnbundledForecasts(&state)
    #expect(state.unbundledForecasts.count == WeatherBotState.unbundledForecastLimit)
    #expect(state.unbundledForecasts["14.000,-100.000"] != nil)
    #expect(state.unbundledForecasts["2.000,-100.000"] == nil)
  }
}

// MARK: - Times ahead of the phone's clock (spec §17.5, 17 October 2026)
//
// Every bot is two self-asserted bytes on the wire (spec §2.2), so anyone on the channel can send
// a message in a bot's name. A time ahead of the phone's clock is never one a bot sends honestly,
// and kept it would stand as the newest of its kind over everything real.

@Suite("WeatherStateReducer: times ahead of the clock")
struct WeatherFutureTimeTests {
  private typealias F = WeatherFixture

  private let horizonMinutes = UInt32(WeatherStateReducer.warningHorizon / 60)

  private func fresh() -> WeatherBotState { WeatherBotState(botID: F.botID) }
  private func minutes(_ value: Double) -> TimeInterval { value * 60 }

  private func warning(_ message: MeshWXMessage) -> MeshWXWarning {
    guard case let .warning(warning) = message.payload else { fatalError("not a warning") }
    return warning
  }

  private func digest(_ message: MeshWXMessage) -> MeshWXDigest {
    guard case let .digest(digest) = message.payload else { fatalError("not a digest") }
    return digest
  }

  private func forecast(_ message: MeshWXMessage) -> MeshWXForecast {
    guard case let .forecast(forecast) = message.payload else { fatalError("not a forecast") }
    return forecast
  }

  private func radar(_ message: MeshWXMessage) -> MeshWXRadar {
    guard case let .radar(radar) = message.payload else { fatalError("not a radar tile") }
    return radar
  }

  /// The adversarial review's reproduction: one forged digest stamped `0xFFFFFF00` with no entries
  /// ended every warning held and turned every later digest away as older.
  @Test
  func `a digest built in the future is refused, ends nothing and wedges nothing`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, identity: F.svw42), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.warning(seq: 2, identity: F.wsw7, expiresMinutes: F.t0Minutes + 600), to: &state, receivedAt: F.t0)
    let forged = WeatherStateReducer.apply(
      F.digest(seq: 3, nowMinutes: 0xFFFF_FF00, entries: []), to: &state,
      receivedAt: F.t0.addingTimeInterval(minutes(1)))
    #expect(forged == [.futureTimeRejected(minutes: 0xFFFF_FF00)])
    #expect(state.warnings.count == 2, "nothing ended")
    #expect(state.digest == nil, "not held as the newest list")

    let real = WeatherStateReducer.apply(
      F.digest(seq: 4, nowMinutes: F.t0Minutes + 5, entries: [(F.svw42, 40), (F.svw43, 30)]), to: &state,
      receivedAt: F.t0.addingTimeInterval(minutes(5)))
    #expect(real == [.digestApplied(missing: [F.svw43], removed: [F.wsw7])])
    #expect(state.digest?.digest.nowMinutes == F.t0Minutes + 5)
  }

  @Test
  func `a digest up to fifteen minutes ahead is a clock that runs fast, and still a digest`() {
    var state = fresh()
    var changes = WeatherStateReducer.apply(
      F.digest(seq: 1, nowMinutes: F.t0Minutes + 15, entries: []), to: &state, receivedAt: F.t0)
    #expect(changes == [.digestApplied(missing: [], removed: [])])
    changes = WeatherStateReducer.apply(
      F.digest(seq: 2, nowMinutes: F.t0Minutes + 31, entries: []), to: &state,
      receivedAt: F.t0.addingTimeInterval(minutes(15)))
    #expect(changes == [.futureTimeRejected(minutes: F.t0Minutes + 31)])
    #expect(state.digest?.digest.nowMinutes == F.t0Minutes + 15)
  }

  @Test
  func `a batch from the future is refused and never stands over the real readings`() {
    var state = fresh()
    var changes = WeatherStateReducer.apply(
      F.observations(seq: 1, timestampMinutes: F.t0Minutes + 600, stations: [(202, 120), (860, 120)]),
      to: &state, receivedAt: F.t0)
    #expect(changes == [.futureTimeRejected(minutes: F.t0Minutes + 600)])
    #expect(state.observations.isEmpty)

    changes = WeatherStateReducer.apply(
      F.observations(seq: 2, timestampMinutes: F.t0Minutes, stations: [(202, 88), (860, 84)]),
      to: &state, receivedAt: F.t0)
    #expect(changes == [.observationsStored(stations: [202, 860])])
    #expect(state.observations[202]?.observation.tempF == 88)
    #expect(state.observations[202]?.lastBatchMinutes == F.t0Minutes)
  }

  @Test
  func `a forecast issued in the future is refused, and the real one is kept`() {
    var state = fresh()
    var changes = WeatherStateReducer.apply(
      F.forecast(seq: 1, point: 102, issuedMinutes: F.t0Minutes + 600), to: &state, receivedAt: F.t0)
    #expect(changes == [.futureTimeRejected(minutes: F.t0Minutes + 600)])
    #expect(state.forecasts.isEmpty)
    changes = WeatherStateReducer.apply(
      F.forecast(seq: 2, point: 102, issuedMinutes: F.t0Minutes - 30), to: &state, receivedAt: F.t0)
    #expect(changes == [.forecastStored(point: 102)])
  }

  @Test
  func `a sweep built in the future is refused, so it cannot retire the real one`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(
      F.areaSweep(seq: 1, group: 1, index: 0, total: 1, entries: [F.texasSweepEntry]), to: &state,
      receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(
      F.areaSweep(seq: 2, builtMinutes: F.t0Minutes + 600, group: 2, index: 0, total: 1, entries: []),
      to: &state, receivedAt: F.t0)
    #expect(changes == [.futureTimeRejected(minutes: F.t0Minutes + 600)])
    #expect(state.areaSweeps.map(\.group) == [1])
  }

  /// `retainedRadarTiles` reads the bot's clock off the newest picture held, so one picture from
  /// the future would have dropped every real one as more than three hours behind it.
  @Test
  func `a radar picture taken in the future is refused, and the real pictures stay`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.radar(seq: 1, takenMinutes: F.t0Minutes - 10), to: &state, receivedAt: F.t0)
    let changes = WeatherStateReducer.apply(
      F.radar(seq: 2, takenMinutes: F.t0Minutes + 600, west: -97), to: &state, receivedAt: F.t0)
    #expect(changes == [.futureTimeRejected(minutes: F.t0Minutes + 600)])
    #expect(state.radarTiles.map(\.takenMinutes) == [F.t0Minutes - 10])
  }

  /// Dropping the warning would lose a warning; dropping the time loses only a line of copy.
  @Test
  func `a warning issued in the future is kept, without its issue time or its start`() throws {
    var state = fresh()
    let changes = WeatherStateReducer.apply(
      F.warning(
        seq: 1, expiresMinutes: F.t0Minutes + 900, issuedMinutes: F.t0Minutes + 600,
        beginsMinutes: F.t0Minutes + 700),
      to: &state, receivedAt: F.t0)
    #expect(changes == [
      .futureTimeRejected(minutes: F.t0Minutes + 600), .warningStored(F.svw42, replacedExisting: false)
    ])
    let stored = try #require(state.warnings[F.svw42])
    #expect(stored.issuedAt == nil)
    #expect(stored.beginsAt == nil)
    #expect(stored.warning.issuedMinutes == nil)
    #expect(stored.warning.beginsMinutes == nil)
    #expect(stored.warning.expiresMinutes == F.t0Minutes + 900)
  }

  @Test
  func `a forged issue time never erases the one already known`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, issuedMinutes: F.t0Minutes - 21), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.warning(seq: 2, expiresMinutes: F.t0Minutes + 900, issuedMinutes: F.t0Minutes + 600), to: &state,
      receivedAt: F.t0)
    #expect(state.warnings[F.svw42]?.issuedAt == Date(unixMinutes: F.t0Minutes - 21))
  }

  @Test
  func `an expiry past the horizon is clamped to it, and a watch that starts later keeps its start`() throws {
    var state = fresh()
    // Forty days out: inside what the wire's two issue-time bytes can say, past any real product.
    _ = WeatherStateReducer.apply(
      F.warning(seq: 1, expiresMinutes: F.t0Minutes + 40 * 1440, issuedMinutes: F.t0Minutes - 5), to: &state,
      receivedAt: F.t0)
    var stored = try #require(state.warnings[F.svw42])
    #expect(stored.warning.expiresMinutes == F.t0Minutes + horizonMinutes)
    #expect(stored.issuedAt == Date(unixMinutes: F.t0Minutes - 5), "a real issue time survives the clamp")
    #expect(stored.warning.issuedMinutes == F.t0Minutes - 5, "the wire's relative field is re-stated against it")
    // The far end of the wire: no issue time, an expiry thousands of years away.
    _ = WeatherStateReducer.apply(
      F.warning(seq: 2, identity: F.svw43, expiresMinutes: 0xFFFF_FFFF), to: &state, receivedAt: F.t0)
    stored = try #require(state.warnings[F.svw43])
    #expect(stored.warning.expiresMinutes == F.t0Minutes + horizonMinutes)
    #expect(
      stored.isExpired(at: F.t0.addingTimeInterval(minutes(Double(horizonMinutes)))),
      "it ends at the horizon instead of in the year 10,000")

    // A watch issued this morning for the day after tomorrow: in the future by design (spec §3).
    _ = WeatherStateReducer.apply(
      F.warning(
        seq: 3, identity: F.wsw7, expiresMinutes: F.t0Minutes + 3 * 1440, issuedMinutes: F.t0Minutes - 60,
        beginsMinutes: F.t0Minutes + 2 * 1440),
      to: &state, receivedAt: F.t0)
    stored = try #require(state.warnings[F.wsw7])
    #expect(stored.beginsAt == Date(unixMinutes: F.t0Minutes + 2 * 1440))
    #expect(stored.warning.expiresMinutes == F.t0Minutes + 3 * 1440)
  }

  /// Spec §3: a product in force until further notice is sent with an expiry the bot invents 12 h
  /// ahead, under its original issue time. A cap counted from the issue time would end it.
  @Test
  func `until further notice still works: an old issue time with an invented expiry is not capped`() throws {
    var state = fresh()
    let issued = F.t0Minutes - 20 * 1440
    _ = WeatherStateReducer.apply(
      F.warning(seq: 1, expiresMinutes: F.t0Minutes + 12 * 60, issuedMinutes: issued), to: &state,
      receivedAt: F.t0)
    let stored = try #require(state.warnings[F.svw42])
    #expect(stored.warning.expiresMinutes == F.t0Minutes + 12 * 60)
    #expect(stored.issuedAt == Date(unixMinutes: issued))
  }

  @Test
  func `a digest's expiry is clamped to the same horizon`() {
    var state = fresh()
    _ = WeatherStateReducer.apply(F.warning(seq: 1, expiresMinutes: F.t0Minutes + 45), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.digest(seq: 2, nowMinutes: F.t0Minutes + 10, entries: [(F.svw42, 0xFFFF)]), to: &state,
      receivedAt: F.t0.addingTimeInterval(minutes(10)))
    #expect(state.warnings[F.svw42]?.warning.expiresMinutes == F.t0Minutes + 10 + horizonMinutes)
  }

  @Test
  func `state saved with times from the future is cleaned when it is read back`() throws {
    var clean = fresh()
    _ = WeatherStateReducer.apply(
      F.warning(seq: 1, identity: F.svw42, issuedMinutes: F.t0Minutes - 21), to: &clean, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 2, stations: [(202, 88), (860, 84)]), to: &clean, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.forecast(seq: 3, point: 102), to: &clean, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.radar(seq: 4), to: &clean, receivedAt: F.t0)
    // What a phone that heard the forgeries before this rule would have saved.
    var poisoned = clean
    poisoned.digest = WeatherStoredDigest(
      digest: digest(F.digest(seq: 5, nowMinutes: 0xFFFF_FF00, entries: [])), receivedAt: F.t0)
    poisoned.missingFromDigest = [F.svw43]
    poisoned.warnings[F.wsw7] = WeatherStoredWarning(
      warning: warning(F.warning(seq: 6, identity: F.wsw7, expiresMinutes: 0xFFFF_FFFF, issuedMinutes: 0xFFFF_FFF0)),
      receivedAt: F.t0, issuedAt: Date(unixMinutes: 0xFFFF_FFF0))
    poisoned.observations[999] = WeatherStoredObservation(
      observation: MeshWXStationObservation(stationIndex: 999, tempF: 120),
      timestampMinutes: F.t0Minutes + 600, receivedAt: F.t0)
    poisoned.observations[202]?.lastBatchMinutes = F.t0Minutes + 600
    poisoned.forecasts[103] = WeatherStoredForecast(
      forecast: forecast(F.forecast(seq: 8, point: 103, issuedMinutes: F.t0Minutes + 600)), receivedAt: F.t0)
    poisoned.areaSweeps = [WeatherAreaSweepAssembly(
      builtMinutes: F.t0Minutes + 600, group: 9, total: 1, firstReceivedAt: F.t0, lastReceivedAt: F.t0)]
    let future = radar(F.radar(seq: 9, takenMinutes: F.t0Minutes + 600, west: -97))
    poisoned.radarTiles.append(WeatherStoredRadarTile(tile: future.tile, radar: future, receivedAt: F.t0))

    var read = poisoned
    WeatherStateReducer.dropFutureTimes(&read, now: F.t0.addingTimeInterval(minutes(1)))
    #expect(read.digest == nil)
    #expect(read.missingFromDigest.isEmpty)
    #expect(Set(read.observations.keys) == [202, 860])
    #expect(read.observations[202]?.lastBatchMinutes == nil)
    #expect(read.observations[860] == clean.observations[860])
    #expect(Set(read.forecasts.keys) == [102])
    #expect(read.areaSweeps.isEmpty)
    #expect(read.radarTiles == clean.radarTiles)
    #expect(read.warnings[F.svw42] == clean.warnings[F.svw42], "a clean warning is untouched")
    let capped = try #require(read.warnings[F.wsw7])
    #expect(capped.warning.expiresMinutes == F.t0Minutes + 1 + horizonMinutes)
    #expect(capped.issuedAt == nil)
    #expect(capped.warning.issuedMinutes == nil)

    // Clean state comes back unchanged: nothing to write.
    var untouched = clean
    WeatherStateReducer.dropFutureTimes(&untouched, now: F.t0)
    #expect(untouched == clean)
  }
}

// MARK: - What a digest speaks for (spec §5, 17 October 2026)
//
// A bot answers a place-named `>w` nationwide (spec §14), but its digest lists only what is
// active in its own coverage. WX-AUS's next digest used to end a Houston warning the phone had
// fetched from it for a saved place.

@Suite("WeatherStateReducer: a digest ends only what the bot covers")
struct WeatherDigestCoverageTests {
  private typealias F = WeatherFixture

  /// Harris County, TX (Houston), about 230 km east of WX-AUS's centre.
  private static let houston = MeshWXWarningIdentity(event: 3, office: 51, etn: 77)
  private static let houstonPolygon = [
    MeshWXCoordinate(latitude: 29.9, longitude: -95.6),
    MeshWXCoordinate(latitude: 29.95, longitude: -95.2),
    MeshWXCoordinate(latitude: 29.6, longitude: -95.3)
  ]
  private static let harris = MeshWXAreaRun(stateIndex: 42, isCounty: true, start: 201, run: 1)
  /// The bundle's centres for the counties these tests name.
  private static let centres: [String: MeshWXCoordinate] = [
    "42:C:453": MeshWXCoordinate(latitude: 30.3344, longitude: -97.781),
    "42:C:201": MeshWXCoordinate(latitude: 29.8327, longitude: -95.3854),
    "42:C:477": MeshWXCoordinate(latitude: 30.2216, longitude: -96.4288)
  ]
  private static let areaCentre: WeatherAreaCentre = { state, isCounty, number in
    centres["\(state):\(isCounty ? "C" : "Z"):\(number)"]
  }

  private func tornadoWatch(_ etn: UInt16) -> MeshWXWarningIdentity {
    MeshWXWarningIdentity(event: 1, office: 35, etn: etn)
  }

  private func minutes(_ value: Double) -> TimeInterval { value * 60 }

  private func covered(by coverage: MeshWXCoverage? = F.austinCoverage) -> WeatherBotState {
    var state = WeatherBotState(botID: F.botID)
    if let coverage { apply(F.coverage(seq: 1, coverage), to: &state, at: F.t0) }
    return state
  }

  @discardableResult
  private func apply(_ message: MeshWXMessage, to state: inout WeatherBotState, at date: Date) -> [WeatherStateChange] {
    WeatherStateReducer.apply(message, to: &state, receivedAt: date, areaCentre: Self.areaCentre)
  }

  private func houstonWarning(seq: UInt8) -> MeshWXMessage {
    F.warning(seq: seq, identity: Self.houston, polygon: Self.houstonPolygon, areas: [Self.harris])
  }

  private func emptyDigest(seq: UInt8) -> MeshWXMessage {
    F.digest(seq: seq, nowMinutes: F.t0Minutes + 10, entries: [])
  }

  @Test
  func `a Houston warning fetched from WX-AUS survives WX-AUS's digest; Austin's does not`() {
    var state = covered()
    apply(houstonWarning(seq: 2), to: &state, at: F.t0)
    apply(F.warning(seq: 3, identity: F.svw42), to: &state, at: F.t0)
    let changes = apply(emptyDigest(seq: 4), to: &state, at: F.t0.addingTimeInterval(minutes(10)))
    #expect(changes == [.digestApplied(missing: [], removed: [F.svw42])])
    #expect(state.warnings[Self.houston] != nil, "outside the bot's area: the list says nothing about it")
    // It still ends by its own expiry, or by a cancel.
    #expect(
      apply(F.cancel(seq: 5, identity: Self.houston), to: &state, at: F.t0.addingTimeInterval(minutes(11)))
        == [.warningRemoved(Self.houston, reason: .expiredEarly)])
  }

  @Test
  func `a zone product ends only inside the stated runs`() {
    var state = covered()
    let inside = MeshWXWarningIdentity(event: 24, office: 35, etn: 1)
    let outside = MeshWXWarningIdentity(event: 24, office: 51, etn: 2)
    apply(
      F.warning(seq: 2, identity: inside, polygon: nil,
                areas: [MeshWXAreaRun(stateIndex: 42, isCounty: false, start: 192, run: 1)]),
      to: &state, at: F.t0)
    apply(
      F.warning(seq: 3, identity: outside, polygon: nil,
                areas: [MeshWXAreaRun(stateIndex: 42, isCounty: false, start: 213, run: 1)]),
      to: &state, at: F.t0)
    let changes = apply(emptyDigest(seq: 4), to: &state, at: F.t0.addingTimeInterval(minutes(10)))
    #expect(changes == [.digestApplied(missing: [], removed: [inside])])
  }

  /// A tornado watch names counties and has no polygon (spec §14): the bot covers every county
  /// its circle reaches, and the phone judges one by the county's centre.
  @Test
  func `a county watch ends when its county reaches the stated circle`() {
    var state = covered()
    apply(F.warning(seq: 2, identity: tornadoWatch(1), polygon: nil, areas: [F.travisCounty]), to: &state, at: F.t0)
    apply(F.warning(seq: 3, identity: tornadoWatch(2), polygon: nil, areas: [Self.harris]), to: &state, at: F.t0)
    // Washington County: its centre 126 km out, inside the circle's reach.
    apply(
      F.warning(seq: 4, identity: tornadoWatch(3), polygon: nil,
                areas: [MeshWXAreaRun(stateIndex: 42, isCounty: true, start: 477, run: 1)]),
      to: &state, at: F.t0)
    let changes = apply(emptyDigest(seq: 5), to: &state, at: F.t0.addingTimeInterval(minutes(10)))
    #expect(changes == [.digestApplied(missing: [], removed: [tornadoWatch(1), tornadoWatch(3)])])
  }

  @Test
  func `a cut statement, or none at all, leaves the digest speaking for everything`() {
    var zonesCut = F.austinCoverage
    zonesCut.areasCut = true
    var officesCut = F.austinCoverage
    officesCut.officesCut = true
    for coverage in [nil, zonesCut, officesCut] {
      var state = covered(by: coverage)
      apply(houstonWarning(seq: 2), to: &state, at: F.t0)
      let changes = apply(emptyDigest(seq: 3), to: &state, at: F.t0.addingTimeInterval(minutes(10)))
      #expect(changes == [.digestApplied(missing: [], removed: [Self.houston])])
    }
  }

  @Test
  func `a statement with no area filter speaks for the whole country`() {
    let everything = MeshWXCoverage(
      latitude: 0, longitude: 0, radiusKilometres: 0, stationCap: 14, officeIndices: [], areas: [])
    var state = covered(by: everything)
    apply(houstonWarning(seq: 2), to: &state, at: F.t0)
    let changes = apply(emptyDigest(seq: 3), to: &state, at: F.t0.addingTimeInterval(minutes(10)))
    #expect(changes == [.digestApplied(missing: [], removed: [Self.houston])])
  }

  @Test
  func `a statement with no circle reaches as far as the areas it names`() {
    // An area of Travis County alone, stated as its county with no centre.
    let travisOnly = MeshWXCoverage(
      latitude: 0, longitude: 0, radiusKilometres: 0, stationCap: 14, officeIndices: [35],
      areas: [F.travisCounty])
    var state = covered(by: travisOnly)
    let nearAustin = MeshWXWarningIdentity(event: 3, office: 35, etn: 50)
    apply(F.warning(seq: 2, identity: nearAustin, areas: []), to: &state, at: F.t0)
    apply(houstonWarning(seq: 3), to: &state, at: F.t0)
    let changes = apply(emptyDigest(seq: 4), to: &state, at: F.t0.addingTimeInterval(minutes(10)))
    #expect(changes == [.digestApplied(missing: [], removed: [nearAustin])])
  }

  @Test
  func `an upgrade marker outside the bot's area is not the list's to settle`() {
    var state = covered()
    apply(houstonWarning(seq: 2), to: &state, at: F.t0)
    apply(F.warning(seq: 3, identity: F.svw42), to: &state, at: F.t0)
    apply(F.cancel(seq: 4, identity: Self.houston, reason: .upgraded), to: &state, at: F.t0)
    apply(F.cancel(seq: 5, identity: F.svw42, reason: .upgraded), to: &state, at: F.t0)
    apply(emptyDigest(seq: 6), to: &state, at: F.t0.addingTimeInterval(minutes(10)))
    #expect(Array(state.pendingUpgrades.keys) == [Self.houston])
  }
}

// MARK: - What a list does to a numbering gap

extension WeatherStateReducerTests {
  /// Sequence 1, then 3, with the gap noticed at `gapAt`.
  private func gapped(at gapAt: Date = F.t0) -> WeatherBotState {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 1, stations: [(202, 88)]), to: &state, receivedAt: gapAt)
    _ = WeatherStateReducer.apply(F.observations(seq: 3, stations: [(202, 88)]), to: &state, receivedAt: gapAt)
    return state
  }

  private func heatAdvisories(_ count: Int) -> [(MeshWXWarningIdentity, UInt16)] {
    (1...count).map { (etn: Int) in
      (MeshWXWarningIdentity(event: 14, office: 35, etn: UInt16(etn)), UInt16(60 + etn))
    }
  }

  @Test
  func `a list that answers this phone's request clears a gap however recent`() {
    for answers in [true, false] {
      var state = gapped()
      _ = WeatherStateReducer.apply(
        F.digest(seq: 4, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(10),
        answersOwnRequest: answers)
      #expect(state.needsDigest == !answers)
      #expect(state.gapDetectedAt == (answers ? nil : F.t0))
    }
  }

  @Test
  func `a list that reveals a gap itself does not clear it as an answer`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.observations(seq: 1, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.digest(seq: 3, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(10), answersOwnRequest: true)
    #expect(state.needsDigest)
    #expect(state.gapDetectedAt == F.t0.addingTimeInterval(10))
  }

  @Test
  func `a late list does not clear a gap as an answer`() {
    var state = WeatherBotState(botID: F.botID)
    for seq: UInt8 in [1, 2, 4] {
      _ = WeatherStateReducer.apply(F.observations(seq: seq, stations: [(202, 88)]), to: &state, receivedAt: F.t0)
    }
    let changes = WeatherStateReducer.apply(
      F.digest(seq: 3, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(10), answersOwnRequest: true)
    #expect(changes == [.outOfOrder(seq: 3), .digestApplied(missing: [], removed: [])])
    #expect(state.needsDigest)
  }

  @Test
  func `a list of 23 clears a gap, one of 24 or 25 never does`() {
    for count in 23...25 {
      let entries = heatAdvisories(count)
      var answer = gapped()
      _ = WeatherStateReducer.apply(
        F.digest(seq: 4, entries: entries), to: &answer, receivedAt: F.t0.addingTimeInterval(10),
        answersOwnRequest: true)
      #expect(answer.needsDigest == (count >= 24), "\(count) entries, as an answer")
      #expect(answer.digest?.digest.entries.count == count, "the list is held either way")

      var later = gapped()
      _ = WeatherStateReducer.apply(
        F.digest(seq: 4, nowMinutes: F.t0Minutes + 5, entries: entries), to: &later,
        receivedAt: F.t0.addingTimeInterval(300))
      #expect(later.needsDigest == (count >= 24), "\(count) entries, five minutes later")
    }
  }

  @Test
  func `a list that may have been cut leaves a gap without a time open`() {
    for count in [23, 24] {
      var state = gapped()
      state.numbering.missing = []
      state.raiseUnknown(at: nil)
      _ = WeatherStateReducer.apply(F.digest(seq: 4, entries: heatAdvisories(count)), to: &state, receivedAt: F.t0)
      #expect(state.needsDigest == (count == 24))
    }
  }

  @Test
  func `an older or future list clears nothing though it answers this phone's request`() {
    var state = gapped()
    _ = WeatherStateReducer.apply(F.digest(seq: 4, entries: []), to: &state, receivedAt: F.t0)
    #expect(state.needsDigest)
    let older = WeatherStateReducer.apply(
      F.digest(seq: 5, nowMinutes: F.t0Minutes - 1, entries: []), to: &state, receivedAt: F.t0, answersOwnRequest: true)
    #expect(older == [.digestIgnoredOlder(builtMinutes: F.t0Minutes - 1)])
    #expect(state.needsDigest)
    let future = WeatherStateReducer.apply(
      F.digest(seq: 6, nowMinutes: F.t0Minutes + 60, entries: []), to: &state, receivedAt: F.t0, answersOwnRequest: true)
    #expect(future == [.futureTimeRejected(minutes: F.t0Minutes + 60)])
    #expect(state.needsDigest)
  }

  @Test
  func `an answer that leaves out a warning heard just before it keeps the gap`() {
    let houston = [
      MeshWXCoordinate(latitude: 29.85, longitude: -95.45), MeshWXCoordinate(latitude: 29.85, longitude: -95.25),
      MeshWXCoordinate(latitude: 29.65, longitude: -95.35)
    ]
    func answered(polygon: [MeshWXCoordinate], listed: Bool) -> WeatherBotState {
      var state = WeatherBotState(botID: F.botID)
      _ = WeatherStateReducer.apply(F.coverage(seq: 1), to: &state, receivedAt: F.t0.addingTimeInterval(-40))
      _ = WeatherStateReducer.apply(
        F.warning(seq: 2, polygon: polygon, areas: nil), to: &state, receivedAt: F.t0.addingTimeInterval(-30))
      _ = WeatherStateReducer.apply(
        F.observations(seq: 4, stations: [(202, 88)]), to: &state, receivedAt: F.t0.addingTimeInterval(-10))
      _ = WeatherStateReducer.apply(
        F.digest(seq: 5, entries: listed ? [(F.svw42, UInt16(45))] : []), to: &state,
        receivedAt: F.t0.addingTimeInterval(5), answersOwnRequest: true)
      return state
    }
    let unlisted = answered(polygon: F.austinPolygon, listed: false)
    #expect(unlisted.warnings[F.svw42] != nil)
    #expect(unlisted.needsDigest)
    #expect(!answered(polygon: F.austinPolygon, listed: true).needsDigest)
    #expect(!answered(polygon: houston, listed: false).needsDigest, "the list does not speak for Houston")
  }

  // MARK: Lists that state the alert count

  /// Applies each message live, at its seconds after `t0`.
  private func heardLive(
    _ messages: [(MeshWXMessage, TimeInterval)], in state: WeatherBotState = WeatherBotState(botID: F.botID)
  ) -> WeatherBotState {
    var state = state
    for (message, seconds) in messages {
      let receivedAt = F.t0.addingTimeInterval(seconds)
      _ = WeatherStateReducer.apply(message, to: &state, receivedAt: receivedAt)
      state.lastLiveHeardAt = receivedAt
    }
    return state
  }

  private func readings(_ seq: UInt8) -> MeshWXMessage { F.observations(seq: seq, stations: [(202, 88)]) }

  @Test
  func `a list in order with a count settles everything before it`() {
    let gap: [(MeshWXMessage, TimeInterval)] = [(readings(1), 0), (readings(3), 0)]
    func list(_ seq: UInt8, _ count: UInt8?, at seconds: TimeInterval) -> (MeshWXMessage, TimeInterval) {
      (F.digest(seq: seq, nowMinutes: F.t0Minutes + UInt32(seconds / 60), entries: [], alertsSent: count), seconds)
    }
    #expect(!heardLive(gap + [list(4, 5, at: 10)]).numbering.hasDoubt, "ten seconds after the gap, unasked")
    #expect(heardLive(gap + [list(4, nil, at: 10)]).numbering.hasDoubt, "without a count it keeps the two minutes")
    #expect(!heardLive(gap + [list(6, 5, at: 10)]).numbering.hasDoubt, "it reveals a gap itself")
    #expect(!heardLive(gap + [list(90, 5, at: 7 * 3600)]).numbering.hasDoubt, "after a long silence")

    for (minutes, settles) in [(UInt32(3), true), (1, false)] {
      var state = heardLive(gap)
      _ = WeatherStateReducer.apply(
        F.digest(seq: 4, nowMinutes: F.t0Minutes + minutes, entries: [], alertsSent: 5), to: &state,
        receivedAt: F.t0.addingTimeInterval(600), isBacklog: true)
      #expect(state.numbering.hasDoubt == !settles, "from the queue, built \(minutes) minutes after the last heard live")
    }
  }

  @Test
  func `it settles nothing when cut, in doubt, unplaced or at a restart`() {
    let gap: [(MeshWXMessage, TimeInterval)] = [(readings(1), 0), (readings(3), 0)]
    let cut = heardLive(gap + [(F.digest(seq: 4, entries: heatAdvisories(24), alertsSent: 5), 10)])
    #expect(cut.numbering.hasDoubt)
    let inDoubt = heardLive([(F.warning(seq: 1), 0), (readings(3), 0), (F.digest(seq: 4, entries: [], alertsSent: 5), 10)])
    #expect(inDoubt.warnings[F.svw42] != nil)
    #expect(inDoubt.numbering.hasDoubt)
    let restart = heardLive(gap + [(F.digest(seq: 200, entries: [], alertsSent: 5), 10)])
    #expect(restart.numbering.unknown != nil)

    // Under a number already heard: it is held, and says nothing of what is missing.
    let unplaced = heardLive(gap + [(F.digest(seq: 1, nowMinutes: F.t0Minutes + 5, entries: [], alertsSent: 5), 300)])
    #expect(unplaced.digest != nil)
    #expect(unplaced.numbering.listPosition == nil)
    #expect(unplaced.numbering.hasDoubt)
  }

  @Test
  func `a late list settles only what is before it`() {
    let state = heardLive([
      (readings(1), 0), (readings(6), 2), (F.digest(seq: 4, entries: [], alertsSent: 5), 10)
    ])
    #expect(state.numbering.openNumbers.map(\.position) == [5])
    #expect(state.numbering.listPosition == 4)
    #expect(state.missedSince(at: F.t0.addingTimeInterval(60)) == F.t0)
  }

  @Test
  func `an earlier list of the same minute does not replace a later one`() {
    var state = heardLive([(readings(10), 0), (F.digest(seq: 12, entries: [(F.svw42, 45)]), 4)])
    #expect(state.missingFromDigest == [F.svw42])
    let changes = WeatherStateReducer.apply(
      F.digest(seq: 11, entries: []), to: &state, receivedAt: F.t0.addingTimeInterval(10))
    #expect(changes == [.lateArrival(seq: 11), .digestIgnoredOlder(builtMinutes: F.t0Minutes)])
    #expect(state.missingFromDigest == [F.svw42])
    #expect(state.digest?.digest.entries.count == 1)
  }

  @Test
  func `the two-minute rule judges each number by its own time`() {
    let state = heardLive([
      (readings(1), 0), (readings(3), 0), (readings(5), 170),
      (F.digest(seq: 6, nowMinutes: F.t0Minutes + 3, entries: []), 180)
    ])
    #expect(state.numbering.openNumbers.map(\.position) == [4])
    #expect(state.gapDetectedAt == F.t0.addingTimeInterval(170))
  }
}
