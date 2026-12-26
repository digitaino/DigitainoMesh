import Foundation
import MeshWX

/// A radar ask of this phone: what for, and what the map showed when it was tapped
/// (docs/MESHWX_UI.md §18.2).
public struct WeatherRadarAsked: Sendable, Hashable {
  /// The patch asked for.
  public var tile: MeshWXRadarTile
  public var request: WeatherRequest
  /// Where the map stood at the tap, which is where Show goes. Nil for an ask made on Now.
  public var spot: WeatherRadarGround.Spot?
  /// For an ask made on Now the place it was made for: Show goes to its home view, whatever place is selected by then.
  public var home: MeshWXCoordinate?
  /// What the title named at the tap; for an ask made on Now, the place.
  public var name: String?
  public var sentAt: Date
  /// When the same request went to a second weather radio. Until that one has settled the ask is still
  /// on the air, whatever the first came to.
  public var reaskedAt: Date?
  /// Shown, or its ground was on screen with the outcome: no notice any more. Its outcome is still said over
  /// its own ground.
  public var isSeen: Bool

  public init(
    tile: MeshWXRadarTile, request: WeatherRequest, spot: WeatherRadarGround.Spot?, home: MeshWXCoordinate? = nil,
    name: String?, sentAt: Date, reaskedAt: Date? = nil, isSeen: Bool = false
  ) {
    self.tile = tile
    self.request = request
    self.spot = spot
    self.home = home
    self.name = name
    self.sentAt = sentAt
    self.reaskedAt = reaskedAt
    self.isSeen = isSeen
  }

  /// The part of the view a patch has to fill, or the part of the patch that has to be in the view, to be on
  /// screen without the middle.
  public static let leastView = 0.25
  public static let leastPatch = 0.5
  /// Minutes before a refusal for asking again so soon within which the picture it speaks of was heard: the
  /// weather radio's five, and the time on the way.
  public static let fallbackHeardMinutes = 6

  /// What the weather radio sends when it has no picture of the finest patch. Nil for any other size.
  public var fallback: MeshWXRadarTile? { WeatherRadarSquare.fallback(of: tile) }

  /// A picture of this patch answers the ask.
  public func isAnswered(by patch: MeshWXRadarTile) -> Bool { patch == tile || patch == fallback }

  /// A picture that answers it has come since the ask went out.
  public func hasCome(in tiles: [WeatherStoredRadarTile]) -> Bool {
    tiles.contains { isAnswered(by: $0.tile) && $0.receivedAt >= sentAt }
  }

  /// The weather radio had no picture of the finest patch and sent the closest one.
  public func fellBack(in tiles: [WeatherStoredRadarTile]) -> Bool {
    guard request.asksFineRadar else { return false }
    let come = tiles.filter { $0.receivedAt >= sentAt }
    return come.contains { $0.tile == fallback } && !come.contains { $0.tile == tile }
  }

  /// The ground asked for is on screen, so that a small move of the map while waiting changes nothing.
  public func isOnScreen(_ ground: WeatherRadarGround) -> Bool { Self.isOnScreen(tile, ground) }

  /// The same for any patch, such as that of a last hour still arriving.
  public static func isOnScreen(_ tile: MeshWXRadarTile, _ ground: WeatherRadarGround) -> Bool {
    if tile.holds(ground.middle) || ground.share(of: tile) >= leastView { return true }
    let patch = WeatherRadarRectangle(tile)
    let seen = [-360.0, 0, 360].compactMap { turn in
      patch.overlap(WeatherRadarRectangle(
        level: .none, south: ground.box.south, west: ground.box.west + turn,
        north: ground.box.north, east: ground.box.east + turn))?.area
    }.reduce(0, +)
    return seen >= leastPatch * patch.area
  }

  /// `status`, the request's own, while it is the first weather radio's outcome and a second one is being
  /// asked: the ask is on the air.
  fileprivate func corrected(_ status: WeatherRequestStatus) -> WeatherRequestStatus {
    guard let reaskedAt, case let .settled(_, at) = status, at <= reaskedAt else { return status }
    return .pending(attempt: 0, sentAt: reaskedAt)
  }

  /// Which of this phone's asks the line speaks of: the one on the air, else the one with the newest outcome
  /// that has something to say here.
  ///
  /// - Parameter asks: each with the status of its request, the last one first.
  public static func leading(
    _ asks: [(asked: WeatherRadarAsked, status: WeatherRequestStatus)], on ground: WeatherRadarGround
  ) -> WeatherRadarAsked? {
    func settledAt(_ status: WeatherRequestStatus) -> Date? {
      if case let .settled(_, at) = status { at } else { nil }
    }
    let all = asks.map { (asked: $0.asked, status: $0.asked.corrected($0.status)) }
    if let pending = all.first(where: { if case .pending = $0.status { true } else { false } }) { return pending.asked }
    let settled = all.filter { settledAt($0.status) != nil && (!$0.asked.isSeen || $0.asked.isOnScreen(ground)) }
      .max { (settledAt($0.status) ?? .distantPast) < (settledAt($1.status) ?? .distantPast) }
    return settled?.asked ?? asks.first?.asked
  }
}

