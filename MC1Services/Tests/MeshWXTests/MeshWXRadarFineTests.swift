import Foundation
import Testing

@testable import MeshWX

/// The 1° radar tile (type 14, spec §13.6), and the byte of a Coverage that announces it (§10).
///
/// The packets are the shared ones of `docs/meshwx_v5_vectors.json`; the ones that are to be refused
/// are in no file and are written out here, as they are in the bot's and the web client's tests.
@Suite("MeshWX radar, 1 degree")
struct MeshWXRadarFineTests {

  private static func vector(_ name: String) throws -> Data {
    let vector = try #require(MeshWXVectors.all.first { $0.name == name })
    return try #require(Data(meshWXHex: vector.hex))
  }

  private static func bytes(_ hex: String) throws -> Data { try #require(Data(meshWXHex: hex)) }

  private static func radar(_ data: Data) throws -> MeshWXRadar {
    guard case let .radar(radar) = try MeshWXDecoder.decode(data).payload else {
      throw MeshWXDecodeError.badUTF8
    }
    return radar
  }

  // MARK: - The shared packets

  @Test func `the shared tiles decode to their squares and go back to the same bytes`() throws {
    let want: [(name: String, bytes: Int, south: Double, west: Double, product: UInt8, isCoarse: Bool, wet: Int)] = [
      ("radar_fine_tile", 100, 32.5, -97.5, 1, false, 439),
      ("radar_fine_austin", 41, 30, -98, 1, false, 155),
      ("radar_fine_coarse_partial", 26, 24.5, -99, 1, true, 7),
      ("radar_fine_dry", 13, 21, -158.5, 12, false, 0),
      ("radar_fine_range", 23, -0.5, 179, 31, false, 2)
    ]
    for tile in want {
      let data = try Self.vector(tile.name)
      let message = try MeshWXDecoder.decode(data)
      #expect(message.header.type == .radarFine && message.header.rawType == 14)
      let radar = try Self.radar(data)
      #expect(data.count == tile.bytes)
      #expect(radar.tile == MeshWXRadarTile(south: tile.south, west: tile.west, zoom: -1), "\(tile.name)")
      #expect(radar.product == tile.product && radar.isCoarse == tile.isCoarse && radar.wetCellCount == tile.wet)
      #expect(radar.takenMinutes == 29_832_458 && radar.tile.spanDegrees == 1)
      #expect(try MeshWXEncoder.encode(message) == data, "\(tile.name)")
    }
    let partial = try Self.radar(Self.vector("radar_fine_coarse_partial"))
    #expect(partial.bounds == MeshWXRadarBounds(row0: 0, row1: 7, col0: 0, col1: 15))
    #expect(partial.tile.cellDegrees(size: partial.size) == 1.0 / 16)
    let austin = try Self.radar(Self.vector("radar_fine_austin"))
    #expect(austin.tile.cellDegrees(size: austin.size) == 1.0 / 32)
    #expect(austin.level(row: 0, col: 0) == .light && austin.level(row: 31, col: 31) == .none)
  }

  // MARK: - What is refused, and what is unknown

  @Test func `a tile that leaves the map and one without cells are refused`() throws {
    #expect(throws: MeshWXDecodeError.radarFineOffMap(south: 30, west: 179.5)) {
      _ = try MeshWXDecoder.decode(Self.bytes("017a4ce40a35c7011eb3000600"))
    }
    for hex in ["017a4ce40a35c7011e4bff0600", "017a4ce40a35c701599eff0500"] {
      #expect(throws: MeshWXDecodeError.self, "\(hex)") { _ = try MeshWXDecoder.decode(Self.bytes(hex)) }
    }
    #expect(throws: MeshWXDecodeError.truncated(what: "radar fine", need: 13, have: 12)) {
      _ = try MeshWXDecoder.decode(Self.bytes("2e7a4ce40a35c7011561ff32"))
    }
    let data = try Self.vector("radar_fine_austin")
    #expect(throws: MeshWXDecodeError.self) { _ = try MeshWXDecoder.decode(data.dropLast(3)) }
    #expect(try Self.radar(data + Data([0xAA, 0xBB])) == Self.radar(data), "bytes after the tree are ignored")
    var bounds = try Self.vector("radar_fine_coarse_partial")
    bounds[13] = 16
    #expect(throws: MeshWXDecodeError.self) { _ = try MeshWXDecoder.decode(bounds) }
  }

  /// Not broken: its number counts, so it leaves no gap (spec §2.4).
  @Test func `a packet with the reserved bit is a message of an unknown type`() throws {
    // `radar_fine_dry` with bit 7 of the shape byte set; also cut off after that byte, and off the map.
    for hex in ["2e7a4ce40a35c7011561ffb200", "2e7a4ce40a35c7011561ffb2", "2e7a4ce40a35c7015961ffb3"] {
      let message = try MeshWXDecoder.decode(Self.bytes(hex))
      #expect(message.payload == .unknown)
      #expect(message.header == MeshWXHeader(seq: 46, bot: 0x4C7A, rawType: 14, flags: 4))
    }
  }

  // MARK: - The lattice

  @Test(arguments: [
    (30.2672, -97.7431, 30.0, -98.0), (32.78, -96.80, 32.5, -97.5), (39.74, -104.99, 39.0, -105.5),
    (21.31, -157.86, 21.0, -158.5), (18.47, -66.11, 18.0, -66.5), (30.25, -97.75, 30.0, -98.0),
    (30.75, -97.25, 30.5, -97.5), (-0.1, 0.1, -0.5, -0.5), (30.5, -97.5, 30.0, -98.0)
  ])
  func `the 1 degree tile of a coordinate`(_ latitude: Double, _ longitude: Double, _ south: Double, _ west: Double) {
    let tile = MeshWXRadarTile.containing(latitude: latitude, longitude: longitude, zoom: -1)
    #expect(tile == MeshWXRadarTile(south: south, west: west, zoom: -1))
    #expect(tile.contains(latitude: latitude, longitude: longitude))
    let wide = MeshWXRadarTile.containing(latitude: latitude, longitude: longitude, zoom: 0)
    #expect(wide.south <= tile.south && wide.west <= tile.west && wide.north >= tile.north && wide.east >= tile.east)
  }

  @Test func `a step is half the span at every zoom`() {
    #expect((-1...3).map { MeshWXRadarTile.step(zoom: $0) } == [0.5, 1, 2, 4, 8])
    for zoom in -1...3 {
      #expect(MeshWXRadarTile(south: 0, west: 0, zoom: zoom).spanDegrees == 2 * MeshWXRadarTile.step(zoom: zoom))
    }
  }

  // MARK: - The encoder

  private static func encode(
    south: Double = 30, west: Double = -98, product: UInt8 = 1, cells: [UInt8] = MeshWXRadarTests.grid(32)
  ) throws -> Data {
    try MeshWXEncoder.radar(
      seq: 1, bot: 0x4C7A, takenMinutes: 5, south: south, west: west, zoom: -1, product: product, cells: cells)
  }

  @Test func `every half degree goes there and back`() throws {
    let edges = Array(stride(from: -1.0, through: 1, by: 0.5))
    for (south, west) in edges.flatMap({ south in edges.map { (south, $0) } }) + [(-90, -180), (89, 179), (88.5, 178.5)] {
      let radar = try Self.radar(Self.encode(south: south, west: west, product: 31))
      #expect(radar.south == south && radar.west == west && radar.zoom == -1 && radar.product == 31)
    }
  }

  @Test func `the encoder refuses what a type 14 packet cannot carry`() {
    #expect(throws: MeshWXEncodeError.outOfRange(field: "radar product", value: 32)) { try Self.encode(product: 32) }
    for south in [30.25, 89.5, 90, -90.5, .nan] {
      #expect(throws: MeshWXEncodeError.self, "\(south)") { try Self.encode(south: south) }
    }
    for west in [-97.75, 179.5, -180.5] {
      #expect(throws: MeshWXEncodeError.self, "\(west)") { try Self.encode(west: west) }
    }
  }

  // MARK: - Coverage

  @Test func `the abilities byte is read when it is there, and what follows it is not`() throws {
    func coverage(_ data: Data) throws -> MeshWXCoverage {
      guard case let .coverage(coverage) = try MeshWXDecoder.decode(data).payload else { throw MeshWXDecodeError.badUTF8 }
      return coverage
    }
    let plain = try Self.vector("coverage_wx_aus")
    let with = try Self.vector("coverage_wx_aus_abilities")
    #expect(try coverage(plain).abilities == nil && !coverage(plain).offersFineRadar)
    #expect(try coverage(with).abilities == 1 && coverage(with).offersFineRadar)
    var same = try coverage(with)
    same.abilities = nil
    #expect(try same == coverage(plain))
    #expect(try coverage(with + Data([0xFF, 0x00])) == coverage(with))
    // Another ability alone, and none at all.
    #expect(try !coverage(plain + Data([0xFE])).offersFineRadar && !coverage(plain + Data([0])).offersFineRadar)
    // The longest a bot sends: 22 offices and 29 runs with the byte are under the limit, and 154 bytes; 30 runs
    // without it are the limit itself.
    for (runs, abilities, size) in [(29, UInt8?(1), 154), (30, nil, 157)] {
      let sent = MeshWXCoverage(
        latitude: 30, longitude: -98, radiusKilometres: 120, stationCap: 13, officeIndices: Array(0..<22),
        areas: (0..<runs).map { MeshWXAreaRun(stateIndex: 42, isCounty: false, start: UInt16($0 * 3 + 1), run: 2) },
        areasCut: abilities != nil, abilities: abilities)
      let data = try MeshWXEncoder.coverage(seq: 1, bot: 0x4C7A, sent)
      #expect(data.count == size && data.count <= MeshWXWire.maxSend)
      #expect(try coverage(data) == sent)
    }
  }

  @Test func `a coverage saved without abilities reads as having said nothing`() throws {
    let coverage = MeshWXCoverage(
      latitude: 30, longitude: -98, radiusKilometres: 120, stationCap: 13, officeIndices: [35], areas: [], abilities: 1)
    let saved = try JSONEncoder().encode(coverage)
    #expect(try JSONDecoder().decode(MeshWXCoverage.self, from: saved) == coverage)
    var object = try #require(try JSONSerialization.jsonObject(with: saved) as? [String: Any])
    #expect(object.removeValue(forKey: "abilities") != nil)
    let old = try JSONDecoder().decode(MeshWXCoverage.self, from: JSONSerialization.data(withJSONObject: object))
    #expect(old.abilities == nil && !old.offersFineRadar && old.officeIndices == [35])
  }
}
