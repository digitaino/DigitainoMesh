import CryptoKit
import Foundation
@testable import MC1Services
import SwiftData
import Testing

@Suite("RadioID Migration Tests", .serialized)
struct RadioIDMigrationTests {
  // MARK: - Test Helpers

  private func createTestStore() async throws -> PersistenceStore {
    let container = try PersistenceStore.createContainer(inMemory: true)
    return PersistenceStore(modelContainer: container)
  }

  // MARK: - radioID Propagation

  @Test
  func `Migration propagates new radioID from Device to all children`() async throws {
    let suiteName = "test.\(UUID().uuidString)"
    // UserDefaults is thread-safe but not marked Sendable, so reusing this value
    // across the performRadioIDMigration actor boundary needs the isolation opt-out.
    nonisolated(unsafe) let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    let store = try await createTestStore()

    let bleUUID = UUID()

    // Create device with id = bleUUID; radioID will get UUID() default but we
    // simulate the post-rename state where children have radioID == bleUUID.
    let device = DeviceDTO.testDevice(id: bleUUID, radioID: bleUUID)
    try await store.saveDevice(device)

    let contact = ContactDTO.testContact(id: UUID(), radioID: bleUUID, name: "Alice")
    try await store.saveContact(contact)

    let channel = ChannelDTO(
      id: UUID(),
      radioID: bleUUID,
      index: 0,
      name: "General",
      secret: Data(repeating: 0, count: 16),
      isEnabled: true,
      lastMessageDate: nil,
      unreadCount: 0,
      notificationLevel: .all
    )
    try await store.saveChannel(channel)

    let messageID = UUID()
    let message = MessageDTO.testDirectMessage(
      id: messageID,
      radioID: bleUUID,
      contactID: contact.id,
      text: "Hello",
      direction: .outgoing,
      status: .sent
    )
    try await store.saveMessage(message)

    try await store.performRadioIDMigration(defaults: defaults)

    // The device adopts its legacy id as its radioID: children already carry that
    // value via the deviceID→radioID column rename, so no child rewrite happens.
    let fetchedDevice = try await store.fetchDevice(id: bleUUID)
    #expect(fetchedDevice != nil)
    let newRadioID = try #require(fetchedDevice?.radioID)
    #expect(newRadioID == bleUUID, "Migrated device adopts its legacy id as the radioID")

    // All children should share the new radioID
    let contacts = try await store.fetchContacts(radioID: newRadioID)
    #expect(contacts.count == 1)
    #expect(contacts.first?.radioID == newRadioID)

    let channels = try await store.fetchChannels(radioID: newRadioID)
    #expect(channels.count == 1)
    #expect(channels.first?.radioID == newRadioID)

    let fetchedMessage = try await store.fetchMessage(id: messageID)
    #expect(fetchedMessage != nil)
    #expect(fetchedMessage?.radioID == newRadioID)
  }

  // MARK: - Dedup Key Backfill

  @Test
  func `Outgoing DM with nil dedup key gets backfilled`() async throws {
    let suiteName = "test.\(UUID().uuidString)"
    nonisolated(unsafe) let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    let store = try await createTestStore()

    let bleUUID = UUID()
    let device = DeviceDTO.testDevice(id: bleUUID, radioID: bleUUID)
    try await store.saveDevice(device)

    let contactID = UUID()
    let timestamp: UInt32 = 1_704_067_200
    let text = "Hello mesh"
    let messageID = UUID()

    let message = MessageDTO(
      id: messageID,
      radioID: bleUUID,
      contactID: contactID,
      channelIndex: nil,
      text: text,
      timestamp: timestamp,
      createdAt: Date(),
      direction: .outgoing,
      status: .sent,
      textType: .plain,
      ackCode: nil,
      pathLength: 0,
      snr: nil,
      senderKeyPrefix: nil,
      senderNodeName: nil,
      isRead: false,
      replyToID: nil,
      roundTripTime: nil,
      heardRepeats: 0,
      retryAttempt: 0,
      maxRetryAttempts: 0,
      deduplicationKey: nil
    )
    try await store.saveMessage(message)

    try await store.performRadioIDMigration(defaults: defaults)

    let fetchedMsg = try await store.fetchMessage(id: messageID)
    #expect(fetchedMsg != nil)

    let key = fetchedMsg?.deduplicationKey
    #expect(key != nil, "Outgoing message should have a dedup key after migration")

    // Verify format matches fallbackDeduplicationKey exactly
    let expectedKey = SyncCoordinator.fallbackDeduplicationKey(
      contactID: contactID,
      channelIndex: nil,
      senderNodeName: nil,
      timestamp: timestamp,
      content: text
    )
    #expect(key == expectedKey, "Dedup key format must match fallbackDeduplicationKey: got \(key ?? "nil"), expected \(expectedKey)")
  }

