import CryptoKit
import Foundation
import Testing

@testable import MeshWX

/// Packed text (type 13, spec §8.1): the table, and the decoder against the bot's own.
@Suite("MeshWX packed text")
struct MeshWXPackedTextTests {
  private struct Sample: Decodable {
    struct Chunk: Decodable {
      let hex: String
      /// Nil where the bot's decoder refuses the bytes.
      let text: String?
    }

    /// Chunks the bot built from real products.
    let chunks: [Chunk]
    /// The same, truncated or with bits flipped behind the fixed bytes.
    let mutants: [Chunk]
  }

  /// The fixture, or the whole day it was drawn from when `MESHWX_PACKED_CORPUS` names the file.
  private func sample() throws -> Sample {
    let url: URL
    if let path = ProcessInfo.processInfo.environment["MESHWX_PACKED_CORPUS"] {
      url = URL(fileURLWithPath: path)
    } else {
      url = try #require(
        Bundle.module.url(
          forResource: "packed_text_chunks", withExtension: "json", subdirectory: "Fixtures"))
    }
    return try JSONDecoder().decode(Sample.self, from: Data(contentsOf: url))
  }

  private func vector(_ name: String) throws -> Data {
    let vector = try #require(MeshWXVectors.all.first { $0.name == name })
    return try #require(Data(meshWXHex: vector.hex))
  }

  private func chunk(_ data: Data) throws -> MeshWXText? {
    guard case let .text(text) = try MeshWXDecoder.decode(data).payload else { return nil }
    return text
  }

  // MARK: - The table

  @Test func theBundledTableIsTheOnePublished() throws {
    let url = try #require(MeshWXTables.bundledResourceDirectory).appendingPathComponent("text_table_1.json")
    let sum = SHA256.hash(data: try Data(contentsOf: url)).map { String(format: "%02x", $0) }.joined()
    #expect(sum == "3dd95762ca12d92a569c3da6b5713d660cf5a79f8977f6a88ccb22b0f9801fed")
    let table = try #require(MeshWXTextTables.shared.table(1))
    #expect(table.number == 1)
    #expect(table.tokens.count == 4193)
    #expect(MeshWXTextTables.shared.canReadPackedText)
    #expect(MeshWXTextTables.shared.table(2) == nil)
    #expect(!MeshWXTextTables(resourceDirectory: nil).canReadPackedText)
  }

  /// A table that is not byte for byte the published one would decode to readable nonsense.
  @Test func aTableThatDoesNotMatchItsSumIsNotUsed() throws {
    let bundled = try #require(MeshWXTables.bundledResourceDirectory)
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    for name in ["protocol.json", "text_table_1.json"] {
      try Data(contentsOf: bundled.appendingPathComponent(name)).write(to: directory.appendingPathComponent(name))
    }
    #expect(MeshWXTextTables(resourceDirectory: directory).canReadPackedText)

    let url = directory.appendingPathComponent("text_table_1.json")
    try (Data(contentsOf: url) + Data([0x0A])).write(to: url)
    let damaged = MeshWXTextTables(resourceDirectory: directory)
    #expect(damaged.table(1) == nil)
    #expect(!damaged.canReadPackedText)
  }

  /// Spec §8.1's small example, worked out there by hand.
  @Test func theSpecsSmallExample() throws {
    let file = #"{"table":9,"escape":2,"pad":5,"bits":[2,2,3,3,3,3],"tokens":[" ","rain","","S","now",""]}"#
    let table = try #require(MeshWXTextTable(file: Data(file.utf8)))
    #expect(try table.decode([0xB8, 0x7F]) == "Snow rain")
    #expect(try table.decode([0x98, 0x52, 0xC3]) == "°")
    #expect(try table.decode([]) == "")
    // ESCAPE with fewer than 8 bits behind it, and one byte of a character without the other.
    #expect(throws: MeshWXDecodeError.packedTextTruncated) { try table.decode([0x98]) }
    #expect(throws: MeshWXDecodeError.badUTF8) { try table.decode([0x98, 0x5F]) }
  }

  @Test(arguments: [
    #"{"table":1,"escape":0,"pad":2,"bits":[1,2,3],"tokens":["","a",""]}"#,
    #"{"table":1,"escape":0,"pad":2,"bits":[2,1,2],"tokens":["","a",""]}"#,
    #"{"table":1,"escape":0,"pad":1,"bits":[1,2,2],"tokens":["","","a"]}"#,
    #"{"table":1,"escape":0,"pad":2,"bits":[1,2,2],"tokens":["","é",""]}"#,
    #"{"table":1,"escape":0,"pad":2,"bits":[1,2],"tokens":["","a",""]}"#,
    #"{"table":1}"#
  ])
  func aDamagedTableFileIsRefused(_ file: String) {
    #expect(MeshWXTextTable(file: Data(file.utf8)) == nil)
  }

  // MARK: - Against the bot's decoder

  @Test func everyChunkDecodesAloneToTheBotsText() throws {
    let chunks = try sample().chunks
    #expect(!chunks.isEmpty)
    var wrong = 0
    for row in chunks {
      let data = try #require(Data(meshWXHex: row.hex))
      let message = try MeshWXDecoder.decode(data)
      guard case let .text(text) = message.payload, let want = row.text else {
        wrong += 1
        continue
      }
      // Bytes, since `==` on strings takes two spellings of one character for the same.
      if Array(text.text.utf8) != Array(want.utf8) { wrong += 1 }
      if try MeshWXEncoder.encode(message) != data { wrong += 1 }
    }
    #expect(wrong == 0, "of \(chunks.count)")
  }

  /// Truncated and bit-flipped chunks read exactly as the bot reads them, or are refused where it
  /// refuses them, and never yield more than a token a bit.
  @Test func damagedChunksAreReadOrRefusedAsTheBotDoes() throws {
    let mutants = try sample().mutants
    #expect(mutants.contains { $0.text == nil } && mutants.contains { $0.text != nil })
    var wrong = 0
    for row in mutants {
      let data = try #require(Data(meshWXHex: row.hex))
      let text = try? chunk(data)?.text
      if text.map({ Array($0.utf8) }) != row.text.map({ Array($0.utf8) }) { wrong += 1 }
      if let text, text.utf8.count > data.count * 8 * MeshWXTextTable.maxTokenBytes { wrong += 1 }
    }
    #expect(wrong == 0, "of \(mutants.count)")
  }

  @Test func everyLengthOfARealChunkIsSafe() throws {
    let data = try vector("packed_text_afd_cut_chunk0")
    for length in 4..<12 {
      #expect(throws: MeshWXDecodeError.truncated(what: "packed text", need: 12, have: length)) {
        _ = try MeshWXDecoder.decode(data.prefix(length))
      }
    }
    #expect(try chunk(data.prefix(12))?.text == "", "an empty body is the empty text")
    for length in 12...data.count { _ = try? MeshWXDecoder.decode(data.prefix(length)) }
    // The longest `data` the transport carries: whatever the bits are, it ends.
    var generator = SystemRandomNumberGenerator()
    for _ in 0..<500 {
      let body = (0..<153).map { _ in UInt8.random(in: 0...255, using: &generator) }
      let text = try? chunk(data.prefix(12) + Data(body))?.text
      #expect((text?.utf8.count ?? 0) <= 153 * 8 * 24)
    }
  }

  /// A byte order mark is three bytes of the text like any others, not something to strip.
  @Test func utf8IsReadStrictly() throws {
    let file = #"{"table":9,"escape":0,"pad":2,"bits":[1,2,2],"tokens":["","a",""]}"#
    let table = try #require(MeshWXTextTable(file: Data(file.utf8)))
    // 0 EF, 0 BB, 0 BF, 10 (a), padding.
    #expect(Array(try table.decode([0x77, 0xAE, 0xD7, 0xF7]).utf8) == [0xEF, 0xBB, 0xBF, 0x61])
  }

  // MARK: - The message

  @Test func aChunkInAnUnknownTableKeepsItsTagAndNoWords() throws {
    var data = try vector("packed_text_metar")
    data[8] = 7
    let message = try MeshWXDecoder.decode(data)
    guard case let .unreadableText(text) = message.payload else {
      Issue.record("expected an unreadable chunk")
      return
    }
    #expect(text.text.isEmpty)
    #expect(text.subject == .metarOrTAF && text.group == 60 && text.total == 1)
    #expect(text.packed?.table == 7)
    #expect(text.packed?.tag == MeshWXRequestTag(asker: 513, ask: 100))
    #expect(try MeshWXEncoder.encode(message) == data)

    // Likewise for an app with no table at all.
    guard case .unreadableText = try MeshWXDecoder.decode(
      vector("packed_text_metar"), textTables: MeshWXTextTables(resourceDirectory: nil)).payload
    else {
      Issue.record("expected an unreadable chunk")
      return
    }
  }

  /// The tag of an answer is bytes 4, 5 and 10 of its Request.
  @Test func theRequestAndItsAnswerCarryTheSameTag() throws {
    guard case let .request(request) = try MeshWXDecoder.decode(vector("request_reads_packed_text")).payload
    else {
      Issue.record("expected a request")
      return
    }
    #expect(request.readsPackedText)
    #expect(try request.encode()[3] == 0x91)
    for index in 0..<4 {
      #expect(try chunk(vector("packed_text_afd_cut_chunk\(index)"))?.packed?.tag == request.tag)
    }
  }
}
