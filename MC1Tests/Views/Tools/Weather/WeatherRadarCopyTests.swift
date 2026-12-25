import Foundation
import MC1Services
import MeshWX
import Testing

@testable import MC1

/// The sentences a radar picture is read out in (docs/MESHWX_UI.md §18.3).
///
/// The screens are two lists and a map; what they *say* is all here, and every rule the owner
/// decided on is a sentence rather than a pixel: "precipitation", not "rain", because radar sees
/// snow; widths named and not measured; a picture past half an hour saying so out loud; unknown
/// ground never described as dry.
@Suite("Weather radar copy")
struct WeatherRadarCopyTests {
  typealias F = WeatherFormattingTests

  static let now = F.now
  static let place = "Austin, TX"
  /// The zoom 0 square Austin falls in: 29 N to 31 N, 99 W to 97 W.
  static let tile = MeshWXRadarTile(south: 29, west: -99, zoom: 0)
  static let austin = MeshWXCoordinate(latitude: 30.2672, longitude: -97.7431)

  static func minutes(ago: Int) -> UInt32 {
    MeshWXPresentation.unixMinutes(for: now) - UInt32(ago)
  }

  static func reach(_ level: MeshWXRadarLevel, _ kilometres: Double, _ bearing: MeshWXCompass)
    -> WeatherRadarSummary.Reach {
    WeatherRadarSummary.Reach(level: level, kilometres: kilometres, bearing: bearing)
  }

  static func lines(
    here: MeshWXRadarLevel?,
    nearest: WeatherRadarSummary.Reach? = nil,
    heavy: WeatherRadarSummary.Reach? = nil
  ) -> [String] {
    WeatherCopy.radarSummary(
      WeatherRadarSummary(here: here, nearest: nearest, nearestHeavy: heavy), placeName: place)
  }

  // MARK: - What the picture says (§3)

  @Test
  func `precipitation over the place is named by its level, and never as rain`() {
    #expect(Self.lines(here: .light) == ["Light precipitation at Austin, TX."])
    #expect(Self.lines(here: .moderate) == ["Moderate precipitation at Austin, TX."])
    #expect(Self.lines(here: .heavy) == ["Heavy precipitation at Austin, TX."])
  }

