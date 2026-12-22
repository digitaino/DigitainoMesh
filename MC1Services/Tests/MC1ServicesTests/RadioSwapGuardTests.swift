import Foundation
@testable import MC1Services
import MeshCore
import SwiftData
import Testing

/// The swap guard's storage rules (docs/RADIO_SWAP.md, rule R2): who arms it, that the
/// contact watermark goes with it, and that no DTO save can release it.
@Suite("Radio swap guard")
struct RadioSwapGuardTests {
  private func createStore() async throws -> PersistenceStore {
    let container = try PersistenceStore.createContainer(inMemory: true)
    return PersistenceStore(modelContainer: container)
  }

  private static let identityKey = Data(repeating: 0xAB, count: 32)

  private static func makeSelfInfo(publicKey: Data = identityKey) -> SelfInfo {
    SelfInfo(
      advertisementType: 0,
      txPower: 20,
      maxTxPower: 20,
      publicKey: publicKey,
      latitude: 0,
      longitude: 0,
      multiAcks: 2,
      advertisementLocationPolicy: 0,
      telemetryModeEnvironment: 0,
      telemetryModeLocation: 0,
      telemetryModeBase: 2,
      manualAddContacts: false,
      radioFrequency: 915.0,
      radioBandwidth: 250.0,
      radioSpreadingFactor: 10,
      radioCodingRate: 5,
      name: "TestNode"
    )
  }

  private static let capabilities = DeviceCapabilities(
    firmwareVersion: 9,
    maxContacts: 100,
    maxChannels: 8,
    blePin: 0,
    firmwareBuild: "01 Jan 2025",
    model: "T-Deck",
    version: "v1.13.0"
  )

  // MARK: - Store

  @Test
  func `A device starts with nothing held back`() async throws {
    let store = try await createStore()
    let device = DeviceDTO.testDevice(radioID: UUID())
    try await store.saveDevice(device)

    #expect(try await store.fetchSwapGuard(radioID: device.radioID).isEmpty)
    #expect(try await store.fetchSwapGuard(radioID: UUID()).isEmpty)
  }

  @Test
  func `Arming holds back contacts and channels and clears the contact watermark`() async throws {
    let store = try await createStore()
    let device = DeviceDTO.testDevice(radioID: UUID(), lastContactSync: 1_700_000_000)
    try await store.saveDevice(device)

    try await store.armSwapGuard(id: device.id)

    #expect(try await store.fetchSwapGuard(radioID: device.radioID) == .all)
    #expect(try await store.fetchDevice(id: device.id)?.lastContactSync == 0)
  }

  @Test
  func `Releasing one part leaves the other armed`() async throws {
    let store = try await createStore()
    let device = DeviceDTO.testDevice(radioID: UUID())
    try await store.saveDevice(device)
    try await store.armSwapGuard(id: device.id)

    try await store.releaseSwapGuard(radioID: device.radioID, .contacts)

    #expect(try await store.fetchSwapGuard(radioID: device.radioID) == .channels)
  }

  @Test
  func `A stale DTO save cannot release the guard`() async throws {
    let store = try await createStore()
    let device = DeviceDTO.testDevice(radioID: UUID())
    try await store.saveDevice(device)
    // Snapshot taken before arming, saved after: the read-snapshot-then-save pattern
    // settings refreshes use.
    let snapshot = try #require(try await store.fetchDevice(id: device.id))
    try await store.armSwapGuard(id: device.id)

    try await store.saveDevice(snapshot.copy { $0.nodeName = "Renamed" })

    #expect(try await store.fetchSwapGuard(radioID: device.radioID) == .all)
  }

  @Test
  func `A ghost rejoin arms the guard and drops the interim watermark`() async throws {
    let store = try await createStore()
    let historyRadioID = UUID()
    let oldRadio = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, isActive: true)
    try await store.saveDevice(oldRadio)
    try await store.demoteDeviceToGhost(id: oldRadio.id)

    // The replacement radio was paired under its own key first, then given the identity.
    let newRadio = DeviceDTO.testDevice(
      radioID: UUID(),
      publicKey: Data(repeating: 0x02, count: 32),
      lastContactSync: 1_700_000_000,
      isActive: true
    )
    try await store.saveDevice(newRadio)

    let rejoined = try await store.reconcileGhostIdentity(currentDeviceID: newRadio.id, newPublicKey: Self.identityKey)

