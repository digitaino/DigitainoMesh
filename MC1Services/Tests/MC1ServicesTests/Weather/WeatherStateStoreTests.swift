import Foundation
@testable import MC1Services
import MeshWX
import Testing

@Suite("Weather state store")
struct WeatherStateStoreTests {
  private func temporaryURL() -> URL {
    FileManager.default.temporaryDirectory.appendingPathComponent("weather-\(UUID().uuidString)/state.json")
  }

  @Test
  func `every caller of a file gets the one store`() {
    let url = temporaryURL()
    #expect(FileWeatherStateStore.shared(url: url) === FileWeatherStateStore.shared(url: url))
    #expect(FileWeatherStateStore.default() === FileWeatherStateStore.default())
    #expect(FileWeatherStateStore(url: url) !== FileWeatherStateStore.shared(url: url))
  }

  /// Forty writers each adding one bot: with load-then-save from separate callers some would be
  /// lost; `modify` keeps every one.
  @Test
  func `concurrent edits through modify are all kept`() async throws {
    let url = temporaryURL()
    let store = FileWeatherStateStore.shared(url: url)
    try await withThrowingTaskGroup(of: Void.self) { group in
      for id in 1...40 {
        group.addTask {
          try await FileWeatherStateStore.shared(url: url).modify { states in
            states[UInt16(id)] = WeatherBotState(botID: UInt16(id))
          }
        }
      }
      try await group.waitForAll()
    }
    #expect(try await store.load().count == 40)
    try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
  }

  @Test
  func `live hearing round-trips, and a file from before it decodes with it absent`() throws {
    var state = WeatherBotState(botID: 7)
    state.lastHeardAt = Date(timeIntervalSince1970: 1_000_000)
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970

    let old = try encoder.encode(state)
    let object = try #require(try JSONSerialization.jsonObject(with: old) as? [String: Any])
    #expect(object["lastLiveHeardAt"] == nil)
    #expect(try decoder.decode(WeatherBotState.self, from: old).lastLiveHeardAt == nil)

    state.lastLiveHeardAt = Date(timeIntervalSince1970: 999_000)
    #expect(try decoder.decode(WeatherBotState.self, from: encoder.encode(state)) == state)
  }

  /// Spec §3, revision 5. A file written before the app could read the issue time — or one
  /// holding a warning from a bot that does not send it — is still the last picture the bot sent:
  /// the field decodes as absent, and the warning shows its arrival as it always did.
  @Test
  func `a warning's issue time round-trips, and a file from before it decodes with it absent`() throws {
    var state = WeatherBotState(botID: 7)
    let issued = Date(timeIntervalSince1970: 1_789_436_700)
    guard case let .warning(warning) = WeatherFixture.warning(seq: 1).payload else {
      Issue.record("expected a warning")
      return
    }
    state.warnings[warning.identity] = WeatherStoredWarning(
      warning: warning, receivedAt: Date(timeIntervalSince1970: 1_789_440_000), seq: 1)
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970

    let old = try encoder.encode(state)
    #expect(!String(decoding: old, as: UTF8.self).contains("issuedAt"))
    let fromOldFile = try decoder.decode(WeatherBotState.self, from: old)
    #expect(fromOldFile.warnings[warning.identity]?.issuedAt == nil)
    #expect(fromOldFile == state)

    state.warnings[warning.identity]?.issuedAt = issued
    let decoded = try decoder.decode(WeatherBotState.self, from: encoder.encode(state))
    #expect(decoded == state)
    #expect(decoded.warnings[warning.identity]?.issuedAt == issued)
  }

  /// Spec §3, revision 12. A file written before the app could read a warning's start is still
  /// the last picture the bot sent: the start decodes as absent — in effect from issuance, which
  /// is what every bot before revision 12 said — and a start round-trips once there is one, on
  /// the stored copy and inside the warning's own wire fields.
  @Test
  func `a warning's start round-trips, and a file from before it decodes with it absent`() throws {
    var state = WeatherBotState(botID: 7)
    guard case let .warning(warning) = WeatherFixture.warning(seq: 1).payload else {
      Issue.record("expected a warning")
      return
    }
    state.warnings[warning.identity] = WeatherStoredWarning(
      warning: warning, receivedAt: Date(timeIntervalSince1970: 1_789_440_000), seq: 1,
      issuedAt: Date(timeIntervalSince1970: 1_789_436_700))
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970

    let old = try encoder.encode(state)
    let oldText = String(decoding: old, as: UTF8.self)
    #expect(!oldText.contains("beginsAt") && !oldText.contains("beginsBeforeMinutes"))
    let fromOldFile = try decoder.decode(WeatherBotState.self, from: old)
    #expect(fromOldFile.warnings[warning.identity]?.beginsAt == nil)
    #expect(fromOldFile.warnings[warning.identity]?.warning.beginsBeforeMinutes == nil)
    #expect(fromOldFile == state)

    let begins = Date(timeIntervalSince1970: 1_789_500_000)
    state.warnings[warning.identity]?.beginsAt = begins
    state.warnings[warning.identity]?.warning.beginsBeforeMinutes = 30
    let decoded = try decoder.decode(WeatherBotState.self, from: encoder.encode(state))
    #expect(decoded == state)
    #expect(decoded.warnings[warning.identity]?.beginsAt == begins)
    #expect(decoded.warnings[warning.identity]?.warning.beginsBeforeMinutes == 30)
  }

