import Foundation
@testable import MC1Services
@testable import MeshCore
import MeshCoreTestSupport
import os
import Testing

/// Service-layer validation gates for the pipelined channel sync path (real session over a
/// MockTransport): #1 correctness with gaps, #2 mid-burst disconnect (throw and partial-drain
/// sub-cases), #4 drop-reconcile, plus serial-path parity.
@Suite("ChannelService pipelined sync")
struct ChannelServicePipelineTests {
  // MARK: - Gate #1: correctness with gaps

  @Test
  func `pipelined sync persists non-contiguous configured channels to their own slots`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 8)
    let transport = MockTransport()
    await transport.setSupportsWriteWithoutResponse(true)
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)

    let syncTask = Task {
      try await service.syncChannels(radioID: radioID, maxChannels: 8, usePipelinedRead: true)
    }

    try await waitUntil("all eight channel reads should be primed") {
      await transport.sentData.count == 9 // appStart + 8 reads
    }

    let configuredIndices: Set<UInt8> = [0, 2, 7]
    for index in UInt8(0)..<8 {
      if configuredIndices.contains(index) {
        await transport.simulateReceive(
          makeChannelInfoPacket(index: index, name: "ch\(index)", secret: Data(repeating: 0xAB, count: 16))
        )
      } else {
        await transport.simulateReceive(
          makeChannelInfoPacket(index: index, name: "", secret: Data(repeating: 0, count: 16))
        )
      }
    }

    let result = try await syncTask.value
    #expect(result.channelsSynced == 3)

    let stored = try await dataStore.fetchChannels(radioID: radioID).sorted { $0.index < $1.index }
    #expect(stored.map(\.index) == [0, 2, 7])
    #expect(stored.first { $0.index == 0 }?.name == "ch0")
    #expect(stored.first { $0.index == 2 }?.name == "ch2")
    #expect(stored.first { $0.index == 7 }?.name == "ch7")
  }

  // MARK: - Gate #4: drop-reconcile

  @Test
  func `a dropped write is reconciled with a serial read and persisted`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 4)
    let transport = MockTransport()
    await transport.setSupportsWriteWithoutResponse(true)
    let clock = TestClock()
    let session = try await startedSession(transport, clock: clock)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)

    let syncTask = Task {
      try await service.syncChannels(radioID: radioID, maxChannels: 4, usePipelinedRead: true)
    }

    try await waitUntil("all four reads should be primed") {
      await transport.sentData.count == 5
    }

    for index: UInt8 in [0, 1, 3] {
      await transport.simulateReceive(
        makeChannelInfoPacket(index: index, name: "ch\(index)", secret: Data(repeating: 0xAB, count: 16))
      )
    }

    try await waitUntil("three responses should dispatch before idle expires") {
      await session.dispatchedChannelInfoCountForTest >= 3
    }
    try await waitUntil("reconcile should issue a serial read for the dropped index") {
      if await transport.sentData.count == 6 { return true }
      if clock.sleeperCount > 0 { clock.advanceToNextSleep() }
      return false
    }
    await transport.simulateReceive(
      makeChannelInfoPacket(index: 2, name: "ch2", secret: Data(repeating: 0xAB, count: 16))
    )

    let result = try await syncTask.value
    #expect(result.channelsSynced == 4)

    let stored = try await dataStore.fetchChannels(radioID: radioID).sorted { $0.index < $1.index }
    #expect(stored.map(\.index) == [0, 1, 2, 3])
    #expect(stored.first { $0.index == 2 }?.name == "ch2")
  }

  // MARK: - Gate #2a: transport throws mid-pipeline → nothing persisted

  @Test
  func `a transport send failure mid-pipeline throws and persists nothing`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 4)
    let transport = MockTransport()
    await transport.setSupportsWriteWithoutResponse(true)
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)

    // appStart was send #1; fail every send from #2 (the first channel read) onward.
    await transport.failSends(fromSendIndex: 2)

    await #expect(throws: Error.self) {
      _ = try await service.syncChannels(radioID: radioID, maxChannels: 4, usePipelinedRead: true)
    }

    let stored = try await dataStore.fetchChannels(radioID: radioID)
    #expect(stored.isEmpty, "a hard send failure must not persist a partial channel set")
  }

  // MARK: - Gate #2b: partial drain → no mis-index, unread configured slot survives

  @Test
  func `a mid-drain stall persists only read slots and never deletes an unread configured slot`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 4)

    // Pre-seed a configured channel at index 2 that the upcoming sync cannot read.
    _ = try await dataStore.batchSaveChannels(
      radioID: radioID,
      configured: [ChannelInfo(index: 2, name: "keep", secret: Data(repeating: 0xCD, count: 16))],
      unconfiguredIndices: [],
      pruneBeyond: nil
    )

    let transport = MockTransport()
    await transport.setSupportsWriteWithoutResponse(true)
    let clock = TestClock()
    let session = try await startedSession(transport, clock: clock)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)

    let syncTask = Task {
      try await service.syncChannels(radioID: radioID, maxChannels: 4, usePipelinedRead: true)
    }

    try await waitUntil("all four reads should be primed") {
      await transport.sentData.count == 5
    }

    await transport.failSends(fromSendIndex: 6)

    for index: UInt8 in [0, 1, 3] {
      await transport.simulateReceive(
        makeChannelInfoPacket(index: index, name: "ch\(index)", secret: Data(repeating: 0xAB, count: 16))
      )
    }

    try await waitUntil("all three responses should dispatch before idle expires") {
      await session.dispatchedChannelInfoCountForTest >= 3
    }
    let result = try await advanceClockUntilDone(clock, task: syncTask)
    #expect(result.channelsSynced == 3)

    let stored = try await dataStore.fetchChannels(radioID: radioID).sorted { $0.index < $1.index }
    #expect(stored.map(\.index) == [0, 1, 2, 3], "no mis-indexed rows; the unread index 2 is not deleted")
    #expect(stored.first { $0.index == 2 }?.name == "keep", "the unread configured slot is preserved verbatim")
  }

  // MARK: - Gate #4b: reconcile circuit breaker

  @Test
  func `reconcile circuit breaker opens after consecutive failures and never deletes unread slots`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 8)

    // Pre-seed configured rows at every index the pipeline will fail to read. Indices 2-4
    // each fail their reconcile read (transport drop); indices 5-7 are skipped once the
    // breaker opens at threshold 3. All six land in neither the configured nor the
    // unconfigured list, so the data-loss guard must leave their rows intact.
    let preseeded: [ChannelInfo] = (UInt8(2)...UInt8(7)).map {
      ChannelInfo(index: $0, name: "keep\($0)", secret: Data(repeating: 0xCD, count: 16))
    }
    _ = try await dataStore.batchSaveChannels(
      radioID: radioID,
      configured: preseeded,
      unconfiguredIndices: [],
      pruneBeyond: nil
    )

    let transport = MockTransport()
    await transport.setSupportsWriteWithoutResponse(true)
    let clock = TestClock()
    let session = try await startedSession(transport, clock: clock)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)

    let syncTask = Task {
      try await service.syncChannels(radioID: radioID, maxChannels: 8, usePipelinedRead: true)
    }

    try await waitUntil("all eight reads should be primed") {
      await transport.sentData.count == 9 // appStart + 8 primed reads
    }

    await transport.failSends(fromSendIndex: 10)

    for index: UInt8 in [0, 1] {
      await transport.simulateReceive(
        makeChannelInfoPacket(index: index, name: "ch\(index)", secret: Data(repeating: 0xAB, count: 16))
      )
    }

    try await waitUntil("both responses should dispatch before idle expires") {
      await session.dispatchedChannelInfoCountForTest >= 2
    }
    let result = try await advanceClockUntilDone(clock, task: syncTask)

    #expect(result.channelsSynced == 2)
    #expect(result.circuitBreakerAborted)

    let transportErrorIndices = result.errors
      .filter { $0.errorType == .transportError }
      .map(\.index)
      .sorted()
    let circuitBreakerIndices = result.errors
      .filter { $0.errorType == .circuitBreaker }
      .map(\.index)
      .sorted()
    #expect(transportErrorIndices == [2, 3, 4], "the first three missing indices each fail their reconcile read")
    #expect(circuitBreakerIndices == [5, 6, 7], "the open breaker skips the remaining missing indices")

    let stored = try await dataStore.fetchChannels(radioID: radioID).sorted { $0.index < $1.index }
    #expect(stored.map(\.index) == [0, 1, 2, 3, 4, 5, 6, 7], "no unread slot is deleted")
    for index: UInt8 in 2...7 {
      #expect(
        stored.first { $0.index == index }?.name == "keep\(index)",
        "an unread slot (reconcile-failed or breaker-skipped) is preserved verbatim"
      )
    }
    #expect(stored.first { $0.index == 0 }?.name == "ch0")
  }

  // MARK: - Parity: serial path unchanged

  @Test
  func `serial path (usePipelinedRead: false) still syncs via acknowledged reads`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 2)
    let transport = MockTransport() // capability defaults to false
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)

    let syncTask = Task {
      try await service.syncChannels(radioID: radioID, maxChannels: 2, usePipelinedRead: false)
    }

    try await waitUntil("first serial read should be sent") {
      await transport.sentData.count == 2
    }
    await transport.simulateReceive(
      makeChannelInfoPacket(index: 0, name: "ch0", secret: Data(repeating: 0xAB, count: 16))
    )
    try await waitUntil("second serial read should be sent after the first responds") {
      await transport.sentData.count == 3
    }
    await transport.simulateReceive(
      makeChannelInfoPacket(index: 1, name: "", secret: Data(repeating: 0, count: 16))
    )

    let result = try await syncTask.value
    #expect(result.channelsSynced == 1)

    let stored = try await dataStore.fetchChannels(radioID: radioID)
    #expect(stored.map(\.index) == [0])
  }
}

