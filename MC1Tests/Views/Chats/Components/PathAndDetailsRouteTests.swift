import CoreLocation
import Foundation
@testable import MC1
@testable import MC1Services
import SwiftUI
import Testing
import UIKit

/// Fork: Path & Details is the one path row in the message sheet. It took over the old View Path
/// row's job, so it has to offer Reply with Route, for the arrival that is selected.
@Suite("Path and Details route", .serialized, .timeLimit(.minutes(1)))
@MainActor
struct PathAndDetailsRouteTests {
  private static let viewport = CGRect(x: 0, y: 0, width: 390, height: 844)
  private static let firstPath = Data([0xA1, 0xB2])
  private static let laterPath = Data([0xC3, 0xD4, 0xE5])

  private static func message(path: Data = firstPath, packetHash: String? = nil) -> MessageDTO {
    MessageDTO(from: Message(
      radioID: UUID(), channelIndex: 0, text: "Test", timestamp: 1_700_000_000,
      directionRawValue: MessageDirection.incoming.rawValue, statusRawValue: MessageStatus.delivered.rawValue,
      pathLength: UInt8(path.count), snr: 13, pathNodes: path, senderNodeName: "Alice", heardRepeats: 1
    )).copy { $0.packetContentHash = packetHash }
  }

  private static let later = MessagePathArrival(
    id: UUID(), pathNodes: laterPath, pathLength: 3, snr: 2, rssi: nil, receivedAt: Date(timeIntervalSince1970: 1_700_000_005)
  )

  // MARK: - What the reply says

