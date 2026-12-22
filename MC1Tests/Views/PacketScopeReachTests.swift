import CoreLocation
import Foundation
@testable import MC1
@testable import MC1Services
import SwiftUI
import Testing
import UIKit

/// Network View's rules, as agreed with the owner on 2026-12-22 (docs/PACKET_SCOPE.md).
@Suite("Packet scope reach")
@MainActor
struct PacketScopeReachTests {
  // A small mesh around Austin. The first two bytes of a key are its two-byte ID.
  static let austin = CLLocationCoordinate2D(latitude: 30.27, longitude: -97.74)
  static let killeen = CLLocationCoordinate2D(latitude: 31.12, longitude: -97.73)
  static let sanMarcos = CLLocationCoordinate2D(latitude: 29.88, longitude: -97.94)
  static let fredericksburg = CLLocationCoordinate2D(latitude: 30.27, longitude: -98.87)

  static func repeater(_ id: [UInt8], _ name: String, at place: CLLocationCoordinate2D?) -> ContactDTO {
    ContactDTO(
      id: UUID(), radioID: UUID(), publicKey: Data(id) + Data(repeating: 7, count: 32 - id.count), name: name,
      typeRawValue: ContactType.repeater.rawValue, flags: 0, outPathLength: 0, outPath: Data(), lastAdvertTimestamp: 0,
      latitude: place?.latitude ?? 0, longitude: place?.longitude ?? 0, lastModified: 0, lastHeardTimestamp: nil,
      nickname: nil, isBlocked: false, isMuted: false, isFavorite: false, lastMessageDate: nil, unreadCount: 0
    )
  }

  static func observer(_ id: String, at place: CLLocationCoordinate2D?, lastSeen: Date? = Date(), firstSeen: Date? = nil) -> PacketScopeObserver {
    PacketScopeObserver(
      id: id, name: id.capitalized, iata: nil, latitude: place?.latitude, longitude: place?.longitude,
      firstSeen: firstSeen, lastSeen: lastSeen
    )
  }

  static func report(_ observer: String, _ hops: [String], keys: [String?] = [], snr: Double = 5) -> PacketScopeObservation {
    PacketScopeObservation(
      id: Int.random(in: 1...1_000_000), observerID: observer.uppercased(), observerName: observer.capitalized,
      observerIATA: nil, snr: snr, rssi: nil, pathHops: hops, resolvedPath: keys, timestamp: Date()
    )
  }

  static func message(isSent: Bool = true) -> MessageDTO {
    MessageDTO(from: Message(
      radioID: UUID(), channelIndex: 0, text: "adelante",
      directionRawValue: (isSent ? MessageDirection.outgoing : .incoming).rawValue,
      statusRawValue: MessageStatus.sent.rawValue, senderNodeName: isSent ? nil : "Nobody known"
    )).copy {
      if isSent {
        $0.userLatitude = austin.latitude
        $0.userLongitude = austin.longitude
      }
      $0.packetContentHash = "0011223344556677"
    }
  }

  static func digest(
    _ reports: [PacketScopeObservation], observers: [PacketScopeObserver] = [], repeaters: [ContactDTO] = [], isSent: Bool = true
  ) -> PacketScopeDigest {
    PacketScopeDigest.make(
      message: message(isSent: isSent), receptions: PacketScopeFold.receptions(from: reports), observers: observers,
      contacts: [], repeaters: repeaters, discoveredRepeaters: [], userLocation: nil, localName: "Digitaino"
    )
  }

  // MARK: - What counts as certain

  @Test
  func `a one-byte ID is only ever a guess and adds no area`() {
    let digest = Self.digest([Self.report("dripping", ["D0"])], repeaters: [Self.repeater([0xD0, 0x01], "Downtown", at: Self.austin)])

    #expect(digest.places.isEmpty)
    #expect(digest.entry?.hop.identity == .probable(name: "Downtown", others: []))
    #expect(digest.usesShortIDs)
  }