/// What the line under the radar page's Get button says, the only place that says what became of an ask,
/// as a value without its words (docs/MESHWX_UI.md §18.2).
public enum WeatherRadarAskLine: Sendable, Hashable {
  /// The ask for ground on screen: pending or settled.
  case own(WeatherRequestStatus)
  /// The last hour of ground on screen is still arriving.
  case lastHour
  case blocked(WeatherRequestBlock)
  /// Radar for ground not on screen is on its way.
  case elsewherePending(name: String)
  /// Something else is on the air.
  case waiting
  /// Tapped within five seconds of the last send.
  case tooSoon
  /// The answer brought a picture that was not new when it came: the weather radio has none newer.
  case newest
  /// The answer brought a picture that lies mostly under a newer one.
  case behind
  /// Radar for ground not on screen came. Without a name when it has none, or the title's own.
  case elsewhereArrived(name: String?)
  case elsewhereMissing(name: String?)
  /// A picture somebody else asked for took the middle from one with smaller cells.
  case wider
  /// The weather radio has been silent since then.
  case quiet(Date)
  /// Play is running, or stopped on an older time.
  case lastHourShown
  /// The middle has no picture.
  case gray
  /// The middle's picture is not old, and much of the rest is. With the details shown, which say so
  /// themselves, the line is that of ``idle``.
  case someOld
  /// Nothing has happened, and the middle has a picture. The line has room for the reading, or for how often
  /// pictures are made while the details are shown.
  case idle

  /// What an answer brought on the map.
  public enum Brought: Sendable, Hashable {
    /// A picture made shortly before it came.
    case fresh
    /// A picture that was already ``newestFromMinutes`` old when it came.
    case newest
    /// A picture that lies mostly under a newer one.
    case behind
  }

  /// Minutes from which a picture that has just come is worth calling the newest there is.
  public static let newestFromMinutes = 10
  /// The part of an answer's ground in the view that has to be drawn from it.
  static let leastDrawn = 0.5

  /// What the answer to `asked` brought on the map, or nil when it brought nothing there: for any other
  /// outcome, an answer with nothing new, and a last hour of only older pictures.
  ///
  /// - Parameters:
  ///   - status: that of `asked.request`.
  ///   - isUnchanged: the answer held what the phone had already.
  ///   - ground: where the picture is judged.
  public static func brought(
    by asked: WeatherRadarAsked?, status: WeatherRequestStatus?, isUnchanged: Bool, tiles: [WeatherStoredRadarTile],
    mosaic: WeatherRadarMosaic, on ground: WeatherRadarGround
  ) -> Brought? {
    guard case .settled(.answered, _)? = status, !isUnchanged, let asked else { return nil }
    /// The newest picture of a patch that has come since the ask.
    func newest(of patch: MeshWXRadarTile) -> WeatherStoredRadarTile? {
      tiles.filter { $0.tile == patch && $0.receivedAt >= asked.sentAt }.min { WeatherRadarMosaic.isNewer($0, than: $1) }
    }
    guard let came = newest(of: asked.tile) ?? asked.fallback.flatMap(newest) else { return nil }
    let there = ground.points.filter { came.knownGround.holds($0) }.compactMap(mosaic.picture(at:))
    let drawn = there.count { $0 == came }
    let isCovered = !there.isEmpty && Double(drawn) < leastDrawn * Double(there.count)
    if case .radarLoop = asked.request {
      // The pictures of an hour are older than the one shown, and are no news of the newest.
      if isCovered || drawn == 0 { return nil }
    } else if isCovered, there.contains(where: { $0.takenMinutes > came.takenMinutes }) {
      return .behind
    }
    let age = WeatherRadarAge.make(takenMinutes: came.takenMinutes, now: came.receivedAt)
    return age.minutes >= newestFromMinutes ? .newest : .fresh
  }

  /// Whether a picture that has just come took the middle from one of a smaller patch, so that the cells there
  /// are larger than before.
  ///
  /// - Parameters:
  ///   - isAnswer: it answers an ask of this phone, and its taker expects it.
  ///   - before: the mosaic without it.
  public static func isWider(
    _ after: WeatherRadarMosaic, than before: WeatherRadarMosaic, at middle: MeshWXCoordinate, isAnswer: Bool
  ) -> Bool {
    guard !isAnswer, let was = before.picture(at: middle), let shown = after.picture(at: middle) else { return false }
    return shown != was && shown.tile.zoom > was.tile.zoom
  }

