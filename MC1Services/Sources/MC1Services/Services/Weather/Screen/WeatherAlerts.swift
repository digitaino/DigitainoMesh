import Foundation
import MeshWX

// MARK: - Placement

/// Where an alert sits relative to the place (docs/MESHWX_UI.md §7.1).
public enum WeatherAlertPlacement: Sendable, Hashable {
  /// Its polygon or one of its areas contains the place or passes within the place's
  /// uncertainty.
  case here
  /// Within 50 km; the direction is from the place towards the alert.
  case near(kilometres: Double, direction: MeshWXCompass)
  /// It names areas and the outlines are still loading.
  case checking
  /// Nothing to measure against: no polygon and no outline for an area that could be close.
  /// Never read as "not here".
  case unplaced
  case elsewhere

  public static let nearKilometres = 50.0
  /// An area the bundle has no outline for counts as possibly-here when its centroid is this
  /// close, or when it has no centroid either.
  static let unoutlinedReachKilometres = 150.0

  /// Whether the alert is a row on the card rather than a count in the footer.
  public var isCardRow: Bool {
    switch self {
    case .here, .near, .checking, .unplaced: true
    case .elsewhere: false
    }
  }

  /// The order among alerts of the same priority below *here*: an alert that may be here
  /// before one known to be near, before one known to be elsewhere.
  var sortOrder: Int {
    switch self {
    case .here: 0
    case .checking, .unplaced: 1
    case .near: 2
    case .elsewhere: 3
    }
  }

  public static func place(
    _ warning: MeshWXWarning,
    at place: WeatherPlace,
    geometry: any WeatherAreaGeometry,
    tables: MeshWXTables
  ) -> WeatherAlertPlacement {
    let point = place.coordinate
    let radius = place.uncertaintyKilometres

    if let polygon = warning.polygon, polygon.count >= 3 {
      // Storm-based products: the polygon is the warning; the county list is only what lies
      // under it.
      let distance = MeshWXGeometry.distanceKilometres(from: point, to: polygon)
      return classify(distance: distance, radius: radius, from: point, towards: WeatherGeo.centre(of: polygon))
    }

    let areas = tables.namedAreas(for: warning)
    guard !areas.isEmpty else { return .unplaced }
    guard geometry.isLoaded else { return .checking }

    var nearest: (distance: Double, ugc: String)?
    var unoutlinedWithinReach = false
    for area in areas {
      if let distance = geometry.distanceKilometres(from: point, toArea: area.ugc) {
        if nearest.map({ distance < $0.distance }) ?? true { nearest = (distance, area.ugc) }
      } else if let lat = area.lat, let lon = area.lon {
        let centroid = MeshWXCoordinate(latitude: lat, longitude: lon)
        if WeatherGeo.kilometres(point, centroid) <= unoutlinedReachKilometres { unoutlinedWithinReach = true }
      } else {
        unoutlinedWithinReach = true
      }
    }
    if let nearest, nearest.distance <= radius { return .here }
    if unoutlinedWithinReach { return .unplaced }
    guard let nearest else { return .unplaced }
    return classify(distance: nearest.distance, radius: radius, from: point, towards: geometry.centre(ofArea: nearest.ugc))
  }

  static func classify(
    distance: Double,
    radius: Double,
    from point: MeshWXCoordinate,
    towards target: MeshWXCoordinate?
  ) -> WeatherAlertPlacement {
    if distance <= radius { return .here }
    if distance <= nearKilometres {
      return .near(kilometres: distance, direction: target.map { WeatherGeo.direction(from: point, to: $0) } ?? .north)
    }
    return .elsewhere
  }
}

// MARK: - Priority

/// The fixed order alerts are listed in (docs/MESHWX_UI.md §7.2). Severity from the
/// significance letter alone would put a tornado warning behind a flood advisory that expires
/// sooner.
public enum WeatherAlertPriority {
  /// Lower is more urgent.
  public static func rank(_ warning: MeshWXWarning, tables: MeshWXTables) -> Int {
    rank(vtec: tables.vtec(for: warning.event) ?? "", floodDamage: warning.floodDamage, tornado: warning.tornado)
  }

