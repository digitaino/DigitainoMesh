import Foundation
import MeshWX

/// Which numbers of one bot's run this phone is missing, and what its alert count says about them
/// (spec §17.2, §17.4, §17.8).
///
/// A **place** is a packet's position in the bot's run: an integer that only grows, whose low byte is
/// the `seq` on the wire. A **carrier** is an alert list or a batch of readings that states
/// `alerts_sent`. An **open number** is a missing number nothing has explained. A **doubt** is an open
/// number, an ``unknown`` entry or a lost alert: while there is one, "no alerts" cannot be claimed.
///
/// What the count says is worked out when it is read, so an alert that arrives late changes it by
/// itself.
public struct WeatherNumbering: Sendable, Hashable, Codable {
  /// A number that did not arrive. A settled one is kept, so that its packet arriving late is
  /// recognised and raises nothing.
  public struct Missing: Sendable, Hashable, Codable {
    public var position: Int
    public var noticedAt: Date
    public var isSettled: Bool

    public init(position: Int, noticedAt: Date, isSettled: Bool = false) {
      self.position = position
      self.noticedAt = noticedAt
      self.isSettled = isSettled
    }
  }

  /// Anything at a place below `before` may be missing. Only a list ends it.
  public struct Unknown: Sendable, Hashable, Codable {
    public var before: Int
    /// Nil when the time is not known.
    public var noticedAt: Date?

    public init(before: Int, noticedAt: Date?) {
      self.before = before
      self.noticedAt = noticedAt
    }
  }

  /// A Warning or Cancel at a place below `before` never arrived.
  public struct Lost: Sendable, Hashable, Codable {
    public var before: Int
    public var noticedAt: Date?

    public init(before: Int, noticedAt: Date?) {
      self.before = before
      self.noticedAt = noticedAt
    }
  }

  /// The multi-packet answer heard last: the place of its first piece, and the places of its pieces
  /// heard or excused.
  public struct Answer: Sendable, Hashable, Codable {
    public var start: Int
    public var heard: [Int]

    public init(start: Int, heard: [Int]) {
      self.start = start
      self.heard = heard
    }
  }

  /// A message that stated the alert count.
  public struct Carrier: Sendable, Hashable, Codable {
    public var position: Int
    public var count: UInt8
    /// The earlier of the message's own time and its arrival.
    public var time: Date
    public var receivedAt: Date
    /// False when it cannot be compared with the carrier before it.
    public var follows: Bool

    public init(position: Int, count: UInt8, time: Date, receivedAt: Date, follows: Bool) {
      self.position = position
      self.count = count
      self.time = time
      self.receivedAt = receivedAt
      self.follows = follows
    }
  }

  /// What two consecutive carriers say about the numbers between them.
  enum Verdict: Sendable, Hashable {
    /// They cannot be compared.
    case none
    /// Every alert sent between them arrived.
    case equal
    /// More alerts were sent than arrived.
    case fewer
    /// More arrived than the count allows, which nothing explains.
    case more
  }

  /// Two consecutive carriers and what comparing them gives.
  struct Pair: Sendable, Hashable {
    var first: Carrier
    var second: Carrier
    var verdict: Verdict
    /// Alerts the bot sent between the two.
    var sent: Int
    /// Alerts received at a place between the two.
    var held: Int

    func spans(_ position: Int) -> Bool { position > first.position && position < second.position }
  }

  /// The place of `lastSeq`: `position & 255 == lastSeq` always. Nil with no `lastSeq`.
  public var position: Int?
  /// Ascending, at most ``numberWindow`` back.
  public var missing: [Missing]
  public var unknown: Unknown?
  /// From comparisons whose carriers are no longer kept.
  public var lost: Lost?
  /// Ascending.
  public var carriers: [Carrier]
  /// The places of the alerts received after the first carrier, ascending and distinct.
  public var alerts: [Int]
  /// The next carrier cannot be compared with the last one.
  public var isChainBroken: Bool
  public var answer: Answer?
  /// The place of the list held in `WeatherBotState.digest`. Nil when it is not known.
  public var listPosition: Int?