  @Test
  func `the route sent is the selected arrival's and other clients can read it`() throws {
    let message = Self.message()

    let first = try #require(MessageRouteInfo.text(for: message, locatedNodes: []))
    let second = try #require(MessageRouteInfo.text(
      for: MessageRouteInfo.message(message, by: Self.later), locatedNodes: []
    ))

    #expect(first == "RX via A1,B2. 2 hops")
    #expect(second == "RX via C3,D4,E5. 3 hops")
    #expect(SharedRouteParser.parse(second) != nil)
  }

  @Test
  func `a direct message has no route to send`() {
    let direct = Self.message(path: Data())
    #expect(!MessageRouteInfo.isShareable(direct))
    #expect(MessageRouteInfo.text(for: direct, locatedNodes: []) == nil)
  }

  @Test
  func `the preview places the receiver where the message was received`() throws {
    let received = CLLocation(latitude: 30.3, longitude: -97.7)
    let canvas = MessagePathMapView.canvasModel(
      sender: .unknown, arrival: Self.later, pathViewModel: MessagePathViewModel(), connectedDevice: nil,
      userLocation: CLLocation(latitude: 40, longitude: -80), receiverFix: received
    )
    let pin = try #require(canvas.points.first { $0.pinStyle == .pointB })
    #expect(pin.coordinate.latitude == received.coordinate.latitude)
    #expect(pin.coordinate.longitude == received.coordinate.longitude)
  }

  // MARK: - On screen

  /// The whole way through the real sheet: one path row, pick the later arrival, reply with it.
  @Test
  func `the sheet has one path row and replies with the arrival picked behind it`() async throws {
    let scopeKey = AppStorageKey.packetScopeEnabled.rawValue
    let savedScope = UserDefaults.standard.object(forKey: scopeKey)
    UserDefaults.standard.set(true, forKey: scopeKey)
    defer { UserDefaults.standard.set(savedScope, forKey: scopeKey) }

    let preferences = IsolatedUserDefaults()
    let appState = try AppState(
      modelContainer: PersistenceStore.createContainer(inMemory: true), isPlaceholder: true, defaults: preferences.defaults
    )
    defer { appState.shutdown() }
    let store = appState.connectionManager.persistenceStore
    let message = Self.message(packetHash: "0011223344556677")
    try await store.saveMessage(message)
    try await store.saveMessageRepeat(MessageRepeatDTO(
      messageID: message.id, receivedAt: message.createdAt.addingTimeInterval(5),
      pathNodes: Self.laterPath, pathLength: UInt8(Self.laterPath.count), snr: 2, rssi: nil, rxLogEntryID: nil
    ))
    for (index, hash) in (Self.firstPath + Self.laterPath).enumerated() {
      try await store.saveContact(Self.repeater(hash: hash, index: index, radioID: message.radioID))
    }
    appState.connectionManager.persistConnection(deviceID: UUID(), radioID: message.radioID, deviceName: "Radio")
    var actions: [MessageAction] = []
    let host = try HostedWindow(
      frame: Self.viewport,
      root: MessageActionsSheet(message: message, recentEmojis: ["👍"], onAction: { actions.append($0) })
        .environment(\.appState, appState)
        .environment(\.locale, Locale(identifier: "en_US"))
        .environment(\.accessibilityEnabled, true)
    )
    defer { host.close() }

    let pathRow = L10n.Chats.Chats.Message.Action.pathAndDetails
    try await waitUntil("the sheet did not appear") { Self.buttons(in: host, containing: pathRow).count == 1 }
    #expect(Self.buttons(in: host, containing: "Path").count == 1)
    #expect(Self.buttons(in: host, containing: L10n.Chats.Chats.Message.Action.networkView).count == 1)
    #expect(Self.buttons(in: host, containing: pathRow).first?.accessibilityActivate() == true)

    let reply = L10n.Chats.Chats.Path.replyWithRoute
    let laterArrival = L10n.Chats.Chats.Path.Arrival.offsetAccessibility(L10n.Chats.Chats.Repeats.Hop.plural(3), "5s")
    try await waitUntil("the later arrival and Reply with Route did not appear") {
      Self.buttons(in: host, containing: reply).contains { !$0.accessibilityTraits.contains(.notEnabled) }
        && !Self.buttons(in: host, containing: laterArrival).isEmpty
    }
    #expect(Self.buttons(in: host, containing: laterArrival).first?.accessibilityActivate() == true)
    try await waitUntil("the later path did not show") {
      host.layout()
      return accessibilityNodes(in: host.window).contains { $0.accessibilityLabel?.contains("C3,D4,E5") == true }
    }
    #expect(Self.buttons(in: host, containing: reply).first?.accessibilityActivate() == true)

    try await waitUntil("no reply was sent") { !actions.isEmpty }
    guard case let .replyWithRoute(text) = actions.first else {
      Issue.record("Expected a route reply, got \(actions)")
      return
    }
    #expect(text.hasPrefix("RX via C3,D4,E5. 3 hops"))
  }

  /// A sent message has one row too: every echo on the map is behind Repeat Details.
  @Test
  func `a sent message has one details row, with the map of its echoes behind it`() async throws {
    let preferences = IsolatedUserDefaults()
    let appState = try AppState(
      modelContainer: PersistenceStore.createContainer(inMemory: true), isPlaceholder: true, defaults: preferences.defaults
    )
    defer { appState.shutdown() }
    let store = appState.connectionManager.persistenceStore
    let message = MessageDTO(from: Message(
      radioID: UUID(), channelIndex: 0, text: "morning", directionRawValue: MessageDirection.outgoing.rawValue,
      statusRawValue: MessageStatus.sent.rawValue, heardRepeats: 1
    ))
    try await store.saveMessage(message)
    // No repeater is known, so this echo has no preview: the button is the only way to the map.
    try await store.saveMessageRepeat(MessageRepeatDTO(
      messageID: message.id, receivedAt: Date(), pathNodes: Self.firstPath, pathLength: UInt8(Self.firstPath.count),
      snr: 4, rssi: nil, rxLogEntryID: nil
    ))
    // The app reads saved messages for the radio it was last connected to.
    appState.connectionManager.persistConnection(deviceID: UUID(), radioID: message.radioID, deviceName: "Radio")
    let host = try HostedWindow(
      frame: Self.viewport,
      root: MessageActionsSheet(message: message, recentEmojis: ["👍"], onAction: { _ in })
        .environment(\.appState, appState)
        .environment(\.locale, Locale(identifier: "en_US"))
        .environment(\.accessibilityEnabled, true)
    )
    defer { host.close() }

    let detailsRow = L10n.Chats.Chats.Message.Action.repeatDetails, map = L10n.Chats.Chats.Repeats.viewOnMap
    try await waitUntil("the sheet did not appear") { Self.buttons(in: host, containing: detailsRow).count == 1 }
    #expect(Self.buttons(in: host, containing: map).isEmpty)
    #expect(Self.buttons(in: host, containing: detailsRow).first?.accessibilityActivate() == true)

    try await waitUntil("View on Map did not appear in the details") { Self.buttons(in: host, containing: map).count == 1 }
    #expect(Self.buttons(in: host, containing: map).first?.accessibilityActivate() == true)
    try await waitUntil("the map did not open") {
      host.layout()
      return host.controller.presentedViewController != nil
    }
  }

  private static func buttons(in host: HostedWindow, containing text: String) -> [NSObject] {
    host.layout()
    return accessibilityNodes(in: host.window).filter {
      $0.accessibilityTraits.contains(.button) && $0.accessibilityLabel?.contains(text) == true
    }
  }

  private static func repeater(hash: UInt8, index: Int, radioID: UUID) -> ContactDTO {
    ContactDTO(
      id: UUID(), radioID: radioID, publicKey: Data([hash]) + Data(repeating: UInt8(index), count: 31),
      name: "Repeater \(index + 1)", typeRawValue: ContactType.repeater.rawValue, flags: 0, outPathLength: 0,
      outPath: Data(), lastAdvertTimestamp: 0, latitude: 30.2 + Double(index) * 0.05,
      longitude: -97.8 + Double(index % 2) * 0.08, lastModified: 0, lastHeardTimestamp: nil, nickname: nil,
      isBlocked: false, isMuted: false, isFavorite: false, lastMessageDate: nil, unreadCount: 0
    )
  }
}