  /// The rank of an event alone, for a warning known only by its identity: as though it carried
  /// no tags.
  public static func rank(event: UInt8, tables: MeshWXTables) -> Int {
    rank(vtec: tables.vtec(for: event) ?? "", floodDamage: .none, tornado: .none)
  }

  private static func rank(vtec: String, floodDamage: MeshWXFloodDamage, tornado: MeshWXTornadoTag) -> Int {
    switch vtec {
    case "TO.W": return 0
    case "EW.W": return 1
    case "FF.W" where floodDamage == .catastrophic: return 2
    case "SV.W" where tornado != .none: return 3
    case "FF.W": return 4
    case "SV.W": return 5
    default:
      switch MeshWXSeverity(vtec: vtec) {
      case .warning: return 6
      case .watch: return 7
      case .advisory: return 8
      case .statement: return 9
      case nil: return 10
      }
    }
  }

  public static func isTornadoWarning(_ warning: MeshWXWarning, tables: MeshWXTables) -> Bool {
    tables.vtec(for: warning.event) == "TO.W"
  }
}

// MARK: - Items

/// One alert as the screen lists it: the union across bots, placed and ranked.
public struct WeatherAlertItem: Sendable, Hashable, Identifiable {
  public enum Kind: Sendable, Hashable {
    case active
    /// Cancelled as upgraded; the replacement has not been received.
    case upgradedAwaitingReplacement(cancelledAt: Date)
    /// Covered the place and passed its expiry in the last 15 minutes with no update: kept,
    /// because a phone clock ahead of the bot's would otherwise end it early.
    case expiredRecently
    /// A copy another bot's cancel ended (`WeatherCrossBot.ending`, phase 2): the cancelling bot
    /// was in range and carries the warning's ground, and the copy was issued before the cancel.
    /// Not in force, whoever is still sending it — WX-AUS's feed five hours behind repeats what
    /// WX-SAT cancelled at noon — so it is a note about what ended, like an expired one, and it
    /// never notifies. `botID` is the bot whose cancel ended it.
    case ended(endedAt: Date, botID: UInt16)
  }

  public var identity: MeshWXWarningIdentity
  public var warning: MeshWXWarning
  public var kind: Kind
  public var placement: WeatherAlertPlacement
  public var rank: Int
  /// Every bot holding a copy; the alert's detail names them all, each with its four hex digits
  /// (phase 2), because a name alone is self-asserted.
  public var botIDs: [UInt16]
  public var receivedAt: Date
  /// When it takes effect (spec §3, revision 12), from the stored copy rather than recomputed from
  /// the wire's expiry-relative field. Nil when it is in effect from its issuance — or the bot did
  /// not say — which is every warning before revision 12. A start still ahead is what makes an
  /// alert read "from Wed 19:00 until Fri 19:00" instead of counting down to an end that has not
  /// begun; it changes nothing about where the alert sorts or whether it covers the place.
  public var beginsAt: Date?
  /// The bot whose copy is shown (phase 2); nil reads as the first of ``botIDs``.
  public var shownBotID: UInt16?

  public var id: MeshWXWarningIdentity { identity }
  public var expiresAt: Date { Date(unixMinutes: warning.expiresMinutes) }
  /// The bot whose copy is shown.
  public var botID: UInt16? { shownBotID ?? botIDs.first }

  /// A note about what ended rather than something to act on: expired, or ended by a cancel.
  public var isEnded: Bool {
    switch kind {
    case .expiredRecently, .ended: true
    default: false
    }
  }
}

public enum WeatherAlertItems {
  public static let expiredHold: TimeInterval = 15 * 60