// MARK: - Radio swap guard

/// docs/RADIO_SWAP.md, rule R2: a radio that has just taken on an identity reports its own
/// slots, so an empty slot there is not a channel the user removed.
@Suite("ChannelService radio swap guard")
struct ChannelServiceSwapGuardTests {
  /// Serial two-slot sync: slot 0 holds "ch0"; slot 1 is empty on the radio unless `slot1` names
  /// a channel and its secret byte.
  private func syncTwoSlots(
    _ service: ChannelService,
    _ transport: MockTransport,
    radioID: UUID,
    slot1: (name: String, secretByte: UInt8)? = nil
  ) async throws {
    let syncTask = Task {
      try await service.syncChannels(radioID: radioID, maxChannels: 2, usePipelinedRead: false)
    }
    try await waitUntil("first serial read should be sent") {
      await transport.sentData.count == 2
    }
    await transport.simulateReceive(
      makeChannelInfoPacket(index: 0, name: "ch0", secret: Data(repeating: 0xAB, count: 16))
    )
    try await waitUntil("second serial read should be sent after the first responds") {
      await transport.sentData.count == 3
    }
    await transport.simulateReceive(
      makeChannelInfoPacket(
        index: 1,
        name: slot1?.name ?? "",
        secret: Data(repeating: slot1?.secretByte ?? 0, count: 16)
      )
    )
    _ = try await syncTask.value
  }

