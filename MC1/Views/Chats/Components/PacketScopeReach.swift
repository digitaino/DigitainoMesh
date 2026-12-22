import CoreLocation
import CryptoKit
import MC1Services

// What the observer network's reports say about where a message got to, told in areas.
// Rules (owner, 2026-12-22; docs/PACKET_SCOPE.md):
// - An area is reached when an observer there reported the message, or when a repeater there
//   relayed it and it is certain which repeater that was. A guess never adds an area.
// - A gap in a path stays a gap.

/// Who one hop of a path was.
enum PacketScopeHopIdentity: Equatable {
  /// One repeater and no other this phone knows of. `coordinate` is nil when it publishes none.
  case certain(key: Data, name: String, coordinate: CLLocationCoordinate2D?)
  /// The best guess, with the other repeaters that share the ID.
  case probable(name: String, others: [String])
  case unknown

  static func == (lhs: Self, rhs: Self) -> Bool {
    switch (lhs, rhs) {
    case let (.certain(a, _, _), .certain(b, _, _)): a == b
    case let (.probable(a, x), .probable(b, y)): a == b && x == y
    case (.unknown, .unknown): true
    default: false
    }
  }
}

struct PacketScopeHop: Equatable, Identifiable {
  /// 1 for the first repeater.
  let position: Int
  /// The repeater ID as it was sent, uppercase.
  let shortID: String
  let identity: PacketScopeHopIdentity

  var id: Int {
    position
  }

  var coordinate: CLLocationCoordinate2D? {
    if case let .certain(_, _, coordinate) = identity { return coordinate }
    return nil
  }
}

/// Names hops, once per ID. The server's full key wins, since it cannot collide; then an ID of two
/// or more bytes that matches one known repeater. A one-byte ID is never more than a guess: there
/// are 256 of them and hundreds of repeaters, so the one this phone knows may not be the one that sent.
@MainActor
final class PacketScopeHopResolver {
  private struct Query: Hashable {
    let shortID: String
    let key: String?
  }

  private let repeaters: [ContactDTO]
  private let discovered: [DiscoveredNodeDTO]
  private let reference: CLLocation?
  private var memo: [Query: PacketScopeHopIdentity] = [:]

  init(repeaters: [ContactDTO], discovered: [DiscoveredNodeDTO], reference: CLLocation?) {
    self.repeaters = repeaters
    self.discovered = discovered
    self.reference = reference
  }

  func hops(of route: PacketScopeReception.Route) -> [PacketScopeHop] {
    route.hops.enumerated().map { index, shortID in
      PacketScopeHop(
        position: index + 1,
        shortID: shortID.uppercased(),
        identity: identity(shortID: shortID, key: index < route.resolvedHops.count ? route.resolvedHops[index] : nil)
      )
    }
  }

  func identity(shortID: String, key: String?) -> PacketScopeHopIdentity {
    let query = Query(shortID: shortID, key: key)
    if let known = memo[query] { return known }
    let result = resolve(query)
    memo[query] = result
    return result
  }

  private func resolve(_ query: Query) -> PacketScopeHopIdentity {
    if let hex = query.key, let key = Data(hexString: hex), key.count == ProtocolLimits.publicKeySize {
      // A key this phone has never heard is still one certain repeater, only without a name.
      return certain(key: key) ?? .certain(key: key, name: hex.prefix(4).uppercased(), coordinate: nil)
    }
    guard let bytes = Data(hexString: query.shortID), !bytes.isEmpty else { return .unknown }
    let (contacts, nodes) = RepeaterResolver.pruneExpiredRivals(
      contacts: repeaters.filter { $0.publicKey.prefix(bytes.count) == bytes },
      discoveredNodes: discovered.filter { $0.publicKey.prefix(bytes.count) == bytes }
    )
    let keys = Set(contacts.map(\.publicKey) + nodes.map(\.publicKey))
    guard let only = keys.first else { return .unknown }
    if keys.count == 1, bytes.count >= 2, let match = certain(key: only) { return match }
    let names = Set(contacts.map(\.resolvableName) + nodes.map(\.resolvableName))
    guard let best = NeighborNameResolver.resolve(
      for: bytes, contacts: repeaters, discoveredNodes: discovered, userLocation: reference
    )?.displayName else { return .unknown }
    return .probable(name: best, others: names.subtracting([best]).sorted())
  }