  @Test
  func `Incoming message with nil dedup key stays nil`() async throws {
    let suiteName = "test.\(UUID().uuidString)"
    nonisolated(unsafe) let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    let store = try await createTestStore()

    let bleUUID = UUID()
    let device = DeviceDTO.testDevice(id: bleUUID, radioID: bleUUID)
    try await store.saveDevice(device)

    let messageID = UUID()
    let message = MessageDTO(
      id: messageID,
      radioID: bleUUID,
      contactID: UUID(),
      channelIndex: nil,
      text: "Incoming hello",
      timestamp: 1_704_067_200,
      createdAt: Date(),
      direction: .incoming,
      status: .delivered,
      textType: .plain,
      ackCode: nil,
      pathLength: 1,
      snr: nil,
      senderKeyPrefix: nil,
      senderNodeName: nil,
      isRead: false,
      replyToID: nil,
      roundTripTime: nil,
      heardRepeats: 0,
      retryAttempt: 0,
      maxRetryAttempts: 0,
      deduplicationKey: nil
    )
    try await store.saveMessage(message)

    try await store.performRadioIDMigration(defaults: defaults)

    let fetchedMsg = try await store.fetchMessage(id: messageID)
    #expect(fetchedMsg != nil)
    #expect(fetchedMsg?.deduplicationKey == nil, "Incoming message dedup key should stay nil")
  }

  @Test
  func `Existing dedup key is not overwritten`() async throws {
    let suiteName = "test.\(UUID().uuidString)"
    nonisolated(unsafe) let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    let store = try await createTestStore()

    let bleUUID = UUID()
    let device = DeviceDTO.testDevice(id: bleUUID, radioID: bleUUID)
    try await store.saveDevice(device)

    let existingKey = "dm-existing-key-12345678"
    let messageID = UUID()
    let message = MessageDTO(
      id: messageID,
      radioID: bleUUID,
      contactID: UUID(),
      channelIndex: nil,
      text: "Already keyed",
      timestamp: 1_704_067_200,
      createdAt: Date(),
      direction: .outgoing,
      status: .sent,
      textType: .plain,
      ackCode: nil,
      pathLength: 0,
      snr: nil,
      senderKeyPrefix: nil,
      senderNodeName: nil,
      isRead: false,
      replyToID: nil,
      roundTripTime: nil,
      heardRepeats: 0,
      retryAttempt: 0,
      maxRetryAttempts: 0,
      deduplicationKey: existingKey
    )
    try await store.saveMessage(message)

    try await store.performRadioIDMigration(defaults: defaults)

    let fetchedMsg = try await store.fetchMessage(id: messageID)
    #expect(fetchedMsg != nil)
    #expect(fetchedMsg?.deduplicationKey == existingKey, "Pre-existing dedup key must not be modified")
  }

  @Test
  func `UserDefaults guard prevents re-run`() async throws {
    let suiteName = "test.\(UUID().uuidString)"
    nonisolated(unsafe) let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    let store = try await createTestStore()

    let bleUUID = UUID()
    let device = DeviceDTO.testDevice(id: bleUUID, radioID: bleUUID)
    try await store.saveDevice(device)

    let contact = ContactDTO.testContact(id: UUID(), radioID: bleUUID, name: "Bob")
    try await store.saveContact(contact)

    // First run
    try await store.performRadioIDMigration(defaults: defaults)

    let fetchedDevice = try await store.fetchDevice(id: bleUUID)
    let firstRadioID = try #require(fetchedDevice?.radioID)
    #expect(firstRadioID == bleUUID, "Migrated device adopts its legacy id as the radioID")

    // Second run should be a no-op (guarded by UserDefaults)
    try await store.performRadioIDMigration(defaults: defaults)

    let fetchedDeviceAgain = try await store.fetchDevice(id: bleUUID)
    #expect(fetchedDeviceAgain?.radioID == firstRadioID, "Second migration run should not change radioID")

    let contacts = try await store.fetchContacts(radioID: firstRadioID)
    #expect(contacts.count == 1, "Contact should still have the radioID from the first run")
  }

  // MARK: - Upgrade-shaped store (Build 40 regression)

