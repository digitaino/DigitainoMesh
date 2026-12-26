import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The request grammar is the one part of the protocol the app *sends*, so every line of the
/// spec §14 table is pinned here byte for byte.
@Suite("WeatherRequest")
struct WeatherRequestTests {
  @Test
  func `every request renders the spec's wire text`() {
    let expected: [(WeatherRequest, String)] = [
      (.digest, ">d"),
      (.activeWarnings, ">w"),
      (.warning(identity: "SV.W.EWX.42"), ">w SV.W.EWX.42"),
      (.warningsTouching(ugc: "TXC453"), ">w TXC453"),
      (.warningsTouching(ugc: "TXZ192"), ">w TXZ192"),
      (.warningText(identity: "SV.W.EWX.42"), ">wt SV.W.EWX.42"),
      (.observations, ">o"),
      (.observation(station: "KAUS"), ">o KAUS"),
      (.homeForecast, ">f"),
      (.forecast(point: 102), ">f 102"),
      (.forecastForPlace("round rock tx"), ">f round rock tx"),
      (.forecastDiscussion(office: "EWX"), ">afd EWX"),
      (.spaceWeather, ">space"),
      (.stormReports(state: "TX"), ">storm TX"),
      (.rainfall(state: "TX"), ">rain TX"),
      (.metar(station: "KAUS"), ">metar KAUS"),
      (.taf(station: "KAUS"), ">taf KAUS"),
      (.hazardousOutlook, ">hwo"),
      (.coverage, ">cov"),
      (.areaSweep(includesAdvisories: false, states: []), ">wmap"),
      (.areaSweep(includesAdvisories: true, states: []), ">wmap all"),
      // Spec revision 11, §13: three decimals, the `>f` form, and no `z` word at zoom 0.
      (.radar(latitude: 30.27, longitude: -97.74, zoom: 0), ">radar 30.270,-97.740"),
      (.radar(latitude: 30.27, longitude: -97.74, zoom: 2), ">radar 30.270,-97.740 z2"),
      (.radar(latitude: 32.78, longitude: -96.80, zoom: 0), ">radar 32.780,-96.800"),
      (.radar(latitude: 32.78, longitude: -96.80, zoom: 3), ">radar 32.780,-96.800 z3"),
      // Spec revision 13, §13.5: `loop` after the zoom, and the held pictures as UTC `HHMM`, newest first — the
      // `request_radar_loop` vector, whatever order the minutes were handed over in.
      (.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 0, held: []), ">radar 30.270,-97.740 loop"),
      (.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 0, held: [Self.at2338, Self.at2353]),
       ">radar 30.270,-97.740 loop 2353 2338"),
      (.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 2, held: [Self.at2353]),
       ">radar 30.270,-97.740 z2 loop 2353"),
      (.radarLoop(latitude: 32.78, longitude: -96.80, zoom: 1, held: []),
       ">radar 32.780,-96.800 z1 loop")
    ]
    for (request, text) in expected {
      #expect(request.wireText == text)
      #expect(text.utf8.count <= MeshWXWire.maxRequestTextBytes)
    }
  }

  /// 2026-09-20 23:38 UTC, the minute printed on the vectors' Dallas picture, and the picture a
  /// quarter hour after it.
  static let at2338: UInt32 = 29_832_458
  static let at2353: UInt32 = 29_832_473

  /// Spec revision 13, §13.5: the held pictures go newest first and only as many as keep the
  /// request within 40 bytes. `>radar 30.270,-97.740 loop` is 26 bytes, so two fit and a third
  /// would be 41; a zoom word still leaves room for exactly two; a coordinate that is southern and
  /// western both, at a zoom other than 0, leaves room for one. Never more than five, whatever
  /// fits.
  @Test
  func `a loop lists its newest held pictures, as many as fit 40 bytes`() {
    let hour = (0..<5).map { Self.at2353 - UInt32($0) * 15 }  // 2353 2338 2323 2308 2253
    let austin = WeatherRequest.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 0, held: hour.reversed())
    #expect(austin.wireText == ">radar 30.270,-97.740 loop 2353 2338")
    #expect(austin.wireText.utf8.count == 36)

    let wide = WeatherRequest.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 2, held: hour)
    #expect(wide.wireText == ">radar 30.270,-97.740 z2 loop 2353 2338")
    #expect(wide.wireText.utf8.count == 39)

    let sydney = WeatherRequest.radarLoop(latitude: -33.9, longitude: -151.2, zoom: 2, held: hour)
    #expect(sydney.wireText == ">radar -33.900,-151.200 z2 loop 2353")

    // The middle of a square is short enough for more.
    let equator = WeatherRequest.radarLoop(latitude: 0, longitude: 0, zoom: 0, held: hour)
    #expect(equator.wireText == ">radar 0,0 loop 2353 2338 2323 2308 2253")

    // Hour and minute in UTC, four digits, across midnight; a picture listed twice is listed once.
    let pastMidnight = Self.at2353 + 15  // 00:08
    #expect(WeatherRequest.radarLoop(
      latitude: 30.27, longitude: -97.74, zoom: 0, held: [pastMidnight, Self.at2353, Self.at2353]
    ).wireText == ">radar 30.270,-97.740 loop 0008 2353")
    for request in [austin, wide, sydney] {
      #expect(request.wireText.utf8.count <= MeshWXWire.maxRequestTextBytes)
    }
  }

  /// The middle of a square is whole degrees, and goes on the wire with no decimals.
  @Test
  func `a radar request in whole degrees has no decimals`() {
    #expect(WeatherRequest.radar(latitude: 30, longitude: -98, zoom: 0).wireText == ">radar 30,-98")
    #expect(WeatherRequest.radar(latitude: 30, longitude: -98, zoom: 1).wireText == ">radar 30,-98 z1")
    #expect(WeatherRequest.radar(latitude: 32, longitude: -96, zoom: 2).wireText == ">radar 32,-96 z2")
    #expect(WeatherRequest.radarLoop(latitude: 30, longitude: -98, zoom: 0, held: [Self.at2353]).wireText
      == ">radar 30,-98 loop 2353")
    // A negative zero is a zero, and each half is judged by itself.
    #expect(WeatherRequest.radar(latitude: -0.0, longitude: -0.0, zoom: 0).wireText == ">radar 0,0")
    #expect(WeatherRequest.radarKey(latitude: 30, longitude: -97.7431) == "30,-97.743")
    #expect(WeatherRequest.radarKey(latitude: 30.27, longitude: -97.74) == "30.270,-97.740")
    // A forecast's coordinate keeps its three decimals: it is also the key the answer is stored under.
    #expect(WeatherRequest.coordinateKey(latitude: 30, longitude: -98) == "30.000,-98.000")
  }

  /// The middle of a square is short, so a loop request lists four pictures of the closest one and three
  /// of the wider ones.
  @Test
  func `what a loop request lists is what it has room for`() {
    let hour = (0..<5).map { Self.at2353 - UInt32($0) * 15 }
    let squares: [(latitude: Double, longitude: Double, zoom: Int, room: Int)] = [
      (30, -98, 0, 4), (30, -98, 1, 3), (32, -96, 2, 3), (0, 0, 0, 5)
    ]
    for square in squares {
      let listed = WeatherRequest.radarLoopListed(
        latitude: square.latitude, longitude: square.longitude, zoom: square.zoom, held: hour.reversed())
      #expect(listed == Array(hour.prefix(square.room)))
      let text = WeatherRequest.radarLoop(
        latitude: square.latitude, longitude: square.longitude, zoom: square.zoom, held: hour).wireText
      #expect(text.hasSuffix(" loop " + listed.map(WeatherRequest.utcHourMinute).joined(separator: " ")))
      #expect(text.utf8.count <= MeshWXWire.maxRequestTextBytes)
    }
    #expect(WeatherRequest.radarLoopListed(latitude: 30, longitude: -98, zoom: 0, held: []) == [])
  }

  /// Spec revision 13, §13.5: a loop expects the same tile its single picture would, held
  /// pictures or none, and any bot's frame of that square is it.
  @Test
  func `a loop expects the tile its single picture would`() {
    #expect(WeatherRequest.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 0, held: [Self.at2338])
      .expectedReply == WeatherRequest.radar(latitude: 30.27, longitude: -97.74, zoom: 0).expectedReply)
    #expect(WeatherRequest.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 1, held: [])
      .expectedReply == .radar(tile: MeshWXRadarTile(south: 28, west: -100, zoom: 1)))
    #expect(WeatherRequest.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 0, held: [])
      .acceptsAnswerFromAnyBot)
  }

  /// Spec revision 11, §13: the tile is decided by the lattice, so the request knows which square
  /// of earth it is waiting for before the answer arrives — and any bot's tile of that square is
  /// it, because the lattice is the same arithmetic everywhere.
  @Test
  func `a radar request expects the tile its coordinate falls in`() {
    let request = WeatherRequest.radar(latitude: 30.27, longitude: -97.74, zoom: 0)
    #expect(request.expectedReply == .radar(tile: MeshWXRadarTile(south: 29, west: -99, zoom: 0)))
    #expect(WeatherRequest.radar(latitude: 30.27, longitude: -97.74, zoom: 2).expectedReply
      == .radar(tile: MeshWXRadarTile(south: 28, west: -100, zoom: 2)))
    // Two places in the same square are one question, which is the whole reason the lattice is
    // fixed rather than centred on whoever asked: Austin and a town fifty kilometres away ask for
    // one tile between them, and the second one costs the channel nothing.
    #expect(WeatherRequest.radar(latitude: 29.88, longitude: -98.40, zoom: 0).expectedReply
      == request.expectedReply)
    #expect(request.acceptsAnswerFromAnyBot)
  }

  /// Spec §9 lists the letters a Not-available reply can carry: w, o, f, a, s, r, m, t, h, d.
  @Test
  func `request letters are the first letter after the prefix`() {
    #expect(WeatherRequest.digest.requestLetter == "d")
    #expect(WeatherRequest.activeWarnings.requestLetter == "w")
    #expect(WeatherRequest.warningText(identity: "SV.W.EWX.42").requestLetter == "w")
    #expect(WeatherRequest.observation(station: "KAUS").requestLetter == "o")
    #expect(WeatherRequest.forecastForPlace("austin tx").requestLetter == "f")
    #expect(WeatherRequest.forecastDiscussion(office: "EWX").requestLetter == "a")
    #expect(WeatherRequest.spaceWeather.requestLetter == "s")
    #expect(WeatherRequest.stormReports(state: "TX").requestLetter == "s")
    #expect(WeatherRequest.rainfall(state: "TX").requestLetter == "r")
    #expect(WeatherRequest.metar(station: "KAUS").requestLetter == "m")
    #expect(WeatherRequest.taf(station: "KAUS").requestLetter == "t")
    #expect(WeatherRequest.hazardousOutlook.requestLetter == "h")
    #expect(WeatherRequest.coverage.requestLetter == "c")
    // The sweep rides on `w` like every other warning request, so a refusal for it comes back
    // under the same letter (spec §9).
    #expect(WeatherRequest.areaSweep(includesAdvisories: false, states: []).requestLetter == "w")
    #expect(WeatherRequest.areaSweep(includesAdvisories: true, states: []).requestLetter == "w")
    // Spec revision 11, §13: `>radar` is the one request whose letter is not its own first. `r`
    // is `>rain`, and a refusal that could mean either is a refusal nobody can act on.
    #expect(WeatherRequest.radar(latitude: 30.27, longitude: -97.74, zoom: 0).requestLetter == "x")
    #expect(WeatherRequest.radar(latitude: 30.27, longitude: -97.74, zoom: 2).requestLetter == "x")
    // Revision 13: the loop is a `>radar` too.
    #expect(WeatherRequest.radarLoop(latitude: 30.27, longitude: -97.74, zoom: 0, held: [])
      .requestLetter == "x")
    #expect(WeatherRequest.rainfall(state: "TX").requestLetter == "r", "still the rain request")
  }

  /// Spec §10: a statement describes the bot that sent it, so another bot's — or another
  /// bot's answer to somebody else — says nothing about this one's area.
  @Test
  func `only the bot asked can answer for its own area`() {
    #expect(!WeatherRequest.coverage.acceptsAnswerFromAnyBot)
    #expect(!WeatherRequest.observations.acceptsAnswerFromAnyBot)
    #expect(WeatherRequest.observation(station: "KAUS").acceptsAnswerFromAnyBot)
    // Spec §12: a sweep is one bot's reading of the country, cut where its own feed runs out,
    // so another bot's sweep is not this request's answer.
    #expect(!WeatherRequest.areaSweep(includesAdvisories: false, states: []).acceptsAnswerFromAnyBot)
    #expect(!WeatherRequest.areaSweep(includesAdvisories: true, states: []).acceptsAnswerFromAnyBot)
  }

  @Test
  func `expected replies carry the station, point and subject the request named`() {
    #expect(WeatherRequest.digest.expectedReply == .digest)
    #expect(WeatherRequest.activeWarnings.expectedReply == .warnings)
    // Only the bare `>w` ends with a digest; the other two are that warning, or warnings naming that area.
    #expect(WeatherRequest.warning(identity: "SV.W.EWX.42").expectedReply == .warning(identity: "SV.W.EWX.42"))
    #expect(WeatherRequest.warningsTouching(ugc: "TXZ192").expectedReply == .warningsTouching(ugc: "TXZ192"))
    #expect(WeatherRequest.observations.expectedReply == .observations(station: nil))
    #expect(WeatherRequest.observation(station: "KAUS").expectedReply == .observations(station: "KAUS"))
    #expect(WeatherRequest.homeForecast.expectedReply == .forecast(point: nil))
    #expect(WeatherRequest.forecast(point: 102).expectedReply == .forecast(point: 102))
    // A place is resolved by the bot; the point that comes back may even be 0xFFFF.
    #expect(WeatherRequest.forecastForPlace("round rock tx").expectedReply == .forecast(point: nil))
    #expect(WeatherRequest.warningText(identity: "x").expectedReply == .text(subject: 0))
    #expect(WeatherRequest.forecastDiscussion(office: "EWX").expectedReply == .text(subject: 1))
    #expect(WeatherRequest.spaceWeather.expectedReply == .text(subject: 2))
    #expect(WeatherRequest.stormReports(state: "TX").expectedReply == .text(subject: 3))
    #expect(WeatherRequest.rainfall(state: "TX").expectedReply == .text(subject: 4))
    #expect(WeatherRequest.metar(station: "KAUS").expectedReply == .text(subject: 5))
    #expect(WeatherRequest.taf(station: "KAUS").expectedReply == .text(subject: 5))
    #expect(WeatherRequest.hazardousOutlook.expectedReply == .text(subject: 6))
    #expect(WeatherRequest.coverage.expectedReply == .coverage)
    // Both scopes expect the same answer: the sweep's own flag says which one arrived, and a bot
    // that will not widen to advisories still answers the tap with the narrow sweep.
    #expect(WeatherRequest.areaSweep(includesAdvisories: false, states: []).expectedReply == .areaSweep)
    #expect(WeatherRequest.areaSweep(includesAdvisories: true, states: []).expectedReply == .areaSweep)
  }

  /// Two scopes are two requests: one on the air must not settle the other's button, and the
  /// request log has to be able to say which one was asked for.
  @Test
  func `the two map scopes are distinct requests`() {
    #expect(WeatherRequest.areaSweep(includesAdvisories: false, states: [])
      != WeatherRequest.areaSweep(includesAdvisories: true, states: []))
  }

  // MARK: - Revision 10

  /// Spec §14.3. The compact form on purpose: upper case, run together, no
  /// separators, so fifteen states fit the forty-byte request text beside `>wmap all `.
  @Test
  func `a scoped map names its states run together and upper case`() {
    #expect(WeatherRequest.areaSweep(includesAdvisories: false, states: ["TX"]).wireText == ">wmap TX")
    #expect(WeatherRequest.areaSweep(includesAdvisories: true, states: ["TX", "OK"]).wireText == ">wmap all OKTX")
    // Sorted and upper-cased wherever it was built, so one selection is one request: the
    // five-minute slot and the request log both key off the value.
    #expect(WeatherRequest.areaSweep(includesAdvisories: false, states: ["tx", "ok"]).wireText == ">wmap OKTX")
    #expect(WeatherRequest.areaSweep(includesAdvisories: false, states: ["OK", "TX"])
      == WeatherRequest.areaSweep(includesAdvisories: false, states: ["OK", "TX"]))
    #expect(WeatherRequest.sweepStates(["tx", "OK", "tx"]) == ["OK", "TX"])
    // Fifteen two-letter codes, `>wmap all ` in front: exactly the forty bytes the wire allows.
    let fifteen = ["AL", "AR", "AZ", "CO", "IA", "KS", "LA", "MO", "MS", "NE", "NM", "OK", "TN", "TX", "UT"]
    let widest = WeatherRequest.areaSweep(includesAdvisories: true, states: fifteen).wireText
    #expect(widest.utf8.count == 40)
    #expect(widest.utf8.count <= MeshWXWire.maxRequestTextBytes)
  }

  /// Spec §14.5: `>part <group> <idx>[,<idx>…]`, decimal, no spaces after the commas.
  @Test
  func `a parts request names its group and its indexes in decimal`() {
    #expect(WeatherRequest.parts(group: 212, indexes: [1, 4, 6], of: .areaSweep).wireText
      == ">part 212 1,4,6")
    #expect(WeatherRequest.parts(group: 0, indexes: [0], of: .text(subject: 3)).wireText
      == ">part 0 0")
    // `p`, its own letter in the §9 table, so a refusal for it cannot be read as a `>wmap` one.
    #expect(WeatherRequest.parts(group: 212, indexes: [1], of: .areaSweep).requestLetter == "p")
    // The kind is for the log's wording; it is not on the wire and pairs nothing.
    #expect(WeatherRequest.parts(group: 212, indexes: [1], of: .areaSweep).expectedReply
      == .parts(group: 212))
    #expect(WeatherRequest.parts(group: 212, indexes: [1], of: .text(subject: 3)).expectedReply
      == .parts(group: 212))
    // A `group` byte is one bot's counter and means nothing on another's.
    #expect(!WeatherRequest.parts(group: 212, indexes: [1], of: .areaSweep).acceptsAnswerFromAnyBot)
  }

  /// Spec §14.2, §14.3: three decimals, recognised by the comma, and the `f` letter the rest
  /// of the forecast grammar uses.
  @Test
  func `a coordinate forecast is two signed decimals with three places`() {
    let santaFe = WeatherRequest.forecastAt(latitude: 35.6870, longitude: -105.9378)
    #expect(santaFe.wireText == ">f 35.687,-105.938")
    #expect(santaFe.requestLetter == "f")
    #expect(santaFe.expectedReply == .forecast(point: nil))
    // The bot resolves the point for itself, exactly as it does for `>f <place>`.
    #expect(!santaFe.acceptsAnswerFromAnyBot)
    #expect(WeatherRequest.forecastAt(latitude: 0, longitude: 0).wireText == ">f 0.000,0.000")
    #expect(WeatherRequest.coordinateKey(latitude: 35.6870, longitude: -105.9378)
      == "35.687,-105.938")
  }

  /// The request log and the weather state on a phone already hold `WeatherRequest` values, so a
  /// file written before revision 10 has to keep loading. `>wmap` was the whole country then, and
  /// that is what it decodes as.
  @Test
  func `an old areaSweep in a saved file decodes as the whole country`() throws {
    let old = Data(#"{"areaSweep":{"includesAdvisories":true}}"#.utf8)
    #expect(try JSONDecoder().decode(WeatherRequest.self, from: old)
      == .areaSweep(includesAdvisories: true, states: []))
  }

  /// Every case survives a round trip through the encoding a phone's files are written in — and
  /// the encoded shape is the contract the JavaScript port reads (`meshwx/web/docs/PORTING.md`),
  /// so the two spellings that are easy to get wrong are pinned as bytes.
  @Test
  func `every request round-trips through its saved form`() throws {
    let all: [WeatherRequest] = [
      .digest, .activeWarnings, .warning(identity: "SV.W.EWX.42"), .warningsTouching(ugc: "TXC453"),
      .warningText(identity: "SV.W.EWX.42"), .observations, .observation(station: "KAUS"),
      .homeForecast, .forecast(point: 102), .forecastForPlace("round rock tx"),
      .forecastAt(latitude: 35.687, longitude: -105.938), .forecastDiscussion(office: "EWX"),
      .spaceWeather, .stormReports(state: "TX"), .rainfall(state: "TX"), .metar(station: "KAUS"),
      .taf(station: "KAUS"), .hazardousOutlook, .coverage,
      .areaSweep(includesAdvisories: false, states: []),
      .areaSweep(includesAdvisories: true, states: ["OK", "TX"]),
      .parts(group: 212, indexes: [1, 4, 6], of: .areaSweep),
      .parts(group: 7, indexes: [2], of: .text(subject: 3)),
      .radar(latitude: 30.27, longitude: -97.74, zoom: 0),
      .radar(latitude: 32.78, longitude: -96.80, zoom: 2),
      .radarLoop(latitude: 30.27, longitude: -97.74, zoom: 0, held: []),
      .radarLoop(latitude: 32.78, longitude: -96.80, zoom: 1, held: [Self.at2353, Self.at2338])
    ]
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    for request in all {
      let data = try encoder.encode(request)
      #expect(try JSONDecoder().decode(WeatherRequest.self, from: data) == request, "\(request)")
    }
    #expect(String(decoding: try encoder.encode(WeatherRequest.digest), as: UTF8.self)
      == #"{"digest":{}}"#)
    #expect(String(decoding: try encoder.encode(WeatherRequest.forecastForPlace("austin tx")), as: UTF8.self)
      == #"{"forecastForPlace":{"_0":"austin tx"}}"#)
    #expect(String(decoding: try encoder.encode(
      WeatherRequest.areaSweep(includesAdvisories: false, states: ["TX"])), as: UTF8.self)
      == #"{"areaSweep":{"includesAdvisories":false,"states":["TX"]}}"#)
    #expect(String(decoding: try encoder.encode(
      WeatherRequest.parts(group: 212, indexes: [1, 4], of: .text(subject: 3))), as: UTF8.self)
      == #"{"parts":{"group":212,"indexes":[1,4],"of":{"text":{"subject":3}}}}"#)
    #expect(String(decoding: try encoder.encode(
      WeatherRequest.radar(latitude: 30.5, longitude: -97.5, zoom: 2)), as: UTF8.self)
      == #"{"radar":{"latitude":30.5,"longitude":-97.5,"zoom":2}}"#)
    #expect(String(decoding: try encoder.encode(
      WeatherRequest.radarLoop(latitude: 30.5, longitude: -97.5, zoom: 2, held: [Self.at2353])),
      as: UTF8.self)
      == #"{"radarLoop":{"held":[29832473],"latitude":30.5,"longitude":-97.5,"zoom":2}}"#)
  }

  /// A request log written before revision 13 holds a radar zoom of 0 to 2, which reads the same
  /// as an `Int`.
  @Test
  func `a radar request saved before revision 13 still decodes`() throws {
    let old = Data(#"{"radar":{"latitude":30.27,"longitude":-97.74,"zoom":1}}"#.utf8)
    #expect(try JSONDecoder().decode(WeatherRequest.self, from: old)
      == .radar(latitude: 30.27, longitude: -97.74, zoom: 1))
  }

  /// The first build of revision 13 logged asks at zoom −1 by the coordinate. Such a row still reads,
  /// as the ask for the 1° tile it was.
  @Test
  func `a detail ask logged by the first revision 13 build reads as the 1 degree ask`() throws {
    let logged = Data(#"{"radar":{"latitude":30.27,"longitude":-97.74,"zoom":-1}}"#.utf8)
    let request = try JSONDecoder().decode(WeatherRequest.self, from: logged)
    #expect(request == .radar(latitude: 30.27, longitude: -97.74, zoom: -1))
    #expect(request.wireText == ">radar 30.270,-97.740 z-1")
    #expect(request.expectedReply == .radar(
      tile: MeshWXRadarTile(south: 30, west: -98, zoom: -1), fallback: MeshWXRadarTile(south: 29, west: -99, zoom: 0)))
    #expect(WeatherRequest.radarLoop(latitude: 30.27, longitude: -97.74, zoom: -1, held: []).wireText
      == ">radar 30.270,-97.740 z-1 loop")
  }

  // MARK: - The 1 degree tile

  private static func ask(_ south: Double, _ west: Double) -> WeatherRequest {
    WeatherRadarCard.ask(square: MeshWXRadarTile(south: south, west: west, zoom: -1))
  }

  @Test
  func `the 1 degree ask is written with one decimal at most`() {
    #expect(Self.ask(30, -98).wireText == ">radar 30.5,-97.5 z-1")
    #expect(Self.ask(29.5, -98.5).wireText == ">radar 30,-98 z-1")
    #expect(Self.ask(39, -105.5).wireText == ">radar 39.5,-105 z-1")
    #expect(Self.ask(-0.5, -1).wireText == ">radar 0,-0.5 z-1")
    #expect(Self.ask(30, -98).asksFineRadar)
    #expect(WeatherRequest.radarLoop(latitude: 30.5, longitude: -97.5, zoom: -1, held: []).asksFineRadar)
    #expect(!WeatherRequest.radar(latitude: 30, longitude: -98, zoom: 0).asksFineRadar && !WeatherRequest.digest.asksFineRadar)
    // Austin's fallback is the tile round the middle of its own, and not the one round Austin.
    #expect(Self.ask(30, -98).expectedReply == .radar(
      tile: MeshWXRadarTile(south: 30, west: -98, zoom: -1), fallback: MeshWXRadarTile(south: 30, west: -98, zoom: 0)))
  }

  @Test
  func `every 1 degree tile comes back as itself through the request's text`() throws {
    for south in stride(from: -90.0, through: 89, by: 0.5) {
      for west in stride(from: -180.0, through: 179, by: 0.5) {
        let tile = MeshWXRadarTile(south: south, west: west, zoom: -1)
        let words = WeatherRadarCard.ask(square: tile).wireText.split(separator: " ")
        let numbers = words[1].split(separator: ",").compactMap { Double($0) }
        guard words.count == 3, words[2] == "z-1", numbers.count == 2,
              MeshWXRadarTile.containing(latitude: numbers[0], longitude: numbers[1], zoom: -1) == tile else {
          Issue.record("\(tile) \(words)")
          return
        }
      }
    }
  }

  @Test
  func `a 1 degree loop fits 40 bytes with two held times, and three on whole degrees`() {
    let held = (0..<5).map { Self.at2353 - UInt32($0) * 15 }
    let long = WeatherRequest.radarLoop(latitude: 21.5, longitude: -158.5, zoom: -1, held: held).wireText
    #expect(long == ">radar 21.5,-158.5 z-1 loop 2353 2338" && long.utf8.count <= MeshWXWire.maxRequestTextBytes)
    let short = WeatherRequest.radarLoop(latitude: 30, longitude: -98, zoom: -1, held: held).wireText
    #expect(short == ">radar 30,-98 z-1 loop 2353 2338 2323" && short.utf8.count <= MeshWXWire.maxRequestTextBytes)
  }
}