  @Test
  func `an ID that matches two repeaters is a guess that names the other`() throws {
    let repeaters = [Self.repeater([0xD0, 0x01, 1], "Downtown", at: Self.austin), Self.repeater([0xD0, 0x01, 2], "Salt", at: Self.killeen)]
    let digest = Self.digest([Self.report("dripping", ["D001"])], repeaters: repeaters)

    #expect(digest.places.isEmpty)
    guard case let .probable(name, others) = try #require(digest.entry?.hop.identity) else {
      Issue.record("Expected a guess")
      return
    }
    #expect(Set([name] + others) == ["Downtown", "Salt"])
  }

  @Test
  func `the server's full key makes even a one-byte ID certain`() {
    let repeater = Self.repeater([0xD0, 0x01], "Downtown", at: Self.austin)
    let digest = Self.digest([Self.report("dripping", ["D0"], keys: [repeater.publicKey.hexString])], repeaters: [repeater])

    #expect(digest.places.map(\.name) == ["Downtown"])
  }

  // MARK: - What counts as reached

  @Test
  func `a repeater that relayed it counts, with the repeaters before it as its path`() throws {
    let repeaters = [Self.repeater([0xA0, 1], "First", at: Self.austin), Self.repeater([0xB0, 1], "Second", at: Self.killeen)]
    let digest = Self.digest([Self.report("far", ["A001", "B001"])], repeaters: repeaters)
    let reach = PacketScopeReach.make(digest: digest, towns: Dictionary(uniqueKeysWithValues: digest.places.map { ($0.id, $0.name + " town") }))

    let second = try #require(reach.areas.first { $0.name == "Second town" })
    #expect(second.places.first?.kind == .repeater)
    #expect(second.hopCount == 1)
    #expect(second.paths.first?.hops.map(\.shortID) == ["A001"])
  }

  @Test
  func `places in one town are one area, and its observer's report beats its repeater's relay`() throws {
    let repeaters = [Self.repeater([0xA0, 1], "Relay", at: Self.killeen)]
    let digest = Self.digest([Self.report("station", ["A001"])], observers: [Self.observer("station", at: Self.killeen)], repeaters: repeaters)
    let reach = PacketScopeReach.make(digest: digest, towns: Dictionary(uniqueKeysWithValues: digest.places.map { ($0.id, "Killeen") }))

    let area = try #require(reach.areas.first)
    #expect(reach.areas.count == 1)
    #expect(area.places.map(\.name) == ["Station", "Relay"])
    #expect(area.paths.allSatisfy { $0.place.kind == .observer })
  }

  @Test
  func `observers that report without a location are listed by name, not placed`() {
    let digest = Self.digest([Self.report("hidden", ["A001"])], observers: [Self.observer("hidden", at: nil)])
    #expect(digest.places.isEmpty)
    #expect(digest.unlocated.map(\.name) == ["Hidden"])
  }

  @Test
  func `online, offline and not yet installed observers are told apart`() {
    let digest = Self.digest(
      [Self.report("heard", [])],
      observers: [
        Self.observer("heard", at: Self.austin),
        Self.observer("quiet", at: Self.killeen),
        Self.observer("dead", at: Self.killeen, lastSeen: Date(timeIntervalSinceNow: -10 * 86400)),
        Self.observer("newer", at: Self.killeen, firstSeen: Date(timeIntervalSinceNow: 3600)),
      ]
    )
    #expect(digest.silent.map(\.name) == ["Quiet"])
    #expect(digest.offline.map(\.name) == ["Dead"])
    #expect(digest.onlineCount == 2)
  }

  // MARK: - Summary

  @Test
  func `the edges are the farthest area each way, and home is not one`() {
    let reports = ["home", "killeen", "marcos", "fred"].map { Self.report($0, []) }
    let digest = Self.digest(reports, observers: [
      Self.observer("home", at: CLLocationCoordinate2D(latitude: 30.29, longitude: -97.70)),
      Self.observer("killeen", at: Self.killeen), Self.observer("marcos", at: Self.sanMarcos),
      Self.observer("fred", at: Self.fredericksburg),
    ])
    let reach = PacketScopeReach.make(digest: digest, towns: [:])

    #expect(reach.edges == [
      PacketScopeEdge(direction: .north, areaName: "Killeen"),
      PacketScopeEdge(direction: .west, areaName: "Fred"),
      PacketScopeEdge(direction: .south, areaName: "Marcos"),
    ])
    #expect(reach.areas.first?.name == "Fred")
    #expect(reach.areas.last?.name == "Home")
  }

  @Test
  func `an unknown sender gives directions but no distances`() {
    let digest = Self.digest(
      [Self.report("killeen", ["A001"]), Self.report("marcos", ["A001"])],
      observers: [Self.observer("killeen", at: Self.killeen), Self.observer("marcos", at: Self.sanMarcos)],
      repeaters: [Self.repeater([0xA0, 1], "First", at: Self.austin)], isSent: false
    )
    let reach = PacketScopeReach.make(digest: digest, towns: [:])

    #expect(digest.origin == nil)
    #expect(reach.farthest == nil)
    #expect(reach.edges.map(\.areaName) == ["Killeen", "Marcos"])
  }

  @Test
  func `the first repeater is the one most reports came through`() {
    let digest = Self.digest([
      Self.report("one", ["A001"]), Self.report("two", ["A001", "B001"]), Self.report("two", ["C001"]), Self.report("three", ["A001"]),
    ])
    #expect(digest.entry?.hop.shortID == "A001")
    #expect(digest.entry?.observerCount == 3)
  }

  // MARK: - Map

  @Test
  func `a hop that cannot be placed leaves a gap in the line`() throws {
    let repeaters = [Self.repeater([0xA0, 1], "First", at: Self.austin), Self.repeater([0xC0, 1], "Third", at: Self.killeen)]
    let digest = Self.digest(
      [Self.report("end", ["A001", "B001", "C001"])], observers: [Self.observer("end", at: Self.fredericksburg)], repeaters: repeaters
    )
    let path = try #require(digest.pathsByPlace["obs:end"]?.first)
    let runs = path.segments(from: Self.sanMarcos)

    #expect(runs.map(\.count) == [2, 2])
    #expect(runs.first?.last?.latitude == Self.austin.latitude)
    #expect(runs.last?.first?.latitude == Self.killeen.latitude)
  }

  @Test
  func `the main route keeps shared links and drops one observer's own`() {
    let repeaters = [
      Self.repeater([0xA0, 1], "First", at: Self.austin), Self.repeater([0xB0, 1], "Second", at: Self.killeen),
      Self.repeater([0xC0, 1], "Spur", at: Self.fredericksburg),
    ]
    let digest = Self.digest([
      Self.report("one", ["A001", "B001"]), Self.report("two", ["A001", "B001"]), Self.report("three", ["A001", "B001"]),
      Self.report("four", ["A001", "C001"]),
    ], repeaters: repeaters)

    #expect(digest.mainRoute.map(\.observerCount).sorted() == [3, 4])
  }

  @Test
  func `an observer with two equally short paths counts for the links of both`() {
    let repeaters = [
      Self.repeater([0xA0, 1], "First", at: Self.austin), Self.repeater([0xB0, 1], "Second", at: Self.killeen),
      Self.repeater([0xC0, 1], "Third", at: Self.fredericksburg),
    ]
    let digest = Self.digest([
      Self.report("one", ["A001", "B001"]), Self.report("one", ["A001", "C001"]),
      Self.report("two", ["A001", "B001"]), Self.report("two", ["A001", "C001"]),
    ], repeaters: repeaters)

    #expect(digest.mainRoute.map(\.observerCount) == [2, 2, 2])
  }

  @Test
  func `a message that spreads out at once still shows its most shared links, never one observer's`() {
    func link(_ id: String, _ count: Int) -> PacketScopeLink {
      PacketScopeLink(id: id, from: Self.austin, to: Self.killeen, observerCount: count)
    }
    let shared = PacketScopeDigest.mainRoute(of: [link("a", 9), link("b", 8), link("c", 7), link("d", 3)], observerCount: 20)
    #expect(shared.map(\.id) == ["a", "b", "c"])
    let spread = PacketScopeDigest.mainRoute(of: [link("a", 3), link("b", 3), link("c", 2), link("d", 1)], observerCount: 20)
    #expect(spread.map(\.id) == ["a", "b", "c"])
  }

  @Test
  func `signal is kept only where an observer heard the sender itself`() {
    let digest = Self.digest(
      [Self.report("near", [], snr: 12), Self.report("near", ["A001"], snr: 9)], observers: [Self.observer("near", at: Self.austin)]
    )
    let paths = digest.pathsByPlace["obs:near"] ?? []
    #expect(paths.map(\.directSNR) == [12, nil])
    #expect(digest.directNames == ["Near"])
  }
}