  /// Whether that is still news here, and would be put right by a sharper picture.
  ///
  /// - Parameters:
  ///   - wider: the last picture for which ``isWider(_:than:at:isAnswer:)`` held.
  ///   - shown: the picture drawn in the middle. Over any other the sentence would not be true.
  public static func isWiderNews(
    _ wider: WeatherStoredRadarTile?, shown: WeatherStoredRadarTile?, aim: WeatherRadarAim, now: Date
  ) -> Bool {
    guard let wider, let shown, wider.tile == shown.tile, wider.takenMinutes == shown.takenMinutes, aim.isMiddleCoarse
    else { return false }
    return now.timeIntervalSince(wider.receivedAt) < WeatherRequestStatus.outcomeLifetime
  }

  /// The first that holds.
  ///
  /// - Parameters:
  ///   - asked: the ask to speak of (``WeatherRadarAsked/leading(_:on:)``).
  ///   - askedStatus: that of `asked.request`. Outcomes past their lifetime are not settled any more
  ///     (``WeatherRequestStatus/resolve(request:block:pending:outcomes:now:)``).
  ///   - isOnScreen: the ground of `asked` is on screen.
  ///   - title: what the title names, so that a second Houston is never named under the first.
  ///   - arriving: the patch whose last hour is still arriving.
  ///   - block: why nothing can be asked at all.
  ///   - isOtherPending: a request for something else is on the air.
  ///   - isTooSoon: the last tap came too soon after the last send.
  ///   - brought: what the answer brought on the map
  ///     (``brought(by:status:isUnchanged:tiles:mosaic:on:)``). A picture that is there to see needs no words.
  ///   - quietSince: when the weather radio was last heard, while it counts as silent.
  ///   - isRunning: Play is running, or stopped on an older time.
  ///   - isMiddleGray: the middle has no picture, and the view is not too wide.
  ///   - isWiderNews: ``isWiderNews(_:shown:aim:now:)``.
  ///   - isPartlyOld: ``WeatherRadarPage/isPartlyOld``.
  public static func make(
    asked: WeatherRadarAsked?, askedStatus: WeatherRequestStatus?, isOnScreen: Bool, title: String?,
    arriving: MeshWXRadarTile?, isArrivingOnScreen: Bool, block: WeatherRequestBlock?, isOtherPending: Bool,
    isTooSoon: Bool, brought: Brought?, quietSince: Date?, isRunning: Bool, isMiddleGray: Bool,
    isWiderNews: Bool, isPartlyOld: Bool
  ) -> WeatherRadarAskLine {
    let status = asked.flatMap { asked in askedStatus.map(asked.corrected) }
    let name = asked?.name.flatMap { $0 == title ? nil : $0 }
    let isPending = if case .pending? = status { true } else { false }

    if isPending, isOnScreen, let status { return .own(status) }
    if arriving != nil, isArrivingOnScreen { return .lastHour }
    if let block { return .blocked(block) }
    if isPending { return name.map { .elsewherePending(name: $0) } ?? .waiting }
    if let arriving {
      return (arriving == asked?.tile ? name : nil).map { .elsewherePending(name: $0) } ?? .waiting
    }
    if isOtherPending { return .waiting }
    if isTooSoon { return .tooSoon }

    if case let .settled(outcome, _)? = status, let asked, let status {
      if isOnScreen {
        switch (outcome, brought) {
        case (.answered, .fresh?): break
        case (.answered, .newest?): return .newest
        case (.answered, .behind?): return .behind
        // The weather radio does not know the finest patch any more. It knows the place, and the next tap asks
        // for a patch it can send.
        case (.notAvailable(.unknownLocation), _) where asked.request.asksFineRadar: break
        default: return .own(status)
        }
      } else if !asked.isSeen {
        switch outcome {
        case .answered, .alreadyReceived: return .elsewhereArrived(name: name)
        case .notAvailable, .timedOut, .failed: return .elsewhereMissing(name: name)
        }
      }
    }
    if isWiderNews { return .wider }
    if let quietSince { return .quiet(quietSince) }
    if isRunning { return .lastHourShown }
    if isMiddleGray { return .gray }
    return isPartlyOld ? .someOld : .idle
  }

  /// The button spins: the ask for ground on screen is on the air.
  public var isBusy: Bool {
    if case .own(.pending) = self { return true }
    return false
  }

  /// Asking is possible. Whether there is anything to get is ``WeatherRadarAim``'s to say, so that the last hour
  /// can still be asked for beside a fresh picture.
  public var canAsk: Bool {
    switch self {
    case .own(.pending), .own(.blocked), .own(.waitingForOther), .lastHour, .blocked, .elsewherePending, .waiting:
      false
    case .own(.idle), .own(.settled), .tooSoon, .newest, .behind, .elsewhereArrived, .elsewhereMissing, .wider,
         .quiet, .lastHourShown, .gray, .someOld, .idle:
      true
    }
  }

  /// The line has a button that goes back to the ground asked for.
  public var offersShow: Bool {
    switch self {
    case .elsewhereArrived, .elsewhereMissing: true
    default: false
    }
  }
}
