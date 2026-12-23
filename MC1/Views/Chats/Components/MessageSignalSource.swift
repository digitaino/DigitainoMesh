import CoreLocation
import Foundation
import MC1Services

/// Whose transmission a message's SNR and RSSI measure.
///
/// A radio measures only what it hears itself, so the reading is always for the last hop into it.
/// Packets carry no signal from earlier hops. Shown bare beside a hop count, "12 dB, Excellent"
/// reads as the quality of the whole route when it may only be the repeater next door.
enum MessageSignalSource: Equatable {
  /// No repeater in between: the one case where the reading is about the message's sender.
  case sender
  /// The last repeater in the path, by its ID in the packet.
  case repeater(Data)
  /// A direct-routed packet arrives with its path used up, so who sent the last hop isn't known.
  case unknown

  init(message: MessageDTO, arrival: MessagePathArrival?) {
    if message.isDirectRouted {
      self = .unknown
    } else if let arrival {
      self.init(arrival: arrival)
    } else if let last = message.pathNodes?.pathHops(hashSize: message.pathHashSize).last {
      self = .repeater(last.data)
    } else {
      self = message.hopCount == 0 ? .sender : .unknown
    }
  }

  init(arrival: MessagePathArrival) {
    if let last = arrival.pathHops.last {
      self = .repeater(last.data)
    } else {
      self = arrival.isZeroHop ? .sender : .unknown
    }
  }
}

extension MessagePathViewModel {
  /// The repeater a reading belongs to: its name when the ID settles it, otherwise the ID, so a
  /// guess is never stated as fact. Nil when the reading isn't a repeater's.
  func signalSourceName(_ source: MessageSignalSource, userLocation: CLLocation?) -> String? {
    guard case let .repeater(hash) = source else { return nil }
    let resolution = repeaterResolution(for: hash, userLocation: userLocation)
    return resolution.matchKind == .exact ? resolution.displayName : hash.uppercaseHexString()
  }
}