  @Test
  func `armed guard keeps rows at empty slots and beyond capacity`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 2)
    // History from the previous radio, which had more slots.
    _ = try await dataStore.saveChannel(
      radioID: radioID, from: ChannelInfo(index: 1, name: "Private", secret: Data(repeating: 0xCD, count: 16))
    )
    _ = try await dataStore.saveChannel(
      radioID: radioID, from: ChannelInfo(index: 5, name: "Far", secret: Data(repeating: 0xEF, count: 16))
    )
    try await dataStore.armSwapGuard(id: radioID)

    let transport = MockTransport()
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)
    try await syncTwoSlots(service, transport, radioID: radioID)

    let stored = try await dataStore.fetchChannels(radioID: radioID).sorted { $0.index < $1.index }
    #expect(stored.map(\.index) == [0, 1, 5])
    #expect(stored.first { $0.index == 1 }?.name == "Private")
    #expect(try await dataStore.fetchSwapGuard(radioID: radioID).contains(.channels))
  }

  @Test
  func `armed guard is released by a complete pass with nothing to delete`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 2)
    try await dataStore.armSwapGuard(id: radioID)

    let transport = MockTransport()
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)
    try await syncTwoSlots(service, transport, radioID: radioID)

    let held = try await dataStore.fetchSwapGuard(radioID: radioID)
    #expect(held.contains(.channels) == false)
    // The contacts half is released only by a contact sync.
    #expect(held.contains(.contacts))
    #expect(try await dataStore.fetchChannels(radioID: radioID).map(\.index) == [0])
  }

  @Test
  func `armed guard holds while the radio has a different channel in one of your slots`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 2)
    _ = try await dataStore.saveChannel(
      radioID: radioID, from: ChannelInfo(index: 1, name: "Club", secret: Data(repeating: 0xCD, count: 16))
    )
    // The profile captures Club at slot 1.
    try await dataStore.armSwapGuard(id: radioID)

    let transport = MockTransport()
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)
    try await syncTwoSlots(service, transport, radioID: radioID, slot1: ("Theirs", 0x99))

    // Nothing would be deleted, but slot 1 does not hold Club: the hold stays.
    #expect(try await dataStore.fetchSwapGuard(radioID: radioID).contains(.channels))
    #expect(try await dataStore.fetchSwapProfile(radioID: radioID)?.channels.map(\.name) == ["Club"])
  }

  @Test
  func `armed guard is released once the radio holds your channels in their slots`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 2)
    _ = try await dataStore.saveChannel(
      radioID: radioID, from: ChannelInfo(index: 1, name: "Club", secret: Data(repeating: 0xCD, count: 16))
    )
    try await dataStore.armSwapGuard(id: radioID)

    let transport = MockTransport()
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)
    try await syncTwoSlots(service, transport, radioID: radioID, slot1: ("Club", 0xCD))

    #expect(try await dataStore.fetchSwapGuard(radioID: radioID).contains(.channels) == false)
  }

  @Test
  func `a channel deleted on another radio is emptied from this one and not brought back`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 2)
    try await dataStore.recordIdentityDeletion(radioID: radioID, kind: .channel, key: Data(repeating: 0xCD, count: 16))

    let transport = MockTransport()
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)

    let syncTask = Task {
      try await service.syncChannels(radioID: radioID, maxChannels: 2, usePipelinedRead: false)
    }
    try await waitUntil("first serial read should be sent") {
      await transport.sentData.count == 2
    }
    await transport.simulateReceive(
      makeChannelInfoPacket(index: 0, name: "ch0", secret: Data(repeating: 0xAB, count: 16))
    )
    try await waitUntil("second serial read should be sent after the first responds") {
      await transport.sentData.count == 3
    }
    await transport.simulateReceive(
      makeChannelInfoPacket(index: 1, name: "Deleted", secret: Data(repeating: 0xCD, count: 16))
    )
    try await waitUntil("the stale slot should be emptied on the radio") {
      await transport.sentData.count == 4
    }
    await transport.simulateOK()
    _ = try await syncTask.value

    let emptied = try #require(await transport.sentData.last)
    #expect(emptied.first == CommandCode.setChannel.rawValue)
    #expect(emptied.dropFirst().first == 1)
    #expect(try await dataStore.fetchChannels(radioID: radioID).map(\.index) == [0])
  }

  @Test
  func `a retry pass never releases the guard`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 2)
    try await dataStore.armSwapGuard(id: radioID)

    let transport = MockTransport()
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)
    // A retry re-reads only the slots that failed; finding nothing to delete there proves
    // nothing about the slots it never read.
    let retry = Task { try await service.retryFailedChannels(radioID: radioID, indices: [0]) }
    try await waitUntil("retry read should be sent") {
      await transport.sentData.count == 2
    }
    await transport.simulateReceive(
      makeChannelInfoPacket(index: 0, name: "ch0", secret: Data(repeating: 0xAB, count: 16))
    )
    _ = try await retry.value

    #expect(try await dataStore.fetchSwapGuard(radioID: radioID).contains(.channels))
  }

  @Test
  func `without the guard an empty slot still deletes its row`() async throws {
    let radioID = UUID()
    let dataStore = try await PersistenceStore.createTestDataStore(radioID: radioID, maxChannels: 2)
    _ = try await dataStore.saveChannel(
      radioID: radioID, from: ChannelInfo(index: 1, name: "Removed", secret: Data(repeating: 0xCD, count: 16))
    )

    let transport = MockTransport()
    let session = try await startedSession(transport)
    defer { Task { await session.stop() } }
    let service = ChannelService(session: session, dataStore: dataStore, rxLogService: nil)
    try await syncTwoSlots(service, transport, radioID: radioID)

    #expect(try await dataStore.fetchChannels(radioID: radioID).map(\.index) == [0])
  }
}

