import Foundation
@testable import MC1Services
import Testing

@Suite("ReactionService Tests")
struct ReactionServiceTests {
  @Test
  func `Builds correct wire format with Crockford Base32 identifier`() {
    let service = ReactionService()
    let timestamp: UInt32 = 1_704_067_200

    let text = service.buildReactionText(
      emoji: "👍",
      targetSender: "AlphaNode",
      targetText: "What's the situation at Main St today?",
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )

    // Emoji-first v1: {emoji}@[{sender}]\n{hash}
    #expect(text.hasPrefix("👍@[AlphaNode]\n"))

    // Verify 8-char Crockford Base32 identifier is present (lowercase) at end
    let idPattern = #/\n([0-9a-hj-km-np-tv-z]{8})$/#
    #expect(text.firstMatch(of: idPattern) != nil)
  }

  /// Stock 1.4.1 and later accept a reaction only when the emoji field is exactly one emoji;
  /// 1.3.0 to 1.4.0 accept only emoji-first. What we send must satisfy both.
  @Test
  func `A sent reaction is exactly one emoji before the mention, so every stock release shows a tapback`() throws {
    let service = ReactionService()
    let text = service.buildReactionText(
      emoji: "👍🏽",
      targetSender: "Node",
      targetText: "see you at the meetup",
      targetTimestamp: 1_704_067_200,
      localNodeName: "Me"
    )

    let emojiField = try #require(text.components(separatedBy: "@[").first)
    #expect(emojiField == "👍🏽")
    #expect(emojiField.count == 1)
    let parsed = try #require(ReactionParser.parse(text))
    #expect(parsed.emoji == "👍🏽")
    #expect(parsed.messageHash == ReactionParser.generateMessageHash(
      text: "see you at the meetup", timestamp: 1_704_067_200
    ))
  }

  @Test
  func `Builds wire format with short message`() {
    let service = ReactionService()
    let timestamp: UInt32 = 1_704_067_200

    let text = service.buildReactionText(
      emoji: "❤️",
      targetSender: "Node",
      targetText: "ok",
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )

    #expect(text.hasPrefix("❤️@[Node]\n"))
    #expect(ReactionParser.parse(text)?.targetSender == "Node")
  }

  @Test
  func `Generated identifier is consistent`() {
    let service = ReactionService()
    let timestamp: UInt32 = 1_704_067_200
    let targetText = "Hello world"

    let text1 = service.buildReactionText(
      emoji: "👍",
      targetSender: "Node",
      targetText: targetText,
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )

    let text2 = service.buildReactionText(
      emoji: "👍",
      targetSender: "Node",
      targetText: targetText,
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )

    #expect(text1 == text2)
  }

  @Test
  func `Different timestamps produce different identifiers`() {
    let service = ReactionService()
    let targetText = "Hello world"

    let text1 = service.buildReactionText(
      emoji: "👍",
      targetSender: "Node",
      targetText: targetText,
      targetTimestamp: 1_704_067_200,
      localNodeName: "Me"
    )

    let text2 = service.buildReactionText(
      emoji: "👍",
      targetSender: "Node",
      targetText: targetText,
      targetTimestamp: 1_704_067_201,
      localNodeName: "Me"
    )

    #expect(text1 != text2)
  }

  // MARK: - Disambiguation Tests

  @Test
  func `Finds indexed message by hash and preview`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    await service.indexMessage(
      id: messageID,
      channelIndex: 0,
      target: ChannelReactionTarget(senderName: "Node", text: "Hello world", timestamp: timestamp)
    )

    let reactionText = service.buildReactionText(
      emoji: "👍",
      targetSender: "Node",
      targetText: "Hello world",
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )

    let parsed = try #require(ReactionParser.parse(reactionText))
    let foundID = await service.findTargetMessage(parsed: parsed, channelIndex: 0)

    #expect(foundID == messageID)
  }

  @Test
  func `Returns most recently indexed when multiple candidates have same hash`() async throws {
    let service = ReactionService()
    let id1 = UUID()
    let id2 = UUID()
    let timestamp: UInt32 = 1_704_067_200

    // Index two messages with same hash (same text and timestamp)
    _ = await service.indexMessage(
      id: id1,
      channelIndex: 0,
      target: ChannelReactionTarget(senderName: "Node", text: "Same message", timestamp: timestamp)
    )

    // Small delay to ensure different indexedAt times
    try? await Task.sleep(for: .milliseconds(10))

    _ = await service.indexMessage(
      id: id2,
      channelIndex: 0,
      target: ChannelReactionTarget(senderName: "Node", text: "Same message", timestamp: timestamp)
    )

    // Build reaction for the message
    let reactionText = service.buildReactionText(
      emoji: "👍",
      targetSender: "Node",
      targetText: "Same message",
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )

    let parsed = try #require(ReactionParser.parse(reactionText))
    let foundID = await service.findTargetMessage(parsed: parsed, channelIndex: 0)

    // Should find the most recently indexed (id2)
    #expect(foundID == id2)
  }

  // MARK: - Pending Reactions Queue Tests

  @Test
  func `Queued reaction matches when message indexed`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    // Build reaction text for a message that doesn't exist yet
    let reactionText = service.buildReactionText(
      emoji: "👍",
      targetSender: "AlphaNode",
      targetText: "Hello world",
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )

    let parsed = try #require(ReactionParser.parse(reactionText))

    // Queue the reaction (target message not indexed yet)
    await service.queuePendingReaction(
      parsed: parsed,
      channelIndex: 0,
      senderNodeName: "BetaNode",
      rawText: reactionText,
      radioID: radioID
    )

    // Now index the target message - should return the pending reaction
    let matches = await service.indexMessage(
      id: messageID,
      channelIndex: 0,
      target: ChannelReactionTarget(senderName: "AlphaNode", text: "Hello world", timestamp: timestamp)
    )

    #expect(matches.count == 1)
    #expect(matches.first?.parsed.emoji == "👍")
    #expect(matches.first?.senderNodeName == "BetaNode")
  }

  @Test
  func `Multiple reactions for same target all match`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    // Queue multiple reactions for the same message
    for emoji in ["👍", "❤️", "😂"] {
      let reactionText = service.buildReactionText(
        emoji: emoji,
        targetSender: "AlphaNode",
        targetText: "Hello world",
        targetTimestamp: timestamp,
        localNodeName: "Me"
      )
      let parsed = try #require(ReactionParser.parse(reactionText))

      await service.queuePendingReaction(
        parsed: parsed,
        channelIndex: 0,
        senderNodeName: "BetaNode",
        rawText: reactionText,
        radioID: radioID
      )
    }

    // Index the target message - should return all pending reactions
    let matches = await service.indexMessage(
      id: messageID,
      channelIndex: 0,
      target: ChannelReactionTarget(senderName: "AlphaNode", text: "Hello world", timestamp: timestamp)
    )

    #expect(matches.count == 3)
    let emojis = Set(matches.map(\.parsed.emoji))
    #expect(emojis == ["👍", "❤️", "😂"])
  }

  @Test
  func `Hash mismatch prevents false match`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    // Queue a reaction for "Hello world"
    let reactionText = service.buildReactionText(
      emoji: "👍",
      targetSender: "AlphaNode",
      targetText: "Hello world",
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )
    let parsed = try #require(ReactionParser.parse(reactionText))

    await service.queuePendingReaction(
      parsed: parsed,
      channelIndex: 0,
      senderNodeName: "BetaNode",
      rawText: reactionText,
      radioID: radioID
    )

    // Index a different message (different hash)
    let matches = await service.indexMessage(
      id: messageID,
      channelIndex: 0,
      target: ChannelReactionTarget(senderName: "AlphaNode", text: "Different text", timestamp: timestamp)
    )

    // Should NOT match because hash is different
    #expect(matches.isEmpty)
  }

  @Test
  func `Clear removes all pending reactions`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    // Queue a reaction
    let reactionText = service.buildReactionText(
      emoji: "👍",
      targetSender: "AlphaNode",
      targetText: "Hello world",
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )
    let parsed = try #require(ReactionParser.parse(reactionText))

    await service.queuePendingReaction(
      parsed: parsed,
      channelIndex: 0,
      senderNodeName: "BetaNode",
      rawText: reactionText,
      radioID: radioID
    )

    // Clear all pending
    await service.clearPendingReactions()

    // Index the target message - should return nothing
    let matches = await service.indexMessage(
      id: messageID,
      channelIndex: 0,
      target: ChannelReactionTarget(senderName: "AlphaNode", text: "Hello world", timestamp: timestamp)
    )

    #expect(matches.isEmpty)
  }

  @Test
  func `Pending reactions are scoped by channel`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    // Queue a reaction for channel 0
    let reactionText = service.buildReactionText(
      emoji: "👍",
      targetSender: "AlphaNode",
      targetText: "Hello world",
      targetTimestamp: timestamp,
      localNodeName: "Me"
    )
    let parsed = try #require(ReactionParser.parse(reactionText))

    await service.queuePendingReaction(
      parsed: parsed,
      channelIndex: 0,
      senderNodeName: "BetaNode",
      rawText: reactionText,
      radioID: radioID
    )

    // Index on channel 1 - should NOT match
    let matchesChannel1 = await service.indexMessage(
      id: messageID,
      channelIndex: 1,
      target: ChannelReactionTarget(senderName: "AlphaNode", text: "Hello world", timestamp: timestamp)
    )

    #expect(matchesChannel1.isEmpty)

    // Index on channel 0 - should match
    let matchesChannel0 = await service.indexMessage(
      id: messageID,
      channelIndex: 0,
      target: ChannelReactionTarget(senderName: "AlphaNode", text: "Hello world", timestamp: timestamp)
    )

    #expect(matchesChannel0.count == 1)
  }

  // MARK: - DM Reaction Tests

  @Test
  func `Builds DM wire format`() {
    let service = ReactionService()
    let text = service.buildDMReactionText(
      emoji: "👍",
      targetText: "Hello world",
      targetTimestamp: 1_704_067_200
    )
    #expect(text.hasPrefix("👍\n"))
    #expect(!text.contains("@[")) // the DM form must never carry the channel's sender field
  }

  @Test
  func `Indexes DM message and finds by hash`() async {
    let service = ReactionService()
    let messageID = UUID()
    let contactID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    _ = await service.indexDMMessage(
      id: messageID,
      contactID: contactID,
      text: "Hello world",
      timestamp: timestamp
    )

    let hash = ReactionParser.generateMessageHash(text: "Hello world", timestamp: timestamp)
    let foundID = await service.findDMTargetMessage(
      messageHash: hash,
      contactID: contactID
    )

    #expect(foundID == messageID)
  }

  @Test
  func `DM pending reactions match when message indexed`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let contactID = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    let reactionText = service.buildDMReactionText(
      emoji: "👍",
      targetText: "Hello world",
      targetTimestamp: timestamp
    )

    let parsed = try #require(ReactionParser.parseDM(reactionText))

    await service.queuePendingDMReaction(
      parsed: parsed,
      contactID: contactID,
      senderName: "Alice",
      rawText: reactionText,
      radioID: radioID
    )

    let matches = await service.indexDMMessage(
      id: messageID,
      contactID: contactID,
      text: "Hello world",
      timestamp: timestamp
    )

    #expect(matches.count == 1)
    #expect(matches.first?.parsed.emoji == "👍")
  }

  @Test
  func `DM reactions scoped by contact`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let contactID1 = UUID()
    let contactID2 = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    let reactionText = service.buildDMReactionText(
      emoji: "👍",
      targetText: "Hello world",
      targetTimestamp: timestamp
    )
    let parsed = try #require(ReactionParser.parseDM(reactionText))

    // Queue for contact1
    await service.queuePendingDMReaction(
      parsed: parsed,
      contactID: contactID1,
      senderName: "Alice",
      rawText: reactionText,
      radioID: radioID
    )

    // Index for contact2 - should NOT match
    let matchesContact2 = await service.indexDMMessage(
      id: messageID,
      contactID: contactID2,
      text: "Hello world",
      timestamp: timestamp
    )
    #expect(matchesContact2.isEmpty)

    // Index for contact1 - should match
    let matchesContact1 = await service.indexDMMessage(
      id: messageID,
      contactID: contactID1,
      text: "Hello world",
      timestamp: timestamp
    )
    #expect(matchesContact1.count == 1)
  }

  @Test
  func `DM hash mismatch prevents false match`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let contactID = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    // Queue a reaction for "Hello world"
    let reactionText = service.buildDMReactionText(
      emoji: "👍",
      targetText: "Hello world",
      targetTimestamp: timestamp
    )
    let parsed = try #require(ReactionParser.parseDM(reactionText))

    await service.queuePendingDMReaction(
      parsed: parsed,
      contactID: contactID,
      senderName: "Alice",
      rawText: reactionText,
      radioID: radioID
    )

    // Index a different message (different hash)
    let matches = await service.indexDMMessage(
      id: messageID,
      contactID: contactID,
      text: "Different text",
      timestamp: timestamp
    )

    // Should NOT match because hash is different
    #expect(matches.isEmpty)
  }

  @Test
  func `Clear removes DM pending reactions`() async throws {
    let service = ReactionService()
    let messageID = UUID()
    let contactID = UUID()
    let radioID = UUID()
    let timestamp: UInt32 = 1_704_067_200

    // Queue a DM reaction
    let reactionText = service.buildDMReactionText(
      emoji: "👍",
      targetText: "Hello world",
      targetTimestamp: timestamp
    )
    let parsed = try #require(ReactionParser.parseDM(reactionText))

    await service.queuePendingDMReaction(
      parsed: parsed,
      contactID: contactID,
      senderName: "Alice",
      rawText: reactionText,
      radioID: radioID
    )

    // Clear all pending
    await service.clearPendingReactions()

    // Index the target message - should return nothing
    let matches = await service.indexDMMessage(
      id: messageID,
      contactID: contactID,
      text: "Hello world",
      timestamp: timestamp
    )

    #expect(matches.isEmpty)
  }

  /// The send queue builds text, picture and tune reactions through this one function; upstream's
  /// writes mention-first, which stock 1.3.0 to 1.4.0 show as chat.
  @Test
  func `A reaction built from a target is emoji-first and parses back`() throws {
    let target = ChannelReactionTarget(senderName: "Alpha Node", messageHash: "b45pc4ek")

    let text = ReactionService().buildReactionText(emoji: "👍", target: target)

    #expect(text == "👍@[Alpha Node]\nb45pc4ek")
    let parsed = try #require(ReactionParser.parse(text))
    #expect(parsed.targetSender == target.senderName)
    #expect(parsed.messageHash == target.messageHash)
  }
}
