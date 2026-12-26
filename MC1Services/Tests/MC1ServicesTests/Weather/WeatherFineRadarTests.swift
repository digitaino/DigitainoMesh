import Foundation
@testable import MC1Services
import MeshCore
import MeshWX
import Testing

/// The 1° radar tile (spec §13.6) in the stored state and through the service: where it is saved,
/// who is asked for it, and what settles the ask.
@Suite("Weather 1 degree radar")
struct WeatherFineRadarTests {
  private typealias F = WeatherFixture

  private static let fine = MeshWXRadarTile(south: 30, west: -98, zoom: -1)
  /// What a bot sends in its place: the zoom 0 tile of the same coordinate.
  private static let fallback = MeshWXRadarTile(south: 30, west: -98, zoom: 0)
  private static let ask = WeatherRadarCard.ask(square: fine)

  private static var announced: MeshWXCoverage {
    var coverage = F.austinCoverage
    coverage.abilities = 1
    return coverage
  }

  private static func radar(
    _ seq: UInt8, _ tile: MeshWXRadarTile, takenMinutes: UInt32 = F.t0Minutes, bot: UInt16 = F.botID
  ) -> MeshWXMessage {
    F.radar(
      seq: seq, takenMinutes: takenMinutes, south: tile.south, west: tile.west, zoom: tile.zoom, wet: [(1, 1, 2)], bot: bot)
  }

  private static func state(_ tiles: [MeshWXRadarTile]) -> WeatherBotState {
    var state = WeatherBotState(botID: F.botID)
    for (index, tile) in tiles.enumerated() {
      _ = WeatherStateReducer.apply(
        radar(UInt8(index + 1), tile, takenMinutes: F.t0Minutes + UInt32(index)), to: &state, receivedAt: F.t0)
    }
    return state
  }

