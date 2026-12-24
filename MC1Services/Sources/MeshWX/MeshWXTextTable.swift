import CryptoKit
import Foundation
import OSLog
import Synchronization

// MARK: - One table

/// One code table for Packed text (spec §8.1, §16.4): the tokens, and what is needed to recognise
/// their codes.
///
/// The codes are canonical Huffman codes, so the file publishes lengths only: it lists its symbols
/// in code order and the codes count upward along that list. Nothing is ever sorted here, least of
/// all by comparing strings, which is the one step two languages could do differently.
public struct MeshWXTextTable: Sendable {
  static let maxCodeBits = 16
  static let maxTokenBytes = 24

  /// The number a Packed text names it by.
  public let number: UInt8
  /// Each symbol's characters as ASCII, in code order. Empty for the two controls.
  let tokens: [[UInt8]]
  /// The position of ESCAPE: the next 8 bits are one byte of the text.
  let escape: Int
  /// The position of PAD: the body ends here.
  let pad: Int
  /// By code length: the first code of that length, the position of its symbol, and how many codes
  /// have that length. Enough to recognise a code without storing one (spec §8.1).
  private let firstCode: [Int]
  private let firstPosition: [Int]
  private let codeCount: [Int]

  private struct File: Decodable {
    let table: UInt8
    let escape: Int
    let pad: Int
    let bits: [Int]
    let tokens: [String]
  }

  /// Reads a table file. Nil for a file that is not a whole table: one that does not fill the code
  /// space, or a token out of range, would decode to readable nonsense.
  init?(file data: Data) {
    guard let file = try? JSONDecoder().decode(File.self, from: data) else { return nil }
    let bits = file.bits
    let tokens = file.tokens.map { Array($0.utf8) }
    guard file.table > 0, bits.count == tokens.count, bits.count >= 2,
          file.pad == bits.count - 1, (0..<file.pad).contains(file.escape),
          bits[0] >= 1, bits[bits.count - 1] <= Self.maxCodeBits,
          zip(bits, bits.dropFirst()).allSatisfy({ $0 <= $1 })
    else { return nil }
    for (position, token) in tokens.enumerated() {
      let isControl = position == file.escape || position == file.pad
      guard isControl ? token.isEmpty : (1...Self.maxTokenBytes).contains(token.count),
            token.allSatisfy({ $0 == 0x0A || (0x20...0x7E).contains($0) })
      else { return nil }
    }

    var firstCode = [Int](repeating: 0, count: Self.maxCodeBits + 1)
    var firstPosition = firstCode
    var codeCount = firstCode
    var code = 0
    var previous = bits[0]
    for (position, width) in bits.enumerated() {
      code <<= width - previous
      previous = width
      if codeCount[width] == 0 {
        firstCode[width] = code
        firstPosition[width] = position
      }
      codeCount[width] += 1
      code += 1
    }
    // The codes fill the code space, so any run of bits is the start of some symbol and the decoder
    // never collects more than the longest code.
    guard code == 1 << previous else { return nil }

    number = file.table
    self.tokens = tokens
    escape = file.escape
    pad = file.pad
    self.firstCode = firstCode
    self.firstPosition = firstPosition
    self.codeCount = codeCount
  }

  /// The text of one chunk's body (spec §8.1), most significant bit first.
  ///
  /// Running out of bits between two codes, or inside one, is the normal end: what is left is
  /// padding. Every bit yields at most one token, so the text is bounded by the packet.
  ///
  /// - Throws: ``MeshWXDecodeError/packedTextTruncated`` when the body ends inside an escaped byte,
  ///   ``MeshWXDecodeError/badUTF8`` when the bytes collected are not UTF-8.
  func decode(_ body: some Sequence<UInt8>) throws -> String {
    var out: [UInt8] = []
    var value = 0
    var width = 0
    /// Bits still to read of an escaped byte; 0 while reading codes.
    var literalBits = 0

    scan: for byte in body {
      for shift in stride(from: 7, through: 0, by: -1) {
        value = value << 1 | Int(byte >> UInt8(shift) & 1)
        if literalBits > 0 {
          literalBits -= 1
          if literalBits == 0 {
            out.append(UInt8(value))
            value = 0
          }
          continue
        }
        width += 1
        let offset = value - firstCode[width]
        guard offset >= 0, offset < codeCount[width] else { continue }
        let symbol = firstPosition[width] + offset
        value = 0
        width = 0
        if symbol == pad { break scan }
        if symbol == escape {
          literalBits = 8
        } else {
          out.append(contentsOf: tokens[symbol])
        }
      }
    }
    guard literalBits == 0 else { throw MeshWXDecodeError.packedTextTruncated }
    // Validating, never repairing: a replacement character would hide a chunk that did not decode.
    guard let text = String(validating: out, as: UTF8.self) else { throw MeshWXDecodeError.badUTF8 }
    return text
  }
}