  @Test
  func `a list's alert count round-trips, and a file without it decodes with it absent`() throws {
    var state = WeatherBotState(botID: 7)
    guard case let .digest(digest) = WeatherFixture.digest(
      seq: 1, entries: [(WeatherFixture.svw42, 45)]).payload else {
      Issue.record("expected a digest")
      return
    }
    state.digest = WeatherStoredDigest(
      digest: digest, receivedAt: Date(timeIntervalSince1970: 1_789_440_000))
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970

    let old = try encoder.encode(state)
    #expect(!String(decoding: old, as: UTF8.self).contains("alertsSent"))
    let fromOldFile = try decoder.decode(WeatherBotState.self, from: old)
    #expect(fromOldFile == state)
    #expect(fromOldFile.digest?.digest.alertsSent == nil)

    state.digest?.digest.alertsSent = 0
    let decoded = try decoder.decode(WeatherBotState.self, from: encoder.encode(state))
    #expect(decoded == state)
    #expect(decoded.digest?.digest.alertsSent == 0)
  }

  /// Spec §10. A file written before the bot could state its coverage is still the last picture
  /// it sent: the field decodes as absent, which falls back to the station footprint.
  @Test
  func `a coverage statement round-trips, and a file from before it decodes with it absent`() throws {
    var state = WeatherBotState(botID: 7)
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970

    let old = try encoder.encode(state)
    let object = try #require(try JSONSerialization.jsonObject(with: old) as? [String: Any])
    #expect(object["coverage"] == nil)
    #expect(try decoder.decode(WeatherBotState.self, from: old).coverage == nil)

    state.coverage = WeatherStoredCoverage(
      coverage: WeatherFixture.austinCoverage, receivedAt: Date(timeIntervalSince1970: 1_789_000_000))
    let decoded = try decoder.decode(WeatherBotState.self, from: encoder.encode(state))
    #expect(decoded == state)
    #expect(decoded.coverage?.coverage.radiusKilometres == 120)
    #expect(decoded.coverage?.coverage.covers(ugc: "TXZ192", states: MeshWXTables.shared.states) == true)
  }

  // MARK: - Numbering

  private static func encoded(_ state: WeatherBotState) throws -> [String: Any] {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    return try #require(try JSONSerialization.jsonObject(with: encoder.encode(state)) as? [String: Any])
  }

  private static func decoded(_ json: [String: Any]) throws -> WeatherBotState {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970
    return try decoder.decode(WeatherBotState.self, from: JSONSerialization.data(withJSONObject: json))
  }

  private static func readings(_ seq: UInt8, _ count: UInt8? = nil) -> MeshWXMessage {
    WeatherFixture.observations(seq: seq, stations: [(202, 88)], alertsSent: count)
  }

  /// Heard live, two seconds apart from `t0`.
  private static func heard(_ messages: [MeshWXMessage]) -> WeatherBotState {
    var state = WeatherBotState(botID: WeatherFixture.botID)
    for (index, message) in messages.enumerated() {
      let receivedAt = WeatherFixture.t0.addingTimeInterval(Double(index) * 2)
      _ = WeatherStateReducer.apply(message, to: &state, receivedAt: receivedAt)
      state.lastLiveHeardAt = receivedAt
    }
    return state
  }