  private static func object(_ state: WeatherBotState) throws -> [String: Any] {
    try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as? [String: Any])
  }

  private static func read(_ object: [String: Any]) throws -> WeatherBotState {
    try JSONDecoder().decode(WeatherBotState.self, from: JSONSerialization.data(withJSONObject: object))
  }

  // MARK: - The file

  @Test
  func `a fine picture is saved under its own key and radarTiles holds none`() throws {
    let state = Self.state([F.austinTile, Self.fine, Self.fallback, MeshWXRadarTile(south: 30.5, west: -97.5, zoom: -1)])
    #expect(state.radarTiles.count == 4)
    let object = try Self.object(state)
    func zooms(_ key: String) throws -> [Int] {
      try #require(object[key] as? [[String: Any]]).compactMap { ($0["tile"] as? [String: Any])?["zoom"] as? Int }
    }
    #expect(try zooms("radarTiles") == [0, 0])
    #expect(try zooms("fineRadarTiles") == [-1, -1])
    #expect(try Self.read(object) == state, "both lists joined in the order they had")
  }

  /// What a build of 20 September to 2 October 2026 reads of the pictures: its edges are integers, and one that is
  /// none costs it the whole file.
  private struct September: Decodable {
    struct Stored: Decodable {
      struct Tile: Decodable { var south: Int, west: Int, zoom: Int }
      struct Radar: Decodable { var takenMinutes: UInt32, south: Int8, west: Int16, zoom: UInt8, product: UInt8, cells: [UInt8] }
      var tile: Tile
      var radar: Radar
    }

    var botID: UInt16
    var radarTiles: [Stored]
  }

  @Test
  func `the file reads in the shape of 20 September`() throws {
    let state = Self.state([F.austinTile, MeshWXRadarTile(south: 30.5, west: -97.5, zoom: -1), Self.fine, Self.fallback])
    let old = try JSONDecoder().decode(September.self, from: JSONEncoder().encode(state))
    #expect(old.botID == F.botID)
    #expect(old.radarTiles.map(\.tile.south) == [30, 29])
    // The shape is the reason for the key: the other list does not read in it.
    let object = try Self.object(state)
    let fine = try JSONSerialization.data(withJSONObject: ["botID": 1, "radarTiles": #require(object["fineRadarTiles"])])
    #expect(throws: DecodingError.self) { _ = try JSONDecoder().decode(September.self, from: fine) }
  }

  @Test
  func `an unreadable fineRadarTiles costs only the fine pictures`() throws {
    let state = Self.state([F.austinTile, Self.fine])
    let object = try Self.object(state)
    let bad: [Any] = ["nonsense", 7, [["tile": "here"]], NSNull()]
    for value in bad {
      var damaged = object
      damaged["fineRadarTiles"] = value
      #expect(try Self.read(damaged).radarTiles.map(\.tile) == [F.austinTile])
    }
    var without = object
    without.removeValue(forKey: "fineRadarTiles")
    #expect(try Self.read(without).radarTiles.map(\.tile) == [F.austinTile])
    // Off the lattice, off the map, and a larger one under this key are dropped one by one.
    var frames = try #require(object["fineRadarTiles"] as? [[String: Any]])
    let whole = frames[0]
    for (south, west, zoom) in [(30.25, -98.0, -1), (89.5, -98, -1), (30, 179.5, -1), (30, -98, 0), (30, -98, -2)] {
      var frame = whole
      var radar = try #require(frame["radar"] as? [String: Any])
      let tile: [String: Any] = ["south": south, "west": west, "zoom": zoom]
      radar.merge(tile) { $1 }
      frame["tile"] = tile
      frame["radar"] = radar
      frames.append(frame)
    }
    var mixed = object
    mixed["fineRadarTiles"] = frames
    #expect(try Self.read(mixed) == state)
  }

  @Test
  func `the written encoder writes every key and a full state comes back equal`() throws {
    var state = WeatherBotState(botID: F.botID)
    let messages = [
      F.warning(seq: 1), F.observations(seq: 2, stations: [(202, 88)]), F.forecast(seq: 3),
      F.text(seq: 4, group: 7, index: 0, total: 2, text: "part"), F.coverage(seq: 5, Self.announced),
      F.areaSweep(seq: 6, group: 3, index: 0, total: 1, entries: [F.texasSweepEntry]),
      Self.radar(7, F.austinTile), Self.radar(8, Self.fine),
      F.digest(seq: 9, entries: [(F.svw42, 60), (F.svw43, 60)]),
      // Two numbers missing.
      F.cancel(seq: 12, identity: F.wsw7)
    ]
    for message in messages { _ = WeatherStateReducer.apply(message, to: &state, receivedAt: F.t0) }
    state.lastLiveHeardAt = F.t0
    state.endings = [F.wsw7: F.t0]
    state.unbundledForecasts = ["30.000,-98.000": try #require(state.forecasts[102])]
    state.pendingUpgrades = [
      F.svw43: WeatherPendingUpgrade(warning: try #require(state.warnings[F.svw42]).warning, cancelledAt: F.t0)
    ]

    // Each field holds something, so that none can go missing unseen.
    let fields = Mirror(reflecting: state).children
    for (label, value) in fields {
      let mirror = Mirror(reflecting: value)
      let isEmpty = [.collection, .dictionary, .set, .optional].contains(mirror.displayStyle) && mirror.children.isEmpty
      #expect(!isEmpty, "\(label ?? "?")")
    }
    #expect(state.needsDigest)
    let object = try Self.object(state)
    #expect(Set(object.keys) == Set(fields.compactMap(\.label)).union(["fineRadarTiles"]))
    #expect(try Self.read(object) == state)
  }

  @Test
  func `80 pictures of all sizes are kept, the oldest dropped first`() {
    var state = WeatherBotState(botID: F.botID)
    for step in 0..<90 {
      let tile = MeshWXRadarTile.containing(latitude: 30 + Double(step % 7), longitude: -98, zoom: step % 4 - 1)
      _ = WeatherStateReducer.apply(
        Self.radar(UInt8(step), tile, takenMinutes: F.t0Minutes + UInt32(step)), to: &state,
        receivedAt: F.t0.addingTimeInterval(Double(step) * 60))
    }
    #expect(state.radarTiles.count == 80)
    #expect(state.radarTiles.last?.takenMinutes == F.t0Minutes + 10 && state.radarTiles.first?.takenMinutes == F.t0Minutes + 89)
    #expect(Set(state.radarTiles.map(\.tile.zoom)) == [-1, 0, 1, 2])
  }

  // MARK: - The service

  private struct Harness {
    let transport: FakeWeatherTransport
    let clock = WeatherTestClock()
    let store = InMemoryWeatherStateStore()
    let service: WeatherService
    let settled = LockedValue<[WeatherRequestOutcome]>([])

    init(sendsDatagrams: Bool = true) {
      transport = FakeWeatherTransport(channelRequestsSupported: sendsDatagrams)
      let clock = clock
      service = WeatherService(
        transport: transport, store: store, now: { clock.now }, answerTimeout: .seconds(15),
        stationIndex: { _ in nil }, tables: .shared)
      let (events, settled) = (service.events(), settled)
      Task {
        for await event in events {
          if case let .requestSettled(_, outcome) = event { settled.value.append(outcome) }
        }
      }
    }

    /// The bot announces the 1° tile, and the phone asks for one.
    func ask(_ request: WeatherRequest = WeatherFineRadarTests.ask) async throws {
      _ = await service.ingest(F.coverage(seq: 1, WeatherFineRadarTests.announced))
      _ = try await service.send(request, to: F.bot)
      clock.advance(by: 2)
    }

    var isWaiting: Bool { get async { await !service.pendingRequests().isEmpty } }
    var offers: Bool { get async { await service.state(for: F.botID)?.offersFineRadar == true } }
    var savedOffers: Bool { get async { await store.states[F.botID]?.offersFineRadar == true } }
  }

  @Test
  func `the fine tile settles the ask, from the radio asked and from another`() async throws {
    for bot in [F.botID, 0x1234] {
      let h = Harness()
      try await h.ask()
      #expect(await h.transport.channelSent.map(\.text) == [">radar 30.5,-97.5 z-1"])
      _ = await h.service.ingest(Self.radar(2, Self.fine, bot: bot))
      #expect(await weatherWaitUntil { h.settled.value == [.answered] })
      #expect(await !h.isWaiting)
    }
  }

  @Test
  func `the fallback settles it from the radio asked alone, and other ground never`() async throws {
    let h = Harness()
    try await h.ask()
    _ = await h.service.ingest(Self.radar(2, Self.fallback, bot: 0x1234))
    #expect(await h.isWaiting)
    // Austin's own 2° tile is another one.
    _ = await h.service.ingest(Self.radar(2, F.austinTile))
    #expect(await h.isWaiting)
    _ = await h.service.ingest(Self.radar(3, Self.fallback))
    #expect(await weatherWaitUntil { h.settled.value == [.answered] })
    #expect(await !h.isWaiting)
    // It holds back the next ask for its own patch and not the one for the fine one.
    h.clock.advance(by: 10)
    #expect(try await h.service.send(WeatherRadarCard.ask(square: Self.fallback), to: F.bot) == nil)
    #expect(try await h.service.send(Self.ask, to: F.bot) != nil)
  }

  @Test
  func `a last hour is settled by its first picture, fine or fallback`() async throws {
    for tile in [Self.fine, Self.fallback] {
      let h = Harness()
      try await h.ask(.radarLoop(latitude: 30.5, longitude: -97.5, zoom: -1, held: []))
      _ = await h.service.ingest(Self.radar(2, tile))
      #expect(await weatherWaitUntil { h.settled.value == [.answered] })
    }
  }

  @Test
  func `reason 1 to a fine ask forgets the announcement and saves that, and a Coverage brings it back`() async throws {
    let h = Harness()
    try await h.ask()
    #expect(await h.offers)
    #expect(await h.savedOffers)
    _ = await h.service.ingest(F.notAvailable(seq: 2, letter: "x", reason: .unknownLocation))
    #expect(await weatherWaitUntil { h.settled.value == [.notAvailable(.unknownLocation)] })
    #expect(await !h.offers)
    #expect(await !h.savedOffers)
    // A fine tile heard brings nothing back.
    _ = await h.service.ingest(Self.radar(3, Self.fine))
    #expect(await !h.offers)
    _ = await h.service.ingest(F.coverage(seq: 4, Self.announced))
    #expect(await h.offers)
    #expect(await h.savedOffers)
  }

  @Test
  func `no other refusal forgets, nor reason 1 to a 2 degree ask`() async throws {
    let refusals: [(WeatherRequest, MeshWXNotAvailableReason)] = [
      (Self.ask, .noData), (Self.ask, .unsupported), (Self.ask, .rateLimited), (Self.ask, .botError),
      (WeatherRadarCard.ask(square: Self.fallback), .unknownLocation)
    ]
    for (request, reason) in refusals {
      let h = Harness()
      try await h.ask(request)
      _ = await h.service.ingest(F.notAvailable(seq: 2, letter: "x", reason: reason))
      #expect(await weatherWaitUntil { h.settled.value == [.notAvailable(reason)] })
      #expect(await h.offers, "\(reason)")
    }
  }

  @Test
  func `without the announcement nothing is sent and the spacing does not start`() async throws {
    let h = Harness()
    let loop = WeatherRequest.radarLoop(latitude: 30.5, longitude: -97.5, zoom: -1, held: [])
    for coverage in [nil, F.austinCoverage] {
      if let coverage { _ = await h.service.ingest(F.coverage(seq: 1, coverage)) }
      for request in [Self.ask, loop] {
        await #expect(throws: WeatherRequestError.notOffered) { _ = try await h.service.send(request, to: F.bot) }
      }
    }
    #expect(await h.transport.channelSent.isEmpty)
    #expect(await h.transport.sent.isEmpty)
    #expect(await !h.isWaiting)
    #expect(h.settled.value.isEmpty)
    // Another ask goes out in the same second.
    #expect(try await h.service.send(WeatherRadarCard.ask(square: Self.fallback), to: F.bot) != nil)
  }

  @Test
  func `a direct message carries z-1`() async throws {
    let h = Harness(sendsDatagrams: false)
    try await h.ask()
    #expect(await h.transport.sent.map(\.text) == [">radar 30.5,-97.5 z-1"])
  }

  /// Between two tiles of 2°, a type 14 packet and one in a coding this build does not know.
  @Test
  func `type 14 leaves no gap in the numbers, known or not`() async throws {
    let austin = "2c7a4ce40a35c7011e9eff04ccea344a2d0249aa6800093a89035400750a00000020408022b0288000"
    let unknown = "2e7a4ce40a35c7011561ffb200"
    let bot: UInt16 = 0x4C7A
    let now = Date(unixMinutes: 29_832_460)
    for (hex, tiles) in [(austin, 3), (unknown, 2)] {
      let h = Harness()
      h.clock.advance(by: now.timeIntervalSince(h.clock.now))
      let data = try #require(WeatherTrafficEntry(
        at: now, direction: .received, channelIndex: 3, length: hex.count / 2, hex: hex).bytes)
      let seq = data[0]
      func hear(_ data: Data) async -> [WeatherStateChange]? {
        await h.service.ingest(ChannelDatagram(
          channelIndex: 3, pathLength: 0xFF, dataType: MeshWXWire.dataType, data: data, snr: 6.5))
      }
      for (offset, zoom) in [(UInt8(0), 0), (2, 1)] {
        if offset == 2 { #expect(await hear(data) != nil) }
        let tile = MeshWXRadarTile.containing(latitude: 30, longitude: -98, zoom: zoom)
        _ = await hear(try MeshWXEncoder.encode(Self.radar(seq - 1 + offset, tile, takenMinutes: 29_832_458, bot: bot)))
      }
      let state = try #require(await h.service.state(for: bot))
      #expect(state.radarTiles.count == tiles)
      #expect(state.lastSeq == seq + 1 && !state.needsDigest && state.gapDetectedAt == nil)
    }
  }
}