  /// Mirrors the real state a legacy store lands in after the lightweight schema
  /// migration: the device's brand-new radioID column holds the model default (a
  /// constant that is NOT the device id), while every child row carries the legacy
  /// device id via the deviceID→radioID rename. Regression for the Build 40 → v2
  /// upgrade where the old per-child rewrite never finished on a 300 MB store.
  @Test
  func `Upgrade-shaped store binds children and backfills defaults in one cheap pass`() async throws {
    let suiteName = "test.\(UUID().uuidString)"
    nonisolated(unsafe) let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    let store = try await createTestStore()

    let legacyDeviceID = UUID()
    let lightweightDefault = UUID() // the constant the schema migration stamps on every device
    let device = DeviceDTO.testDevice(id: legacyDeviceID, radioID: lightweightDefault)
    try await store.saveDevice(device)

    let contact = ContactDTO.testContact(id: UUID(), radioID: legacyDeviceID, name: "Upgrader")
    try await store.saveContact(contact)

    defaults.set(legacyDeviceID.uuidString, forKey: "com.pocketmesh.lastConnectedDeviceID")
    defaults.removeObject(forKey: "com.pocketmesh.lastConnectedRadioID")

    try await store.performRadioIDMigration(defaults: defaults)

    let fetchedDevice = try await store.fetchDevice(id: legacyDeviceID)
    #expect(fetchedDevice?.radioID == legacyDeviceID)

    // The contact was never rewritten, yet resolves through the device's radioID.
    let contacts = try await store.fetchContacts(radioID: legacyDeviceID)
    #expect(contacts.count == 1)

    // Offline browsing resolves immediately: the preference points at the same value.
    #expect(
      defaults.string(forKey: "com.pocketmesh.lastConnectedRadioID") == legacyDeviceID.uuidString
    )
  }

  // MARK: - lastConnectedRadioID Backfill

  @Test
  func `Migration backfills lastConnectedRadioID from lastConnectedDeviceID`() async throws {
    let suiteName = "test.\(UUID().uuidString)"
    nonisolated(unsafe) let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    let store = try await createTestStore()

    let bleUUID = UUID()
    let device = DeviceDTO.testDevice(id: bleUUID, radioID: bleUUID)
    try await store.saveDevice(device)

    // Simulate pre-upgrade state: lastConnectedDeviceID exists, lastConnectedRadioID does not
    defaults.set(bleUUID.uuidString, forKey: "com.pocketmesh.lastConnectedDeviceID")
    defaults.removeObject(forKey: "com.pocketmesh.lastConnectedRadioID")

    try await store.performRadioIDMigration(defaults: defaults)

    // lastConnectedRadioID should now be populated
    let radioIDString = defaults.string(forKey: "com.pocketmesh.lastConnectedRadioID")
    #expect(radioIDString != nil)

    // It should match the device's new radioID
    let fetchedDevice = try await store.fetchDevice(id: bleUUID)
    #expect(radioIDString == fetchedDevice?.radioID.uuidString)
  }

  @MainActor
  @Test
  func `activate keeps GPS settings apart for radios sharing one identity`() async throws {
    let suiteName = "test.activate-prefs.\(UUID().uuidString)"
    nonisolated(unsafe) let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    // Two radios carrying one node: separate rows, one shared radioID (docs/RADIO_SWAP.md, R1).
    defaults.set(true, forKey: "hasPopulatedRadioIDs")
    let withGPS = UUID()
    let withoutGPS = UUID()
    let sharedRadioID = UUID()
    let before = DevicePreferenceStore(userDefaults: defaults)
    before.setAutoUpdateLocationEnabled(true, deviceID: withGPS)
    before.setGPSSource(.device, deviceID: withGPS)
    before.setGPSSource(.phone, deviceID: withoutGPS)

    let (manager, _) = try ConnectionManager.createForTesting(defaults: defaults)
    for id in [withGPS, withoutGPS] {
      try await manager.persistenceStore.saveDevice(DeviceDTO.testDevice(id: id, radioID: sharedRadioID))
    }

    await manager.activate()

    let store = DevicePreferenceStore(userDefaults: defaults)
    #expect(store.isAutoUpdateLocationEnabled(deviceID: withGPS))
    #expect(store.gpsSource(deviceID: withGPS) == .device)
    #expect(!store.isAutoUpdateLocationEnabled(deviceID: withoutGPS))
    #expect(store.gpsSource(deviceID: withoutGPS) == .phone)
  }
}
