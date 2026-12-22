import CoreLocation
import MC1Services

/// What Reply with Route sends: the route of one arrival of a message, as the "RX via ..." line.
/// Path & Details and the full path map both build it here, so the two always send the same text.
enum MessageRouteInfo {
  typealias LocatedNode = (point: MapPoint, coordinate: CLLocationCoordinate2D)

  /// The message as it came in by `arrival`. The receiver pin still comes from the message's own
  /// receive-time fix.
  static func message(_ message: MessageDTO, by arrival: MessagePathArrival) -> MessageDTO {
    guard arrival.id != message.id else { return message }
    return message.copy {
      $0.pathNodes = arrival.pathNodes
      $0.pathLength = arrival.pathLength
      $0.snr = arrival.snr
    }
  }

  /// Whether there is a route to send. False for a direct message and for a reserved path byte,
  /// which gives no hop count to state.
  static func isShareable(_ message: MessageDTO) -> Bool {
    (message.hopCount ?? 0) > 0 && !message.pathNodesHex.isEmpty
  }

  /// Deliberately not localized: it is a wire format other clients parse back into a shared-route
  /// card (`SharedRouteParser`), so the shape must stay stable across locales.
  static func text(for message: MessageDTO, locatedNodes: [LocatedNode]) -> String? {
    guard isShareable(message), let hopCount = message.hopCount else { return nil }
    let pathHex = message.pathNodesHex.joined(separator: ",")
    let hopWord = hopCount == 1 ? "hop" : "hops"
    let distancePart = distanceText(hopCount: hopCount, locatedNodes: locatedNodes).map { " \($0)" } ?? ""
    return "RX via \(pathHex). \(hopCount) \(hopWord)\(distancePart)"
  }

  /// Distance over the same nodes the full map plots, so the shared figure matches the drawn
  /// route. Prefixed "≥" when some hops could not be located: the drawn path is then a lower bound.
  private static func distanceText(hopCount: Int, locatedNodes: [LocatedNode]) -> String? {
    guard let distance = locatedNodes.map(\.coordinate).totalDistance() else { return nil }
    let formatted = Measurement(value: distance, unit: UnitLength.meters)
      .formatted(.measurement(width: .abbreviated, usage: .road))
    let locatedHops = locatedNodes.count(where: { $0.point.pinStyle == .repeaterHop })
    return locatedHops < hopCount ? "≥ \(formatted)" : formatted
  }
}