  /// A contact row without a location must not hide the located discovered row of the same key.
  private func certain(key: Data) -> PacketScopeHopIdentity? {
    let rows: [any RepeaterResolvable] = repeaters.filter { $0.publicKey == key } + discovered.filter { $0.publicKey == key }
    guard let first = rows.first else { return nil }
    let coordinate = rows
      .map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
      .first(where: \.isValidFix)
    return .certain(key: key, name: first.resolvableName, coordinate: coordinate)
  }
}

/// Somewhere the message is known to have been heard.
struct PacketScopePlace: Identifiable, Equatable {
  enum Kind { case observer, repeater }

  let id: String
  let kind: Kind
  let name: String
  let coordinate: CLLocationCoordinate2D

  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.id == rhs.id && lhs.name == rhs.name
      && lhs.coordinate.latitude == rhs.coordinate.latitude && lhs.coordinate.longitude == rhs.coordinate.longitude
  }
}

/// One way the message got to a place: the repeaters before it, in order.
struct PacketScopePath: Identifiable, Equatable {
  let id: String
  let hops: [PacketScopeHop]
  let place: PacketScopePlace
  /// Only when an observer heard the sender's own radio. Through a repeater the figure measures
  /// that repeater's link, so it is not kept.
  let directSNR: Double?

  /// Runs of points next to each other in the path. A hop that cannot be placed ends a run.
  func segments(from origin: CLLocationCoordinate2D?) -> [[CLLocationCoordinate2D]] {
    var runs: [[CLLocationCoordinate2D]] = []
    var run: [CLLocationCoordinate2D] = origin.map { [$0] } ?? []
    for coordinate in hops.map(\.coordinate) + [place.coordinate] {
      if let coordinate {
        run.append(coordinate)
      } else {
        runs.append(run)
        run = []
      }
    }
    return (runs + [run]).filter { $0.count >= 2 }
  }
}

struct PacketScopeLink: Identifiable, Equatable {
  let id: String
  let from: CLLocationCoordinate2D
  let to: CLLocationCoordinate2D
  /// How many observers' shortest path uses it.
  let observerCount: Int

  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.id == rhs.id && lhs.observerCount == rhs.observerCount
  }
}

/// The repeater most reports came through first.
struct PacketScopeEntry: Equatable {
  let hop: PacketScopeHop
  let observerCount: Int
}

/// An observer that has no area to stand for: it reported but publishes no location, or it did
/// not report.
struct PacketScopeStation: Identifiable, Equatable {
  let id: String
  let name: String
  let coordinate: CLLocationCoordinate2D?
  let lastSeen: Date?

  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.id == rhs.id && lhs.name == rhs.name && lhs.lastSeen == rhs.lastSeen
  }
}

/// The reports, with every hop named and every place found, before the places have town names.
@MainActor
struct PacketScopeDigest {
  /// A link is part of the main route when at least this share of observers' shortest paths use it.
  /// On the owner's messages that is a median of 6 links that can be seen, and at most 11 in nine
  /// out of ten.
  static let mainRouteShare = 1.0 / 4
  /// A message that spreads out at once has no link that many share. Then the most shared ones
  /// stand in, down to two observers, until there are this many long enough to see.
  static let minimumVisibleLinks = 3
  static let visibleLinkLength: CLLocationDistance = 3000
  /// How long before a message an observer may have last been heard and still count as online for it.
  static let onlineGrace: TimeInterval = 10 * 60

