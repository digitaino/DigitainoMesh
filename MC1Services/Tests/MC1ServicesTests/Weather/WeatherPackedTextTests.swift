import Foundation
@testable import MC1Services
import MeshCore
@testable import MeshWX
import Testing

private typealias F = WeatherFixture

/// Packed text in the service (spec §8.1, §17.4, §19.2, §19.3, §19.5): the flag on Requests, the
/// answer known by its tag, and the one request that is sent again for a Text.
@Suite("WeatherPackedText")
struct WeatherPackedTextTests {
  private struct Harness {
    let transport: FakeWeatherTransport
    let clock = WeatherTestClock()
    let service: WeatherService
    let settled = LockedValue<[(WeatherRequest, WeatherRequestOutcome)]>([])

    init(
      channelRequests: Bool = true, channelAnswerTimeout: Duration = .seconds(30),
      answerTimeout: Duration = .seconds(30), textTables: MeshWXTextTables = .shared
    ) {
      transport = FakeWeatherTransport(channelRequestsSupported: channelRequests)
      let clock = clock
      service = WeatherService(
        transport: transport, store: InMemoryWeatherStateStore(), now: { clock.now },
        answerTimeout: answerTimeout, channelAnswerTimeout: channelAnswerTimeout,
        textTables: textTables)
      let events = service.events()
      let settled = settled
      Task {
        for await event in events {
          if case let .requestSettled(request, outcome) = event {
            settled.value.append((request.request, outcome))
          }
        }
      }
    }

    func texts() async -> [UInt8: WeatherTextAssembly] {
      await service.state(for: F.botID)?.texts ?? [:]
    }
  }

  private static let warningText = WeatherRequest.warningText(identity: "SV.W.EWX.42")
  private static let afd = WeatherRequest.forecastDiscussion(office: "EWX")

  private func vector(_ name: String) throws -> Data {
    let url = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("MeshWXTests/Fixtures/meshwx_v5_vectors.json")
    let list = try #require(try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [[String: Any]])
    let hex = try #require(list.first { $0["name"] as? String == name }?["hex"] as? String)
    let digits = Array(hex)
    return Data(try stride(from: 0, to: digits.count, by: 2).map {
      try #require(UInt8(String(digits[$0...($0 + 1)]), radix: 16))
    })
  }

  private func datagram(_ data: Data) -> ChannelDatagram {
    ChannelDatagram(channelIndex: 3, pathLength: 0xFF, dataType: MeshWXWire.dataType, data: data, snr: 6.5)
  }

  // MARK: - The flag