  /// The one sentence that must never be "Dry at Austin": inside the square, outside the picture.
  /// The mosaic did not look here, and a screen that filled that in with fair weather would be
  /// inventing the one thing a radar cannot tell you.
  @Test
  func `a picture that does not reach the place says so, and says nothing else`() {
    #expect(Self.lines(here: nil, nearest: Self.reach(.heavy, 20, .north))
      == ["This picture does not reach Austin, TX."])
  }

  @Test
  func `a picture with nothing on it anywhere is one sentence`() {
    #expect(Self.lines(here: MeshWXRadarLevel.none) == ["No precipitation on this picture."])
  }

  /// Standing in the rain, the nearest *other* wet cell is seven kilometres away and means
  /// nothing. Dry, it is the whole of what the picture has to say.
  @Test
  func `the nearest precipitation is named only when it is not falling here`() {
    #expect(Self.lines(here: MeshWXRadarLevel.none, nearest: Self.reach(.light, 45.2, .northWest))
      == ["Dry at Austin, TX.", "Nearest precipitation \(WeatherFormatting.kilometres(45.2)) NW."])
    #expect(Self.lines(here: .light, nearest: Self.reach(.light, 45.2, .northWest))
      == ["Light precipitation at Austin, TX."])
  }

  /// A separate heavy core is named either way: it is the one thing on a picture worth knowing
  /// about from inside light rain. The screen rules have already dropped it when it is the cell
  /// just named, or when the reader is standing in it.
  @Test
  func `a separate heavy core is named whether or not it is falling here`() {
    #expect(Self.lines(here: .light, heavy: Self.reach(.heavy, 80.4, .northWest))
      == ["Light precipitation at Austin, TX.", "Heavy precipitation \(WeatherFormatting.kilometres(80.4)) NW."])
    #expect(Self.lines(
      here: MeshWXRadarLevel.none, nearest: Self.reach(.light, 45.2, .northWest),
      heavy: Self.reach(.heavy, 80.4, .west))
      == [
        "Dry at Austin, TX.", "Nearest precipitation \(WeatherFormatting.kilometres(45.2)) NW.", "Heavy precipitation \(WeatherFormatting.kilometres(80.4)) W."
      ])
  }

  // MARK: - The time line (§3)

  static func picture(minutesOld: Int, coarse: Bool = false, bounds: MeshWXRadarBounds? = nil)
    -> WeatherRadarPicture {
    let radar = MeshWXRadar(
      takenMinutes: minutes(ago: minutesOld), south: 29, west: -99, zoom: 0, product: 1,
      isCoarse: coarse, bounds: bounds,
      cells: [UInt8](repeating: 0, count: coarse ? 256 : 1024))
    let stored = WeatherStoredRadarTile(
      tile: tile, radar: radar, receivedAt: now, source: .goesSatellite)
    return WeatherRadarPicture(
      stored: stored,
      age: WeatherRadarAge.make(takenMinutes: radar.takenMinutes, now: now),
      summary: WeatherRadarSummary(here: MeshWXRadarLevel.none, nearest: nil, nearestHeavy: nil))
  }

  static func timeLine(minutesOld: Int) -> String {
    F.plain(WeatherCopy.radarTime(
      picture(minutesOld: minutesOld), now: now, calendar: F.calendar, locale: F.locale))
  }

  @Test
  func `the time line is the picture's own clock time and its age`() {
    #expect(Self.timeLine(minutesOld: 12) == "Picture from 11:08 PM · 12 min old")
    // Under a minute there is no age worth printing: "0 s old" reads as a stopwatch.
    #expect(Self.timeLine(minutesOld: 0) == "Picture from 11:20 PM")
  }

  /// Half an hour is two mosaics. The picture stays on screen — where a storm was half an hour
  /// ago is worth more than nothing — and its line turns to the caution tone.
  @Test
  func `from thirty minutes the picture is old, and the time line stays the time and the age`() {
    #expect(!Self.picture(minutesOld: 29).age.isOld)
    #expect(Self.timeLine(minutesOld: 29) == "Picture from 10:51 PM · 29 min old")
    #expect(Self.picture(minutesOld: 45).age.isOld)
    #expect(Self.timeLine(minutesOld: 45) == "Picture from 10:35 PM · 45 min old")
  }

  // MARK: - Refusals (§3)

  static func refusal(_ reason: MeshWXNotAvailableReason, source: String = "WX-AUS") -> String? {
    WeatherCopy.requestStatus(
      .settled(.notAvailable(reason), at: now), source: source,
      request: .radar(latitude: austin.latitude, longitude: austin.longitude, zoom: 0),
      now: now, calendar: F.calendar, locale: F.locale)
  }

  /// Radar is the request whose refusal carries most of the information: three of these ask the
  /// reader to do entirely different things, and the generic "not available" said none of them.
  @Test
  func `each refusal says which of the four it is`() {
    #expect(Self.refusal(.noData) == "WX-AUS has no recent radar picture for this area.")
    #expect(Self.refusal(.unsupported) == "WX-AUS does not receive radar pictures.")
    #expect(Self.refusal(.rateLimited)
      == "WX-AUS sent this picture a few minutes ago and has nothing newer yet.")
    // Reason 1 is the forecast's sentence: the same fact, and the app sends a coordinate, so it
    // means the radio could not place it at all.
    #expect(Self.refusal(.unknownLocation) == "WX-AUS didn't recognize that place")
    // Anything else falls back to the words every other request uses.
    #expect(Self.refusal(.botError) == "WX-AUS had an error")
  }

  @Test
  func `a refusal names a generic radio at a sentence start`() {
    #expect(Self.refusal(.unsupported, source: "the weather radio")
      == "The weather radio does not receive radar pictures.")
  }

  /// The alert map's rate-limit sentence is the alert map's: a sweep somebody else paid eight
  /// packets for is about to arrive, which is not what a radar reason 4 means.
  @Test
  func `radar does not borrow the alert map's busy sentence`() {
    let sweep = WeatherCopy.requestStatus(
      .settled(.notAvailable(.rateLimited), at: Self.now), source: "WX-AUS",
      request: .areaSweep(includesAdvisories: false, states: []), now: Self.now,
      calendar: F.calendar, locale: F.locale)
    #expect(sweep != Self.refusal(.rateLimited))
  }

  /// "Nothing newer" is said of a picture that went out minutes ago. Without one here, it was missed.
  @Test
  func `nothing newer has other words when no picture of the square is held`() {
    #expect(WeatherCopy.radarRefusal(.sentRecently, source: "WX-AUS", holdsPicture: false)
      == "WX-AUS sent this recently, but it did not arrive here. Try again in 5 minutes.")
    #expect(WeatherCopy.radarRefusal(.noPicture, source: "WX-AUS", holdsPicture: false)
      == "WX-AUS has no recent radar picture for this area.")
  }

  // MARK: - The Map's radar page (§18.2)

  typealias R = WeatherRadarFixture

  /// Houston in the title, or no town.
  @MainActor
  private func page(
    _ square: MeshWXRadarTile = WeatherRadarFixture.houstonClosest, _ tiles: [WeatherStoredRadarTile] = [],
    isNamed: Bool = true, isFarOut: Bool = false
  ) -> WeatherRadarPage {
    .make(
      look: WeatherRadarLook(
        square: square, point: R.houston, isHome: false,
        spot: isNamed ? WeatherRadarSpot(name: "Houston", coordinate: R.houston) : nil, isFarOut: isFarOut
      ),
      tiles: tiles, now: F.now
    )
  }

  @MainActor
  private func spoken(_ page: WeatherRadarPage?, shown: UInt32? = nil, namesButton: Bool = false) -> String {
    F.plain(WeatherCopy.radarSpoken(
      page: page, shown: shown, namesButton: namesButton, now: F.now, calendar: F.calendar, locale: F.locale))
  }

  @Test @MainActor
  func `the title names the town, or the area`() {
    #expect(WeatherCopy.radarTitle(page()) == "Radar near Houston")
    #expect(WeatherCopy.radarTitle(page(isNamed: false)) == "Radar for this area")
    #expect(WeatherCopy.radarTitle(nil) == "Radar")
  }

  @Test @MainActor
  func `the time line in each of its four cases`() {
    func line(_ page: WeatherRadarPage, shown: UInt32? = nil) -> (text: String, isCaution: Bool) {
      let line = WeatherCopy.radarHeader(page: page, shown: shown, now: F.now, calendar: F.calendar, locale: F.locale)
      return (F.plain(line.text), line.isCaution)
    }
    #expect(line(page()) == ("Move the map to choose the area.", false))
    let hour = [45, 30, 15, 0].map { R.picture(R.houstonClosest, minutesOld: $0) }
    #expect(line(page(R.houstonClosest, hour), shown: Self.minutes(ago: 30)) == ("10:50 PM · 2 of 4", true))
    // The closest picture lies inside the middle square and covers a quarter of it.
    #expect(line(page(R.houstonMiddle, [R.picture(R.houstonClosest)])) == ("Only part of this area · 11:08 PM", true))
    #expect(line(page(R.houstonClosest, [R.picture(R.houstonClosest)])) == ("Picture from 11:08 PM · 12 min old", false))
    #expect(line(page(R.houstonClosest, [R.picture(R.houstonMiddle, minutesOld: 31)]))
      == ("Picture from 10:49 PM · 31 min old", true))
  }

  /// The frame on the map says it, and once is enough. VoiceOver cannot see the frame.
  @Test @MainActor
  func `No radar picture here is spoken in the header and not shown there`() {
    func line(isSpoken: Bool) -> String {
      WeatherCopy.radarHeader(page: page(), isSpoken: isSpoken, now: F.now, calendar: F.calendar, locale: F.locale).text
    }
    #expect(line(isSpoken: true) == "No radar picture here")
    #expect(line(isSpoken: false) == "Move the map to choose the area.")
  }

  /// The two squares the owner asked about, by the towns the app ships with.
  @Test
  func `the Florida square is titled Tallahassee and its neighbor Pensacola`() {
    for (west, south, title) in [(-85.0, 29.0, "Radar near Tallahassee"), (-88, 30, "Radar near Pensacola")] {
      let square = MeshWXRadarTile(south: south, west: west, zoom: 0)
      let spot = WeatherRadarSpot.naming(square, place: nil, places: MeshWXTables.shared.places)
      let look = WeatherRadarLook(square: square, point: WeatherRadarSquare.middle(square), isHome: false, spot: spot)
      #expect(WeatherCopy.radarTitle(.make(look: look, tiles: [], now: F.now)) == title)
    }
  }

  @Test @MainActor
  func `the button says what a tap brings`() {
    #expect(WeatherCopy.radarGetTitle(page().button) == "Get radar here")
    #expect(WeatherCopy.radarGetTitle(page(R.houstonMiddle, [R.picture(R.houstonClosest)]).button) == "Get radar here")
    #expect(WeatherCopy.radarGetTitle(page(R.houstonClosest, [R.picture(R.houstonMiddle)]).button) == "Get a sharper picture")
    #expect(WeatherCopy.radarGetTitle(page(R.houstonClosest, [R.picture(R.houstonClosest)]).button) == "Get a newer picture")
    #expect(WeatherAreaMapCopy.packets(1) == "1 packet")
  }

  @Test
  func `the words of each line under the button`() {
    let request = WeatherRequest.radar(latitude: 30, longitude: -95, zoom: 0)
    func words(_ line: WeatherRadarAskLine, holdsPicture: Bool = true) -> String {
      F.plain(WeatherCopy.radarAskLine(
        line, source: "WX-AUS", request: request, holdsPicture: holdsPicture, now: F.now, calendar: F.calendar,
        locale: F.locale
      ).text)
    }
    func settled(_ outcome: WeatherRequestOutcome) -> WeatherRadarAskLine { .own(.settled(outcome, at: F.now)) }
    let received = WeatherRequestOutcome.alreadyReceived(receivedAt: F.now.addingTimeInterval(-40), contentAsOf: nil)
    let expected: [(WeatherRadarAskLine, String)] = [
      (.own(.pending(attempt: 0, sentAt: F.now)), "Asking WX-AUS…"),
      (.own(.pending(attempt: 1, sentAt: F.now)), "Asking again…"),
      (.lastHour, "Getting the last hour of pictures…"),
      (.blocked(.radioOffline), "Connect your radio to ask WX-AUS"),
      (.elsewherePending(name: "Houston"), "Still getting radar near Houston…"),
      (.waiting, "Waiting for another answer…"),
      (.tooSoon, "Wait a few seconds between requests"),
      (.elsewhereArrived(name: "Houston"), "Radar near Houston arrived"),
      (.elsewhereArrived(name: nil), "The radar you asked for arrived"),
      (.elsewhereMissing(name: "Houston"), "No radar came for Houston"),
      (.elsewhereMissing(name: nil), "The radar you asked for did not come"),
      (settled(.answered), "WX-AUS answered at 11:20 PM"),
      (settled(received), "Received 40 s ago"),
      (settled(.timedOut(botWasHeard: false)), "No answer at 11:20 PM. WX-AUS may be out of range or busy."),
      (settled(.failed("")), "Your radio couldn't send this at 11:20 PM."),
      (settled(.notAvailable(.noData)), "WX-AUS has no recent radar picture for this area."),
      (settled(.notAvailable(.unsupported)), "WX-AUS does not receive radar pictures."),
      (settled(.notAvailable(.rateLimited)), "WX-AUS sent this picture a few minutes ago and has nothing newer yet."),
      (.quiet(F.now), "WX-AUS not heard since 11:20 PM — it may not answer"),
      (.smallest, "Smallest radar area. Close radar to zoom in further."),
      (.newest, "This is the newest picture WX-AUS has."),
      (.pictureUp, "Move the map to choose the area."),
      (.tapToAsk, "Tap to ask WX-AUS. The answer can take a minute.")
    ]
    for (line, text) in expected { #expect(words(line) == text) }
    #expect(words(settled(.notAvailable(.rateLimited)), holdsPicture: false)
      == "WX-AUS sent this recently, but it did not arrive here. Try again in 5 minutes.")
    // Only a silent weather radio is a caution.
    for (line, _) in expected {
      let isCaution = WeatherCopy.radarAskLine(
        line, source: "WX-AUS", request: request, holdsPicture: true, now: F.now, calendar: F.calendar, locale: F.locale
      ).isCaution
      #expect(isCaution == (line == .quiet(F.now)))
    }
  }

  @Test @MainActor
  func `away from home the reading is of the area, and never of ground the picture may not cover`() {
    let own = R.houstonClosest
    func reading(_ page: WeatherRadarPage, isFull: Bool = true) -> (text: String, isCaution: Bool)? {
      WeatherCopy.radarReading(page, isFull: isFull).map { (F.plain($0.text), $0.isCaution) }
    }
    #expect(reading(page()) == nil)
    #expect(reading(page(R.houstonMiddle, [R.picture(own)])) == nil, "part of the square")
    #expect(reading(page(own, [R.picture(own)])).map(\.text) == "A little precipitation in this area.")
    #expect(reading(page(own, [R.picture(own, wet: [.heavy])])).map(\.text) == "Heavy precipitation in a small part of this area.")
    // The label in the frame says it.
    #expect(reading(page(own, [R.picture(own, wet: [])])) == nil)
    #expect(reading(page(own, [R.picture(own, wet: [])], isFarOut: true)) == nil)
    // Dry where the radar looked, which is not all of it.
    let bounds = MeshWXRadarBounds(row0: 0, row1: 7, col0: 0, col1: 31)
    let part = reading(page(own, [R.picture(own, wet: [], bounds: bounds)]))
    #expect(part?.text == "Part of this area is outside the radar picture." && part?.isCaution == true)
  }

  @Test @MainActor
  func `at home the reading is measured from the place, and only the full one names a separate heavy core`() throws {
    let home = R.page(R.closest, [R.picture(wet: [.heavy, .light])])
    let line = F.plain(try #require(WeatherCopy.radarReading(home, isFull: false)).text)
    let full = F.plain(try #require(WeatherCopy.radarReading(home, isFull: true)).text)
    #expect(line.hasPrefix("Dry at Austin. Nearest precipitation ") && !line.contains("Heavy"))
    #expect(full.hasPrefix(line) && full.contains(" Heavy precipitation "))
  }

  @Test @MainActor
  func `the spoken header says what the label says`() {
    let own = R.houstonClosest
    let dry = R.picture(own, wet: [])
    #expect(spoken(page(own, [dry]))
      == "Radar near Houston. Picture from 11:08 PM, 12 minutes old. No precipitation at 11:08 PM.")
    #expect(spoken(page(own, [dry], isNamed: false, isFarOut: true))
      == "Radar for this area. Picture from 11:08 PM, 12 minutes old. Radar may not reach this far.")
    #expect(spoken(page(R.houstonMiddle, [R.picture(own)])) == "Radar near Houston. Only part of this area, 11:08 PM.")
    #expect(spoken(page()) == "Radar near Houston. No radar picture here.")
    #expect(spoken(nil) == "Radar")
    // A wider picture that is wet only outside the square is dry here.
    let wide = R.picture(MeshWXRadarTile(south: 28, west: -98, zoom: 1), wet: [.moderate])
    let whole = page(own, [wide], isNamed: false)
    #expect(whole.reach == .whole)
    #expect(spoken(whole)
      == "Radar for this area. Picture from 11:08 PM, 12 minutes old. No precipitation at 11:08 PM.")
    #expect(spoken(page(own, [R.picture(own)]))
      == "Radar near Houston. Picture from 11:08 PM, 12 minutes old. A little precipitation in this area.")
  }

  @Test @MainActor
  func `over an older picture of the loop nothing is said of the newest`() throws {
    let own = R.houstonClosest
    for wet in [[], [MeshWXRadarLevel.moderate]] {
      let page = page(own, [R.picture(own, minutesOld: 12, wet: wet), R.picture(own, minutesOld: 42, wet: wet)])
      let older = try #require(page.loop.frames.first?.takenMinutes)
      #expect(spoken(page, shown: older) == "Radar near Houston. 10:38 PM, 1 of 2.")
    }
  }

  @Test @MainActor
  func `after a VoiceOver action the new ground and what can be got for it are said`() {
    let own = R.houstonClosest
    #expect(spoken(page(), namesButton: true) == "Radar near Houston. No radar picture here. Get radar here.")
    #expect(spoken(page(own, [R.picture(own, wet: [])]), namesButton: true)
      == "Radar near Houston. Picture from 11:08 PM, 12 minutes old. No precipitation at 11:08 PM. Get a newer picture.")
    #expect(WeatherRadarLook.Direction.allCases.map(WeatherCopy.radarMove)
      == ["Move north", "Move south", "Move east", "Move west"])
    #expect(L10n.Weather.Weather.Radar.further == "See further out")
    #expect(L10n.Weather.Weather.Radar.closer == "See closer")
  }

  // MARK: - Widths (§3)

  /// Not kilometres, which is the owner's decision: a tile is two degrees, 222 km tall everywhere
  /// and a different width at every latitude.
  @Test
  func `the three offered widths have names and the fourth has none`() {
    #expect(WeatherCopy.radarWidthName(0) == "Local")
    #expect(WeatherCopy.radarWidthName(1) == "Regional")
    #expect(WeatherCopy.radarWidthName(2) == "Wide")
    #expect(WeatherCopy.radarWidthName(3) == nil)
  }

  @Test
  func `a tile is named by its centre, in three decimals`() {
    #expect(WeatherCopy.radarCentre(Self.tile) == "30.000,-98.000")
    #expect(WeatherCopy.radarCentre(MeshWXRadarTile(south: 26, west: -102, zoom: 2))
      == "30.000,-98.000")
  }

  // MARK: - Rows elsewhere in the tool (§3, §12)

  @Test
  func `a request row names the picture and the coordinate as it was asked`() {
    #expect(WeatherCopy.requestName(.radar(latitude: 30, longitude: -98, zoom: 0), tables: .shared)
      == "Radar picture · 30,-98")
    // One logged with the place's own coordinate still reads.
    #expect(WeatherCopy.requestName(
      .radar(latitude: 30.2672, longitude: -97.7431, zoom: 0), tables: .shared)
      == "Radar picture · 30.267,-97.743")
  }

  /// The Cached row: a square of earth has no name, so it is the width and the middle. Nothing on
  /// the wire says who asked for it, and the lattice means several people may have.
  @Test
  func `a cached radar row is the width and the tile's centre`() {
    #expect(WeatherCopy.cacheGroup(.radarPictures) == "Radar pictures")
    #expect(WeatherCopy.channelSubject(.radar(tile: Self.tile, frames: 1))
      == "Radar picture · Local · 30.000,-98.000")
  }

  // MARK: - Revision 13: loops

  /// One row per square, its newest time, and how many pictures of it are held when there is more
  /// than one (docs/MESHWX_UI.md §18.4).
  @Test
  func `a cached row with several frames counts its pictures`() {
    #expect(WeatherCopy.channelSubject(.radar(tile: Self.tile, frames: 5))
      == "Radar picture · Local · 30.000,-98.000 · 5 pictures")
  }

  @Test
  func `a loop request row reads Radar, last hour`() {
    #expect(WeatherCopy.requestName(
      .radarLoop(latitude: 30, longitude: -98, zoom: 0, held: [1, 2]), tables: .shared)
      == "Radar, last hour · 30,-98")
  }

  /// A loop is refused under `x` like any `>radar`, and says the radar's own sentences.
  @Test
  func `a loop's refusal is the radar's sentence`() {
    let loop = WeatherCopy.requestStatus(
      .settled(.notAvailable(.noData), at: Self.now), source: "WX-AUS",
      request: .radarLoop(latitude: Self.austin.latitude, longitude: Self.austin.longitude, zoom: 0, held: []),
      now: Self.now, calendar: F.calendar, locale: F.locale)
    #expect(loop == "WX-AUS has no recent radar picture for this area.")
  }

  /// The English is fixed by docs/MESHWX_UI.md §18.5, so both clients say the
  /// same thing.
  @Test
  func `the revision 13 sentences are the contract's`() {
    #expect(L10n.Weather.Weather.Radar.Loop.play == "Play")
    #expect(L10n.Weather.Weather.Radar.Loop.pause == "Pause")
    #expect(L10n.Weather.Weather.Radar.Loop.ask == "Get the last hour of pictures")
    #expect(L10n.Weather.Weather.Radar.Loop.cost(5) == "Up to 5 packets")
    #expect(L10n.Weather.Weather.Radar.Loop.frame("6:08 PM", 2, 5) == "6:08 PM · 2 of 5")
    #expect(L10n.Weather.Weather.Radar.Loop.missing == "Some pictures from this hour are missing.")
    #expect(L10n.Weather.Weather.Radar.Loop.Request.title == "Radar, last hour")
    #expect(L10n.Weather.Weather.Radar.Cached.frames(5) == "5 pictures")
  }

  @Test
  func `a channel traffic row reads Radar picture, the width, and the wet cells`() {
    let summary = WeatherTrafficSummary(
      title: .radar,
      detail: [.tile(south: 29, west: -99, zoom: 0), .wetCells(214)])
    #expect(WeatherTrafficCopy.title(.radar, isSent: false, tables: .shared) == "Radar picture")
    #expect(WeatherTrafficCopy.details(summary, tables: .shared)
      == ["Local", "214 cells with precipitation"])
  }

  @Test
  func `one wet cell is one cell, and an unoffered width falls back to the centre`() {
    #expect(WeatherTrafficCopy.detail(.wetCells(1), tables: .shared) == "1 cell with precipitation")
    #expect(WeatherTrafficCopy.detail(.tile(south: 16, west: -112, zoom: 3), tables: .shared)
      == "24.000,-104.000")
  }

  // MARK: - The mosaic line (§12.1)

  @Test
  func `the mosaic is named when the bundle knows it, and nothing is claimed when it does not`() {
    let tables = MeshWXTables.shared
    if let first = tables.radarProductNames.first {
      #expect(WeatherCopy.radarMosaic(0, tables: tables) == "Cut from the \(first) mosaic.")
    }
    #expect(WeatherCopy.radarMosaic(200, tables: tables) == nil)
  }
}