  @Test
  func `a flag saved by the older app loads as an unknown, with and without a time`() throws {
    let now = WeatherFixture.t0
    for time in [now, nil] {
      var json = try Self.encoded(Self.heard([
        Self.readings(1), WeatherFixture.digest(seq: 2, entries: []), Self.readings(3)
      ]))
      json.removeValue(forKey: "numbering")
      json["needsDigest"] = true
      json["gapDetectedAt"] = time?.timeIntervalSince1970
      var state = try Self.decoded(json)
      #expect(state.numbering.position == 3)
      #expect(state.numbering.unknown == WeatherNumbering.Unknown(before: 4, noticedAt: time))
      #expect(state.needsDigest)
      #expect(state.gapDetectedAt == time)
      #expect(WeatherAlertStatus.hasMissedMessages(state, at: now))
      #expect(!state.isWaiting(at: now))
      #expect(state.missedSince(at: now) == nil, "a caution without a time")
      _ = WeatherStateReducer.apply(
        WeatherFixture.digest(seq: 4, nowMinutes: WeatherFixture.t0Minutes + 5, entries: []), to: &state,
        receivedAt: now.addingTimeInterval(300))
      #expect(!state.numbering.hasDoubt)
    }

    var calm = try Self.encoded(Self.heard([Self.readings(1), Self.readings(2)]))
    calm.removeValue(forKey: "numbering")
    #expect(try !Self.decoded(calm).numbering.hasDoubt)

    // Saved before any number was: the entry stands before the first one heard.
    var empty = try Self.encoded(WeatherBotState(botID: 7))
    empty.removeValue(forKey: "numbering")
    empty["needsDigest"] = true
    #expect(try Self.decoded(empty).numbering.unknown == WeatherNumbering.Unknown(before: 0, noticedAt: nil))
  }

  @Test
  func `numbers, carriers and alerts survive a save`() throws {
    let before = Self.heard([Self.readings(10, 5), WeatherFixture.warning(seq: 11), WeatherFixture.forecast(seq: 13)])
    var state = try Self.decoded(Self.encoded(before))
    #expect(state == before)
    #expect(state.numbering.openNumbers.map(\.position) == [12])
    #expect(state.numbering.alerts == [11])
    _ = WeatherStateReducer.apply(
      Self.readings(14, 6), to: &state, receivedAt: WeatherFixture.t0.addingTimeInterval(60))
    #expect(!state.numbering.hasDoubt)
  }

  @Test
  func `the file still tells an older app that something is missing`() throws {
    let json = try Self.encoded(Self.heard([Self.readings(1), Self.readings(3)]))
    #expect(json["needsDigest"] as? Bool == true)
    #expect(json["gapDetectedAt"] as? Double == WeatherFixture.t0.timeIntervalSince1970 + 2)
    let calm = try Self.encoded(Self.heard([Self.readings(1), Self.readings(2)]))
    #expect(calm["needsDigest"] as? Bool == false)
    #expect(calm["gapDetectedAt"] == nil)
  }

  @Test
  func `numbering that disagrees with the last number, or cannot be read, is read as an older file`() throws {
    let json = try Self.encoded(Self.heard([Self.readings(1), Self.readings(3)]))
    var disagrees = json
    disagrees["lastSeq"] = 9
    var unreadable = json
    unreadable["numbering"] = ["position": "three"]
    for (file, before) in [(disagrees, 10), (unreadable, 4)] {
      let state = try Self.decoded(file)
      #expect(state.numbering.missing.isEmpty)
      #expect(state.numbering.unknown?.before == before)
      #expect(state.needsDigest)
    }
  }
}

@Suite("Weather digest margin")
struct WeatherDigestMarginTests {
  private typealias F = WeatherFixture

  /// The bot keeps no answer cache (spec §14, revision 2): a list is built when it is sent, so the
  /// margin only absorbs the phone's and the bot's clocks disagreeing and the minute `now` is
  /// truncated to. A list built within two minutes of the gap could still, on those clocks, be
  /// from before it; the card keeps saying messages were missed until a later list clears it.
  @Test
  func `a list built within two minutes of a gap leaves the gap open`() {
    var state = WeatherBotState(botID: F.botID)
    _ = WeatherStateReducer.apply(F.warning(seq: 1), to: &state, receivedAt: F.t0)
    _ = WeatherStateReducer.apply(F.observations(seq: 3, stations: [(202, 88)]), to: &state, receivedAt: F.t0.addingTimeInterval(60))
    #expect(state.needsDigest)

    // `>d` answered at once, with a list built in the gap's own minute.
    _ = WeatherStateReducer.apply(
      F.digest(seq: 4, nowMinutes: F.t0Minutes + 1, entries: [(F.svw42, 45)]), to: &state, receivedAt: F.t0.addingTimeInterval(70))
    #expect(state.needsDigest)
    #expect(state.digest?.digest.nowMinutes == F.t0Minutes + 1)

    // Built four minutes after t0, three after the gap: it was built after it.
    _ = WeatherStateReducer.apply(
      F.digest(seq: 5, nowMinutes: F.t0Minutes + 4, entries: [(F.svw42, 45)]), to: &state, receivedAt: F.t0.addingTimeInterval(240))
    #expect(!state.needsDigest)
  }
}