@Suite("Packet scope town names")
struct PacketScopeTownNamesTests {
  private final class FakeGeocoder: Geocoder, @unchecked Sendable {
    let answers: [String?]
    private(set) var asked = 0

    init(_ answers: [String?]) {
      self.answers = answers
    }

    func reverseGeocode(_: CLLocation, preferredLocale _: Locale?) async throws -> GeocodeResult? {
      defer { asked += 1 }
      guard asked < answers.count else { throw CLError(.network) }
      return GeocodeResult(countryCode: "US", administrativeArea: "TX", subAdministrativeArea: nil, locality: answers[asked])
    }

    func cancelGeocode() {}
  }

  private static func place(_ id: String, _ latitude: Double) -> PacketScopePlace {
    PacketScopePlace(id: id, kind: .repeater, name: id, coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: -97))
  }

  @Test
  func `each spot is asked about once, neighbours share the answer, and it survives a restart`() async {
    let file = FileManager.default.temporaryDirectory.appending(path: "towns-\(UUID().uuidString).json")
    defer { try? FileManager.default.removeItem(at: file) }
    let geocoder = FakeGeocoder(["Austin", nil])
    let places = [Self.place("a", 30.001), Self.place("b", 30.002), Self.place("lake", 31)]
    let names = PacketScopeTownNames(geocoder: geocoder, fileURL: file)

    await names.lookUpMissing(in: places) { _, _ in }
    await names.lookUpMissing(in: places) { _, _ in }

    #expect(geocoder.asked == 2)
    #expect(await names.known(for: places) == ["a": "Austin", "b": "Austin"])
    let restarted = PacketScopeTownNames(geocoder: FakeGeocoder([]), fileURL: file)
    #expect(await restarted.known(for: places) == ["a": "Austin", "b": "Austin"])
  }

  @Test
  func `a failed lookup stops the round and is asked again next time`() async {
    let geocoder = FakeGeocoder(["Austin"])
    let places = [Self.place("a", 30), Self.place("b", 31), Self.place("c", 32)]
    let names = PacketScopeTownNames(geocoder: geocoder, fileURL: nil)

    await names.lookUpMissing(in: places) { _, _ in }
    #expect(geocoder.asked == 2)
    await names.lookUpMissing(in: places) { _, _ in }
    #expect(geocoder.asked == 3)
  }
}