  let origin: CLLocationCoordinate2D?
  let originName: String?
  let places: [PacketScopePlace]
  let pathsByPlace: [String: [PacketScopePath]]
  let mainRoute: [PacketScopeLink]
  let entry: PacketScopeEntry?
  /// Observers that heard the sender's own radio.
  let directNames: [String]
  let reportingCount: Int
  /// Reported, but publishes no location.
  let unlocated: [PacketScopeStation]
  /// Online for this message and did not report it.
  let silent: [PacketScopeStation]
  let offline: [PacketScopeStation]
  /// The message used one-byte repeater IDs, so its repeaters are guesses at best.
  let usesShortIDs: Bool

  var onlineCount: Int {
    reportingCount + silent.count
  }

  static func make(
    message: MessageDTO,
    receptions: [PacketScopeReception],
    observers: [PacketScopeObserver],
    contacts: [ContactDTO],
    repeaters: [ContactDTO],
    discoveredRepeaters: [DiscoveredNodeDTO],
    userLocation: CLLocation?,
    localName: String?
  ) -> PacketScopeDigest {
    let origin: (coordinate: CLLocationCoordinate2D, name: String?)? = if message.isOutgoing {
      (message.userFixCoordinate ?? userLocation?.coordinate).map { ($0, localName) }
    } else {
      MessagePathViewModel.locatedSender(for: message, contacts: contacts).map {
        (CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude), $0.displayName)
      }
    }
    let reference = origin.map { CLLocation(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude) } ?? userLocation
    let resolver = PacketScopeHopResolver(repeaters: repeaters, discovered: discoveredRepeaters, reference: reference)
    let roster = Dictionary(observers.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

    var places: [String: PacketScopePlace] = [:]
    var paths: [String: [String: PacketScopePath]] = [:]
    var links: [String: (from: CLLocationCoordinate2D, to: CLLocationCoordinate2D, observers: Int)] = [:]
    var firstHops: [String: (hop: PacketScopeHop, observers: Set<String>)] = [:]
    var unlocated: [PacketScopeStation] = []
    var directNames: [String] = []

    func add(_ place: PacketScopePlace, hops: [PacketScopeHop], snr: Double?) {
      places[place.id] = places[place.id] ?? place
      let id = place.id + "|" + hops.map(\.shortID).joined(separator: ",")
      paths[place.id, default: [:]][id] = PacketScopePath(id: id, hops: hops, place: place, directSNR: snr)
    }

    for reception in receptions {
      let observerID = reception.observerID.lowercased()
      let routes = reception.routes.map { (route: $0, hops: resolver.hops(of: $0)) }
      let station = roster[observerID]?.coordinate.map {
        PacketScopePlace(id: "obs:\(observerID)", kind: .observer, name: reception.observerName, coordinate: $0)
      }
      if station == nil {
        unlocated.append(PacketScopeStation(id: observerID, name: reception.observerName, coordinate: nil, lastSeen: nil))
      }
      if reception.heardDirectly { directNames.append(reception.observerName) }

      for (route, hops) in routes {
        if let first = hops.first {
          var seen = firstHops[first.shortID] ?? (first, [])
          // The server may have settled this ID in one report and not in another.
          if case .certain = first.identity { seen.hop = first }
          seen.observers.insert(observerID)
          firstHops[first.shortID] = seen
        }
        if let station { add(station, hops: hops, snr: hops.isEmpty ? route.bestSNR : nil) }
        for (index, hop) in hops.enumerated() {
          guard case let .certain(key, name, coordinate?) = hop.identity else { continue }
          add(
            PacketScopePlace(id: "hop:\(key.hexString)", kind: .repeater, name: name, coordinate: coordinate),
            hops: Array(hops.prefix(index)), snr: nil
          )
        }
      }

      // The main route counts each observer once per link, over every path as short as its shortest:
      // choosing one of several equal ones would drop links at random.
      let fewest = routes.map(\.hops.count).min() ?? 0
      var used: Set<String> = []
      for (_, hops) in routes where hops.count == fewest {
        var previous: (id: String, coordinate: CLLocationCoordinate2D)? = origin.map { ("origin", $0.coordinate) }
        for hop in hops {
          guard case let .certain(key, _, coordinate?) = hop.identity else {
            previous = nil
            continue
          }
          let node = (id: key.hexString, coordinate: coordinate)
          if let previous {
            let id = "\(previous.id)>\(node.id)"
            if used.insert(id).inserted {
              links[id, default: (previous.coordinate, node.coordinate, 0)].observers += 1
            }
          }
          previous = node
        }
      }
    }

    let reported = Set(receptions.map { $0.observerID.lowercased() })
    let missing = observers.filter { !reported.contains($0.id) && ($0.firstSeen ?? .distantPast) <= message.createdAt }
      .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
      .map { PacketScopeStation(id: $0.id, name: $0.name, coordinate: $0.coordinate, lastSeen: $0.lastSeen) }
    let cutoff = message.createdAt.addingTimeInterval(-onlineGrace)
    let isOffline: (PacketScopeStation) -> Bool = { station in station.lastSeen.map { $0 < cutoff } ?? false }

    let entry = firstHops.values
      .sorted { $0.observers.count != $1.observers.count ? $0.observers.count > $1.observers.count : $0.hop.shortID < $1.hop.shortID }
      .first.map { PacketScopeEntry(hop: $0.hop, observerCount: $0.observers.count) }

    return PacketScopeDigest(
      origin: origin?.coordinate,
      originName: origin?.name,
      places: places.values.sorted { $0.id < $1.id },
      pathsByPlace: paths.mapValues { found in
        found.values.sorted { $0.hops.count != $1.hops.count ? $0.hops.count < $1.hops.count : $0.id < $1.id }
      },
      mainRoute: mainRoute(
        of: links.map { PacketScopeLink(id: $0.key, from: $0.value.from, to: $0.value.to, observerCount: $0.value.observers) },
        observerCount: receptions.count
      ),
      entry: entry,
      directNames: directNames.sorted(),
      reportingCount: receptions.count,
      unlocated: unlocated.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending },
      silent: missing.filter { !isOffline($0) },
      offline: missing.filter(isOffline),
      usesShortIDs: receptions.contains { $0.routes.contains { $0.hops.contains { $0.count == 2 } } }
    )
  }
}