  /// How far back a missing number is tracked. Older ones join ``unknown``.
  static let numberWindow = 128
  static let alertLimit = 256
  /// The pieces of an answer remembered: twice the longest answer a bot sends.
  static let answerLimit = 16
  /// Two carriers this far apart or more are not compared.
  static let countWindow: TimeInterval = 6 * 60 * 60
  /// How long after the bot was last heard live a packet behind the newest is believed to be a late
  /// one. A bot leaves two seconds between packets, so inside it the number cannot have come round
  /// again.
  static let lateFillWindow: TimeInterval = 2 * 60
  /// How long a number that may only be late is not spoken of.
  static let cautionDelay: TimeInterval = 30

  public init(position: Int? = nil) {
    self.position = position
    missing = []
    unknown = nil
    lost = nil
    carriers = []
    alerts = []
    isChainBroken = false
    answer = nil
    listPosition = nil
  }

  /// The numbering of a state that holds none that can be used: it stands at `lastSeq`, and a gap
  /// known to be open there is something unknown that only a list can settle.
  init(lastSeq: UInt8?, hasGap: Bool, gapAt: Date?) {
    self.init(position: lastSeq.map(Int.init))
    if hasGap { raiseUnknown(at: gapAt) }
  }

  func agrees(with lastSeq: UInt8?) -> Bool {
    position.map { UInt8(truncatingIfNeeded: $0) } == lastSeq
  }

  // MARK: - What it says

  var pairs: [Pair] {
    var index = 0
    return zip(carriers, carriers.dropFirst()).map { first, second in
      while index < alerts.count, alerts[index] <= first.position { index += 1 }
      var held = 0
      while index < alerts.count, alerts[index] < second.position {
        index += 1
        held += 1
      }
      return Self.compare(first, second, held: held)
    }
  }

  static func compare(_ first: Carrier, _ second: Carrier, held: Int) -> Pair {
    let sent = Int(second.count &- first.count)
    let isComparable = second.follows && second.receivedAt >= first.time
      && second.receivedAt.timeIntervalSince(first.time) < countWindow
    let verdict: Verdict = if !isComparable {
      .none
    } else if held == sent {
      .equal
    } else {
      held < sent ? .fewer : .more
    }
    return Pair(first: first, second: second, verdict: verdict, sent: sent, held: held)
  }

  /// The missing numbers nothing has explained.
  public var openNumbers: [Missing] {
    let equal = pairs.filter { $0.verdict == .equal }
    return missing.filter { number in
      !number.isSettled && !equal.contains { $0.spans(number.position) }
    }
  }

  /// What the count says was lost, the comparisons no longer kept first.
  public var lostFacts: [Lost] {
    [lost].compactMap(\.self) + pairs.filter { $0.verdict == .fewer }.map {
      Lost(before: $0.second.position, noticedAt: $0.second.receivedAt)
    }
  }

  public var hasDoubt: Bool {
    unknown != nil || !openNumbers.isEmpty || !lostFacts.isEmpty
  }

  /// When the newest doubt with a known time was noticed.
  var newestDoubtAt: Date? {
    (openNumbers.map(\.noticedAt) + [unknown?.noticedAt].compactMap(\.self) + lostFacts.compactMap(\.noticedAt)).max()
  }

  /// Whether something noticed at `date` may still only be late at `now`. No time counts as old.
  static func isRecent(_ date: Date?, at now: Date) -> Bool {
    guard let date else { return false }
    let age = now.timeIntervalSince(date)
    return age >= 0 && age < cautionDelay
  }

  // MARK: - Changes

  /// Something at or below the newest place may be missing, noticed at `date`.
  mutating func raiseUnknown(at date: Date?) {
    unknown = Unknown(before: position.map { $0 + 1 } ?? 0, noticedAt: date)
  }