@Suite("Network View screen", .serialized, .timeLimit(.minutes(1)))
@MainActor
struct PacketScopeScreenTests {
  private struct FakeService: PacketScopeServicing {
    var reports: [PacketScopeObservation]?
    var roster: [PacketScopeObserver] = []
    var rosterDelay: Duration = .zero

    func observations(for hashes: [String]) async throws -> [String: [PacketScopeObservation]] {
      reports.map { [hashes[0]: $0] } ?? [:]
    }

    func observers() async throws -> [PacketScopeObserver] {
      try await Task.sleep(for: rosterDelay)
      return roster
    }
  }

  /// Slow enough that the observer list comes in while the first towns are being asked for.
  private struct SlowGeocoder: Geocoder {
    func reverseGeocode(_: CLLocation, preferredLocale _: Locale?) async throws -> GeocodeResult? {
      try await Task.sleep(for: .milliseconds(150))
      return GeocodeResult(countryCode: nil, administrativeArea: nil, subAdministrativeArea: nil, locality: "Sametown")
    }

    func cancelGeocode() {}
  }

  private struct NoGeocoder: Geocoder {
    func reverseGeocode(_: CLLocation, preferredLocale _: Locale?) async throws -> GeocodeResult? { nil }
    func cancelGeocode() {}
  }