    #expect(rejoined == historyRadioID)
    #expect(try await store.fetchSwapGuard(radioID: historyRadioID) == .all)
    #expect(try await store.fetchDevice(id: newRadio.id)?.lastContactSync == 0)
  }

  // MARK: - Identity profile

  @Test
  func `Arming captures the previous radio's settings and the channel rows before any sync`() async throws {
    let store = try await createStore()
    let historyRadioID = UUID()
    let oldRadio = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, nodeName: "Digitaino")
      .copy { $0.frequency = 910_525 }
    try await store.saveDevice(oldRadio)
    _ = try await store.saveChannel(
      radioID: historyRadioID, from: ChannelInfo(index: 4, name: "Club", secret: Data(repeating: 0x02, count: 16))
    )
    let newRadio = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, nodeName: "MeshCore-1234")
    try await store.saveDevice(newRadio)

    try await store.armSwapGuard(id: newRadio.id, previousDeviceID: oldRadio.id)
    try await store.deleteDevice(id: oldRadio.id)

    let profile = try #require(try await store.fetchSwapProfile(radioID: historyRadioID))
    #expect(profile.nodeName == "Digitaino")
    #expect(profile.radio.frequency == 910_525)
    #expect(profile.channels == [IdentityProfile.Channel(slot: 4, name: "Club", secret: Data(repeating: 0x02, count: 16))])
  }

  @Test
  func `An unsettled swap carries its profile to the next radio`() async throws {
    let store = try await createStore()
    let historyRadioID = UUID()
    let first = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, nodeName: "Digitaino")
    try await store.saveDevice(first)
    _ = try await store.saveChannel(
      radioID: historyRadioID, from: ChannelInfo(index: 1, name: "Club", secret: Data(repeating: 0x02, count: 16))
    )
    let second = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, nodeName: "Second")
    try await store.saveDevice(second)
    try await store.armSwapGuard(id: second.id, previousDeviceID: first.id)
    try await store.deleteDevice(id: first.id)
    // The second radio's guarded sync relabels slot 1; its swap is never settled.
    _ = try await store.saveChannel(
      radioID: historyRadioID, from: ChannelInfo(index: 1, name: "Theirs", secret: Data(repeating: 0x09, count: 16))
    )

    let third = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, nodeName: "Third")
    try await store.saveDevice(third)
    try await store.armSwapGuard(id: third.id, previousDeviceID: second.id)
    try await store.deleteDevice(id: second.id)

    let profile = try #require(try await store.fetchSwapProfile(radioID: historyRadioID))
    #expect(profile.nodeName == "Digitaino")
    #expect(profile.channels.map(\.name) == ["Club"])
  }

  @Test
  func `Forgetting a radio mid-swap keeps its guard and profile on the ghost, and a rejoin takes them`() async throws {
    let store = try await createStore()
    let historyRadioID = UUID()
    let oldRadio = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, nodeName: "Digitaino")
    try await store.saveDevice(oldRadio)
    let swapped = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, nodeName: "Swapped")
    try await store.saveDevice(swapped)
    try await store.armSwapGuard(id: swapped.id, previousDeviceID: oldRadio.id)
    try await store.deleteDevice(id: oldRadio.id)

    try await store.demoteDeviceToGhost(id: swapped.id)
    let replacement = DeviceDTO.testDevice(radioID: UUID(), publicKey: Data(repeating: 0x02, count: 32))
    try await store.saveDevice(replacement)
    _ = try await store.reconcileGhostIdentity(currentDeviceID: replacement.id, newPublicKey: Self.identityKey)

    #expect(try await store.fetchSwapGuard(radioID: historyRadioID) == .all)
    #expect(try await store.fetchSwapProfile(radioID: historyRadioID)?.nodeName == "Digitaino")
  }

  // MARK: - One identity, several radios

  private static func bluetooth(_ id: UUID) -> [ConnectionMethod] {
    [.bluetooth(peripheralUUID: id, displayName: nil)]
  }

  /// Rafael, 2026-10-04: a radio that had carried the node was erased and reflashed (new key),
  /// paired again as a new node, then given the node's key back. It must join the history the
  /// other radio carries and be offered the copy, not stay in its own empty partition.
  @Test
  func `A known radio given another radio's key joins that radio's history and is offered the copy`() async throws {
    let store = try await createStore()
    let historyRadioID = UUID()
    let wio = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, nodeName: "Digitaino")
    try await store.saveDevice(wio.copy {
      $0.connectionMethods = Self.bluetooth(wio.id)
      $0.lastConnected = Date(timeIntervalSinceReferenceDate: 1000)
    })
    _ = try await store.saveChannel(
      radioID: historyRadioID, from: ChannelInfo(index: 9, name: "Survey", secret: Data(repeating: 0x09, count: 16))
    )
    let reflashed = DeviceDTO.testDevice(
      radioID: UUID(),
      publicKey: Data(repeating: 0x48, count: 32),
      nodeName: "480A1F8A",
      lastContactSync: 1_700_000_000
    )
    try await store.saveDevice(reflashed.copy {
      $0.connectionMethods = Self.bluetooth(reflashed.id)
      $0.lastConnected = Date(timeIntervalSinceReferenceDate: 2000)
    })

    #expect(try await store.fetchSiblingRadio(publicKey: Self.identityKey, excluding: reflashed.id)?.id == wio.id)
    let joined = try await store.joinSiblingIdentity(currentDeviceID: reflashed.id, newPublicKey: Self.identityKey)

    #expect(joined == historyRadioID)
    let row = try #require(try await store.fetchDevice(id: reflashed.id))
    #expect(row.radioID == historyRadioID)
    #expect(row.publicKey == Self.identityKey)
    #expect(row.lastContactSync == 0)
    #expect(try await store.fetchDevice(id: wio.id)?.radioID == historyRadioID)
    #expect(try await store.fetchDevices(radioID: historyRadioID).count == 2)
    #expect(try await store.fetchSwapGuard(radioID: historyRadioID) == .all)
    let profile = try #require(try await store.fetchSwapProfile(radioID: historyRadioID))
    #expect(profile.nodeName == "Digitaino")
    #expect(profile.channels.map(\.name) == ["Survey"])
  }

  @Test
  func `A radio already in the key's history, or with no other radio carrying the key, is left alone`() async throws {
    let store = try await createStore()
    let radioID = UUID()
    let first = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
    let second = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
    try await store.saveDevice(first.copy { $0.connectionMethods = Self.bluetooth(first.id) })
    try await store.saveDevice(second.copy { $0.connectionMethods = Self.bluetooth(second.id) })
    let loner = DeviceDTO.testDevice(radioID: UUID(), publicKey: Data(repeating: 0x05, count: 32))
    try await store.saveDevice(loner.copy { $0.connectionMethods = Self.bluetooth(loner.id) })

    #expect(try await store.joinSiblingIdentity(currentDeviceID: second.id, newPublicKey: Self.identityKey) == nil)
    #expect(try await store.joinSiblingIdentity(
      currentDeviceID: loner.id, newPublicKey: Data(repeating: 0x06, count: 32)
    ) == nil)
    #expect(try await store.fetchDevice(id: loner.id)?.radioID == loner.radioID)
  }

  @Test
  func `Reads by identity go to the radio that connected most recently`() async throws {
    let store = try await createStore()
    let radioID = UUID()
    let older = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
      .copy { $0.lastConnected = Date(timeIntervalSinceReferenceDate: 1000); $0.lastContactSync = 111 }
    let newer = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
      .copy { $0.lastConnected = Date(timeIntervalSinceReferenceDate: 2000); $0.lastContactSync = 222 }
    try await store.saveDevice(older)
    try await store.saveDevice(newer)

    #expect(try await store.fetchDevice(radioID: radioID)?.id == newer.id)
    try await store.updateDeviceLastContactSync(radioID: radioID, timestamp: 333)
    #expect(try await store.fetchDevice(id: newer.id)?.lastContactSync == 333)
    #expect(try await store.fetchDevice(id: older.id)?.lastContactSync == 111)
  }

  @Test
  func `Forgetting one of two radios removes only its row and keeps the shared history`() async throws {
    let store = try await createStore()
    let radioID = UUID()
    let first = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
    let second = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
    try await store.saveDevice(first.copy { $0.connectionMethods = Self.bluetooth(first.id) })
    try await store.saveDevice(second.copy { $0.connectionMethods = Self.bluetooth(second.id) })
    _ = try await store.saveChannel(radioID: radioID, from: ChannelInfo(index: 0, name: "Public", secret: Data(repeating: 0x01, count: 16)))

    #expect(try await store.otherRadios(sharingIdentityWith: first.id).map(\.id) == [second.id])
    #expect(try await store.forgetRadio(id: first.id))

    #expect(try await store.fetchDevice(id: first.id) == nil)
    #expect(try await store.fetchDevices(radioID: radioID).map(\.id) == [second.id])
    #expect(try await store.fetchChannels(radioID: radioID).count == 1)
  }

  @Test
  func `Forgetting the only radio leaves a ghost that keeps the key-to-history bridge`() async throws {
    let store = try await createStore()
    let radioID = UUID()
    let only = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
    try await store.saveDevice(only.copy { $0.connectionMethods = Self.bluetooth(only.id) })

    #expect(try await store.forgetRadio(id: only.id) == false)

    let ghost = try #require(try await store.fetchDevice(publicKey: Self.identityKey))
    #expect(ghost.radioID == radioID)
    #expect(ghost.connectionMethods.isEmpty)
    #expect(try await store.otherRadios(sharingIdentityWith: ghost.id).isEmpty)
  }

  @Test
  func `Known regions belong to the identity, so every radio carrying it gets them`() async throws {
    let store = try await createStore()
    let radioID = UUID()
    let first = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
    let second = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey)
    try await store.saveDevice(first)
    try await store.saveDevice(second)

    try await store.addDeviceKnownRegion(radioID: radioID, region: "us-nm")

    #expect(try await store.fetchDevice(id: first.id)?.knownRegions == ["us-nm"])
    #expect(try await store.fetchDevice(id: second.id)?.knownRegions == ["us-nm"])
  }

  @Test
  func `A new radio borrows only what belongs to the identity from the radio carrying it`() {
    let sibling = DeviceDTO.testDevice(radioID: UUID(), publicKey: Self.identityKey, lastContactSync: 1_700_000_000)
      .copy {
        $0.connectionMethods = Self.bluetooth(UUID())
        $0.ocvPreset = "liFePO4"
        $0.knownRegions = ["us-nm"]
      }

    let template = ConnectionManager.identityTemplate(from: sibling)

    #expect(template.radioID == sibling.radioID)
    #expect(template.knownRegions == ["us-nm"])
    #expect(template.connectionMethods.isEmpty)
    #expect(template.ocvPreset == nil)
    #expect(template.lastContactSync == 0)
  }

  // MARK: - createDevice

  @Test
  @MainActor
  func `createDevice drops the previous radio's watermark when it takes on the identity`() throws {
    let (cm, _) = try ConnectionManager.createForTesting()
    let previous = DeviceDTO.testDevice(publicKey: Self.identityKey, lastContactSync: 1_700_000_000)

    let swapped = cm.createDevice(
      deviceID: UUID(),
      radioID: previous.radioID,
      selfInfo: Self.makeSelfInfo(),
      capabilities: Self.capabilities,
      autoAddConfig: AutoAddConfig(bitmask: 0),
      existingDevice: previous,
      tookOnIdentity: true
    )
    #expect(swapped.lastContactSync == 0)

    let reconnected = cm.createDevice(
      deviceID: previous.id,
      radioID: previous.radioID,
      selfInfo: Self.makeSelfInfo(),
      capabilities: Self.capabilities,
      autoAddConfig: AutoAddConfig(bitmask: 0),
      existingDevice: previous
    )
    #expect(reconnected.lastContactSync == 1_700_000_000)
  }

  // MARK: - Sibling radios across connect, erase and forget (docs/UPSTREAM_SYNC_1.7.md §3 A, B)

  /// Two Bluetooth radios carrying one node's key, sharing `radioID`, the first connected most
  /// recently, with a channel in the shared history.
  private func makeTwoRadios(_ store: PersistenceStore) async throws -> (first: DeviceDTO, second: DeviceDTO) {
    let radioID = UUID()
    let first = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey).copy {
      $0.connectionMethods = Self.bluetooth($0.id)
      $0.lastConnected = Date(timeIntervalSinceReferenceDate: 2000)
    }
    let second = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey).copy {
      $0.connectionMethods = Self.bluetooth($0.id)
      $0.lastConnected = Date(timeIntervalSinceReferenceDate: 1000)
    }
    try await store.saveDevice(first)
    try await store.saveDevice(second)
    _ = try await store.saveChannel(
      radioID: radioID, from: ChannelInfo(index: 0, name: "Public", secret: Data(repeating: 0x01, count: 16))
    )
    return (first, second)
  }

  @Test
  func `A second radio with a known key gets its own row and leaves the other radio's row`() async throws {
    let store = try await createStore()
    let radioID = UUID()
    let wio = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey, nodeName: "Digitaino").copy {
      $0.connectionMethods = Self.bluetooth($0.id)
      $0.lastConnected = Date(timeIntervalSinceReferenceDate: 1000)
      $0.lastContactSync = 1_700_000_000
    }
    try await store.saveDevice(wio)
    let rakID = UUID()
    #expect(!PersistenceStore.adoptsAsOwnRow(wio, deviceID: rakID))

    let observation = ConnectionManager.identityTemplate(from: wio).copy { $0.id = rakID }
    let registered = try await store.registerConnectionDevice(
      observation, bluetoothPeripheralID: rakID, armsSwapGuard: true, previousDeviceID: wio.id
    )

    #expect(registered.id == rakID)
    #expect(registered.radioID == radioID)
    #expect(registered.lastContactSync == 0)
    let kept = try #require(try await store.fetchDevice(id: wio.id))
    #expect(kept.connectionMethods == Self.bluetooth(wio.id))
    #expect(kept.lastContactSync == 1_700_000_000)
    #expect(try await store.fetchDevices(radioID: radioID).count == 2)
    // Until the connection commits, the new row is not the identity's most recent radio.
    #expect(try await store.fetchDevice(radioID: radioID)?.id == wio.id)

    _ = try await store.selectConnectionDevice(id: rakID, method: .bluetooth(peripheralUUID: rakID, displayName: nil))
    #expect(try await store.fetchDevice(radioID: radioID)?.id == rakID)
    #expect(try await store.fetchSwapGuard(radioID: radioID) == .all)
    #expect(try await store.fetchSwapProfile(radioID: radioID)?.nodeName == "Digitaino")
    #expect(try await store.fetchDevice(id: wio.id) != nil)
  }

  @Test
  func `A ghost found by key is still adopted by the radio that carries its key`() async throws {
    let store = try await createStore()
    let historyRadioID = UUID()
    let ghost = DeviceDTO.testDevice(radioID: historyRadioID, publicKey: Self.identityKey, isActive: false)
    try await store.saveDevice(ghost.copy { $0.connectionMethods = [] })
    let newID = UUID()
    #expect(PersistenceStore.adoptsAsOwnRow(ghost.copy { $0.connectionMethods = [] }, deviceID: newID))

    let observation = ghost.copy { $0.id = newID }
    let registered = try await store.registerConnectionDevice(
      observation, bluetoothPeripheralID: newID, adoptingRowID: ghost.id, armsSwapGuard: true
    )

    #expect(registered.id == newID)
    #expect(registered.radioID == historyRadioID)
    #expect(try await store.fetchDevice(id: ghost.id) == nil)
    #expect(try await store.fetchDevices(radioID: historyRadioID).map(\.id) == [newID])
  }

  @Test
  func `Erasing one of two radios removes only its row and keeps the shared history`() async throws {
    let store = try await createStore()
    let (first, second) = try await makeTwoRadios(store)
    let radioID = first.radioID

    _ = try await store.beginRadioErase(first, isFactoryReset: true)
    try await store.completeRadioErase(radioID: radioID)

    #expect(try await store.fetchDevice(id: first.id) == nil)
    #expect(try await store.fetchDevices(radioID: radioID).map(\.id) == [second.id])
    #expect(try await store.fetchChannels(radioID: radioID).count == 1)
    #expect(try await store.fetchPendingRadioErases().isEmpty)
  }

  @Test
  func `A pending erase of one radio does not block its sibling's connect or receive`() async throws {
    let store = try await createStore()
    let (first, second) = try await makeTwoRadios(store)
    let radioID = first.radioID

    _ = try await store.beginRadioErase(first)

    #expect(try await !store.isRadioErasePending(radioID))
    #expect(try await store.isRadioErasePending(radioID, deviceID: first.id))
    #expect(try await !store.isRadioErasePending(radioID, deviceID: second.id))
    let selected = try await store.selectConnectionDevice(id: second.id, method: nil)
    #expect(selected.id == second.id)
    #expect(try await store.captureReceiveScope(radioID: radioID, link: ReceiveScope.Lifetime()) != nil)
    await #expect(throws: (any Error).self) {
      _ = try await store.selectConnectionDevice(id: first.id, method: nil)
    }
    // Another radio's pending erase is never taken over by a second erase.
    await #expect(throws: (any Error).self) {
      _ = try await store.beginRadioErase(second)
    }
  }

  @Test
  func `Erasing the identity's last radio still removes the identity and its history`() async throws {
    let store = try await createStore()
    let radioID = UUID()
    let only = DeviceDTO.testDevice(radioID: radioID, publicKey: Self.identityKey).copy {
      $0.connectionMethods = Self.bluetooth($0.id)
    }
    try await store.saveDevice(only)
    _ = try await store.saveChannel(
      radioID: radioID, from: ChannelInfo(index: 0, name: "Public", secret: Data(repeating: 0x01, count: 16))
    )

    _ = try await store.beginRadioErase(only)
    #expect(try await store.isRadioErasePending(radioID))
    try await store.completeRadioErase(radioID: radioID)

    #expect(try await store.fetchDevices(radioID: radioID).isEmpty)
    #expect(try await store.fetchChannels(radioID: radioID).isEmpty)
  }

  @Test
  func `A removal aimed at a spare radio matches only that radio`() {
    let radioID = UUID()
    let spare = ConnectionDeviceIdentity(deviceID: UUID(), publicKey: Self.identityKey, radioID: radioID, scopedToDevice: true)
    let connected = ConnectionDeviceIdentity(deviceID: UUID(), publicKey: Self.identityKey, radioID: radioID)

    #expect(!spare.matches(connected))
    #expect(!connected.matches(spare))
    #expect(spare.matches(ConnectionDeviceIdentity(deviceID: spare.deviceID)))
    #expect(ConnectionDeviceIdentity(publicKey: Self.identityKey, radioID: radioID).matches(connected))
  }

  @Test
  @MainActor
  func `Forget of a spare radio is scoped to it and never resolves to its sibling`() async throws {
    let (cm, _) = try ConnectionManager.createForTesting()
    let store = cm.persistenceStore
    let (first, second) = try await makeTwoRadios(store)

    let captured = try await cm.captureRemoval(id: second.id)
    let context = await cm.scopedToDevice(captured)
    #expect(context.identity.scopedToDevice)
    #expect(!context.identity.matches(ConnectionDeviceIdentity(first)))

    // A subject without a row of its own never resolves to a sibling by radio ID or key.
    #expect(try await cm.resolveRemovalDevice(
      ConnectionDeviceIdentity(deviceID: UUID(), publicKey: Self.identityKey, radioID: first.radioID), store: store
    ) == nil)
    #expect(try await cm.resolveRemovalDevice(context.identity, store: store)?.id == second.id)
    try await store.deleteDevice(id: second.id)
    #expect(try await cm.resolveRemovalDevice(context.identity, store: store) == nil)

    #expect(try await store.forgetRadio(id: first.id) == false)
    #expect(try await store.fetchChannels(radioID: first.radioID).count == 1)
  }

  // MARK: - Key import (upstream 1.9 rebuilds the connection without `prepareConnection`)

  @Test(arguments: [true, false])
  func `A regenerated key holds this radio's deletions, and an unchanged one does not`(changesKey: Bool) async throws {
    let store = try await createStore()
    let method = ConnectionMethod.bluetooth(peripheralUUID: UUID(), displayName: "Radio")
    let device = DeviceDTO.testDevice(
      radioID: UUID(), publicKey: Self.identityKey, lastContactSync: 1_700_000_000
    ).copy { $0.connectionMethods = [method] }
    try await store.saveDevice(device)
    let newKey = changesKey ? Data(repeating: 0xCD, count: 32) : Self.identityKey

    let imported = try #require(try await store.importConnectionIdentity(
      deviceID: device.id, expectedRadioID: device.radioID, expectedPublicKey: Self.identityKey,
      selfInfo: Self.makeSelfInfo(publicKey: newKey)
    ))

    // No other radio carries the new key, so the history stays where it is.
    #expect(imported.radioID == device.radioID)
    #expect(imported.publicKey == newKey)
    #expect(try await store.fetchSwapGuard(radioID: device.radioID) == (changesKey ? .all : []))
    #expect(try await store.fetchDevice(id: device.id)?.lastContactSync == (changesKey ? 0 : 1_700_000_000))
  }
}
