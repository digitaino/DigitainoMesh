import Foundation
import MC1Services
import MeshWX
import Testing

@testable import MC1

/// The Map's radar page in the model: which square it is about, and what a tap sends
/// (docs/MESHWX_UI.md §18).
@Suite("Weather radar page model")
@MainActor
struct WeatherRadarPageModelTests {
  typealias R = WeatherRadarFixture
  typealias F = WeatherFormattingTests

  static let page = WeatherPage.myLocationID
  static let dallas = MeshWXCoordinate(latitude: 32.7767, longitude: -96.797)

  /// Counts what `send` is handed, before anything can refuse it.
  final class Probe {
    var sent: [WeatherRequest] = []
  }

  private func watch(_ model: WeatherToolModel) -> Probe {
    let probe = Probe()
    model.sendProbe = { probe.sent.append($0) }
    return probe
  }

  /// A weather radio that takes every request, a clock that stands still until it is moved, and what
  /// VoiceOver is told.
  @MainActor
  final class Air {
    let model: WeatherToolModel
    var now = F.now
    var sent: [WeatherPendingRequest] = []
    var spoken: [String] = []
    /// Why the next request does not go out.
    var refusal: WeatherRequestError?

    init(_ model: WeatherToolModel) {
      self.model = model
      model.clock = { [unowned self] in now }
      model.announceProbe = { [unowned self] in spoken.append(F.plain($0)) }
      model.sendStandIn = { [unowned self] request, bot in
        if let refusal { throw refusal }
        let entry = WeatherPendingRequest(request: request, botID: bot.botID, botPublicKey: bot.publicKey, sentAt: now)
        sent.append(entry)
        return entry
      }
    }

    /// The last request ends.
    func settle(_ outcome: WeatherRequestOutcome, states: [UInt16: WeatherBotState] = [:]) async throws {
      await model.settle(try #require(sent.last), outcome: outcome, states: { states }, pending: { [] })
    }

    /// The page is built again with these pictures, `seconds` later.
    func land(_ tiles: [WeatherStoredRadarTile], after seconds: TimeInterval = 0) {
      now.addTimeInterval(seconds)
      model.land(R.build(tiles: tiles, now: now), isSelected: true)
    }
  }

  /// The person drags the map until this is in the middle of it, at the scale the square was framed at, and the
  /// map goes to its square.
  ///
  /// - Returns: The new square, nil when it stays.
  @discardableResult
  private func pan(_ model: WeatherToolModel, to middle: MeshWXCoordinate, scale: Double = 105) -> MeshWXRadarTile? {
    gesture(model, WeatherMapRest(room: R.room(scale, over: middle), isZoom: false))
  }

  /// The same for a pinch over the selected place.
  @discardableResult
  private func zoom(_ model: WeatherToolModel, to scale: Double) -> MeshWXRadarTile? {
    gesture(model, WeatherMapRest(room: R.room(scale), isZoom: true, start: R.austin.coordinate))
  }

  private func gesture(_ model: WeatherToolModel, _ rest: WeatherMapRest?) -> MeshWXRadarTile? {
    let before = model.radarSquare(forPageID: model.selectedPageID)
    model.radarMotion.beginMoving()
    model.followMap(rest, forPageID: model.selectedPageID)
    model.radarCameToRest(forPageID: model.selectedPageID)
    let after = model.radarSquare(forPageID: model.selectedPageID)
    return after == before ? nil : after
  }

  private func squares(_ model: WeatherToolModel) -> [String: MeshWXRadarTile] {
    model.radarLooks.mapValues(\.square)
  }

  private func line(_ model: WeatherToolModel) -> WeatherRadarAskLine? {
    model.screen?.radarAskLine
  }

  private func ask(_ model: WeatherToolModel) async throws {
    await model.askRadar(on: try #require(model.screen))
  }

  // MARK: - Opening

  @Test
  func `opening radar takes the place's own square with a picture, and the closest with none`() {
    let empty = R.model()
    empty.openMap(.radar)
    #expect(squares(empty) == [Self.page: R.closest])
    #expect(empty.mapShowsRadar && empty.mapFocus == .radar)
    let look = empty.radarLook(forPageID: Self.page)
    #expect(look?.isHome == true && look?.spot?.name == "Austin")
    let wide = R.model(tiles: [R.picture(R.middle)])
    wide.openMap(.radar)
    #expect(squares(wide) == [Self.page: R.middle])
    let other = R.model(tiles: [R.picture(R.houstonMiddle, minutesOld: 1)])
    other.openMap(.radar)
    #expect(squares(other) == [Self.page: R.closest])
  }

  @Test
  func `the square survives closing the page and a picture of another size`() {
    let model = R.model()
    model.openMap(.radar)
    model.land(R.build(tiles: [R.picture(R.middle)]), isSelected: true)
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    model.showInPanel(.list)
    model.tapRadarButton()
    #expect(model.mapFocus == .radar)
    model.settleRadarSquare(forPageID: Self.page)
    #expect(squares(model) == [Self.page: R.closest])
  }

  @Test
  func `off and on again brings back the square`() {
    let model = R.model(tiles: [R.picture()])
    model.tapRadarButton()
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    #expect(model.resizeRadar(by: 1) && model.moveRadar(.east))
    let left = model.radarLook(forPageID: Self.page)
    model.tapRadarButton()
    #expect(!model.mapShowsRadar && model.mapFocus == .list)
    model.tapRadarButton()
    #expect(model.mapShowsRadar && model.mapFocus == .radar)
    #expect(model.radarLook(forPageID: Self.page) == left)
  }

  @Test
  func `a page with no coordinate has no square and no radar page`() {
    let model = R.model(place: nil)
    model.openMap(.radar)
    #expect(model.radarLooks.isEmpty)
    #expect(model.radarSquare(forPageID: Self.page) == nil)
    #expect(model.screen?.radarPage == nil && model.screen?.radarAskLine == nil)
    #expect(!model.showRadarHome() && !model.moveRadar(.north) && !model.resizeRadar(by: 1))
  }

  /// What the Radar button is handed on a map moved by hand.
  private func open(_ model: WeatherToolModel, on scale: Double, over middle: MeshWXCoordinate) -> MeshWXRadarTile? {
    model.tapRadarButton(room: R.room(scale, over: middle), seen: middle)
    return model.radarSquare(forPageID: Self.page)
  }

  @Test
  func `the Radar button opens where a map moved by hand is, and at the last square otherwise`() {
    let model = R.model()
    model.openMap()
    model.mapDetent = .peek
    // Off and on, on a map over Houston: its square. The other pages keep the height of their panel.
    #expect(open(model, on: 105, over: R.overHouston) == R.houstonClosest)
    #expect(model.mapFocus == .radar && !model.isRadarOpen)
    #expect(model.radarLook(forPageID: Self.page)?.isHome == false)
    #expect(model.screen?.radarPage?.title?.name == "Houston")
    model.showInPanel(.list)
    #expect(model.mapDetent == .peek)
    // Zoomed out, the size that fits best.
    #expect(open(model, on: 50, over: R.overHouston) == R.houstonMiddle)
    // Not moved since the page was left.
    model.showInPanel(.list)
    model.tapRadarButton()
    #expect(model.radarSquare(forPageID: Self.page) == R.houstonMiddle)
    // Ground that no square can be asked for.
    model.showInPanel(.list)
    #expect(open(model, on: 105, over: MeshWXCoordinate(latitude: 86, longitude: -98)) == R.closest)
    #expect(model.mapFocus == .radar)
    // With nothing left on this visit: the place.
    let fresh = R.model()
    fresh.tapRadarButton()
    #expect(fresh.radarLook(forPageID: Self.page)?.isHome == true)
  }

  @Test
  func `closed and opened again, a map that is far out is as it was left`() throws {
    let model = R.model()
    model.openMap(.radar)
    zoom(model, to: 5)
    let left = try #require(model.radarLook(forPageID: Self.page))
    #expect(left.square == R.widest && left.farScale == 5)
    model.showInPanel(.list)
    model.tapRadarButton()
    #expect(model.radarLook(forPageID: Self.page) == left)
    // The way home frames it.
    model.showRadarHome()
    #expect(model.radarLook(forPageID: Self.page)?.isFar == false)
  }

  @Test
  func `opening from Now is always the place`() {
    let model = R.model()
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    model.section = .now
    model.openMap(.radar)
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    #expect(model.radarLook(forPageID: Self.page)?.isHome == true)
  }

  @Test
  func `opening a warning turns the alerts on, and opening it again counts`() throws {
    let model = R.model()
    let alert = WeatherMapFocus.alert(try R.alert("TO.W").identity)
    model.mapShowsAlerts = false
    model.openMap(alert)
    #expect(model.mapShowsAlerts)
    let openings = model.mapOpenings
    model.openMap(alert)
    #expect(model.mapOpenings == openings + 1)
  }

  // MARK: - Following the map

  @Test
  func `panning from Austin to Houston changes the square, title and ask, and sends nothing`() throws {
    let cases = [
      (home: R.closest, scale: 105.0, houston: R.houstonClosest, ask: WeatherRequest.radar(latitude: 30, longitude: -95, zoom: 0)),
      (home: R.middle, scale: 53, houston: R.houstonMiddle, ask: .radar(latitude: 30, longitude: -96, zoom: 1))
    ]
    for (home, scale, houston, ask) in cases {
      let model = R.model(tiles: [R.picture(home, minutesOld: 24, wet: [])])
      let probe = watch(model)
      model.openMap(.radar)
      let before = try #require(model.screen?.radarPage)
      #expect(before.square == home && before.title?.name == "Austin" && before.reach == .own)
      #expect(line(model) == .pictureUp)

      #expect(pan(model, to: R.overHouston, scale: scale) == houston)
      let page = try #require(model.screen?.radarPage)
      #expect(page.square == houston && page.title?.name == "Houston")
      #expect(page.ask.request == ask && page.button == .here)
      #expect(line(model) == .tapToAsk && line(model)?.canAsk == true)
      #expect(!model.radarMotion.isMoving)
      #expect(probe.sent.isEmpty)
    }
  }

  @Test
  func `nothing on the Houston page names Austin or its picture`() throws {
    for (home, scale) in [(R.closest, 105.0), (R.middle, 53)] {
      let tiles = [55, 40, 24].map { R.picture(home, minutesOld: $0, wet: []) }
      let model = R.model(tiles: tiles)
      model.openMap(.radar)
      #expect(model.screen?.radarPage?.loop.canPlay == true)
      pan(model, to: R.overHouston, scale: scale)
      let page = try #require(model.screen?.radarPage)
      #expect(page.picture == nil && page.reach == nil && !page.loop.canPlay)
      #expect(page.emptyLabel == .noPicture)
      let button = WeatherCopy.radarButton(
        isOn: true, page: page, shown: model.radarPlayer.position(in: page.loop), now: F.now, calendar: F.calendar,
        locale: F.locale)
      #expect(button.text == "Radar" && !button.isTime)
      #expect(WeatherMapRadarLayer.make(page: page, isOn: true, isPageOpen: true)?.picture == nil)
      #expect(try words(model) == [
        "Radar near Houston", "Move the map to choose the area.", "Get radar here",
        "Tap to ask WX-AUS. The answer can take a minute.", "-"
      ])
      #expect(model.screen?.radarWarning == nil)
    }
  }

