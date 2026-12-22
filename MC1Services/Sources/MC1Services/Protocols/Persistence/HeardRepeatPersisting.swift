import Foundation
import MeshCore

public struct SentChannelMessageKey: Hashable, Sendable {
  public let channelIndex: UInt8
  public let timestamp: UInt32

  public init(channelIndex: UInt8, timestamp: UInt32) {
    self.channelIndex = channelIndex
    self.timestamp = timestamp
  }
}

/// Store operations for correlating RX observations with a known message.
public protocol HeardRepeatPersisting: Actor {
  /// Recent sent channel keys for echo filtering, or `nil` to fail open to store lookups.
  func fetchRecentSentChannelMessageKeys(radioID: UUID, limit: Int) async throws -> [SentChannelMessageKey]?

  /// Recent incoming channel deduplication keys for arrival filtering, or `nil` to fail open.
  func fetchRecentIncomingChannelDeduplicationKeys(radioID: UUID, limit: Int) async throws -> [String]?

  /// Find a sent channel message by exact channel, sender timestamp, and text on the sending radio
  func findSentChannelMessage(radioID: UUID, channelIndex: UInt8, timestamp: UInt32, text: String) async throws -> MessageDTO?

  /// Same radio scope as `MessagePersisting.fetchMessage(deduplicationKey:radioID:)`.
  /// Incoming extras join on the content-based key, not `Message.timestamp`.
  func fetchMessage(deduplicationKey: String, radioID: UUID) async throws -> MessageDTO?

  /// Outgoing channel rows matching `timestamp` window (`airTime`) plus incoming rows matching
  /// local `createdAt` window (`receiveTime`) for datagram identity/repeat correlation.
  func fetchChannelMessagesForDatagramCorrelation(
    radioID: UUID,
    channelIndex: UInt8,
    around date: Date
  ) async throws -> [MessageDTO]

  /// Save a message repeat entry
  func saveMessageRepeat(_ dto: MessageRepeatDTO) async throws

  /// Fetch all repeats for a message
  func fetchMessageRepeats(messageID: UUID) async throws -> [MessageRepeatDTO]

  /// Increment heard repeats count and return new count
  func incrementMessageHeardRepeats(id: UUID) async throws -> Int

  /// Stamp the mesh-wide packet content hash onto a message, first writer wins.
  /// Every echo of one transmission shares the hash, so which echo stamps it is
  /// immaterial — but a hash already present (a retry's echo racing an earlier
  /// attempt's) is never overwritten, keeping the row pinned to one wire packet.
  func setMessagePacketContentHashIfMissing(id: UUID, contentHash: String) async throws

  /// Cache the distinct observer count for a message's packet. The count grows as
  /// more observers report, so unlike the hash every write overwrites, and
  /// `checkedAt` records when the figure was read from the server.
  func setMessageObserverCount(id: UUID, count: Int, checkedAt: Date) async throws

  /// Forget everything this row knows about its packet: the content hash and the
  /// cached observer count with its check time.
  ///
  /// The counterpart to `setMessagePacketContentHashIfMissing`'s first-writer-wins
  /// rule. That rule is right for the echoes of one transmission and wrong for a
  /// resend, which puts a *different* packet on the air under the same message id:
  /// without this the row would keep pointing at the packet that was resent, so
  /// the eye badge and the Network View would describe the previous attempt
  /// forever (Rafael, 2026-09-05: "when we resend a message the eye/network view
  /// does not update"). Clearing all three lets the next echo stamp the new hash.
  func clearMessagePacketScope(id: UUID) async throws
  /// Current canonical, dedup, and insert in one turn.
  /// A nil path adopts the observation (filling unknown route and empty region from
  /// `canonicalContext`, when given); empty path bytes are a 0-hop, and a distinct path is an extra arrival.
  func admitIncomingPath(
    messageID: UUID,
    pathNodes: Data,
    pathLength: UInt8,
    snr: Double?,
    rssi: Int?,
    receivedAt: Date,
    rxLogEntryID: UUID?,
    canonicalContext: IncomingCanonicalContext?
  ) async throws -> IncomingPathAdmission

  /// Records every sent echo, including identical paths, while its timestamp matches.
  /// Returns nil for a duplicate RX entry or an echo from a prior send.
  func admitSentEcho(
    messageID: UUID,
    expectedTimestamp: UInt32,
    receivedAt: Date,
    pathNodes: Data,
    pathLength: UInt8,
    snr: Double?,
    rssi: Int?,
    rxLogEntryID: UUID?
  ) async throws -> Int?

  /// Reprocessed `.tcFlood` region written onto a datagram message from the canonical RX row,
  /// including a later rewrite; backfills an unknown incoming `routeType` to `.tcFlood`.
  func updateMessageRegion(
    id: UUID,
    regionScope: String?,
    regionScopeMatches: [String]
  ) async throws

  /// Writes path columns only when they are still nil. Fetch by id; `#Predicate` cannot match `Data`.
  /// Leaves snr and heardRepeats unchanged.
  func adoptIncomingPathIfUnknown(
    id: UUID,
    pathNodes: Data,
    pathLength: UInt8
  ) async throws -> Bool

  /// Increment send count and return new count
  func incrementMessageSendCount(id: UUID) async throws -> Int
}

public extension HeardRepeatPersisting {
  func fetchChannelMessagesForDatagramCorrelation(
    radioID _: UUID,
    channelIndex _: UInt8,
    around _: Date
  ) async throws -> [MessageDTO] {
    []
  }

  func admitIncomingPath(
    messageID: UUID,
    pathNodes: Data,
    pathLength: UInt8,
    snr: Double?,
    rssi: Int?,
    receivedAt: Date,
    rxLogEntryID: UUID?
  ) async throws -> IncomingPathAdmission {
    try await admitIncomingPath(
      messageID: messageID,
      pathNodes: pathNodes,
      pathLength: pathLength,
      snr: snr,
      rssi: rssi,
      receivedAt: receivedAt,
      rxLogEntryID: rxLogEntryID,
      canonicalContext: nil
    )
  }

  func updateMessageRegion(
    id _: UUID,
    regionScope _: String?,
    regionScopeMatches _: [String]
  ) async throws {}

  func fetchRecentSentChannelMessageKeys(radioID _: UUID, limit _: Int) async throws -> [SentChannelMessageKey]? {
    nil
  }

  func fetchRecentIncomingChannelDeduplicationKeys(radioID _: UUID, limit _: Int) async throws -> [String]? {
    nil
  }
}