extension PacketScopeDigest {
  static func mainRoute(of links: [PacketScopeLink], observerCount: Int) -> [PacketScopeLink] {
    let visible = links.filter { link in
      CLLocation(latitude: link.from.latitude, longitude: link.from.longitude)
        .distance(from: CLLocation(latitude: link.to.latitude, longitude: link.to.longitude)) >= visibleLinkLength
    }
    var needed = max(2, Int((Double(observerCount) * mainRouteShare).rounded(.up)))
    while needed > 2, visible.count(where: { $0.observerCount >= needed }) < minimumVisibleLinks { needed -= 1 }
    return links.filter { $0.observerCount >= needed }.sorted { $0.id < $1.id }
  }
}

struct PacketScopeArea: Identifiable, Equatable {
  let name: String
  /// The middle of its places.
  let coordinate: CLLocationCoordinate2D
  /// Observers first, then repeaters.
  let places: [PacketScopePlace]
  /// Shortest first. To its observers when it has any, since that is a report from there; else to
  /// the repeaters that relayed the message there.
  let paths: [PacketScopePath]
  /// From where the message started, when that is known.
  let distance: CLLocationDistance?

  var id: String {
    name
  }

  var hopCount: Int {
    paths.first?.hops.count ?? 0
  }

  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.name == rhs.name && lhs.places == rhs.places && lhs.paths == rhs.paths && lhs.distance == rhs.distance
  }
}

enum PacketScopeDirection: CaseIterable {
  case north, west, south, east

  init(bearing: Double) {
    switch bearing {
    case 45..<135: self = .east
    case 135..<225: self = .south
    case 225..<315: self = .west
    default: self = .north
    }
  }
}

struct PacketScopeEdge: Equatable {
  let direction: PacketScopeDirection
  let areaName: String
}

/// The answer the screen opens with.
@MainActor
struct PacketScopeReach {
  /// An area nearer than this is home, not an edge.
  static let minimumEdgeDistance: CLLocationDistance = 12000