  /// Records every place between the newest and `place` as missing, and moves on to `place`.
  mutating func skip(to place: Int, at date: Date) {
    if let position, position + 1 < place {
      missing += (position + 1..<place).map { Missing(position: $0, noticedAt: date) }
    }
    position = place
  }

  /// Ends the comparisons held: what they settled stays settled, what they lost stays lost.
  private mutating func foldPairs(_ ended: [Pair]) {
    for pair in ended {
      switch pair.verdict {
      case .equal:
        for index in missing.indices where pair.spans(missing[index].position) { missing[index].isSettled = true }
      case .fewer:
        lost = Lost(
          before: max(lost?.before ?? pair.second.position, pair.second.position),
          noticedAt: max(lost?.noticedAt ?? pair.second.receivedAt, pair.second.receivedAt))
      case .none, .more:
        break
      }
    }
  }

  /// Drops what was known of the numbers so far, keeping the losses the count showed.
  mutating func forget(keepingMissing: Bool = false) {
    foldPairs(pairs)
    carriers = []
    alerts = []
    if !keepingMissing { missing = [] }
    answer = nil
    isChainBroken = false
  }

  /// An alert arrived at `place`.
  mutating func noteAlert(at place: Int) {
    guard let first = carriers.first, place > first.position, !alerts.contains(place) else { return }
    alerts.insert(place, at: alerts.firstIndex { $0 > place } ?? alerts.endIndex)
  }

  /// No carrier after `place` can be compared with one before it.
  mutating func breakChain(at place: Int) {
    if let index = carriers.firstIndex(where: { $0.position > place }) {
      carriers[index].follows = false
    } else {
      isChainBroken = true
    }
  }

  /// A message that stated the count arrived at `place`, late or not.
  mutating func noteCarrier(at place: Int, count: UInt8, time: Date, receivedAt: Date, isLate: Bool) {
    func carrier(follows: Bool) -> Carrier {
      Carrier(position: place, count: count, time: time, receivedAt: receivedAt, follows: follows)
    }
    guard isLate else {
      carriers.append(carrier(follows: !isChainBroken))
      isChainBroken = false
      return
    }
    guard let first = carriers.first, first.position < place else { return }
    if let index = carriers.firstIndex(where: { $0.position > place }) {
      carriers.insert(carrier(follows: carriers[index].follows), at: index)
    } else {
      carriers.append(carrier(follows: !isChainBroken))
    }
  }

  /// Piece `index` of an answer arrived at `place`, in the place its answer calls for. A bot numbers
  /// an answer's pieces one after another, so the one place missing before it is a piece of the same
  /// answer when every other place of the answer up to here was heard. With two missing, this may be a
  /// piece sent again and one of the two an alert: nothing is excused.
  mutating func notePiece(at place: Int, index: Int) {
    let start = place - index
    var heard = answer?.start == start ? answer?.heard ?? [] : []
    let gaps = (start..<place).filter { !heard.contains($0) }
    if !heard.contains(place) { heard.append(place) }
    if gaps.count == 1, let entry = missing.firstIndex(where: { $0.position == gaps[0] }) {
      missing[entry].isSettled = true
      heard.append(gaps[0])
    }
    answer = Answer(start: start, heard: Array(heard.sorted().suffix(Self.answerLimit)))
  }

  /// A list at `place` accounts for what was sent before it: everything, or only what was noticed
  /// missing before `limit`.
  mutating func settle(before place: Int, noticedBefore limit: Date? = nil) {
    func isSpokenFor(_ date: Date?) -> Bool {
      guard let limit, let date else { return true }
      return date < limit
    }
    for index in missing.indices where missing[index].position < place && isSpokenFor(missing[index].noticedAt) {
      missing[index].isSettled = true
    }
    if let held = unknown, held.before <= place, isSpokenFor(held.noticedAt) { unknown = nil }
    if let held = lost, held.before <= place, isSpokenFor(held.noticedAt) { lost = nil }
    guard let limit else {
      carriers.removeAll { $0.position < place }
      alerts.removeAll { $0 < place }
      return
    }
    let answered = Set(pairs.filter {
      $0.verdict == .fewer && $0.second.position <= place && $0.second.receivedAt < limit
    }.map(\.second.position))
    for index in carriers.indices where answered.contains(carriers[index].position) {
      carriers[index].follows = false
    }
  }