  /// Every alert held by any bot, one item per identity, placed against the place and sorted.
  ///
  /// Two bots can hold different copies of one warning (spec §20). Which one is shown is
  /// ``WeatherCrossBot/prefers(_:over:)`` (phase 2, spec §20): one still in force — not expired,
  /// and not ended by another bot's trusted cancel — over one that is not; then a copy from a bot
  /// heard live in the last two hours over a later expiry from one that has not been; then the
  /// later expiry, which is how a bot that heard the extension beats one that did not. A copy
  /// another bot's cancel ended is `.ended`: kept as a row where the place is, like a warning that
  /// just expired, and never as active. An upgrade marker stands in only when no bot holds a copy
  /// of the warning at all.
  ///
  /// Order: anything *here* first, then by priority whatever the placement — a Tornado Warning
  /// 20 km away above a Heat Advisory whose outlines are still loading — then checking/unplaced
  /// before near before elsewhere, then the soonest expiry. A covering alert that just expired
  /// comes last: it is a note about what ended, not something to act on.
  ///
  /// With no place, placement is `.elsewhere` for everything — the card lists them without
  /// claiming any is here.
  public static func make(
    states: [UInt16: WeatherBotState],
    place: WeatherPlace?,
    geometry: any WeatherAreaGeometry,
    tables: MeshWXTables,
    now: Date
  ) -> [WeatherAlertItem] {
    struct Candidate {
      var stored: WeatherStoredWarning
      var kind: WeatherAlertItem.Kind
      var botID: UInt16
      var isLive = false
      var liveHeardAt: Date?
      var botIDs: Set<UInt16>
      /// The start from the first bot, in bot order, whose copy states one: the shown copy's own
      /// wins below, and this stands in when that copy came from a bot that said nothing.
      var anyBeginsAt: Date?
    }
    var candidates: [MeshWXWarningIdentity: Candidate] = [:]
    // Bot order fixed, so which copy wins a full tie does not depend on dictionary order.
    let botIDs = states.keys.sorted()
    let areaCentre = WeatherService.areaCentres(tables)

    for botID in botIDs {
      guard let state = states[botID] else { continue }
      let isLive = WeatherCrossBot.isLive(state, now: now)
      for stored in state.warnings.values {
        let isExpired = stored.isExpired(at: now)
        let withinHold = now.timeIntervalSince(stored.expiresAt) <= expiredHold
        let ending = WeatherCrossBot.ending(of: stored, in: states, areaCentre: areaCentre)
        let kind: WeatherAlertItem.Kind
        if let ending {
          guard !isExpired || withinHold else { continue }
          kind = .ended(endedAt: ending.endedAt, botID: ending.botID)
        } else if !isExpired {
          kind = .active
        } else if withinHold {
          kind = .expiredRecently
        } else {
          continue
        }
        let copy = Candidate(
          stored: stored, kind: kind, botID: botID, isLive: isLive, liveHeardAt: state.lastLiveHeardAt,
          botIDs: [botID], anyBeginsAt: stored.beginsAt)
        guard var held = candidates[stored.identity] else {
          candidates[stored.identity] = copy
          continue
        }
        held.botIDs.insert(botID)
        held.anyBeginsAt = held.anyBeginsAt ?? stored.beginsAt
        if WeatherCrossBot.prefers(
          (kind == .active, isLive, state.lastLiveHeardAt, stored),
          over: (held.kind == .active, held.isLive, held.liveHeardAt, held.stored)) {
          held.stored = stored
          held.kind = kind
          held.botID = botID
          held.isLive = isLive
          held.liveHeardAt = state.lastLiveHeardAt
        }
        candidates[stored.identity] = held
      }
    }

    var markers: [MeshWXWarningIdentity: Candidate] = [:]
    for botID in botIDs {
      guard let state = states[botID] else { continue }
      for (identity, pending) in state.pendingUpgrades where candidates[identity] == nil {
        let stored = WeatherStoredWarning(
          warning: pending.warning, receivedAt: pending.cancelledAt,
          beginsAt: pending.warning.beginsMinutes.map { Date(unixMinutes: $0) })
        let kind = WeatherAlertItem.Kind.upgradedAwaitingReplacement(cancelledAt: pending.cancelledAt)
        guard var held = markers[identity] else {
          markers[identity] = Candidate(stored: stored, kind: kind, botID: botID, botIDs: [botID])
          continue
        }
        held.botIDs.insert(botID)
        if pending.cancelledAt > held.stored.receivedAt {
          held.stored = stored
          held.kind = kind
          held.botID = botID
        }
        markers[identity] = held
      }
    }
    candidates.merge(markers) { warning, _ in warning }

    let items: [WeatherAlertItem] = candidates.values.compactMap { candidate in
      let placement = place.map {
        WeatherAlertPlacement.place(candidate.stored.warning, at: $0, geometry: geometry, tables: tables)
      } ?? .elsewhere
      // An expired or cancelled alert is only worth a row where it mattered.
      switch candidate.kind {
      case .expiredRecently, .ended: if placement != .here { return nil }
      default: break
      }
      return WeatherAlertItem(
        identity: candidate.stored.identity,
        warning: candidate.stored.warning,
        kind: candidate.kind,
        placement: placement,
        rank: WeatherAlertPriority.rank(candidate.stored.warning, tables: tables),
        botIDs: candidate.botIDs.sorted(),
        receivedAt: candidate.stored.receivedAt,
        // The shown copy's start, else another bot's: a start is a fact about the product, and a
        // copy from a bot older than revision 12 saying nothing is not a copy saying it began.
        beginsAt: candidate.stored.beginsAt ?? candidate.anyBeginsAt,
        shownBotID: candidate.botID
      )
    }
    return items.sorted { lhs, rhs in
      let lhsExpired = lhs.isEnded
      let rhsExpired = rhs.isEnded
      if lhsExpired != rhsExpired { return rhsExpired }
      let lhsHere = lhs.placement == .here
      let rhsHere = rhs.placement == .here
      if lhsHere != rhsHere { return lhsHere }
      if lhs.rank != rhs.rank { return lhs.rank < rhs.rank }
      if lhs.placement.sortOrder != rhs.placement.sortOrder { return lhs.placement.sortOrder < rhs.placement.sortOrder }
      if lhs.expiresAt != rhs.expiresAt { return lhs.expiresAt < rhs.expiresAt }
      if lhs.identity.etn != rhs.identity.etn { return lhs.identity.etn < rhs.identity.etn }
      return WeatherStateReducer.identityOrder(lhs.identity, rhs.identity)
    }
  }
}