  let digest: PacketScopeDigest
  /// Farthest first when the start is known, else fewest hops first.
  let areas: [PacketScopeArea]
  let edges: [PacketScopeEdge]

  var farthest: CLLocationDistance? {
    areas.compactMap(\.distance).max()
  }

  /// `towns` maps a place's id to its town. A place without one stands for itself.
  static func make(digest: PacketScopeDigest, towns: [String: String]) -> PacketScopeReach {
    let origin = digest.origin.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude) }
    let areas = Dictionary(grouping: digest.places) { towns[$0.id] ?? $0.name }.map { name, members -> PacketScopeArea in
      let places = members.sorted {
        $0.kind != $1.kind ? $0.kind == .observer : $0.name.localizedStandardCompare($1.name) == .orderedAscending
      }
      let observers = places.filter { $0.kind == .observer }
      let paths = (observers.isEmpty ? places : observers).flatMap { digest.pathsByPlace[$0.id] ?? [] }
      let middle = CLLocationCoordinate2D(
        latitude: places.map(\.coordinate.latitude).reduce(0, +) / Double(places.count),
        longitude: places.map(\.coordinate.longitude).reduce(0, +) / Double(places.count)
      )
      return PacketScopeArea(
        name: name, coordinate: middle, places: places,
        paths: paths.sorted { $0.hops.count != $1.hops.count ? $0.hops.count < $1.hops.count : $0.id < $1.id },
        distance: origin?.distance(from: CLLocation(latitude: middle.latitude, longitude: middle.longitude))
      )
    }
    .sorted { lhs, rhs in
      if let l = lhs.distance, let r = rhs.distance, l != r { return l > r }
      return lhs.hopCount != rhs.hopCount ? lhs.hopCount < rhs.hopCount : lhs.name < rhs.name
    }
    return PacketScopeReach(digest: digest, areas: areas, edges: edges(of: areas, digest: digest))
  }

  /// The farthest area each way from the start; without one, from the first repeater, else from
  /// the middle of what was reached.
  private static func edges(of areas: [PacketScopeArea], digest: PacketScopeDigest) -> [PacketScopeEdge] {
    guard areas.count > 1 else { return [] }
    let middle = CLLocationCoordinate2D(
      latitude: areas.map(\.coordinate.latitude).reduce(0, +) / Double(areas.count),
      longitude: areas.map(\.coordinate.longitude).reduce(0, +) / Double(areas.count)
    )
    let start = digest.origin ?? digest.entry?.hop.coordinate ?? middle
    var best: [PacketScopeDirection: (name: String, distance: CLLocationDistance)] = [:]
    for area in areas {
      let distance = CLLocation(latitude: start.latitude, longitude: start.longitude)
        .distance(from: CLLocation(latitude: area.coordinate.latitude, longitude: area.coordinate.longitude))
      guard distance >= minimumEdgeDistance else { continue }
      let direction = PacketScopeDirection(bearing: bearing(from: start, to: area.coordinate))
      if distance > best[direction]?.distance ?? 0 { best[direction] = (area.name, distance) }
    }
    return PacketScopeDirection.allCases.compactMap { direction in
      best[direction].map { PacketScopeEdge(direction: direction, areaName: $0.name) }
    }
  }

  static func bearing(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
    let lat1 = from.latitude * .pi / 180, lat2 = to.latitude * .pi / 180
    let dLon = (to.longitude - from.longitude) * .pi / 180
    let degrees = atan2(
      sin(dLon) * cos(lat2), cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
    ) * 180 / .pi
    return (degrees + 360).truncatingRemainder(dividingBy: 360)
  }
}

enum PacketScopePinID {
  /// A pin's id comes from what it stands for, so a refresh that changes nothing redraws nothing.
  static func make(_ key: String) -> UUID {
    let b = Array(SHA256.hash(data: Data(key.utf8)).prefix(16))
    return UUID(uuid: (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]))
  }
}