  private func host(
    _ service: FakeService, repeaters: [ContactDTO] = [], geocoder: any Geocoder = NoGeocoder()
  ) throws -> (HostedWindow, AppState) {
    let model = MessagePathViewModel()
    model.repeaters = repeaters
    model.isLoading = false
    let appState = try AppState(modelContainer: PersistenceStore.createContainer(inMemory: true), isPlaceholder: true)
    let old = PacketScopeReachTests.message().copy { $0.createdAt = Date(timeIntervalSinceNow: -3600) }
    return try (HostedWindow(
      frame: CGRect(x: 0, y: 0, width: 390, height: 844),
      root: PacketScopeDetailView(
        message: old, pathViewModel: model, userLocation: nil, service: service,
        townNames: PacketScopeTownNames(geocoder: geocoder, fileURL: nil)
      )
      .environment(\.appState, appState)
      .environment(\.accessibilityEnabled, true)
    ), appState)
  }

  private func labels(_ host: HostedWindow) -> [String] {
    host.layout()
    return accessibilityNodes(in: host.window).compactMap(\.accessibilityLabel)
  }

  @Test
  func `it opens with the reach, and an area opens its path and the others`() async throws {
    typealias R = PacketScopeReachTests
    let (host, appState) = try host(
      FakeService(
        reports: [R.report("killeen", ["A001", "B001"]), R.report("killeen", ["C001"]), R.report("marcos", ["A001"])],
        roster: [R.observer("killeen", at: R.killeen), R.observer("marcos", at: R.sanMarcos), R.observer("quiet", at: R.austin)]
      ),
      repeaters: [R.repeater([0xA0, 1], "Downtown", at: R.austin)]
    )
    defer { host.close(); appState.shutdown() }

    try await waitUntil("the reach did not appear") { labels(host).contains { $0.contains("north to Killeen") } }
    #expect(labels(host).contains { $0.contains("south to Marcos") })
    #expect(labels(host).contains { $0.contains("Quiet") })
    let row = try #require(accessibilityNodes(in: host.window).first {
      $0.accessibilityTraits.contains(.button) && $0.accessibilityLabel?.hasPrefix("Killeen") == true
    })
    #expect(row.accessibilityActivate())

    try await waitUntil("the area's paths did not appear") {
      labels(host).contains(L10n.Localizable.PacketScope.howItGotThere)
        && labels(host).contains(L10n.Localizable.PacketScope.otherPaths(1))
    }
  }

  @Test
  func `observers that turn up during the town lookup get their town too`() async throws {
    typealias R = PacketScopeReachTests
    let (host, appState) = try host(
      FakeService(
        reports: [R.report("late", ["A001"])], roster: [R.observer("late", at: R.killeen)], rosterDelay: .milliseconds(80)
      ),
      repeaters: [R.repeater([0xA0, 1], "Downtown", at: R.austin)], geocoder: SlowGeocoder()
    )
    defer { host.close(); appState.shutdown() }
    try await waitUntil("the areas did not appear") {
      labels(host).contains(L10n.Localizable.PacketScope.reachedList("Sametown"))
    }
    #expect(!labels(host).contains { $0.hasPrefix("Late") })
  }

  @Test
  func `a server still starting is not reported as nobody heard it`() async throws {
    let (host, appState) = try host(FakeService(reports: nil))
    defer { host.close(); appState.shutdown() }
    try await waitUntil("the starting message did not appear") {
      labels(host).contains { $0.contains(L10n.Localizable.PacketScope.Error.serverStarting) }
    }
    #expect(!labels(host).contains(L10n.Localizable.PacketScope.notObserved))
  }
}
