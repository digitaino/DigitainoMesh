import Foundation
import MeshWX

/// The last radar ask of the page: what for, and what it was called when it was tapped
/// (docs/MESHWX_UI.md §18.2).
public struct WeatherRadarAsked: Sendable, Hashable {
  public var look: WeatherRadarLook
  public var request: WeatherRequest
  public var sentAt: Date
  /// When the same request went to a second weather radio. Until that one has settled the ask is still
  /// on the air, whatever the first came to.
  public var reaskedAt: Date?
  /// Shown, or its square entered: no notice any more. Its outcome is still said on its own square.
  public var isSeen: Bool

  public init(
    look: WeatherRadarLook, request: WeatherRequest, sentAt: Date, reaskedAt: Date? = nil, isSeen: Bool = false
  ) {
    self.look = look
    self.request = request
    self.sentAt = sentAt
    self.reaskedAt = reaskedAt
    self.isSeen = isSeen
  }

  /// `status`, the request's own, while it is the first weather radio's outcome and a second one is being
  /// asked: the ask is on the air.
  fileprivate func corrected(_ status: WeatherRequestStatus) -> WeatherRequestStatus {
    guard let reaskedAt, case let .settled(_, at) = status, at <= reaskedAt else { return status }
    return .pending(attempt: 0, sentAt: reaskedAt)
  }
}

/// What the line under the radar page's Get button says, the only place that says what became of an ask,
/// as a value without its words (docs/MESHWX_UI.md §18.2).
public enum WeatherRadarAskLine: Sendable, Hashable {
  /// The square's own request: pending or settled.
  case own(WeatherRequestStatus)
  /// The square's last hour is still arriving.
  case lastHour
  case blocked(WeatherRequestBlock)
  /// Radar for another square is on its way.
  case elsewherePending(name: String)
  /// Something else is on the air.
  case waiting
  /// Tapped within five seconds of the last send.
  case tooSoon
  /// The person zoomed in past the closest square, and the map goes back out to it.
  case smallest
  /// The square's own answer brought the picture on screen, and it was not new when it came: the weather radio
  /// has none newer.
  case newest
  /// Radar for another square came. Without a name when it has none, or the title's own.
  case elsewhereArrived(name: String?)
  case elsewhereMissing(name: String?)
  /// The weather radio has been silent since then.
  case quiet(Date)
  /// Nothing has happened, and a picture of the whole square is drawn.
  case pictureUp
  /// Nothing has happened, and no picture is drawn, or one of only part of the square.
  case tapToAsk

  /// What an answer brought on screen.
  public enum Brought: Sendable, Hashable {
    /// A picture made shortly before it came.
    case fresh
    /// A picture that was already ``newestFromMinutes`` old when it came.
    case newest
  }

  /// Minutes from which a picture that has just come is worth calling the newest there is.
  public static let newestFromMinutes = 10

  /// What the answer to `asked` brought on screen, or nil when it brought nothing there: for any other
  /// outcome, an answer with nothing new, one for another square, and a last hour of only older pictures.
  ///
  /// - Parameters:
  ///   - status: that of `asked.request`.
  ///   - isUnchanged: the answer held what the phone had already.
  public static func brought(
    by asked: WeatherRadarAsked?, status: WeatherRequestStatus?, isUnchanged: Bool, on page: WeatherRadarPage
  ) -> Brought? {
    guard case .settled(.answered, _)? = status, !isUnchanged, let asked, asked.look.square == page.square,
          page.reach == .own, let drawn = page.picture?.stored, drawn.receivedAt >= asked.sentAt else { return nil }
    let age = WeatherRadarAge.make(takenMinutes: drawn.takenMinutes, now: drawn.receivedAt)
    return age.minutes >= newestFromMinutes ? .newest : .fresh
  }