// MARK: - The bundle's tables

/// The code tables this app holds, read from the bundle on the first Packed text or Request.
///
/// `protocol.json` `v5.packed_text.tables` lists each table with the SHA-256 of its file. A file that
/// does not match its sum is not used: nothing on the air would show that the two ends hold
/// different tables, the words would just come out wrong (spec §16.4).
public final class MeshWXTextTables: Sendable {
  private static let log = Logger(subsystem: "com.mc1", category: "MeshWX")

  /// The app's own tables.
  public static let shared = MeshWXTextTables(resourceDirectory: MeshWXTables.bundledResourceDirectory)

  private struct ProtocolFile: Decodable {
    struct V5: Decodable {
      let packedText: PackedText?
      enum CodingKeys: String, CodingKey { case packedText = "packed_text" }
    }

    struct PackedText: Decodable { let tables: [Listing] }

    let v5: V5?
  }

  private struct Listing: Decodable {
    let table: UInt8
    let file: String
    let sha256: String
  }

  private struct Loaded {
    let listings: [Listing]
    /// Nil for a listed table whose file did not pass.
    var tables: [UInt8: MeshWXTextTable?] = [:]
  }

  private let resourceDirectory: URL?
  private let loaded = Mutex<Loaded?>(nil)

  /// - Parameter resourceDirectory: where `protocol.json` and the table files are. Nil holds no
  ///   table at all, which is an app that cannot read Packed text.
  public init(resourceDirectory: URL?) {
    self.resourceDirectory = resourceDirectory
  }

  /// The table with that number, or nil when this app does not have it.
  public func table(_ number: UInt8) -> MeshWXTextTable? {
    loaded.withLock { state in
      var current = state ?? Loaded(listings: readListings())
      defer { state = current }
      return table(number, in: &current)
    }
  }

  /// Whether this app can read Packed text at all: what flags bit 0 of its Requests says (spec §11).
  public var canReadPackedText: Bool {
    loaded.withLock { state in
      var current = state ?? Loaded(listings: readListings())
      defer { state = current }
      return current.listings.contains { table($0.table, in: &current) != nil }
    }
  }

  private func table(_ number: UInt8, in state: inout Loaded) -> MeshWXTextTable? {
    if let known = state.tables[number] { return known }
    guard let listing = state.listings.first(where: { $0.table == number }) else { return nil }
    let table = read(listing)
    state.tables[number] = .some(table)
    return table
  }

  private func readListings() -> [Listing] {
    guard let resourceDirectory else { return [] }
    let url = resourceDirectory.appendingPathComponent("protocol.json", isDirectory: false)
    guard let data = try? Data(contentsOf: url),
          let file = try? JSONDecoder().decode(ProtocolFile.self, from: data)
    else {
      Self.log.warning("MeshWX protocol.json did not load; no Packed text tables")
      return []
    }
    return file.v5?.packedText?.tables ?? []
  }

  private func read(_ listing: Listing) -> MeshWXTextTable? {
    guard let resourceDirectory,
          let data = try? Data(
            contentsOf: resourceDirectory.appendingPathComponent(listing.file, isDirectory: false))
    else {
      Self.log.warning("MeshWX text table \(listing.table) is not in the bundle")
      return nil
    }
    let sum = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    guard sum == listing.sha256.lowercased(), let table = MeshWXTextTable(file: data),
          table.number == listing.table
    else {
      Self.log.error("MeshWX text table \(listing.table) is damaged; Packed text is off")
      return nil
    }
    return table
  }
}