// MARK: - Folding

/// The alerts card's rows (docs/MESHWX_UI.md §7.3): at most `limit`, plus "N more".
///
/// The dangerous ones are never folded, wherever they are: the six storm warnings at the top of
/// the priority order (`WeatherAlertPriority.rank` 0–5), and an upgrade whose replacement has
/// not arrived — the replacement is worse than what it replaced, and this row is all the phone
/// has of it. Only other items past the limit fold. Order is kept.
public enum WeatherAlertFolding {
  /// Tornado, Extreme Wind, catastrophic Flash Flood, tornado-tagged Severe Thunderstorm, Flash
  /// Flood and Severe Thunderstorm Warnings.
  public static let neverFoldedRank = 5

  public static func fold(
    _ items: [WeatherAlertItem],
    limit: Int = 2,
    tables: MeshWXTables
  ) -> (rows: [WeatherAlertItem], folded: Int) {
    let rows = items.enumerated().compactMap { offset, item -> WeatherAlertItem? in
      offset < limit || isNeverFolded(item, tables: tables) ? item : nil
    }
    return (rows, items.count - rows.count)
  }

  public static func isNeverFolded(_ item: WeatherAlertItem, tables: MeshWXTables) -> Bool {
    if case .upgradedAwaitingReplacement = item.kind { return true }
    return WeatherAlertPriority.rank(item.warning, tables: tables) <= neverFoldedRank
  }
}

// MARK: - Status line

