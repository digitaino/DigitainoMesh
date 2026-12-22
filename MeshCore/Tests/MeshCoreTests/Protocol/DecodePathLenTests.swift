import Foundation
@testable import MeshCore
import Testing

@Suite("decodePathLen")
struct DecodePathLenTests {
  @Test(arguments: [
    (UInt8(0b0000_0101), 1, 5, 5),
    (UInt8(0x00), 1, 0, 0),
    (UInt8(0b0011_1111), 1, 63, 63),
    (UInt8(0b0100_0011), 2, 3, 6),
    (UInt8(0x7F), 2, 63, 126),
    (UInt8(0b1000_0100), 3, 4, 12),
    (UInt8(0x80), 3, 0, 0),
    (UInt8(0xBF), 3, 63, 189),
  ])
  func `decodes valid modes 0 through 2`(
    encoded: UInt8,
    expectedHashSize: Int,
    expectedHopCount: Int,
    expectedByteLength: Int
  ) {
    let result = decodePathLen(encoded)

    #expect(result?.hashSize == expectedHashSize)
    #expect(result?.hopCount == expectedHopCount)
    #expect(result?.byteLength == expectedByteLength)
  }

  @Test(arguments: [UInt8(0b1100_0001), UInt8(0xC0), UInt8(0xFF)])
  func `mode 3 reserved and flood sentinel return nil`(encoded: UInt8) {
    #expect(decodePathLen(encoded) == nil)
  }

  @Test(arguments: [
    (1, 5, UInt8(0x05)),
    (2, 10, UInt8(0x4A)),
    (3, 63, UInt8(0xBF)),
    (1, 100, UInt8(63)),
  ])
  func `encode packs hash size and clamped hop count`(
    hashSize: Int,
    hopCount: Int,
    expected: UInt8
  ) {
    #expect(encodePathLen(hashSize: hashSize, hopCount: hopCount) == expected)
  }

  @Test
  func `encode/decode round-trip`() {
    for hashSize in 1...3 {
      for hopCount in [0, 1, 31, 63] {
        let encoded = encodePathLen(hashSize: hashSize, hopCount: hopCount)
        let decoded = decodePathLen(encoded)
        #expect(decoded?.hashSize == hashSize, "Round-trip hashSize for \(hashSize)/\(hopCount)")
        #expect(decoded?.hopCount == hopCount, "Round-trip hopCount for \(hashSize)/\(hopCount)")
      }
    }
  }
}

// MARK: - Hash-size mode

@Suite("PathEncoding hash-size modes")
struct PathEncodingHashSizeTests {
  @Test(arguments: [
    (mode: UInt8(0), size: 1),
    (mode: UInt8(1), size: 2),
    (mode: UInt8(2), size: 3),
    // Mode 3 is reserved; the clamp keeps it inside the 3-byte protocol maximum. Reading the
    // mode as a power of two (4 bytes here) is what broke traces in 3-byte mode.
    (mode: UInt8(3), size: 3),
  ])
  func `hash sizes are linear in the mode, clamped to three bytes`(
    testCase: (mode: UInt8, size: Int)
  ) {
    #expect(PathEncoding.hashSize(forMode: testCase.mode) == testCase.size)
  }

  @Test(arguments: [1, 2, 3])
  func `a hop width round-trips through its mode`(size: Int) {
    #expect(PathEncoding.hashSize(forMode: PathEncoding.mode(forHashSize: size)) == size)
  }

  @Test
  func `an out-of-range width clamps to a usable mode`() {
    #expect(PathEncoding.mode(forHashSize: 0) == 0)
    #expect(PathEncoding.mode(forHashSize: 8) == 2)
  }
}