  @Test
  func `every request datagram and its resend say this app reads Packed text`() async throws {
    let h = Harness(channelAnswerTimeout: .milliseconds(40))
    _ = try await h.service.send(.digest, to: F.bot)
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 1 })
    #expect(await h.transport.channelSent.map(\.readsPackedText) == [true, true])
  }

  @Test
  func `an app without a table does not set the flag, and a DM has none to set`() async throws {
    let none = Harness(textTables: MeshWXTextTables(resourceDirectory: nil))
    _ = try await none.service.send(Self.afd, to: F.bot)
    #expect(await none.transport.channelSent.map(\.readsPackedText) == [false])

    let dm = Harness(channelRequests: false)
    _ = try await dm.service.send(Self.afd, to: F.bot)
    #expect(await dm.transport.sent.map(\.text) == [">afd EWX"])
    // A DM is always answered with Text: a Packed text is somebody else's, whatever its tag.
    _ = await dm.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, text: "words", tag: F.tag(at: F.t0)))
    #expect(await dm.service.pendingRequests().count == 1)
  }

  @Test
  func `the session transport puts the flag in the type byte and returns the tag`() async throws {
    let session = MockMeshCoreSession()
    await session.setCurrentSelfInfo(F.selfInfo())
    let transport = SessionWeatherTransport(session: session, storedWeatherSlot: { 2 })
    let sent = try await transport.sendChannelRequest(
      text: ">afd EWX", botID: F.botID, timestamp: Date(timeIntervalSince1970: 1_789_948_200), seq: 7,
      readsPackedText: true)
    #expect(try sent.payload == vector("request_reads_packed_text"))
    #expect(await session.sendChannelDataInvocations.first?.payload == sent.payload)
    #expect(sent.request.tag == MeshWXRequestTag(asker: 513, ask: 40))
  }

  #if DEBUG
  @Test
  func `the bridge is told the sender and time only when the flag is set`() {
    let request = MeshWXRequest(
      seq: 1, botID: F.botID, senderPrefix: Data([1, 2, 3, 4, 5, 0xAB]), timestamp: 1_789_948_200,
      text: ">hwo", readsPackedText: true)
    let body = RemoteBotWeatherTransport.requestBody(">hwo", client: "sim", datagram: request)
    #expect(body["packed"] as? Bool == true)
    #expect(body["sender"] as? String == "0102030405ab")
    #expect(body["ts"] as? Int == 1_789_948_200)
    #expect(RemoteBotWeatherTransport.requestBody(">hwo", client: "sim", datagram: nil).count == 2)
  }
  #endif

  // MARK: - Assembly

  /// The bot's own four chunks, in the wrong order with one lost, repaired by `>part`.
  @Test
  func `a reply assembles in any order, and a lost chunk comes back with part`() async throws {
    let h = Harness()
    h.clock.advance(by: 511_500) // to the ts of the vector's Request, 1789948200
    _ = try await h.service.send(Self.afd, to: F.bot)
    let chunks = try (0..<4).map { try vector("packed_text_afd_cut_chunk\($0)") }
    for index in [3, 0, 1] { _ = await h.service.ingest(datagram(chunks[index])) }

    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 1 })
    #expect(h.settled.value.first?.1 == .answered)
    var reply = try #require(await h.texts()[50])
    #expect(reply.request == Self.afd)
    #expect(reply.wasCut)
    #expect(reply.source == .goesSatellite)
    #expect(reply.missingIndexes == [2])
    #expect(reply.table == 1)

    h.clock.advance(by: 20)
    let offer = try #require(WeatherPartsOffer.make(assembly: reply, now: h.clock.now))
    #expect(offer.wireText == ">part 50 2")
    _ = try await h.service.send(offer, to: F.bot)
    var again = chunks[2]
    again[0] = 90 // the same bytes under a new seq
    _ = await h.service.ingest(datagram(again))
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 2 })
    #expect(h.settled.value.last?.1 == .answered)
    reply = try #require(await h.texts()[50])
    #expect(reply.isComplete)
    #expect(reply.request == Self.afd, "a repair leaves the reply this phone's")
    #expect(WeatherTextMatch.joinedText(reply).hasPrefix("Key Messages: - A cold front"))
    #expect(WeatherTextMatch.joinedText(reply).hasSuffix("R conditions and wind gusts to 40 knots."))
  }

  @Test
  func `another tag, table or type under the same group is another reply`() async throws {
    let mine = F.tag(at: F.t0)
    var state = WeatherBotState(botID: F.botID)
    func apply(_ message: MeshWXMessage, after seconds: TimeInterval = 0) {
      _ = WeatherStateReducer.apply(message, to: &state, receivedAt: F.t0.addingTimeInterval(seconds))
    }
    apply(F.packedText(seq: 1, group: 1, index: 0, total: 2, text: "a", tag: mine))
    state.texts[1]?.request = Self.warningText
    apply(F.packedText(seq: 2, group: 1, index: 1, total: 2, text: "b", tag: MeshWXRequestTag(asker: 9, ask: 9)))
    #expect(state.texts[1]?.chunks == [1: "b"])
    #expect(state.texts[1]?.request == nil, "not this phone's any more")
    apply(F.text(seq: 3, group: 1, index: 0, total: 2, text: "c"))
    #expect(state.texts[1]?.chunks == [0: "c"])
    #expect(state.texts[1]?.tag == nil)
    apply(F.text(seq: 4, group: 1, index: 1, total: 2, text: "d"), after: 600)
    #expect(state.texts[1]?.isComplete == true)
    // Hours later the same group byte is a new reply (spec §17.4).
    apply(F.text(seq: 5, group: 1, index: 1, total: 2, text: "e"), after: 7200)
    #expect(state.texts[1]?.chunks == [1: "e"])
  }

  @Test
  func `a packed reply survives the state file, and one saved before Packed text still loads`() throws {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(
      F.packedText(seq: 1, group: 1, text: "words", tag: F.tag(at: F.t0)), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(
      F.text(seq: 2, group: 2, index: 0, total: 1, text: "plain"), to: &state, receivedAt: F.t0)
    let data = try JSONEncoder().encode(state)
    #expect(try JSONDecoder().decode(WeatherBotState.self, from: data) == state)

    // What the previous build wrote for a Text: no `table` and no `tag` key at all.
    let plain = try JSONEncoder().encode(try #require(state.texts[2]))
    let keys = try #require(try JSONSerialization.jsonObject(with: plain) as? [String: Any]).keys
    #expect(!keys.contains("table") && !keys.contains("tag"))
    #expect(try JSONDecoder().decode(WeatherTextAssembly.self, from: plain).chunks == [0: "plain"])
  }

  // MARK: - Matching

  /// TX-D3: the bot's right answer to `>wt` often names neither the event nor an area the way the
  /// words were matched. The tag settles it whatever they say.
  @Test
  func `this phone's tag settles the request whatever the words say`() async throws {
    let h = Harness()
    _ = await h.service.ingest(F.warning(seq: 1, identity: F.svw42))
    _ = try await h.service.send(Self.warningText, to: F.bot)
    _ = await h.service.ingest(F.packedText(
      seq: 2, group: 2, text: "...A LINE OF STORMS WILL AFFECT THE AREA...", tag: F.tag(at: F.t0)))
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 1 })
    #expect(h.settled.value.first?.1 == .answered)
    #expect(await h.texts()[2]?.request == Self.warningText)
    // It fills the five-minute slot as a Text does.
    h.clock.advance(by: 6)
    #expect(try await h.service.send(Self.warningText, to: F.bot) == nil)
  }

  /// The answer that comes just after the last wait ended is still this phone's.
  @Test
  func `an answer after the timeout is this phone's, and a second one does not replace it`() async throws {
    let h = Harness(channelAnswerTimeout: .milliseconds(40))
    _ = try await h.service.send(Self.afd, to: F.bot)
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 1 })
    h.clock.advance(by: 21)
    let mine = F.tag(at: F.t0)
    // Neither another phone's reply nor this tag on another subject is claimed.
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, text: "theirs", tag: MeshWXRequestTag(asker: 9, ask: mine.ask)))
    _ = await h.service.ingest(F.packedText(seq: 2, subject: .spaceWeather, group: 2, text: "Kp 4", tag: mine))
    _ = await h.service.ingest(F.packedText(
      seq: 3, subject: .forecastDiscussion, group: 3, index: 0, total: 2, text: "a", tag: mine))
    _ = await h.service.ingest(F.packedText(
      seq: 4, subject: .forecastDiscussion, group: 3, index: 1, total: 2, text: "b", tag: mine))
    _ = await h.service.ingest(F.packedText(
      seq: 5, subject: .forecastDiscussion, group: 5, index: 1, total: 2, text: "b", tag: mine))
    let texts = await h.texts()
    #expect(texts[1]?.request == nil)
    #expect(texts[2]?.request == nil)
    #expect(texts[3]?.request == Self.afd)
    #expect(texts[3]?.isComplete == true)
    #expect(texts[5]?.request == nil)
    #expect(h.settled.value.count == 1)
    // The five-minute rule counts it, so a new tap costs nothing on the air.
    let sends = await h.transport.channelSent.count
    #expect(try await h.service.send(Self.afd, to: F.bot) == nil)
    #expect(await h.transport.channelSent.count == sends)
  }

  @Test
  func `a tag over two minutes old does not make a late answer this phone's`() async throws {
    let h = Harness(channelAnswerTimeout: .milliseconds(40))
    _ = try await h.service.send(Self.afd, to: F.bot)
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 1 })
    h.clock.advance(by: 121)
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, text: "words", tag: F.tag(at: F.t0)))
    #expect(await h.texts()[1]?.chunks == [0: "words"])
    #expect(await h.texts()[1]?.request == nil)
  }

  @Test
  func `another phone's answer is kept as overheard and settles nothing`() async throws {
    let h = Harness()
    _ = try await h.service.send(Self.afd, to: F.bot)
    let mine = F.tag(at: F.t0)
    let theirs = MeshWXRequestTag(asker: 0x0A0B, ask: mine.ask)
    _ = await h.service.ingest(F.packedText(seq: 1, subject: .forecastDiscussion, group: 1, text: "theirs", tag: theirs))
    // This phone's key, another of its requests.
    let other = MeshWXRequestTag(asker: mine.asker, ask: mine.ask &+ 1)
    _ = await h.service.ingest(F.packedText(seq: 2, subject: .forecastDiscussion, group: 2, text: "old", tag: other))
    // The right tag from another bot, and on another subject.
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, text: "elsewhere", tag: mine, bot: 0x0102))
    _ = await h.service.ingest(F.packedText(seq: 3, subject: .spaceWeather, group: 3, text: "Kp 4", tag: mine))
    #expect(await h.service.pendingRequests().count == 1)
    let texts = await h.texts()
    #expect(texts[1]?.chunks == [0: "theirs"])
    #expect(texts.values.allSatisfy { $0.request == nil })
  }

  @Test
  func `a tag of zeros and a Text are matched by their words`() async throws {
    let h = Harness()
    let metar = WeatherRequest.metar(station: "KAUS")
    _ = try await h.service.send(metar, to: F.bot)
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .metarOrTAF, group: 1, text: "METAR KATT 150551Z", tag: .none))
    #expect(await h.service.pendingRequests().count == 1)
    _ = await h.service.ingest(F.packedText(
      seq: 2, subject: .metarOrTAF, group: 2, text: "METAR KAUS 150551Z", tag: .none))
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 1 })

    // An older bot answers a flagged Request with Text.
    h.clock.advance(by: 400)
    _ = try await h.service.send(metar, to: F.bot)
    _ = await h.service.ingest(F.text(
      seq: 3, subject: .metarOrTAF, group: 3, index: 0, total: 1, text: "METAR KAUS 150651Z"))
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 2 })
    #expect(h.settled.value.last?.1 == .answered)
  }

  /// Asked at T and again at T+5: the bot takes the second for a copy, and its one answer carries
  /// the first `ts`. Nothing may be sent again.
  @Test
  func `a second ask is settled by the answer to the first`() async throws {
    let h = Harness()
    _ = try await h.service.send(Self.afd, to: F.bot)
    h.clock.advance(by: 5)
    _ = try await h.service.send(Self.afd, to: F.bot)
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, total: 4, text: "words", tag: F.tag(at: F.t0)))
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 2 })
    #expect(h.settled.value.allSatisfy { $0.1 == .answered })
    #expect(await h.service.pendingRequests().isEmpty, "nothing is left to be sent again")
    #expect(await h.transport.channelSent.count == 2)
  }

  @Test
  func `an ask more than two minutes old, or with other words, lends no tag`() async throws {
    let h = Harness()
    _ = try await h.service.send(Self.afd, to: F.bot)
    h.clock.advance(by: 60)
    _ = try await h.service.send(.forecastDiscussion(office: "FWD"), to: F.bot)
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, total: 4, text: "words", tag: F.tag(at: F.t0)))
    #expect(await h.service.pendingRequests().map(\.request) == [.forecastDiscussion(office: "FWD")])

    h.clock.advance(by: 61)
    _ = try await h.service.send(Self.afd, to: F.bot)
    _ = await h.service.ingest(F.packedText(
      seq: 2, subject: .forecastDiscussion, group: 2, total: 4, text: "words", tag: F.tag(at: F.t0)))
    #expect(await h.service.pendingRequests().count == 2)
  }

  // MARK: - A table this app does not have

  @Test
  func `an answer in an unknown table is not kept, and is asked for once more as a Text`() async throws {
    let h = Harness()
    let first = F.tag(at: F.t0)
    _ = try await h.service.send(Self.afd, to: F.bot)
    // Somebody else's unreadable reply asks for nothing.
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, text: "x", tag: MeshWXRequestTag(asker: 9, ask: 9), table: 2))
    h.clock.advance(by: 6)
    for index in UInt8(0)..<4 {
      _ = await h.service.ingest(F.packedText(
        seq: 2 + index, subject: .forecastDiscussion, group: 2, index: index, total: 4, text: "x\(index)",
        tag: first, table: 2))
    }
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { await h.transport.channelSent.count == 2 })
    // The bot's own resend of the first answer, while the Text is awaited.
    _ = await h.service.ingest(F.packedText(
      seq: 20, subject: .forecastDiscussion, group: 2, index: 0, total: 4, text: "x0", tag: first, table: 2))
    try await Task.sleep(for: .milliseconds(100))

    let sent = await h.transport.channelSent
    #expect(sent.map(\.readsPackedText) == [true, false])
    #expect(sent.map(\.text) == [">afd EWX", ">afd EWX"])
    #expect(sent.map(\.seq) == [0, 1])
    #expect(sent[1].timestamp == F.t0.addingTimeInterval(6), "a new ts, or the bot takes it for a copy")
    #expect(await h.texts().isEmpty)
    #expect(await h.service.pendingRequests().count == 1)

    _ = await h.service.ingest(F.text(
      seq: 21, subject: .forecastDiscussion, group: 21, index: 0, total: 1, text: "The words."))
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 1 })
    #expect(h.settled.value.first?.1 == .answered)
    #expect(await h.texts()[21]?.request == Self.afd)
  }

  /// Five seconds after the last send, like any other request (spec §19.1).
  @Test
  func `the request for a Text waits out the spacing`() async throws {
    let h = Harness()
    _ = try await h.service.send(Self.afd, to: F.bot)
    h.clock.advance(by: 4.8)
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, text: "x", tag: F.tag(at: F.t0), table: 2))
    try await Task.sleep(for: .milliseconds(100))
    #expect(await h.transport.channelSent.count == 1)
    h.clock.advance(by: 0.3)
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { await h.transport.channelSent.count == 2 })
  }

  @Test
  func `the request for a Text is resent once without the flag, and then given up`() async throws {
    let h = Harness(channelAnswerTimeout: .milliseconds(150))
    _ = try await h.service.send(Self.afd, to: F.bot)
    h.clock.advance(by: 6)
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, text: "x", tag: F.tag(at: F.t0), table: 2))
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { h.settled.value.count == 1 })
    let sent = await h.transport.channelSent
    #expect(sent.map(\.readsPackedText) == [true, false, false])
    #expect(sent.count == 3 && sent[1].timestamp == sent[2].timestamp)
    guard case .timedOut = h.settled.value.first?.1 else {
      Issue.record("expected a timeout")
      return
    }
  }

  @Test
  func `a second unreadable answer ends the request instead of asking again`() async throws {
    let h = Harness()
    _ = try await h.service.send(Self.afd, to: F.bot)
    h.clock.advance(by: 6)
    _ = await h.service.ingest(F.packedText(
      seq: 1, subject: .forecastDiscussion, group: 1, text: "x", tag: F.tag(at: F.t0), table: 2))
    #expect(await weatherWaitUntil(timeout: .seconds(20)) { await h.transport.channelSent.count == 2 })
    // Its tag is known as soon as the radio has taken the send.
    #expect(await weatherWaitUntil(timeout: .seconds(20)) {
      _ = await h.service.ingest(F.packedText(
        seq: 2, subject: .forecastDiscussion, group: 2, text: UUID().uuidString, tag: F.tag(at: h.clock.now), table: 2))
      return h.settled.value.count == 1
    })
    #expect(h.settled.value.first?.1 == .timedOut(botWasHeard: true))
    #expect(await h.transport.channelSent.count == 2)
  }
}