/// The one line that says what the alerts card can and cannot claim (docs/MESHWX_UI.md §7.4).
/// Evaluated top to bottom; the first condition that holds wins.
public enum WeatherAlertStatus: Sendable, Hashable {
  case noPlace
  /// The place is outside every bot's area, on the bots' own complete statements (spec §10) or,
  /// for a bot that has stated nothing, on its station footprint.
  case outOfCoverage
  /// No alert list from any bot covering the place.
  case notChecked
  /// The bot has never received anything from its home office (`feed_health` 255): new alerts
  /// may not reach it at all.
  case feedNeverReceived
  case radioOffline(listAsOf: Date)
  /// A bot covering the place lists an alert that no bot has brought this phone. `botID` is that bot,
  /// here and in the next two: the line names it and its Ask asks it (``gapBot(among:states:sourceBotID:listBotID:now:where:)``).
  case listedAlert(botID: UInt16, identity: MeshWXWarningIdentity)
  /// The bot's own count shows that a Warning or Cancel was lost.
  case lostAlert(botID: UInt16)
  case listOld(asOf: Date)
  /// Something from the bot was missed and nobody knows what. `since` is when its list was built, when
  /// everything missing was surely sent after it. `showsNone`: that list still says there was nothing
  /// here at that time. `isWaiting`: all of it may only be late, so nothing is said of it yet.
  case missedSomething(botID: UInt16, since: Date?, showsNone: Bool, isWaiting: Bool)
  case locationOld(since: Date)
  /// No bot's evidence places this place: none has stated its coverage or sent a multi-station
  /// batch in the last day, a statement's lists were cut, or the outlines have not loaded. The
  /// list that arrived may be for somewhere else entirely, and "no alerts" cannot be claimed
  /// from it.
  case coverageUnknown
  /// A bot answering for the place states its offices, with the office-cut flag clear, and the
  /// place's forecast office is not among them.
  case officeMayNotBeCovered(office: String)
  /// Alerts here, near, still being placed, or unplaceable: the rows say it.
  case rowsSpeak
  /// Nothing from the bot's home office for over four hours (spec §5). Normal for a quiet office
  /// overnight and also what a broken feed looks like, so it withholds "none" and the check
  /// without saying anything is wrong; below every status that asks for something.
  case feedQuiet(minutesSinceProduct: Int)
  case noneHere(elsewhere: Int, asOf: Date)
  /// The green check: no alert received, and this phone would have received one.
  case clear(asOf: Date)

  /// Three hours between scheduled lists, plus a quarter of an hour for a late broadcast.
  public static let listFreshFor: TimeInterval = 3 * 60 * 60 + 15 * 60
  /// A bot's missed messages count only while it was heard live this recently (phase 2): a gap in
  /// the stream of a bot that has been out of range for days is no news about the alerts here,
  /// and nothing this phone asks will reach it.
  public static let gapWindow: TimeInterval = 3 * 60 * 60

  /// The bot the line is about, for the statuses that are about one.
  public var namedBotID: UInt16? {
    switch self {
    case let .listedAlert(botID, _), let .lostAlert(botID), let .missedSomething(botID, _, _, _): botID
    default: nil
    }
  }

