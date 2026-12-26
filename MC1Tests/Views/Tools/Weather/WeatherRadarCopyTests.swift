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

  /// The page over Houston, or over ground without a town.
  @MainActor
  private func page(
    _ tiles: [WeatherStoredRadarTile] = [], width: Double? = nil, isNamed: Bool = true, hasUSPlace: Bool? = true
  ) -> WeatherRadarPage {
    R.page(tiles, over: R.houston, width: width, named: isNamed ? R.houstonSpot : nil, hasUSPlace: hasUSPlace)
  }

  private func line(
    _ page: WeatherRadarPage?, run: WeatherRadarRun? = nil, mark: Int? = nil, isSpoken: Bool = false
  ) -> (text: String, isCaution: Bool) {
    let line = WeatherCopy.radarHeader(
      page: page, run: run, mark: mark, isSpoken: isSpoken, now: F.now, calendar: F.calendar, locale: F.locale)
    return (F.plain(line.text), line.isCaution)
  }

  private func spoken(
    _ page: WeatherRadarPage?, run: WeatherRadarRun? = nil, mark: Int? = nil, namesButton: Bool = false
  ) -> String {
    F.plain(WeatherCopy.radarSpoken(
      page: page, run: run, mark: mark, namesButton: namesButton, now: F.now, calendar: F.calendar, locale: F.locale))
  }

  @Test @MainActor
  func `the title names the town, or the area, and on a map too far out nothing`() {
    #expect(WeatherCopy.radarTitle(page()) == "Radar near Houston")
    #expect(WeatherCopy.radarTitle(page(isNamed: false)) == "Radar for this area")
    #expect(WeatherCopy.radarTitle(page(width: 12)) == "Radar")
    #expect(WeatherCopy.radarTitle(nil) == "Radar")
  }

  @Test @MainActor
  func `the one time is that of the picture in the middle, in caution from half an hour`() {
    #expect(line(nil) == ("", false))
    #expect(line(page()) == ("Gray means no radar picture yet.", false))
    #expect(line(page([R.picture(R.houstonClosest)])) == ("Picture from 11:08 PM · 12 min old", false))
    #expect(line(page([R.picture(R.houstonClosest, minutesOld: 29)])).isCaution == false)
    #expect(line(page([R.picture(R.houstonMiddle, minutesOld: 31)])) == ("Picture from 10:49 PM · 31 min old", true))
    // A recent picture of this ground that stops short of the middle.
    let north = R.picture(R.houstonClosest, bounds: MeshWXRadarBounds(row0: 0, row1: 7, col0: 0, col1: 31))
    #expect(line(page([north])) == ("Radar may not reach this far", false))
  }

  @Test @MainActor
  func `in a run the header tells the mark, and has no caution`() throws {
    let page = page([48, 33, 18, 3].map { R.picture(R.houstonClosest, minutesOld: $0) })
    let run = try #require(page.run)
    #expect(line(page, run: run, mark: 0) == ("10:32 PM · 1 of 4", false))
    #expect(line(page, run: run, mark: 3) == ("11:17 PM · 4 of 4", false))
    // Until the first mark is up the pictures at rest are.
    #expect(line(page, run: run) == ("Picture from 11:17 PM · 3 min old", false))
    #expect(spoken(page, run: run, mark: 1) == "Radar near Houston. 10:47 PM, 2 of 4.")
  }

  /// The map shows it in gray. VoiceOver cannot see that.
  @Test @MainActor
  func `over gray the line explains it, and is spoken as no picture`() {
    #expect(line(page(), isSpoken: true).text == "No radar picture here")
    #expect(spoken(page()) == "Radar near Houston. No radar picture here. Part of this area has no radar picture.")
  }

  @Test @MainActor
  func `the button says what a tap brings, and what it costs`() {
    let titles: [(WeatherRadarAim.Button, String)] = [
      (.zoomIn, "Zoom in to get radar"), (.here, "Get radar here"), (.sharper, "Get a sharper picture"),
      (.newer, "Get a newer picture"), (.upToDate, "Up to date")
    ]
    for (button, title) in titles { #expect(WeatherCopy.radarGetTitle(button) == title) }
    #expect(WeatherCopy.radarGetSpoken(page().aim) == "Get radar here, 1 packet")
    #expect(WeatherCopy.radarGetSpoken(page(width: 12).aim) == "Zoom in to get radar")
    #expect(WeatherCopy.radarGetSpoken(page([R.picture(R.houstonClosest, minutesOld: 3)], width: 0.6).aim) == "Up to date")
  }

  @Test
  func `the words of each line under the button`() {
    let request = WeatherRequest.radar(latitude: 30, longitude: -95, zoom: 0)
    func words(
      _ line: WeatherRadarAskLine, holdsPicture: Bool = true, showsDetails: Bool = false, source: String = "WX-AUS"
    ) -> (text: String, isCaution: Bool) {
      let words = WeatherCopy.radarAskLine(
        line, source: source, request: request, holdsPicture: holdsPicture, reading: "The reading.",
        showsDetails: showsDetails, now: F.now, calendar: F.calendar, locale: F.locale)
      return (F.plain(words.text), words.isCaution)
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
      (.newest, "This is the newest picture WX-AUS has."),
      (.behind, "WX-AUS sent an older picture than the one shown."),
      (.wider, "A newer, wider picture arrived."),
      (.quiet(F.now), "WX-AUS not heard since 11:20 PM — it may not answer"),
      (.lastHourShown, "Radar, last hour"),
      (.gray, "Tap to ask WX-AUS. The answer can take a minute."),
      (.someOld, "Some of this radar is over 30 minutes old."),
      (.idle, "The reading.")
    ]
    // Only a silent weather radio is a caution.
    for (line, text) in expected { #expect(words(line) == (text, line == .quiet(F.now))) }
    #expect(words(settled(.notAvailable(.rateLimited)), holdsPicture: false).text
      == "WX-AUS sent this recently, but it did not arrive here. Try again in 5 minutes.")
    // With the details shown they say what the pictures say.
    for line in [WeatherRadarAskLine.idle, .someOld] {
      #expect(words(line, showsDetails: true).text == "Pictures are made about every 15 minutes.")
    }
    #expect(words(.gray, showsDetails: true).text == "Tap to ask WX-AUS. The answer can take a minute.")
    #expect(words(.behind, source: "the weather radio").text == "The weather radio sent an older picture than the one shown.")
  }

  private func reading(_ page: WeatherRadarPage, isFull: Bool = true) -> String? {
    WeatherCopy.radarReading(page, isFull: isFull).map(F.plain)
  }

  @Test @MainActor
  func `away from the place the reading is of the ground on screen`() {
    let own = R.houstonClosest
    #expect(reading(page()) == nil)
    let cells = Array(repeating: MeshWXRadarLevel.heavy, count: 8)
    #expect(reading(page([R.picture(own, wet: [])], width: 0.6)) == "No precipitation in this area.")
    #expect(reading(page([R.picture(own, wet: [])], width: 3)) == "No precipitation where there is a picture.")
    #expect(reading(page([R.picture(own, wet: cells)], width: 3))?.hasPrefix("Heavy precipitation in") == true)
    #expect(reading(page([R.picture(own, wet: [])], isNamed: false, hasUSPlace: false)) == "Radar may not reach this far")
    #expect(reading(page([R.picture(own, wet: [])], isNamed: false, hasUSPlace: nil)) == nil, "nothing is guessed")
  }

  @Test @MainActor
  func `at the place it is measured from there, and only the full one names a separate heavy core`() throws {
    // Wide enough for the northern row of Austin's square to be on screen.
    let home = R.page([R.picture(wet: [.heavy, .light], column: 12)], width: 1.35)
    #expect(home.grayShare < 0.25)
    let line = try #require(reading(home, isFull: false))
    let full = try #require(reading(home))
    #expect(line.hasPrefix("Dry at Austin. Nearest precipitation ") && !line.contains("Heavy"))
    #expect(full.hasPrefix(line) && full.contains(" Heavy precipitation "))
    #expect(reading(R.page([R.picture(wet: [])])) == "Dry at Austin. No precipitation in this area.")
    // With gray on screen nothing is said of all of it.
    #expect(reading(R.page([R.picture(wet: [])], width: 1.9)) == "Dry at Austin.")
  }

  @Test @MainActor
  func `after a VoiceOver action the new ground and what can be got for it are said`() {
    #expect(spoken(nil) == "Radar")
    let dry = R.picture(R.houstonClosest, wet: [])
    #expect(spoken(page([dry], width: 0.6))
      == "Radar near Houston. Picture from 11:08 PM, 12 minutes old. No precipitation in this area.")
    #expect(spoken(page(), namesButton: true)
      == "Radar near Houston. No radar picture here. Part of this area has no radar picture. Get radar here.")
    #expect(WeatherRadarGround.Direction.allCases.map(WeatherCopy.radarMove)
      == ["Move north", "Move south", "Move east", "Move west"])
    #expect(L10n.Weather.Weather.Radar.further == "See further out")
    #expect(L10n.Weather.Weather.Radar.closer == "See closer")
  }

  @Test @MainActor
  func `the color key names gray and clear ground on the Map alone`() {
    #expect(WeatherRadarColorKey.names(showsGround: false) == ["Light", "Moderate", "Heavy"])
    #expect(WeatherRadarColorKey.names(showsGround: true) == ["Light", "Moderate", "Heavy", "No picture yet", "Dry"])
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

  @Test
  func `the 1 degree patch has no size name, and both lists show its middle`() {
    let fine = MeshWXRadarTile(south: 30, west: -98, zoom: -1)
    #expect(WeatherCopy.radarWidthName(-1) == nil)
    #expect(WeatherCopy.channelSubject(.radar(tile: fine, frames: 1)) == "Radar picture · 30.500,-97.500")
    let summary = WeatherTrafficSummary(title: .radar, detail: [.tile(south: 30, west: -98, zoom: -1), .wetCells(155)])
    #expect(WeatherTrafficCopy.details(summary, tables: .shared) == ["30.500,-97.500", "155 cells with precipitation"])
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