  /// The first that holds, but of two outcomes the newer.
  ///
  /// - Parameters:
  ///   - ownStatus: that of `asked.request` when `asked` is for this square, so that a last hour's
  ///     outcome is said too; else that of the page's ask.
  ///   - askedStatus: that of `asked.request`. Outcomes past their lifetime are not settled any more
  ///     (``WeatherRequestStatus/resolve(request:block:pending:outcomes:now:)``).
  ///   - askedCoversLook: the picture that came for `asked` covers this whole square, so it is on screen.
  ///   - arrivingSquare: the square whose last hour is still arriving.
  ///   - isTooSoon: the last tap came too soon after the last send.
  ///   - isPastSmallest: the last gesture zoomed in past the closest square (``WeatherRadarFit``).
  ///   - broughtPicture: what the square's own answer brought on screen
  ///     (``brought(by:status:isUnchanged:on:)``). A picture that is there to see needs no words.
  ///   - quietSince: when the weather radio was last heard, while it counts as silent.
  public static func make(
    look: WeatherRadarLook, reach: WeatherRadarPage.Reach?, ownStatus: WeatherRequestStatus,
    asked: WeatherRadarAsked?, askedStatus: WeatherRequestStatus?, askedCoversLook: Bool,
    arrivingSquare: MeshWXRadarTile?, isTooSoon: Bool, isPastSmallest: Bool,
    broughtPicture: Brought?, quietSince: Date?
  ) -> WeatherRadarAskLine {
    let elsewhere = asked.flatMap { $0.look.square == look.square ? nil : $0 }
    let ownStatus = elsewhere == nil ? asked?.corrected(ownStatus) ?? ownStatus : ownStatus
    let elsewhereStatus = elsewhere.flatMap { asked in askedStatus.map(asked.corrected) }
    // The page never names a second Houston under the first.
    let name = elsewhere?.look.spot.flatMap { $0.name == look.spot?.name ? nil : $0.name }

    if case .pending = ownStatus { return .own(ownStatus) }
    if arrivingSquare == look.square { return .lastHour }
    if case let .blocked(block) = ownStatus { return .blocked(block) }
    if case .pending? = elsewhereStatus { return name.map { .elsewherePending(name: $0) } ?? .waiting }
    if let arrivingSquare {
      let isAsked = arrivingSquare == elsewhere?.look.square
      return (isAsked ? name : nil).map { .elsewherePending(name: $0) } ?? .waiting
    }
    if case .waitingForOther = ownStatus { return .waiting }
    if isTooSoon { return .tooSoon }
    if isPastSmallest { return .smallest }

    let notice = elsewhere.flatMap { asked in
      asked.isSeen ? nil : elsewhereStatus.flatMap { Self.notice($0, name: name, isOnScreen: askedCoversLook) }
    }
    if case let .settled(outcome, at) = ownStatus {
      if let notice, notice.at > at { return notice.line }
      switch (outcome, broughtPicture) {
      case (.answered, .fresh?): break
      case (.answered, .newest?): return .newest
      default: return .own(ownStatus)
      }
    }
    if let notice { return notice.line }
    if let quietSince { return .quiet(quietSince) }
    return switch reach {
    case .own, .whole: .pictureUp
    case .part, nil: .tapToAsk
    }
  }

  /// What another square's outcome says here, and when it came.
  private static func notice(
    _ status: WeatherRequestStatus, name: String?, isOnScreen: Bool
  ) -> (line: WeatherRadarAskLine, at: Date)? {
    guard case let .settled(outcome, at) = status else { return nil }
    switch outcome {
    case .answered, .alreadyReceived: return isOnScreen ? nil : (.elsewhereArrived(name: name), at)
    case .notAvailable, .timedOut, .failed: return (.elsewhereMissing(name: name), at)
    }
  }

  /// The button spins: the square's own request is on the air.
  public var isBusy: Bool {
    if case .own(.pending) = self { return true }
    return false
  }

  /// The button works.
  public var canAsk: Bool {
    switch self {
    case .own(.pending), .own(.blocked), .own(.waitingForOther), .lastHour, .blocked, .elsewherePending, .waiting:
      false
    case .own(.idle), .own(.settled), .tooSoon, .smallest, .newest, .elsewhereArrived, .elsewhereMissing, .quiet,
         .pictureUp, .tapToAsk:
      true
    }
  }

  /// The line has a button that goes to the square asked for.
  public var offersShow: Bool {
    switch self {
    case .elsewhereArrived, .elsewhereMissing: true
    default: false
    }
  }
}