  public static func evaluate(
    place: WeatherPlace?,
    coverage: WeatherCoverage,
    states: [UInt16: WeatherBotState],
    items: [WeatherAlertItem],
    isRadioConnected: Bool,
    sessionStartedAt: Date?,
    tables: MeshWXTables,
    now: Date,
    sourceBotID: UInt16? = nil
  ) -> WeatherAlertStatus {
    guard let place else { return .noPlace }
    // Only a bot's own complete statement (spec §10), or its station footprint where it has
    // stated nothing, can put a place outside an area. A list the bot had to cut means "not
    // listed", which is `.unknown` and lands on `coverageUnknown` below.
    let verdict = coverage.verdict(for: place)
    if verdict == .outside { return .outOfCoverage }

    // Where no bot's area is known to cover the place, every bot's list is considered, which is
    // enough to say what is wrong with the list — but never enough for calm (`coverageUnknown`).
    let covering = coverage.botIDs(covering: place)
    let relevantIDs = states.keys.filter { covering.isEmpty || covering.contains($0) }.sorted()
    let relevant = relevantIDs.compactMap { states[$0] }
    let withDigest = relevant.compactMap { state in state.digest.map { (state, $0) } }
    guard let (listState, digest) = withDigest.max(by: { $0.1.builtAt < $1.1.builtAt }) else { return .notChecked }

    if digest.feed == .neverReceived { return .feedNeverReceived }
    if !isRadioConnected { return .radioOffline(listAsOf: digest.builtAt) }
    func isOld(_ list: WeatherStoredDigest) -> Bool {
      now.timeIntervalSince(list.builtAt) > listFreshFor || (sessionStartedAt.map { list.receivedAt < $0 } ?? true)
    }
    func gapBot(where test: (WeatherBotState) -> Bool) -> UInt16? {
      Self.gapBot(
        among: relevantIDs, states: states, sourceBotID: sourceBotID,
        listBotID: isOld(digest) ? nil : listState.botID, now: now, where: test)
    }
    let held = heldIdentities(in: states, at: now)
    func listed(_ state: WeatherBotState) -> MeshWXWarningIdentity? {
      listedAlert(of: state, held: held, tables: tables, at: now)
    }
    if let botID = gapBot(where: { listed($0) != nil }), let identity = states[botID].flatMap(listed) {
      return .listedAlert(botID: botID, identity: identity)
    }
    if let botID = gapBot(where: { $0.hasLostAlert(at: now) }) { return .lostAlert(botID: botID) }
    if isOld(digest) { return .listOld(asOf: digest.builtAt) }

    let base = whenNothingIsMissed(
      place: place, verdict: verdict, coverage: coverage, digest: digest, items: items)
    guard let botID = gapBot(where: { hasMissedMessages($0, at: now) && !$0.isWaiting(at: now) })
      ?? gapBot(where: { hasMissedMessages($0, at: now) }), let state = states[botID]
    else { return base }
    let isCalm: Bool = switch base {
    case .clear, .noneHere: true
    case .rowsSpeak:
      !items.contains { !$0.isEnded && [.here, .checking, .unplaced].contains($0.placement) }
    default: false
    }
    let since = state.missedSince(at: now)
    let showsNone = isCalm && since != nil && state.digest.map { !isOld($0) } ?? false
    if state.isWaiting(at: now) {
      // It says nothing of the alerts here, so there is nothing to qualify yet.
      if !isCalm { return base }
      if showsNone { return .missedSomething(botID: botID, since: since, showsNone: true, isWaiting: true) }
    }
    return .missedSomething(botID: botID, since: since, showsNone: showsNone, isWaiting: false)
  }

  /// The status of a place whose bots missed nothing and whose list is fresh.
  private static func whenNothingIsMissed(
    place: WeatherPlace, verdict: WeatherCoverageVerdict, coverage: WeatherCoverage,
    digest: WeatherStoredDigest, items: [WeatherAlertItem]
  ) -> WeatherAlertStatus {
    if place.kind == .lastKnown, let locatedAt = place.locatedAt { return .locationOld(since: locatedAt) }
    if verdict == .unknown { return .coverageUnknown }

    // The office claim rests on the bot's own coverage message and nothing weaker
    // (docs/MESHWX_UI.md §3.1 I-B18): stated offices, the office-cut flag clear, and the place's
    // office not among them. The offices a bot has *shown* are whichever products happen to be
    // active this hour — the weather, not the coverage — and a quiet hour turned the bot's own
    // home county into "may not be covered".
    if let office = coverage.uncarriedOffice(for: place) {
      return .officeMayNotBeCovered(office: office)
    }

    if items.contains(where: { $0.placement.isCardRow }) { return .rowsSpeak }
    if case let .quiet(minutes) = digest.feed { return .feedQuiet(minutesSinceProduct: minutes) }
    let elsewhere = items.filter { $0.placement == .elsewhere }.count
    if elsewhere > 0 { return .noneHere(elsewhere: elsewhere, asOf: digest.builtAt) }
    return .clear(asOf: digest.builtAt)
  }

