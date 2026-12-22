import Foundation
@testable import MC1Services
import Testing

/// Reactions this fork sent before 2026-10-04 quote the message they react to, so every hit on
/// a reacted-to message also hits the row that carried the reaction. The timeline hides that
/// row, so a result pointing at it could not be opened.
@Suite("Search hides quoting reaction carriers")
struct SearchReactionCarrierTests {
  private static let target = "see you at the meetup"

  @Test(arguments: [MessageStatus.sent, .failed])
  func `a sent carrier is not a result, a failed one is`(status: MessageStatus) async throws {
    let store = try PersistenceStore(modelContainer: PersistenceStore.createContainer(inMemory: true))
    let radioID = UUID()
    let contactID = UUID()
    let message = Self.message(Self.target, radioID: radioID, contactID: contactID, age: 60)
    let carrier = Self.message(
      ReactionParser.buildDMReactionText(emoji: "👍", targetText: Self.target, targetTimestamp: message.timestamp),
      radioID: radioID, contactID: contactID, age: 0, outgoing: true, status: status
    )
    try await store.saveMessage(message)
    try await store.saveMessage(carrier)

    let hits = try await store.searchDirectMessages(
      radioID: radioID, contactID: contactID, query: ChatSearchQuery(rawQuery: "meetup"), limit: 10
    )

    // A failed carrier is a visible row the user can retry, so it stays findable.
    #expect(hits.map(\.id) == (status == .failed ? [carrier.id, message.id] : [message.id]))
  }

  private static func message(
    _ text: String, radioID: UUID, contactID: UUID, age: TimeInterval,
    outgoing: Bool = false, status: MessageStatus = .delivered
  ) -> MessageDTO {
    let date = Date(timeIntervalSince1970: 1_700_000_000 - age)
    return MessageDTO(from: Message(
      radioID: radioID, contactID: contactID, text: text,
      timestamp: UInt32(date.timeIntervalSince1970), createdAt: date, sortDate: date,
      directionRawValue: (outgoing ? MessageDirection.outgoing : .incoming).rawValue,
      statusRawValue: status.rawValue
    ))
  }
}