  /// Everything the panel says of the page: title, time line, button, its line and the full reading.
  private func words(_ model: WeatherToolModel) throws -> [String] {
    let screen = try #require(model.screen)
    let page = try #require(screen.radarPage)
    let header = WeatherCopy.radarHeader(
      page: page, shown: model.radarPlayer.position(in: page.loop), now: screen.now, calendar: F.calendar,
      locale: F.locale)
    return [
      WeatherCopy.radarTitle(page), header.text, WeatherCopy.radarGetTitle(page.button),
      try #require(screen.radarAskLineText).text, WeatherCopy.radarReading(page, isFull: true)?.text ?? "-"
    ].map(F.plain)
  }

  @Test
  func `Austin's rain in Houston's middle square is drawn as part, and nothing is said of Houston`() throws {
    // The northern row, wet from 98 W to its end: the half of Austin's square that Houston's shares.
    let model = R.model(tiles: [R.picture(R.middle, minutesOld: 24, column: 20)])
    model.openMap(.radar)
    pan(model, to: R.overHouston, scale: 53)
    #expect(model.screen?.radarPage?.reach == .part)
    #expect(try words(model) == [
      "Radar near Houston", "Only part of this area · 10:56 PM", "Get radar here",
      "Tap to ask WX-AUS. The answer can take a minute.", "-"
    ])
    // Houston's own picture comes, newer and with Austin on it, and Austin still has its own square.
    model.land(R.build(tiles: [
      R.picture(R.middle, minutesOld: 24, column: 20), R.picture(R.houstonMiddle, minutesOld: 2)
    ]), isSelected: true)
    #expect(model.screen?.radarPage?.reach == .own)
    model.showRadarHome()
    #expect(model.radarSquare(forPageID: Self.page) == R.middle)
  }

  @Test
  func `the whole walk from Austin to Houston and back reads as the owner was promised`() async throws {
    let austin = R.picture(minutesOld: 24, wet: [], receivedAt: F.now.addingTimeInterval(-1200))
    let model = R.model(tiles: [austin])
    let air = Air(model)
    model.openMap(.radar)
    let home = [
      "Radar near Austin", "Picture from 10:56 PM · 24 min old", "Get a newer picture",
      "Move the map to choose the area.", "-"
    ]
    #expect(try words(model) == home)
    #expect(model.screen?.isRadarGetProminent == true)

    pan(model, to: R.overHouston)
    #expect(try words(model)[3] == "Tap to ask WX-AUS. The answer can take a minute.")
    #expect(model.screen?.isRadarGetProminent == true)
    #expect(air.sent.isEmpty)

    try await ask(model)
    #expect(try words(model)[3] == "Asking WX-AUS…")
    #expect(line(model)?.isBusy == true && line(model)?.canAsk == false)

    try await air.settle(.answered)
    air.land([austin, R.picture(R.houstonClosest, minutesOld: 20, receivedAt: F.now)])
    let answered = try words(model)
    #expect(answered[0] == "Radar near Houston" && answered[1] == "Picture from 11:00 PM · 20 min old")
    #expect(answered[2] == "Get a newer picture" && answered[3] == "This is the newest picture WX-AUS has.")
    #expect(answered[4] == "A little precipitation in this area.")
    #expect(model.screen?.isRadarGetProminent == false, "old, but as new as it gets")

    model.showRadarHome()
    #expect(try words(model) == home)
    #expect(air.sent.count == 1)
  }

  /// One row of docs/MESHWX_UI.md §18.3's table: what the person reads in one state of the page, folded.
  private struct Seen: Equatable {
    var line1: String
    var button: String
    var line2: String
    var frame: String?
    var details: [WeatherRadarDetails.Row]
    /// What is in the slot beside X.
    var slot: String?
  }

  private func seen(_ model: WeatherToolModel) throws -> Seen {
    let screen = try #require(model.screen)
    let page = try #require(screen.radarPage)
    let words = try words(model)
    let isAtRest = model.radarPlayer.position(in: page.loop) == nil
    let label = isAtRest ? page.emptyLabel : nil
    return Seen(
      line1: words[1], button: words[2], line2: words[3],
      frame: label.map { F.plain(WeatherCopy.radarEmptyLabel($0, now: F.now, calendar: F.calendar, locale: F.locale)) },
      details: WeatherRadarDetails.rows(page, hasWarning: screen.radarWarning != nil),
      slot: page.loop.canPlay ? "play" : WeatherRadarLastHourButton.isOffered(on: page) ? "last hour" : nil
    )
  }

  @Test
  func `each state of the page says one thing in each place`() throws {
    let tap = "Tap to ask WX-AUS. The answer can take a minute."
    let move = "Move the map to choose the area."
    let picture = "Picture from 11:08 PM · 12 min old"
    let newer = "Get a newer picture"
    func open(_ tiles: [WeatherStoredRadarTile], alert: WeatherAlertItem? = nil) -> WeatherToolModel {
      let model = R.model(tiles: tiles, alert: alert)
      model.openMap(.radar)
      return model
    }

    let none = open([])
    #expect(try seen(none) == Seen(
      line1: move, button: "Get radar here", line2: tap, frame: "No radar picture here", details: [], slot: nil))
    #expect(none.screen?.hasRadarDetails == false)

    // Austin's picture in the next size out, of which it is a quarter.
    let part = open([R.picture()])
    part.resizeRadar(by: 1)
    #expect(try seen(part) == Seen(
      line1: "Only part of this area · 11:08 PM", button: "Get radar here", line2: tap, frame: "No picture for this part",
      details: [.reading, .notes], slot: nil))
    #expect(part.screen?.radarPage?.reading == nil && part.screen?.radarPage?.isWetInside == true, "the color key only")

    let whole = open([R.picture(R.middle, wet: [.heavy], column: 8)])
    whole.resizeRadar(by: -1)
    let wholeSeen = try seen(whole)
    #expect(wholeSeen.line1 == picture && wholeSeen.button == "Get a sharper picture" && wholeSeen.frame != "No radar picture here")
    #expect(wholeSeen.slot == nil && wholeSeen.details.last == .notes && !wholeSeen.details.contains(.lastHour))

    let wet = open([R.picture(wet: [.light])])
    let reading = try #require(wet.screen?.radarPage.flatMap { WeatherCopy.radarReading($0, isFull: false) }).text
    #expect(try seen(wet) == Seen(
      line1: picture, button: newer, line2: F.plain(reading), frame: nil, details: [.reading, .lastHour, .notes],
      slot: "last hour"))
    #expect(reading.hasPrefix("Dry at Austin. Nearest precipitation "))

    // Dry: said in the frame, and no blank row in the details.
    #expect(try seen(open([R.picture(wet: [])])) == Seen(
      line1: picture, button: newer, line2: move, frame: "No precipitation at 11:08 PM", details: [.lastHour, .notes],
      slot: "last hour"))

    let hour = (0..<5).map { R.picture(minutesOld: UInt32($0) * 15) }
    let two = try seen(open(Array(hour.prefix(2))))
    #expect(two.details == [.strip, .reading, .lastHour, .notes] && two.slot == "play")
    let all = open(hour)
    #expect(try seen(all).details == [.strip, .reading, .notes] && seen(all).slot == "play")

    // Paused on an older picture: its time, and no words about the newest.
    let loop = try #require(all.screen?.radarPage?.loop)
    all.radarPlayer.show(loop.frames[1].takenMinutes, loop: loop)
    let older = try seen(all)
    #expect(older.line1 == "10:35 PM · 2 of 5" && older.line2 == move && older.frame == nil)

    // A warning comes on top, also without a picture.
    let tornado = try R.alert("TO.W")
    #expect(try seen(open([], alert: tornado)).details == [.warning])
    #expect(try seen(open([R.picture()], alert: tornado)).details.first == .warning)
  }

  @Test
  func `a page that is not built says Radar and nothing else`() throws {
    #expect(WeatherCopy.radarTitle(nil) == "Radar")
    #expect(WeatherCopy.radarHeader(page: nil, now: F.now, calendar: F.calendar, locale: F.locale).text.isEmpty)
    #expect(!WeatherRadarLastHourButton.isOffered(on: nil))
  }

  @Test
  func `a refusal leaves the button plain, and says whether a picture was missed`() async throws {
    for holds in [false, true] {
      let held = R.picture(minutesOld: 24, receivedAt: F.now.addingTimeInterval(-1200))
      let model = R.model(tiles: holds ? [held] : [])
      let air = Air(model)
      model.openMap(.radar)
      #expect(model.screen?.isRadarGetProminent == true)
      try await ask(model)
      try await air.settle(.notAvailable(.rateLimited))
      let text = holds
        ? "WX-AUS sent this picture a few minutes ago and has nothing newer yet."
        : "WX-AUS sent this recently, but it did not arrive here. Try again in 5 minutes."
      #expect(try words(model)[3] == text)
      #expect(air.spoken.last == text)
      #expect(model.screen?.isRadarGetProminent == false && line(model)?.canAsk == true)
      // No answer at all is worth another tap.
      let other = R.model()
      let silence = Air(other)
      other.openMap(.radar)
      try await ask(other)
      try await silence.settle(.timedOut(botWasHeard: false))
      #expect(other.screen?.isRadarGetProminent == true)
    }
  }

  @Test
  func `nothing follows the map off the radar page, with radar off or with no place`() {
    let model = R.model(tiles: [R.picture()])
    model.openMap(.radar)
    for focus in [WeatherMapFocus.list, .states] {
      model.showInPanel(focus)
      #expect(pan(model, to: R.overHouston) == nil)
    }
    model.showInPanel(.radar)
    model.mapShowsRadar = false
    #expect(pan(model, to: R.overHouston) == nil)
    #expect(squares(model) == [Self.page: R.closest])

    let nowhere = R.model(place: nil)
    nowhere.openMap(.radar)
    #expect(pan(nowhere, to: R.overHouston) == nil)
    #expect(nowhere.radarLooks.isEmpty)
  }

  @Test
  func `the square follows the person's zoom out and in, and a pinch too far in says that it is the smallest`() {
    let model = R.model()
    let probe = watch(model)
    model.openMap(.radar)
    #expect(zoom(model, to: 90) == nil)
    #expect(zoom(model, to: 50) == R.middle)
    #expect(zoom(model, to: 25) == R.widest)
    #expect(zoom(model, to: 5) == nil)
    #expect(model.radarLook(forPageID: Self.page)?.isFar == true)
    #expect(zoom(model, to: 50) == R.middle)
    // Two sizes at once, and past the last one.
    #expect(zoom(model, to: 20) == R.widest)
    #expect(zoom(model, to: 400) == R.closest)
    #expect(line(model) == .smallest)
    #expect(model.screen?.radarAskLineText?.text == "Smallest radar area. Close radar to zoom in further.")
    // The next gesture ends it, and so does another square.
    pan(model, to: R.overAustin)
    #expect(line(model) == .tapToAsk)
    zoom(model, to: 400)
    #expect(line(model) == .smallest)
    model.moveRadar(.east)
    #expect(line(model) == .tapToAsk)
    #expect(probe.sent.isEmpty)
  }

  @Test
  func `without a radio the line still says why the map moved back from a pinch too far in`() {
    let model = R.model(isRadioConnected: false)
    model.openMap(.radar)
    let offline = model.screen?.radarAskLineText?.text
    #expect(offline?.hasPrefix("Connect your radio") == true)
    zoom(model, to: 400)
    // Only the words change. The button stays off.
    #expect(line(model) == .blocked(.radioOffline))
    #expect(model.screen?.canAskRadar == false)
    #expect(model.screen?.radarAskLineText?.text == "Smallest radar area. Close radar to zoom in further.")
    pan(model, to: R.overAustin)
    #expect(model.screen?.radarAskLineText?.text == offline)
  }

  @Test
  func `folding and unfolding change nothing`() {
    let model = R.model()
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    let look = model.radarLook(forPageID: Self.page)
    for isOpen in [true, false] {
      model.isRadarOpen = isOpen
      model.areRadarDetailsShown = isOpen
      model.settleRadarSquare(forPageID: Self.page)
      #expect(model.radarLook(forPageID: Self.page) == look)
    }
  }

  @Test
  func `my location moving leaves a square chosen by hand alone`() {
    func place(_ coordinate: MeshWXCoordinate) -> WeatherPlace {
      WeatherPlace(
        kind: .current, coordinate: coordinate, label: "On the way, TX", uncertaintyKilometres: 0.5, locatedAt: F.now)
    }
    func arrive(_ model: WeatherToolModel, _ coordinate: MeshWXCoordinate) {
      model.land(R.build(place: place(coordinate)), isSelected: true)
      model.settleRadarSquare(forPageID: Self.page)
    }
    let model = R.model(place: place(R.austin.coordinate))
    model.openMap(.radar)
    // At home it stays while the place is near its middle, and then goes along at its size.
    arrive(model, MeshWXCoordinate(latitude: 30.6, longitude: -97.4))
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    arrive(model, Self.dallas)
    #expect(model.radarSquare(forPageID: Self.page) == WeatherRadarSquare.own(place(Self.dallas), zoom: 0))
    // Not while the map moves, but once it is still: a nudge at home stays home.
    model.radarMotion.beginMoving()
    arrive(model, R.austin.coordinate)
    #expect(model.radarSquare(forPageID: Self.page) == WeatherRadarSquare.own(place(Self.dallas), zoom: 0))
    pan(model, to: WeatherRadarFit.middle(of: WeatherRadarSquare.own(place(Self.dallas), zoom: 0)))
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    // Away from home it leaves the square alone.
    pan(model, to: R.overHouston)
    arrive(model, Self.dallas)
    #expect(model.radarSquare(forPageID: Self.page) == R.houstonClosest)
    model.openMap(.radar)
    #expect(model.moveRadar(.north))
    let moved = model.radarSquare(forPageID: Self.page)
    arrive(model, R.austin.coordinate)
    #expect(model.radarSquare(forPageID: Self.page) == moved)
  }

  @Test
  func `a place without a town is not called This location`() {
    let gulf = WeatherPlace(
      kind: .current, coordinate: MeshWXCoordinate(latitude: 27, longitude: -92),
      label: L10n.Weather.Weather.Place.thisLocation, uncertaintyKilometres: 0.5, locatedAt: F.now)
    let model = R.model(place: gulf)
    model.openMap(.radar)
    #expect(model.screen?.radarPage != nil && model.screen?.radarPage?.title == nil)
  }

  @Test
  func `reading the page never searches the places`() throws {
    let model = R.model(tiles: Self.hour)
    var searches = 0
    model.radarPlaces = {
      searches += 1
      return MeshWXTables.shared.places
    }
    let screen = try #require(model.screen)
    model.mapShowsRadar = true
    model.mapFocus = .radar
    func read() {
      _ = (screen.radarPage, screen.radarAskLine, screen.radarWarning, model.radarSquare(forPageID: Self.page))
    }
    // Before a look is stored too.
    read()
    #expect(searches == 0)
    model.settleRadarSquare(forPageID: Self.page)
    let settled = searches
    #expect(settled > 0)
    model.radarPlayer.toggle(loop: try loop(model))
    for _ in 0..<5 {
      model.radarPlayer.advance(loop: try loop(model))
      read()
    }
    #expect(searches == settled)
  }

  // MARK: - Nothing sends without a tap

  @Test
  func `opening, reopening, settling and turning radar off send nothing`() {
    let model = R.model(tiles: [R.picture()])
    let probe = watch(model)
    model.openMap(.radar)
    model.showInPanel(.list)
    model.tapRadarButton()
    model.settleRadarSquare(forPageID: Self.page)
    model.tapRadarButton()
    #expect(!model.mapShowsRadar)
    model.tapRadarButton(room: R.room(105, over: R.houston))
    #expect(model.mapShowsRadar)
    #expect(probe.sent.isEmpty)
  }

  /// Pulling the details up, as the last-hour button and the handle do, closing with X, and a glide.
  @Test
  func `opening the details, X, Radar again and the map's own way to its square send nothing`() {
    let model = R.model(tiles: [R.picture()])
    let probe = watch(model)
    model.openMap(.radar)
    #expect(WeatherRadarLastHourButton.isOffered(on: model.screen?.radarPage))
    model.toggleRadarDetails()
    #expect(model.isRadarOpen)
    model.toggleRadarDetails()
    #expect(!model.isRadarOpen)
    model.closeRadar()
    model.tapRadarButton()
    model.radarMotion.beginMoving()
    model.followMap(WeatherMapRest(room: R.room(105, over: R.overHouston), isZoom: false), forPageID: Self.page)
    model.radarMotion.glide()
    model.radarCameToRest(forPageID: Self.page)
    #expect(model.radarSquare(forPageID: Self.page) == R.houstonClosest)
    #expect(!WeatherRadarLastHourButton.isOffered(on: model.screen?.radarPage), "no picture there")
    #expect(probe.sent.isEmpty)
  }

  @Test
  func `every VoiceOver action, Show, home and another place send nothing`() async throws {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function))
    model.open(on: R.build())
    let air = Air(model)
    model.openMap(.radar)
    try await ask(model)
    try await air.settle(.answered)
    #expect(air.sent.count == 1)
    let probe = watch(model)
    for direction in WeatherRadarLook.Direction.allCases { #expect(model.moveRadar(direction)) }
    #expect(model.resizeRadar(by: 1) && model.resizeRadar(by: -1))
    pan(model, to: R.overHouston)
    zoom(model, to: 20)
    model.showAskedRadar()
    model.showRadarHome()
    model.isRadarOpen = true
    model.closeRadar()
    model.tapRadarButton()
    model.pick(WeatherSavedPlace(label: "Dallas, TX", latitude: 32.7767, longitude: -96.797, chosenAt: F.now))
    model.showPage(Self.page)
    #expect(probe.sent.isEmpty && air.sent.count == 1)
  }

  @Test
  func `the VoiceOver actions go one step each, and the ask is for the square they end on`() throws {
    let model = R.model(tiles: [R.picture()])
    model.openMap(.radar)
    func page() throws -> WeatherRadarPage { try #require(model.screen?.radarPage) }
    #expect(model.resizeRadar(by: 1))
    #expect(try page().square == R.middle)
    // The picture held stays drawn, as part of the square.
    #expect(try page().picture?.stored.tile == R.closest && page().reach == .part)
    #expect(try page().ask.request == .radar(latitude: 30, longitude: -98, zoom: 1))
    #expect(model.resizeRadar(by: 1) && !model.resizeRadar(by: 1))
    #expect(try page().square == R.widest)
    #expect(model.resizeRadar(by: -1) && model.resizeRadar(by: -1) && !model.resizeRadar(by: -1))
    #expect(try page().square == R.closest && page().reach == .own)
    #expect(model.moveRadar(.east))
    #expect(try page().square == MeshWXRadarTile(south: 29, west: -98, zoom: 0))
    #expect(model.mapFocus == .radar)
  }

  @Test
  func `between the start of a gesture and the decided square nothing is sent`() async throws {
    let model = R.model(tiles: Self.hour)
    let probe = watch(model)
    model.openMap(.radar)
    let screen = try #require(model.screen)
    let request = try loop(model).ask(square: R.closest)
    #expect(screen.canAskRadar && screen.isMapRefreshEnabled)
    let motion = model.radarMotion
    let phases: [(WeatherRadarMotion.Phase, () -> Void)] = [
      (.moving, motion.beginMoving), (.waiting, motion.beginWaiting), (.gliding, motion.glide)
    ]
    for (phase, begin) in phases {
      begin()
      #expect(motion.phase == phase && !screen.canAskRadar && !screen.isMapRefreshEnabled, "\(phase)")
      await model.askRadar(on: screen)
      await model.askRadarLoop(request, square: R.closest)
      await model.tapMapRefresh(on: screen)
      #expect(probe.sent.isEmpty && model.radarLoopAsk == nil && model.radarAsked == nil, "\(phase)")
    }
    // The taps are not kept, and the next one is for the new ground.
    pan(model, to: R.overHouston)
    #expect(probe.sent.isEmpty)
    await model.askRadar(on: screen)
    #expect(probe.sent == [.radar(latitude: 30, longitude: -95, zoom: 0)])
  }

  @Test
  func `the button is ready again once the map is still, after a move of the app's and after leaving the page`() {
    let model = R.model()
    model.isMapOnScreen = true
    let ends: [(String, () -> Void)] = [
      ("a rest", { pan(model, to: R.overHouston) }),
      ("a rest that counts for nothing", { _ = gesture(model, nil) }),
      ("home", { model.showRadarHome() }),
      ("VoiceOver", { model.moveRadar(.north) }),
      ("opening it again", { model.openMap(.radar) }),
      ("another panel page", { model.showInPanel(.list) }),
      ("the Map leaving the screen", { model.isMapOnScreen = false })
    ]
    for (name, end) in ends {
      model.openMap(.radar)
      model.radarMotion.beginMoving()
      end()
      #expect(!model.radarMotion.isMoving, "\(name)")
    }
  }

  @Test
  func `playing, stepping and changing the size send nothing`() throws {
    let model = R.model(tiles: Self.hour)
    let probe = watch(model)
    model.openMap(.radar)
    let screen = try #require(model.screen)
    let loop = try loop(model)
    model.mapDetent = .full
    model.tapRadarPlay(on: screen)
    #expect(model.radarPlayer.isPlaying)
    #expect(model.mapDetent == .full, "the height of the other pages is their own")
    model.radarPlayer.advance(loop: loop)
    model.radarPlayer.show(loop.held[1], loop: loop)
    model.resizeRadar(by: 1)
    model.resizeRadar(by: -1)
    #expect(probe.sent.isEmpty)
  }

  @Test
  func `reopened, a nudge keeps the square and its name`() throws {
    let model = R.model()
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    let left = try #require(model.radarLook(forPageID: Self.page))
    model.showInPanel(.list)
    model.tapRadarButton()
    let middle = WeatherRadarFit.middle(of: left.square)
    pan(model, to: MeshWXCoordinate(latitude: middle.latitude + 0.05, longitude: middle.longitude + 0.05))
    #expect(model.radarSquare(forPageID: Self.page) == left.square)
    #expect(model.radarLook(forPageID: Self.page)?.spot == left.spot)
  }

  @Test
  func `the way home is there only away from home or far out`() {
    let model = R.model()
    model.openMap(.radar)
    func isThere() -> Bool? { model.radarLook(forPageID: Self.page)?.offersWayHome }
    #expect(isThere() == false)
    pan(model, to: MeshWXCoordinate(latitude: 30.1, longitude: -97.9))
    #expect(isThere() == false, "a nudge")
    pan(model, to: R.overHouston)
    #expect(isThere() == true)
    model.showRadarHome()
    #expect(isThere() == false)
    zoom(model, to: 5)
    #expect(model.radarLook(forPageID: Self.page)?.isHome == true && isThere() == true)
    model.showRadarHome()
    #expect(isThere() == false)
  }

  @Test
  func `the details fold when a square without a picture is entered`() {
    let model = R.model(tiles: Self.hour)
    model.openMap(.radar)
    #expect(!model.isRadarOpen && model.screen?.hasRadarDetails == true)
    model.isRadarOpen = true
    // A nudge keeps them.
    pan(model, to: R.overAustin)
    #expect(model.isRadarOpen)
    pan(model, to: R.overHouston)
    #expect(!model.isRadarOpen && model.screen?.hasRadarDetails == false)
    model.showRadarHome()
    #expect(!model.isRadarOpen)
    // Home, and a page opened again, start with them folded, picture or not.
    for reopen in [{ _ = model.showRadarHome() }, { model.showInPanel(.list); model.tapRadarButton() }] {
      model.isRadarOpen = true
      reopen()
      #expect(!model.isRadarOpen)
    }
    // The picture goes.
    model.isRadarOpen = true
    model.land(R.build(), isSelected: true)
    #expect(!model.isRadarOpen)
  }

  @Test
  func `a warning over the place gives details without a picture`() throws {
    let model = R.model(alert: try R.alert("TO.W"))
    model.openMap(.radar)
    #expect(model.screen?.radarPage?.picture == nil && model.screen?.hasRadarDetails == true)
    model.isRadarOpen = true
    pan(model, to: R.overHouston)
    #expect(model.screen?.hasRadarDetails == false && !model.isRadarOpen)
  }

  @Test
  func `in the side layout line 2 does not repeat the reading`() throws {
    let model = R.model(tiles: [R.picture()])
    model.openMap(.radar)
    func words() throws -> String { F.plain(try #require(model.screen?.radarAskLineText).text) }
    #expect(try words().hasPrefix("Dry at Austin. Nearest precipitation "))
    model.areRadarDetailsShown = true
    #expect(try words() == "Move the map to choose the area.")
    // Nor is the newest picture's reading said over an older one.
    model.areRadarDetailsShown = false
    model.land(R.build(tiles: Self.hour), isSelected: true)
    let loop = try loop(model)
    model.radarPlayer.show(try #require(loop.held.last), loop: loop)
    #expect(try words() == "Move the map to choose the area.")
  }

  @Test
  func `the buttons are off while the square is not decided or something is arriving, and on otherwise`() async throws {
    let model = R.model(tiles: Self.hour)
    let air = Air(model)
    model.openMap(.radar)
    let screen = try #require(model.screen)
    #expect(screen.canAskRadar && screen.isMapRefreshEnabled && !screen.isMapRefreshBusy)
    model.radarMotion.beginMoving()
    #expect(!screen.canAskRadar && !screen.isMapRefreshEnabled && !screen.isMapRefreshBusy)
    pan(model, to: R.overAustin)
    #expect(screen.canAskRadar && screen.isMapRefreshEnabled)

    // One picture on the air, for this square and seen from another.
    try await ask(model)
    #expect(!screen.canAskRadar && !screen.isMapRefreshEnabled && screen.isMapRefreshBusy)
    pan(model, to: R.overHouston)
    #expect(!screen.canAskRadar && !screen.isMapRefreshBusy)
    model.showRadarHome()
    try await air.settle(.answered)
    #expect(screen.canAskRadar && screen.isMapRefreshEnabled)

    // The last hour arriving, here and elsewhere.
    await model.askRadarLoop(try loop(model).ask(square: R.closest), square: R.closest)
    try await air.settle(.answered)
    #expect(!screen.canAskRadar && screen.isMapRefreshBusy)
    pan(model, to: R.overHouston)
    #expect(!screen.canAskRadar && !screen.isMapRefreshEnabled)

    // On the list the map's movement is nothing to the refresh button.
    let list = R.model()
    list.openMap()
    list.radarMotion.beginMoving()
    #expect(list.screen?.isMapRefreshEnabled == true)
  }

  @Test
  func `the page of a place not built yet has nothing to tap`() throws {
    let model = opened(#function)
    model.pick(Self.town)
    let waiting = try #require(model.waitingRadarScreen)
    #expect(!waiting.canAskRadar && !waiting.isMapRefreshEnabled)
  }

  @Test
  func `the last hour is offered only with the square's own picture up and pictures missing`() {
    #expect(R.page(R.closest, Self.hour).offersLastHour)
    #expect(!R.page(R.closest, []).offersLastHour)
    let wide = R.page(R.closest, [R.picture(R.middle)])
    #expect(wide.reach == .whole && !wide.offersLastHour)
  }

  // MARK: - Asking and moving on

  @Test
  func `an answer that comes while the map is dragged away is still told, and one dragged back to is read`() async throws {
    let outcomes: [(WeatherRequestOutcome, WeatherRadarAskLine)] = [
      (.answered, .elsewhereArrived(name: "Houston")), (.notAvailable(.noData), .elsewhereMissing(name: "Houston"))
    ]
    for (outcome, notice) in outcomes {
      for returns in [false, true] {
        let model = R.model()
        let air = Air(model)
        model.openMap(.radar)
        pan(model, to: R.overHouston)
        try await ask(model)
        model.radarMotion.beginMoving()
        try await air.settle(outcome)
        if returns {
          pan(model, to: WeatherRadarFit.middle(of: R.houstonClosest))
          #expect(line(model) == .own(.settled(outcome, at: F.now)))
          pan(model, to: Self.dallas)
          #expect(line(model) == .tapToAsk)
        } else {
          pan(model, to: Self.dallas)
          #expect(line(model) == notice)
        }
      }
    }
  }

  @Test
  func `a late picture is an answer also when another square has been asked for since`() async throws {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    try await ask(model)
    air.now.addTimeInterval(20)
    try await air.settle(.timedOut(botWasHeard: false))
    pan(model, to: Self.dallas)
    try await ask(model)
    try await air.settle(.answered)
    let spoken = air.spoken.count
    air.now.addTimeInterval(10)
    let arrivedAt = air.now
    air.land([R.picture(R.houstonClosest, minutesOld: 1, receivedAt: arrivedAt)])
    #expect(air.spoken.count == spoken, "only the last ask is announced")
    pan(model, to: R.overHouston)
    let request = try #require(model.screen?.radarPage?.ask.request)
    #expect(model.status(for: request) == .settled(.answered, at: arrivedAt))
    // The picture is there to see, so the line says what it shows and not that an answer came.
    #expect(line(model) == .pictureUp)
  }

  @Test
  func `a second tap within five seconds of a refusal keeps its reason and the plain button`() async throws {
    let refused = WeatherRequestOutcome.notAvailable(.noData)
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    try await ask(model)
    air.now.addTimeInterval(3)
    try await air.settle(refused)
    air.refusal = .rateLimited(retryAfter: 1)
    try await ask(model)
    #expect(line(model) == .tooSoon)
    #expect(model.screen?.isRadarGetProminent == false)
    // Another send takes the hint away.
    model.beginRequest(.metar(station: "KAUS"))
    model.endRequest(.metar(station: "KAUS"))
    #expect(line(model) == .own(.settled(refused, at: air.now)))
  }

  @Test
  func `an answer for a square the person left does not change the square, and offers Show`() async throws {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    try await ask(model)
    #expect(line(model)?.isBusy == true)
    pan(model, to: R.overAustin)
    #expect(line(model) == .elsewherePending(name: "Houston") && line(model)?.canAsk == false)

    air.now.addTimeInterval(20)
    try await air.settle(.answered)
    air.land([R.picture(R.houstonClosest, minutesOld: 1, now: air.now)])
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    #expect(line(model) == .elsewhereArrived(name: "Houston"))
    #expect(line(model)?.offersShow == true && line(model)?.canAsk == true)
    #expect(air.spoken == ["Radar near Houston arrived"])

    // The same for a refusal.
    pan(model, to: Self.dallas)
    try await ask(model)
    pan(model, to: R.overAustin)
    try await air.settle(.notAvailable(.noData))
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    #expect(line(model) == .elsewhereMissing(name: "Dallas"))
    #expect(air.spoken.last == "No radar came for Dallas")
    #expect(air.sent.count == 2)
  }

  @Test
  func `what was read under the button is no notice elsewhere`() async throws {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    try await ask(model)
    try await air.settle(.answered)
    air.land([R.picture(R.houstonClosest, minutesOld: 1)])
    #expect(line(model) == .pictureUp, "the picture that came needs no words")
    model.showRadarHome()
    #expect(line(model) == .tapToAsk)

    // Coming by while it is still on the air ends nothing.
    pan(model, to: Self.dallas)
    try await ask(model)
    model.showRadarHome()
    pan(model, to: Self.dallas)
    model.showRadarHome()
    try await air.settle(.answered)
    #expect(line(model) == .elsewhereArrived(name: "Dallas"))
  }

  @Test
  func `after Show the reason is under the button`() async throws {
    let refused = WeatherRequestOutcome.notAvailable(.noData)
    let model = R.model(tiles: [R.picture(R.houstonClosest, now: F.now.addingTimeInterval(-600))])
    let air = Air(model)
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    try await ask(model)
    model.showRadarHome()
    try await air.settle(refused)
    #expect(line(model) == .elsewhereMissing(name: "Houston"))
    model.showAskedRadar()
    #expect(model.radarSquare(forPageID: Self.page) == R.houstonClosest)
    #expect(line(model) == .own(.settled(refused, at: F.now)))
    model.showRadarHome()
    #expect(line(model) == .tapToAsk, "the notice has ended")

    // Its last hour.
    pan(model, to: R.overHouston)
    let request = try loop(model).ask(square: R.houstonClosest)
    await model.askRadarLoop(request, square: R.houstonClosest)
    #expect(air.sent.last?.request == request)
    model.showRadarHome()
    #expect(line(model) == .elsewherePending(name: "Houston"))
    air.now.addTimeInterval(10)
    try await air.settle(refused)
    #expect(line(model) == .elsewhereMissing(name: "Houston"))
    model.showAskedRadar()
    #expect(line(model) == .own(.settled(refused, at: air.now)))
  }

  @Test
  func `Show goes to the square asked for and sends nothing`() async throws {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    try await ask(model)
    let named = model.radarLook(forPageID: Self.page)?.spot
    pan(model, to: Self.dallas)
    try await air.settle(.answered)
    let probe = watch(model)
    #expect(model.showAskedRadar())
    let look = try #require(model.radarLook(forPageID: Self.page))
    #expect(look.square == R.houstonClosest && look.spot == named && !look.isHome && !look.isFar)
    #expect(probe.sent.isEmpty)
  }

  @Test
  func `a picture that comes after a time-out or a refusal is an answer`() async throws {
    let bad: [WeatherRequestOutcome] = [.timedOut(botWasHeard: false), .notAvailable(.rateLimited)]
    for outcome in bad {
      for isElsewhere in [false, true] {
        let model = R.model()
        let air = Air(model)
        model.openMap(.radar)
        pan(model, to: R.overHouston)
        try await ask(model)
        if isElsewhere { model.showRadarHome() }
        air.now.addTimeInterval(20)
        try await air.settle(outcome)
        #expect(line(model) == (isElsewhere ? .elsewhereMissing(name: "Houston") : .own(.settled(outcome, at: air.now))))
        // One held from before the ask is no answer to it.
        let old = R.picture(R.houstonClosest, minutesOld: 40, receivedAt: F.now.addingTimeInterval(-60))
        air.land([old])
        #expect(line(model)?.offersShow == isElsewhere && line(model) != .elsewhereArrived(name: "Houston"))

        let arrivedAt = F.now.addingTimeInterval(35)
        air.land([old, R.picture(R.houstonClosest, minutesOld: 1, receivedAt: arrivedAt)], after: 20)
        #expect(line(model)
          == (isElsewhere ? .elsewhereArrived(name: "Houston") : .pictureUp))
        #expect(air.spoken.count == 2)
        #expect(air.spoken.last == (isElsewhere ? "Radar near Houston arrived" : "WX-AUS answered at 11:20 PM"))
        #expect(air.sent.count == 1)
        // Once.
        air.land([old, R.picture(R.houstonClosest, minutesOld: 1, receivedAt: arrivedAt)], after: 5)
        #expect(air.spoken.count == 2)
      }
    }
  }

  @Test
  func `back on a square asked for before the last one, its picture speaks and not the old answer`() async throws {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    // Houston, with a picture made shortly before it came, and one that was the newest there was.
    for (minutesOld, expected) in [(UInt32(2), WeatherRadarAskLine.pictureUp), (20, .newest)] {
      pan(model, to: R.overHouston)
      try await ask(model)
      air.now.addTimeInterval(5)
      let houston = R.picture(R.houstonClosest, minutesOld: minutesOld, now: air.now)
      air.land([houston])
      try await air.settle(.answered)
      #expect(line(model) == expected)
      model.showRadarHome()
      air.now.addTimeInterval(10)
      try await ask(model)
      try await air.settle(.answered)
      model.land(R.build(tiles: [houston], now: air.now), isSelected: true)
      pan(model, to: R.overHouston)
      #expect(model.radarAsked?.look.square == R.closest)
      #expect(line(model) == expected)
      air.now.addTimeInterval(10)
      model.showRadarHome()
    }
  }

  @Test
  func `an unasked picture of another square changes neither the square nor the line`() {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    air.land([R.picture(R.houstonClosest, minutesOld: 1)])
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    #expect(line(model) == .tapToAsk)
    #expect(air.spoken.isEmpty)
  }

  @Test
  func `entering the square asked for, a new ask, and five minutes each end the notice`() async throws {
    func notified() async throws -> (WeatherToolModel, Air) {
      let model = R.model()
      let air = Air(model)
      model.openMap(.radar)
      pan(model, to: R.overHouston)
      try await ask(model)
      model.showRadarHome()
      try await air.settle(.answered)
      #expect(line(model) == .elsewhereArrived(name: "Houston"))
      return (model, air)
    }
    let (entered, first) = try await notified()
    pan(entered, to: R.overHouston)
    entered.showRadarHome()
    #expect(line(entered) == .tapToAsk)

    let (again, second) = try await notified()
    try await ask(again)
    #expect(line(again)?.isBusy == true)
    try await second.settle(.answered)
    pan(again, to: Self.dallas)
    #expect(line(again) == .tapToAsk)

    let (late, third) = try await notified()
    third.land([], after: 299)
    #expect(line(late) == .elsewhereArrived(name: "Houston"))
    third.land([], after: 1)
    #expect(line(late) == .tapToAsk)
    #expect(first.sent.count == 1 && third.sent.count == 1)
  }

  @Test
  func `a square covered by the picture that arrived gives no notice`() async throws {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    zoom(model, to: 50)
    try await ask(model)
    zoom(model, to: 105)
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    air.now.addTimeInterval(10)
    try await air.settle(.answered)
    air.land([R.picture(R.middle, minutesOld: 1, now: air.now)])
    #expect(model.screen?.radarPage?.reach == .whole)
    #expect(line(model) == .pictureUp)

    // Its own picture is recent and stays up, so the one that came is not on screen.
    let own = R.picture(minutesOld: 20)
    let other = R.model(tiles: [own])
    let radio = Air(other)
    other.openMap(.radar)
    zoom(other, to: 50)
    try await ask(other)
    zoom(other, to: 105)
    radio.now.addTimeInterval(10)
    try await radio.settle(.answered)
    radio.land([own, R.picture(R.middle, minutesOld: 1, now: radio.now)])
    #expect(other.screen?.radarPage?.reach == .own)
    #expect(line(other) == .elsewhereArrived(name: nil) && line(other)?.offersShow == true)
  }

  @Test
  func `two taps in one turn keep the first ask`() async throws {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    let screen = try #require(model.screen)
    async let first: Void = model.askRadar(on: screen)
    async let second: Void = model.askRadar(on: screen)
    _ = await (first, second)
    #expect(air.sent.count == 1)
    #expect(model.radarAsked?.request == air.sent.first?.request)
    #expect(line(model)?.isBusy == true)
  }

  @Test
  func `a tap within five seconds keeps the earlier notice`() async throws {
    let model = R.model()
    let air = Air(model)
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    try await ask(model)
    model.showRadarHome()
    try await air.settle(.answered)
    let asked = model.radarAsked
    air.refusal = .rateLimited(retryAfter: 3)
    try await ask(model)
    #expect(line(model) == .tooSoon && line(model)?.canAsk == true)
    #expect(model.radarAsked == asked)
    // The hint is this square's.
    pan(model, to: Self.dallas)
    #expect(line(model) == .elsewhereArrived(name: "Houston"))
  }

  @Test
  func `an ask that never went out is not remembered, and one the radio would not send is`() async throws {
    let model = R.model()
    model.openMap(.radar)
    try await ask(model)
    #expect(model.radarAsked == nil)
    #expect(line(model) == .tapToAsk)

    let air = Air(model)
    air.refusal = .transport("no route")
    try await ask(model)
    #expect(line(model) == .own(.settled(.failed("no route"), at: F.now)))
    model.showRadarHome()
    pan(model, to: R.overHouston)
    #expect(line(model) == .tapToAsk, "it was read where it was asked")
  }

  /// A second weather radio that covers Austin and was heard just now.
  private static let second: (id: UInt16, state: WeatherBotState, stated: WeatherCoverage.Stated) = {
    var state = WeatherBotState(botID: 7)
    state.lastHeardAt = F.now
    state.lastLiveHeardAt = F.now
    let circle = MeshWXCoverage(
      latitude: 30.27, longitude: -97.74, radiusKilometres: 100, stationCap: 5, officeIndices: [1], areas: [],
      areasCut: false, officesCut: false)
    return (7, state, WeatherCoverage.Stated(botID: 7, coverage: circle, receivedAt: F.now))
  }()

  @Test
  func `the second weather radio is asked for the square tapped, and VoiceOver hears no verdict in between`() async throws {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function))
    // The model holds it weakly: it goes again, and with it every rebuild.
    await model.attach(appState: AppState())
    var build = R.build()
    build.snapshot.coverage = WeatherCoverage(stations: [], stated: [Self.second.id: Self.second.stated])
    model.open(on: build)
    let air = Air(model)
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    try await ask(model)
    let request = try #require(air.sent.first?.request)
    model.showRadarHome()

    air.now.addTimeInterval(20)
    try await air.settle(.timedOut(botWasHeard: false), states: [Self.second.id: Self.second.state])
    #expect(line(model) == .elsewherePending(name: "Houston"))
    for _ in 0..<200 where air.sent.count < 2 { try await Task.sleep(for: .milliseconds(10)) }
    #expect(air.sent.map(\.request) == [request, request])
    #expect(air.sent.last?.botID == Self.second.id)
    #expect(line(model) == .elsewherePending(name: "Houston"))
    // Back on the ground it is for, it is that square's own.
    pan(model, to: R.overHouston)
    #expect(line(model)?.isBusy == true)
    model.showRadarHome()
    #expect(air.spoken.isEmpty)

    air.now.addTimeInterval(20)
    try await air.settle(.timedOut(botWasHeard: false), states: [Self.second.id: Self.second.state])
    #expect(line(model) == .elsewhereMissing(name: "Houston"))
    #expect(air.spoken == ["No radar came for Houston"])
    #expect(air.sent.count == 2)
  }

  @Test
  func `a second weather radio that could not be asked leaves the first one's silence`() async throws {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function))
    await model.attach(appState: AppState())
    var build = R.build()
    build.snapshot.coverage = WeatherCoverage(stations: [], stated: [Self.second.id: Self.second.stated])
    model.open(on: build)
    let air = Air(model)
    model.openMap(.radar)
    try await ask(model)
    air.refusal = .transport("no route")
    air.now.addTimeInterval(20)
    try await air.settle(.timedOut(botWasHeard: false), states: [Self.second.id: Self.second.state])
    for _ in 0..<200 where air.spoken.isEmpty { try await Task.sleep(for: .milliseconds(10)) }
    #expect(model.radarAsked?.reaskedAt == nil)
    #expect(line(model)?.isBusy == false && line(model)?.canAsk == true)
    #expect(air.spoken.count == 1)
  }

  // MARK: - Home and other places

  @Test
  func `Show Austin brings back Austin's own square after a pan, a Show, a VoiceOver move and a newer Houston picture`() async throws {
    let model = R.model(tiles: [R.picture(R.middle, minutesOld: 24)])
    let air = Air(model)
    model.openMap(.radar)
    let aways: [(String, () -> Void)] = [
      ("a pan", { pan(model, to: R.overHouston, scale: 53) }),
      ("a VoiceOver move", { model.moveRadar(.west) })
    ]
    for (name, away) in aways {
      away()
      #expect(model.radarLook(forPageID: Self.page)?.isHome == false, "\(name)")
      #expect(model.showRadarHome(), "\(name)")
      #expect(model.radarSquare(forPageID: Self.page) == R.middle, "\(name)")
    }
    // Nothing for the map to wait for when the square is home already.
    #expect(!model.showRadarHome())

    pan(model, to: R.overHouston, scale: 53)
    try await ask(model)
    model.showRadarHome()
    try await air.settle(.answered)
    // It contains Austin, and is newer than Austin's own.
    air.land([R.picture(R.middle, minutesOld: 24), R.picture(R.houstonMiddle, minutesOld: 1)])
    model.showAskedRadar()
    #expect(model.radarSquare(forPageID: Self.page) == R.houstonMiddle)
    model.showRadarHome()
    #expect(model.radarSquare(forPageID: Self.page) == R.middle)
    #expect(model.radarLook(forPageID: Self.page)?.isHome == true)
    #expect(model.screen?.radarPage?.title?.name == "Austin")
  }

  private static let town = WeatherSavedPlace(label: "Dallas, TX", latitude: 32.7767, longitude: -96.797, chosenAt: F.now)

  /// The radar page open for Austin, with nothing built of any other place.
  private func opened(_ name: String) -> WeatherToolModel {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(name))
    model.open(on: R.build())
    model.openMap(.radar)
    return model
  }

  @Test
  func `another place keeps the radar page open on its own square`() {
    let model = opened(#function)
    pan(model, to: R.overHouston)
    model.pick(Self.town)
    #expect(model.mapFocus == .radar && model.mapShowsRadar)
    model.land(R.build(place: Self.town.place, pageID: Self.town.id), isSelected: true)
    model.settleRadarSquare(forPageID: Self.town.id)
    let look = model.radarLook(forPageID: Self.town.id)
    #expect(look?.square == WeatherRadarSquare.own(Self.town.place, zoom: 0))
    #expect(look?.isHome == true && look?.spot?.name == "Dallas")
    // And back: the square looked at before is not kept.
    model.showPage(Self.page)
    #expect(model.mapFocus == .radar)
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
  }

  @Test
  func `a place without a build moves the map once, to its square`() throws {
    let model = opened(#function)
    #expect(model.waitingRadarScreen == nil)
    model.pick(Self.town)
    // The map is up, about the new page, with nothing to say of it and nothing to frame.
    #expect(model.screen == nil)
    let waiting = try #require(model.waitingRadarScreen)
    #expect(waiting.pageID == Self.town.id && waiting.radarPage == nil)
    #expect(model.radarLook(forPageID: Self.town.id) == nil)
    #expect(!model.isCurrent(WeatherMapSubject(pageID: Self.town.id, focus: .radar)))
    #expect(model.isCurrent(WeatherMapSubject(pageID: Self.town.id, focus: .list)))

    model.land(R.build(place: Self.town.place, pageID: Self.town.id), isSelected: true)
    #expect(model.waitingRadarScreen == nil)
    #expect(model.isCurrent(WeatherMapSubject(pageID: Self.town.id, focus: .radar)))
    // The square the map goes to does not change when it is written down.
    let square = model.radarSquare(forPageID: Self.town.id)
    #expect(square == WeatherRadarSquare.own(Self.town.place, zoom: 0))
    model.settleRadarSquare(forPageID: Self.town.id)
    #expect(model.radarSquare(forPageID: Self.town.id) == square)
  }

  @Test
  func `a place without a coordinate puts the panel on the list`() {
    let model = opened(#function)
    model.pick(Self.town)
    model.land(R.build(place: nil, pageID: Self.town.id), isSelected: true)
    #expect(model.mapFocus == .list)

    // Known already when it is picked.
    model.showPage(Self.page)
    model.openMap(.radar)
    model.showPage(Self.town.id)
    #expect(model.mapFocus == .list)
  }

  @Test
  func `the place already selected goes home`() {
    let model = opened(#function)
    pan(model, to: R.overHouston)
    var openings = model.mapOpenings
    model.pickPage(Self.page)
    #expect(model.radarSquare(forPageID: Self.page) == R.closest)
    #expect(model.mapOpenings == openings, "the map goes to another square by itself")
    // Home already, on a map that may have been moved within the square: framed again.
    model.pickPage(Self.page)
    #expect(model.mapOpenings == openings + 1)

    model.pick(Self.town)
    model.land(R.build(place: Self.town.place, pageID: Self.town.id), isSelected: true)
    model.settleRadarSquare(forPageID: Self.town.id)
    pan(model, to: R.overHouston)
    model.pick(Self.town)
    #expect(model.radarSquare(forPageID: Self.town.id) == WeatherRadarSquare.own(Self.town.place, zoom: 0))

    // Not from Now, and not on another page of the panel.
    openings = model.mapOpenings
    pan(model, to: R.overHouston)
    model.section = .now
    model.pickPage(Self.town.id)
    #expect(model.radarSquare(forPageID: Self.town.id) == R.houstonClosest)
    model.section = .map
    model.showInPanel(.list)
    model.pickPage(Self.town.id)
    #expect(model.mapFocus == .list && model.mapOpenings == openings)
  }

  @Test
  func `leaving a place puts the panel back on the list, but not from the radar page`() async {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function))
    // The model holds it weakly.
    let appState = AppState()
    defer { withExtendedLifetime(appState) {} }
    await model.attach(appState: appState)
    model.pick(Self.town)
    #expect(model.selectedPageID == Self.town.id)
    for (focus, after) in [(WeatherMapFocus.states, WeatherMapFocus.list), (.radar, .radar)] {
      model.showPage(Self.town.id)
      model.openMap(focus)
      model.showPage(Self.page)
      #expect(model.mapFocus == after)

      model.showPage(Self.town.id)
      model.openMap(focus)
      model.backToMyLocation()
      #expect(model.selectedPageID == Self.page && model.mapFocus == after)
    }
    // The same page again leaves the panel alone.
    model.openMap(.states)
    model.backToMyLocation()
    #expect(model.mapFocus == .states)
  }

  // MARK: - Refresh

  @Test
  func `refresh asks for the square, folded too, once`() async throws {
    let model = R.model(tiles: [R.picture()])
    let air = Air(model)
    let screen = try #require(model.screen)
    model.openMap(.radar)
    pan(model, to: R.overHouston)
    await model.tapMapRefresh(on: screen)
    #expect(air.sent.map(\.request) == [.radar(latitude: 30, longitude: -95, zoom: 0)])
    #expect(model.radarAsked?.look.square == R.houstonClosest)
    await model.tapMapRefresh(on: screen)
    #expect(air.sent.count == 1)
    #expect(model.blockedPullNotice == L10n.Weather.Weather.Request.pending("WX-AUS"))
  }

  @Test
  func `refresh on the list still asks what the list needs`() async throws {
    let model = R.model(tiles: [R.picture()])
    let probe = watch(model)
    let screen = try #require(model.screen)
    model.openMap()
    await model.tapMapRefresh(on: screen)
    #expect(probe.sent == [screen.mapRefresh.request])
  }

  @Test
  func `refresh with no position says why and sends nothing`() async throws {
    let model = R.model(place: nil)
    let probe = watch(model)
    model.openMap(.radar)
    await model.tapMapRefresh(on: try #require(model.screen))
    #expect(probe.sent.isEmpty)
    #expect(model.blockedPullNotice == L10n.Weather.Weather.Place.choosePrompt)
  }

  // MARK: - The last hour

  /// Five, twenty, thirty-five and fifty minutes old: under an hour, and one short of the five.
  static let hour: [WeatherStoredRadarTile] = [50, 35, 20, 5].map { R.picture(minutesOld: $0) }

  private func loop(_ model: WeatherToolModel) throws -> WeatherRadarLoop {
    try #require(model.screen?.radarPage).loop
  }

  @Test
  func `home, Show, a VoiceOver move, radar off and opening radar put the loop back on the newest`() throws {
    let model = R.model(tiles: Self.hour)
    let resets: [(String, () -> Void)] = [
      ("another size", { model.resizeRadar(by: 1) }),
      ("a VoiceOver move", { model.moveRadar(.east) }),
      ("home, although the square stays", { model.showRadarHome() }),
      ("Show", { model.showRadarLook(WeatherRadarLook(
        square: R.closest, point: R.austin.coordinate, isHome: false)) }),
      ("radar off", { model.tapRadarButton() }),
      ("opening radar on the same square", { model.openMap(.radar) })
    ]
    for (name, reset) in resets {
      model.openMap(.radar)
      let loop = try loop(model)
      model.radarPlayer.toggle(loop: loop)
      #expect(model.radarPlayer.isPlaying && model.radarPlayer.shown == loop.held.last, "\(name)")
      reset()
      #expect(!model.radarPlayer.isPlaying && model.radarPlayer.shown == nil, "\(name)")
    }
  }

  @Test
  func `another place puts the loop back on the newest`() async throws {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function))
    let appState = AppState()
    defer { withExtendedLifetime(appState) {} }
    await model.attach(appState: appState)
    let loop = R.page(R.closest, Self.hour).loop
    model.pick(Self.town)
    for leave in [{ model.showPage(WeatherPage.myLocationID) }, { model.backToMyLocation() }] {
      model.showPage(Self.town.id)
      model.radarPlayer.toggle(loop: loop)
      #expect(model.radarPlayer.isPlaying)
      leave()
      #expect(!model.radarPlayer.isPlaying && model.radarPlayer.shown == nil)
    }
  }

  @Test
  func `another panel page, or leaving the app, only pauses the loop`() throws {
    let model = R.model(tiles: Self.hour)
    let leaves: [() -> Void] = [
      { model.showInPanel(.list) }, { model.openMap(.states) }, { model.scenePhaseChanged(.inactive) }
    ]
    for leave in leaves {
      model.openMap(.radar)
      let loop = try loop(model)
      model.radarPlayer.toggle(loop: loop)
      leave()
      #expect(!model.radarPlayer.isPlaying)
      #expect(model.radarPlayer.position(in: loop) == loop.held.last)
    }
    // Opening the page again keeps the picture.
    model.showInPanel(.list)
    model.tapRadarButton()
    #expect(model.radarPlayer.shown != nil)
  }

  @Test
  func `a gesture keeps the loop's moment, and goes to the newest without it`() throws {
    let east = MeshWXRadarTile(south: 29, west: -98, zoom: 0)
    let model = R.model(
      tiles: Self.hour + [35, 5].flatMap { [R.picture(R.middle, minutesOld: $0), R.picture(east, minutesOld: $0)] })
    model.openMap(.radar)
    let hour = try loop(model)
    let moment = hour.frames[1].takenMinutes
    model.radarPlayer.show(moment, loop: hour)
    // One that leaves the square does not disturb it.
    #expect(pan(model, to: MeshWXCoordinate(latitude: 30.1, longitude: -97.9)) == nil)
    #expect(model.radarPlayer.position(in: try loop(model)) == moment)
    #expect(pan(model, to: MeshWXCoordinate(latitude: 30, longitude: -97)) == east)
    #expect(model.radarPlayer.position(in: try loop(model)) == moment)
    pan(model, to: R.overAustin)
    #expect(zoom(model, to: 50) == R.middle)
    #expect(model.radarPlayer.position(in: try loop(model)) == moment)
    #expect(zoom(model, to: 20) == R.widest)
    #expect(model.radarPlayer.shown == nil && !model.radarPlayer.isPlaying)
  }

  @Test
  func `a square whose own hour is old and not drawn shows the picture that comes, not the old moment`() throws {
    let old = [50, 35].map { R.picture(R.houstonClosest, minutesOld: $0) }
    let wide = R.picture(R.houstonMiddle, minutesOld: 4)
    let model = R.model(tiles: [R.picture(minutesOld: 50), R.picture(minutesOld: 5)] + old + [wide])
    model.openMap(.radar)
    let hour = try loop(model)
    model.radarPlayer.show(try #require(hour.held.last), loop: hour)
    #expect(model.radarPlayer.shown != nil)
    pan(model, to: R.overHouston)
    #expect(model.screen?.radarPage?.reach == .whole)
    model.land(R.build(tiles: old + [wide, R.picture(R.houstonClosest, minutesOld: 1)]), isSelected: true)
    let page = try #require(model.screen?.radarPage)
    #expect(page.reach == .own && page.loop.canPlay)
    #expect(model.radarPlayer.shown == nil)
  }

  @Test
  func `a last hour that is arriving is untouched by moving the map`() async throws {
    let model = R.model(tiles: Self.hour)
    let air = Air(model)
    model.openMap(.radar)
    let request = try loop(model).ask(square: R.closest)
    await model.askRadarLoop(request, square: R.closest)
    let asked = try #require(model.radarLoopAsk)
    #expect(asked.request == request && asked.square == R.closest)
    try await air.settle(.answered)
    #expect(line(model) == .lastHour)
    pan(model, to: R.overHouston)
    #expect(model.radarLoopAsk == asked)
    #expect(line(model) == .elsewherePending(name: "Austin") && line(model)?.canAsk == false)
    pan(model, to: R.overAustin)
    #expect(line(model) == .lastHour)
    #expect(air.sent.map(\.request) == [request])
  }

  @Test
  func `fifteen seconds after its last picture the last hour is over`() async throws {
    let model = R.model(tiles: [R.picture()])
    let air = Air(model)
    model.openMap(.radar)
    let request = try loop(model).ask(square: R.closest)
    await model.askRadarLoop(request, square: R.closest)
    air.now.addTimeInterval(10)
    try await air.settle(.answered)
    let last = R.picture(minutesOld: 27, receivedAt: air.now)
    air.land([R.picture(), last], after: 14)
    #expect(model.screen?.arrivingRadarLoop != nil && line(model) == .lastHour)
    air.land([R.picture(), last], after: 1)
    #expect(model.radarLoopAsk == nil && line(model)?.canAsk == true)
  }

  @Test
  func `the build of a neighboring place does not hold the last hour for longer`() async throws {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function))
    // The model holds it weakly: it goes again, and with it every rebuild.
    await model.attach(appState: AppState())
    model.open(on: R.build(tiles: [R.picture()]))
    let air = Air(model)
    model.openMap(.radar)
    let request = try loop(model).ask(square: R.closest)
    await model.askRadarLoop(request, square: R.closest)
    try await air.settle(.answered)
    // Fourteen and a half of the fifteen seconds of silence have gone by.
    let last = R.picture(minutesOld: 27, receivedAt: air.now.addingTimeInterval(1))
    air.now.addTimeInterval(15.5)
    model.land(R.build(tiles: [R.picture(), last], now: air.now), isSelected: true)
    #expect(model.radarLoopAsk != nil)
    model.land(R.build(place: Self.town.place, pageID: Self.town.id, now: air.now), isSelected: false)
    for _ in 0..<300 where model.radarLoopAsk != nil { try await Task.sleep(for: .milliseconds(10)) }
    #expect(model.radarLoopAsk == nil)
  }

  @Test
  func `one picture on the air stays pending, and the new square cannot be asked for meanwhile`() async throws {
    let model = R.model(tiles: [R.picture()])
    let air = Air(model)
    model.openMap(.radar)
    try await ask(model)
    let old = try #require(air.sent.first?.request)
    zoom(model, to: 50)
    guard case .pending = model.status(for: old) else {
      Issue.record("expected it on the air, got \(model.status(for: old))")
      return
    }
    // Both squares are Austin's, so it is not named.
    #expect(line(model) == .waiting)
    try await ask(model)
    #expect(air.sent.count == 1)
  }

  @Test
  func `a last hour that never went out holds nothing back`() async throws {
    let model = R.model(tiles: Self.hour)
    let probe = watch(model)
    model.openMap(.radar)
    let request = try loop(model).ask(square: R.closest)
    #expect(await !model.send(request))
    await model.askRadarLoop(request, square: R.closest)
    #expect(probe.sent == [request, request])
    #expect(model.radarLoopAsk == nil && model.radarAsked == nil)
    #expect(model.screen?.arrivingRadarLoop == nil)
  }

  @Test
  func `the last hour is held from before it is sent, and refresh waits for it`() async throws {
    let model = R.model(tiles: Self.hour)
    model.openMap(.radar)
    let screen = try #require(model.screen)
    let request = try loop(model).ask(square: R.closest)
    var sent: [WeatherRequest] = []
    var held: WeatherRadarLoopAsk?
    var arriving: WeatherRadarLoopAsk?
    model.sendProbe = {
      sent.append($0)
      guard sent.count == 1 else { return }
      held = model.radarLoopAsk
      arriving = screen.arrivingRadarLoop
      await model.tapMapRefresh(on: screen)
    }
    await model.askRadarLoop(request, square: R.closest)
    #expect(held?.request == request && held?.square == R.closest)
    #expect(arriving == held)
    #expect(sent == [request])
    #expect(model.blockedPullNotice == L10n.Weather.Weather.Request.waiting)
  }

  @Test
  func `a second tap on the last hour while it is being sent does nothing`() async throws {
    let model = R.model(tiles: Self.hour)
    let probe = watch(model)
    model.openMap(.radar)
    let request = try loop(model).ask(square: R.closest)
    model.beginRequest(request)
    await model.askRadarLoop(request, square: R.closest)
    #expect(probe.sent.isEmpty)
    model.endRequest(request)
    await model.askRadarLoop(request, square: R.closest)
    #expect(probe.sent == [request])
  }
}