  /// Whether a bot's state has something outstanding at `now`: a doubt in its numbering
  /// (`WeatherNumbering.hasDoubt`), a warning its list named that still counts as missing
  /// (`WeatherBotState.missingWarnings(at:)`), or an upgrade whose replacement never came.
  public static func hasMissedMessages(_ state: WeatherBotState, at now: Date) -> Bool {
    state.numbering.hasDoubt || !state.pendingUpgrades.isEmpty || !state.missingWarnings(at: now).isEmpty
  }

  /// The identities any bot's state holds unexpired at `now`.
  public static func heldIdentities(
    in states: [UInt16: WeatherBotState], at now: Date
  ) -> Set<MeshWXWarningIdentity> {
    Set(states.values.flatMap { $0.warnings.values.filter { !$0.isExpired(at: now) }.map(\.identity) })
  }

  /// The alert to name among those a bot lists and this phone does not have from any bot, the most
  /// important first. `held` is ``heldIdentities(in:at:)``.
  static func listedAlert(
    of state: WeatherBotState, held: Set<MeshWXWarningIdentity>, tables: MeshWXTables, at now: Date
  ) -> MeshWXWarningIdentity? {
    state.missingWarnings(at: now)
      .filter { !held.contains($0) }
      .min { WeatherAlertRequests.isAskedBefore($0, $1, placeOffice: nil, tables: tables) }
  }

  /// The bot a line about something missed is about (phase 2): among `botIDs`, those heard live in the
  /// last ``gapWindow`` that pass `test`, the source first when it is one of them, else the one heard
  /// live most recently. Nil when none.
  ///
  /// - Parameter listBotID: the bot whose list the status rests on, while that list is not old. The
  ///   window does not apply to it: what is shown is its word, so its doubts count.
  static func gapBot(
    among botIDs: [UInt16], states: [UInt16: WeatherBotState], sourceBotID: UInt16?,
    listBotID: UInt16?, now: Date, where test: (WeatherBotState) -> Bool
  ) -> UInt16? {
    let gapped = botIDs.filter { botID in
      guard let state = states[botID] else { return false }
      let isInRange = state.lastLiveHeardAt.map { now.timeIntervalSince($0) <= gapWindow } ?? false
      return (isInRange || botID == listBotID) && test(state)
    }
    if let sourceBotID, gapped.contains(sourceBotID) { return sourceBotID }
    return gapped.max { lhs, rhs in
      (states[lhs]?.lastLiveHeardAt ?? .distantPast) < (states[rhs]?.lastLiveHeardAt ?? .distantPast)
    }
  }

  /// Whether a warning shows that the bot carries its issuer's forecast office. A national
  /// centre's product covers many offices' areas and shows none of them. Nor does a tornado or
  /// severe thunderstorm watch under office 0: a revision 2 bot, whose bundle had no Storm
  /// Prediction Center, sent its watches as office 0, which reads as Albuquerque.
  ///
  /// Not what `.officeMayNotBeCovered` rests on: since spec revision 4 a bot states its offices
  /// itself (`WeatherCoverage.uncarriedOffice`), which is evidence, and the offices seen on
  /// warnings are not. This stays as the rule for reading the issuer of a warning that arrived
  /// (docs/MESHWX_UI.md §3.1 I-B18, §14 Q2).
  static func showsOffice(_ identity: MeshWXWarningIdentity, tables: MeshWXTables) -> Bool {
    if tables.isNationalCentre(identity.office) { return false }
    if identity.office == 0, let vtec = tables.vtec(for: identity.event), vtec == "TO.A" || vtec == "SV.A" {
      return false
    }
    return true
  }
}