  /// Keeps every part within its bound. What no longer fits is folded into ``unknown`` or ``lost``,
  /// never dropped.
  mutating func trim() {
    guard let position else { return }
    let horizon = position - Self.numberWindow
    while carriers.count >= 2, carriers[1].position < horizon {
      foldPairs(Array(pairs.prefix(1)))
      carriers.removeFirst()
    }
    if missing.contains(where: { $0.position < horizon }) {
      for number in openNumbers where number.position < horizon {
        unknown = Unknown(
          before: max(unknown?.before ?? number.position + 1, number.position + 1),
          noticedAt: max(unknown?.noticedAt ?? number.noticedAt, number.noticedAt))
      }
      missing.removeAll { $0.position < horizon }
    }
    if let first = carriers.first {
      alerts.removeAll { $0 <= first.position }
    } else {
      alerts = []
    }
    if alerts.count > Self.alertLimit { forget(keepingMissing: true) }
  }
}

// MARK: - A bot's doubts, as the screens read them

extension WeatherBotState {
  /// Something this phone cannot account for is missing from this bot, noticed at `date`. Only a list
  /// ends it, and no time is shown for it.
  public mutating func raiseUnknown(at date: Date?) {
    numbering.raiseUnknown(at: date)
    updateNumberingMirrors()
  }

  /// Writes the two stored values an older app reads (``needsDigest``).
  mutating func updateNumberingMirrors() {
    needsDigest = numbering.hasDoubt
    gapDetectedAt = numbering.newestDoubtAt
  }

  /// Everything in doubt may still only be late: a packet the bot sends a second time comes 8 to 12
  /// seconds after the first. An unknown never waits, since nothing that arrives late settles it.
  public func isWaiting(at now: Date) -> Bool {
    guard numbering.unknown == nil, numbering.lost == nil, pendingUpgrades.isEmpty,
          missingWarnings(at: now).isEmpty else { return false }
    let times = numbering.openNumbers.map { Optional($0.noticedAt) } + numbering.lostFacts.map(\.noticedAt)
    return !times.isEmpty && times.allSatisfy { WeatherNumbering.isRecent($0, at: now) }
  }

  /// The bot's count shows that an alert was lost, and no number still on its way can be it.
  public func hasLostAlert(at now: Date) -> Bool {
    let facts = numbering.lostFacts
    guard !facts.isEmpty else { return false }
    return numbering.openNumbers.isEmpty || facts.contains { !WeatherNumbering.isRecent($0.noticedAt, at: now) }
  }

  /// When the list held was built, when everything missing was surely sent after it. Nil otherwise.
  public func missedSince(at now: Date) -> Date? {
    guard let digest, let listPosition = numbering.listPosition, numbering.unknown == nil,
          pendingUpgrades.isEmpty, missingWarnings(at: now).isEmpty else { return nil }
    let open = numbering.openNumbers
    guard !open.isEmpty, open.allSatisfy({ $0.position > listPosition }),
          !numbering.lostFacts.contains(where: { $0.before <= listPosition }) else { return nil }
    return digest.builtAt
  }

  /// When the next thing that may only be late has been missing long enough to be said.
  public func cautionDueAt(at now: Date) -> Date? {
    (numbering.openNumbers.map(\.noticedAt) + numbering.lostFacts.compactMap(\.noticedAt))
      .map { $0.addingTimeInterval(WeatherNumbering.cautionDelay) }
      .filter { $0 > now }
      .min()
  }
}
