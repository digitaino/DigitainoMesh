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

  var square: MeshWXRadarTile
  var request: WeatherRequest
  var sentAt: Date

  /// - Parameter loop: the last hour held of `square`.
  func isArriving(loop: WeatherRadarLoop, now: Date) -> Bool {
    now.timeIntervalSince(sentAt) < Self.arrival && !loop.isFull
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