// MARK: - Helpers

private func advanceClockUntilDone<T: Sendable>(
  _ clock: TestClock,
  task: Task<T, Error>
) async throws -> T {
  let slot = OSAllocatedUnfairLock<Result<T, Error>?>(initialState: nil)
  let watcher = Task {
    let outcome: Result<T, Error>
    do { outcome = try await .success(task.value) } catch { outcome = .failure(error) }
    slot.withLock { $0 = outcome }
  }
  defer { watcher.cancel() }
  try await waitUntil("clocked channel sync should complete") {
    if clock.sleeperCount > 0 { clock.advanceToNextSleep() }
    return slot.withLock { $0 != nil }
  }
  return try slot.withLock { try $0!.get() }
}

private func startedSession(
  _ transport: MockTransport,
  clock: (any Clock<Duration>)? = nil
) async throws -> MeshCoreSession {
  let session = MeshCoreSession(
    transport: transport,
    configuration: SessionConfiguration(
      defaultTimeout: 30.0,
      clientIdentifier: "MCTst",
      channelPipelineWindow: 8,
      channelPipelineIdleTimeout: 2.0,
      channelPipelineHardTimeout: 30.0,
      channelPipelinePostDrainGrace: 0.2
    ),
    clock: clock ?? ContinuousClock()
  )
  let startTask = Task { try await session.start() }
  try await waitUntil("session should send app start") {
    await transport.sentData.count == 1
  }
  await transport.simulateReceive(makeSelfInfoPacket())
  try await startTask.value
  return session
}

