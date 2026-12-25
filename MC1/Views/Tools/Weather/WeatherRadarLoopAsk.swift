import Foundation
import MC1Services
import MeshWX

/// The last hour that was asked for, while its pictures arrive (docs/MESHWX_UI.md §18.5).
///
/// The first picture settles the request and also changes what the next one would list, so without this
/// the button would look ready again with up to four packets still on their way.
struct WeatherRadarLoopAsk: Equatable {
  /// How long after the ask its pictures may still be coming.
  static let arrival: TimeInterval = 60
  /// How long after the last picture that came another one may still be coming. The weather radio starts a
  /// packet two seconds after the one before has ended, so an hour with gaps in it is over well before the
  /// minute is.
  static let silence: TimeInterval = 15

  var square: MeshWXRadarTile
  var request: WeatherRequest
  var sentAt: Date

  /// - Parameter loop: the last hour held of `square`.
  func isArriving(loop: WeatherRadarLoop, now: Date) -> Bool {
    now < end(loop: loop) && !loop.isFull
  }

  /// When nothing more of it is expected.
  ///
  /// - Parameter loop: as in `isArriving(loop:now:)`.
  func end(loop: WeatherRadarLoop) -> Date {
    let latest = sentAt.addingTimeInterval(Self.arrival)
    guard let last = loop.frames.map(\.receivedAt).filter({ $0 > sentAt }).max() else { return latest }
    return min(latest, last.addingTimeInterval(Self.silence))
  }

  /// The ask once its request has settled, or nil when nothing more is coming.
  ///
  /// - Parameter reaskedAt: when the same request went to a second weather radio, if it did.
  func settled(_ outcome: WeatherRequestOutcome, reaskedAt: Date?) -> WeatherRadarLoopAsk? {
    switch outcome {
    case .answered:
      return self
    case .timedOut:
      guard let reaskedAt else { return nil }
      var again = self
      again.sentAt = reaskedAt
      return again
    case .alreadyReceived, .notAvailable, .failed:
      return nil
    }
  }
}
