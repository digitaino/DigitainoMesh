import Foundation
import MeshWX

/// Whether the weather radio is working, in one answer (docs/MESHWX_UI.md §24).
///
/// The last row on Now and the top of the Weather radio page both say this and nothing else does, so
/// they cannot disagree. "Working" is the strong claim: heard live, its Weather Service data coming in,
/// its alert list held and current, and nothing missed. Anything short of that is named for what it is.
public enum WeatherRadioStatus: Sendable, Hashable {
  /// The reason alerts may be missing from this phone although the radio is in range.
  public enum Gap: Sendable, Hashable {
    /// Its list names an alert that no radio has brought this phone.
    case listedAlert(MeshWXWarningIdentity)
    /// Its own count shows that an alert message was lost.
    case lostAlert
    case listOld(asOf: Date)
    /// Something was missed and nobody knows what: after `since`, when its list was built, where that
    /// is sure.
    case missedSomething(since: Date?)
    /// Nothing was missed, and something its list or a cancel announced has not come from this radio.
    case unfinished(asOf: Date)
    case noList
  }

  /// Nothing can arrive at all: the firmware, the missing channel, or two radios under one name.
  case blocked(WeatherScreenSnapshot.Banner)
  /// The user's own radio. `lastHeard` is the weather radio's.
  case offline(lastHeard: Date?)
  /// No weather radio is known.
  case noRadio
  /// Known, and not heard live lately. Nil when it never was.
  case notHeard(since: Date?)
  /// In range, and it has never had anything from the Weather Service to pass on.
  case noFeed
  case mayMiss(Gap)
  /// `feedQuietMinutes` is set past four hours without a product: usual for a quiet office, and also what
  /// a broken feed looks like (spec §5), so it is said and is not an alarm.
  case working(heardAt: Date, feedQuietMinutes: Int?)

  /// Stations go out every hour, so ninety minutes of silence is at least one report missed.
  public static let heardWithin = WeatherScreenSnapshot.quietAfter

  public var isWorking: Bool {
    if case .working = self { true } else { false }
  }

  /// - Parameter held: the identities any radio's state holds unexpired
  ///   (`WeatherAlertStatus.heldIdentities(in:at:)`).
  public static func make(
    banner: WeatherScreenSnapshot.Banner?, source: WeatherScreenSnapshot.Source?, state: WeatherBotState?,
    held: Set<MeshWXWarningIdentity> = [], tables: MeshWXTables = .shared, isRadioConnected: Bool, now: Date
  ) -> WeatherRadioStatus {
    if let banner, banner != .noBotHeard { return .blocked(banner) }
    let heardAt = source?.lastLiveHeardAt
    // Before "no radio": with nothing connected there is nothing to hear one with.
    guard isRadioConnected else { return .offline(lastHeard: heardAt) }
    guard source != nil else { return .noRadio }
    guard let heardAt, now.timeIntervalSince(heardAt) <= heardWithin else { return .notHeard(since: heardAt) }

    let feed = state?.digest?.feed
    if feed == .neverReceived { return .noFeed }
    guard let state, let digest = state.digest else { return .mayMiss(.noList) }
    if let identity = WeatherAlertStatus.listedAlert(of: state, held: held, tables: tables, at: now) {
      return .mayMiss(.listedAlert(identity))
    }
    if state.hasLostAlert(at: now) { return .mayMiss(.lostAlert) }
    if now.timeIntervalSince(digest.builtAt) > WeatherAlertStatus.listFreshFor {
      return .mayMiss(.listOld(asOf: digest.builtAt))
    }
    // From the first second: the row's other state is a green check.
    if state.numbering.hasDoubt { return .mayMiss(.missedSomething(since: state.missedSince(at: now))) }
    if WeatherAlertStatus.hasMissedMessages(state, at: now) {
      return .mayMiss(.unfinished(asOf: digest.builtAt))
    }
    if case let .quiet(minutes) = feed { return .working(heardAt: heardAt, feedQuietMinutes: minutes) }
    return .working(heardAt: heardAt, feedQuietMinutes: nil)
  }
}