private func makeSelfInfoPacket() -> Data {
  var payload = Data()
  payload.append(1)
  payload.append(22)
  payload.append(22)
  payload.append(Data(repeating: 0x01, count: 32))
  payload.append(withUnsafeBytes(of: Int32(0).littleEndian) { Data($0) })
  payload.append(withUnsafeBytes(of: Int32(0).littleEndian) { Data($0) })
  payload.append(0)
  payload.append(0)
  payload.append(0)
  payload.append(withUnsafeBytes(of: UInt32(915_000).littleEndian) { Data($0) })
  payload.append(withUnsafeBytes(of: UInt32(125_000).littleEndian) { Data($0) })
  payload.append(7)
  payload.append(5)
  payload.append(contentsOf: "Test".utf8)

  var packet = Data([ResponseCode.selfInfo.rawValue])
  packet.append(payload)
  return packet
}

private func makeChannelInfoPacket(index: UInt8, name: String, secret: Data) -> Data {
  var packet = Data([ResponseCode.channelInfo.rawValue, index])
  let nameBytes = Array(name.utf8.prefix(31))
  packet.append(contentsOf: nameBytes)
  packet.append(0)
  if nameBytes.count < 31 {
    packet.append(Data(repeating: 0, count: 31 - nameBytes.count))
  }
  packet.append(secret)
  return packet
}
