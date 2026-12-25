import Foundation
import MC1Services
import MeshWX
import Testing

@testable import MC1

/// The Map's radar page in the model: what it says of the ground on screen, and what a tap sends
/// (docs/MESHWX_UI.md §18).
@Suite("Weather radar page model")
@MainActor
struct WeatherRadarPageModelTests {
  typealias R = WeatherRadarFixture
  typealias F = WeatherFormattingTests
  typealias Hand = WeatherRadarHand

  static let page = WeatherPage.myLocationID
  static let tap = "Tap to ask WX-AUS. The answer can take a minute."
  /// Three, eighteen, thirty-three and forty-eight minutes old: a run of four marks, and one short of the hour.
  static let hour: [WeatherStoredRadarTile] = [48, 33, 18, 3].map { R.picture(minutesOld: $0) }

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
      await model.radarRefreshed()
    }

    /// The page is built again with these pictures, `seconds` later.
    func land(_ tiles: [WeatherStoredRadarTile], after seconds: TimeInterval = 0) async {
      now.addTimeInterval(seconds)
      model.land(R.build(tiles: tiles, now: now), isSelected: true)
      await model.radarRefreshed()
    }
  }

  private func ask(_ model: WeatherToolModel) async throws {
    await model.askRadar(on: try #require(model.screen))
    await model.radarRefreshed()
  }

  private func askHour(_ model: WeatherToolModel) async throws {
    let screen = try #require(model.screen)
    let page = try #require(model.radarPage)
    let tile = try #require(page.hourTile)
    await model.askRadarLoop(on: screen, shown: tile, cost: screen.radarLoopCost(tile, page.hour))
    await model.radarRefreshed()
  }

  /// Everything the panel says of the page: title, time line, button, its line and the full reading.
  private func words(_ model: WeatherToolModel) throws -> [String] {
    let screen = try #require(model.screen)
    let page = try #require(screen.radarPage)
    let player = model.radarPlayer
    let header = WeatherCopy.radarHeader(
      page: page, run: player.run, mark: player.mark, now: screen.now, calendar: F.calendar, locale: F.locale)
    return [
      WeatherCopy.radarTitle(page), header.text, WeatherCopy.radarGetTitle(page.aim.button),
      try #require(screen.radarAskLineText).text, WeatherCopy.radarReading(page, isFull: true) ?? "-"
    ].map(F.plain)
  }

  private static let town = WeatherSavedPlace(label: "Dallas, TX", latitude: 32.7767, longitude: -96.797, chosenAt: F.now)

  private func fresh(_ name: String, tiles: [WeatherStoredRadarTile] = []) -> WeatherToolModel {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(name))
    model.open(on: R.build(tiles: tiles))
    return model
  }

  // MARK: - The owner's two complaints

  @Test
  func `a sharper picture stays drawn after a small pan, and the panel names it`() async throws {
    let sharp = R.picture(minutesOld: 12, wet: [.light, .moderate])
    let wide = R.picture(R.middle, minutesOld: 12)
    let model = R.model(tiles: [sharp, wide])
    let hand = await Hand.open(model)
    let drawn = try #require(model.radarShapes?.key)
    let before = try words(model)
    #expect(before[0] == "Radar near Austin" && hand.page?.picture?.stored == sharp)
    for part in [0.05, 0.2, 0.35] {
      for (east, north) in [(1.0, 0.0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)] {
        let home = hand.home()
        await hand.pan(to: MeshWXCoordinate(
          latitude: home.middle.latitude + north * part * 1.17 * 0.6, longitude: home.middle.longitude + east * part * 1.17))
        #expect(model.radarShapes?.key == drawn, "the map draws what it drew")
        guard sharp.tile.contains(latitude: hand.ground.middle.latitude, longitude: hand.ground.middle.longitude) else { continue }
        #expect(hand.page?.picture?.stored == sharp)
        #expect(try words(model)[1] == before[1])
        if part < 0.25 { #expect(try words(model)[0] == before[0]) }
      }
    }
  }

  @Test
  func `filling the gray after a small zoom out leaves the sharp middle sharp`() async throws {
    let first = R.picture(minutesOld: 12, wet: [.light, .moderate], receivedAt: F.now.addingTimeInterval(-600))
    let model = R.model(tiles: [first])
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.zoom(to: 1.7)
    #expect(hand.page?.aim.button == .here && (hand.page?.grayShare ?? 0) > 0.1)
    try await ask(model)
    guard case let .radar(latitude, longitude, zoom)? = air.sent.last?.request else {
      Issue.record("nothing was asked")
      return
    }
    #expect(zoom == 0)
    let patch = MeshWXRadarTile(south: latitude - 1, west: longitude - 1, zoom: 0)
    #expect(patch != first.tile)
    try await air.settle(.answered)
    await air.land([first, R.picture(patch, minutesOld: 0, receivedAt: air.now)])
    // Where the two overlap the newer is drawn, in cells as small as before.
    #expect(hand.page?.picture?.stored.tile.zoom == 0 && (hand.page?.grayShare ?? 1) < 0.1)
    let shown = hand.ground.points.filter { first.tile.contains(latitude: $0.latitude, longitude: $0.longitude) }
    #expect(!shown.isEmpty && shown.allSatisfy { model.radarMosaic?.picture(at: $0)?.tile.zoom == 0 })
  }

  // MARK: - Opening and leaving

  @Test
  func `opening radar says what is at the place, and draws at once`() async throws {
    let model = R.model(tiles: [R.picture()])
    let hand = await Hand.open(model)
    #expect(model.mapFocus == .radar && model.section == .map && model.radarMosaic != nil)
    #expect(hand.page?.spot?.name == "Austin" && hand.page?.picture?.stored.tile == R.closest)
    #expect(hand.line == .idle && hand.page?.offersWayHome == false)
  }

  @Test
  func `a page with no coordinate has nothing to say, and no trip`() async {
    let model = R.model(place: nil)
    let hand = await Hand.open(model)
    #expect(model.radarPage == nil && model.screen?.radarAskLine == nil && hand.frames <= 1)
    model.showRadarHome()
    #expect(!model.moveRadar(.north) && !model.zoomRadar(by: 2))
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

  @Test
  func `a place without a town is not called This location`() async {
    let gulf = WeatherPlace(
      kind: .current, coordinate: MeshWXCoordinate(latitude: 27, longitude: -92),
      label: L10n.Weather.Weather.Place.thisLocation, uncertaintyKilometres: 0.5, locatedAt: F.now)
    let model = R.model(place: gulf)
    let hand = await Hand.open(model)
    #expect(hand.page != nil && hand.page?.spot == nil)
    #expect(WeatherCopy.radarTitle(hand.page) == "Radar for this area")
  }

  @Test
  func `the towns are searched once for a view that nothing else names`() async throws {
    let model = R.model(tiles: Self.hour)
    var searches = 0
    model.radarPlaces = {
      searches += 1
      return MeshWXTables.shared.places
    }
    let hand = await Hand.open(model)
    #expect(searches == 0, "the place names its own ground")
    await hand.pan(to: R.houston)
    #expect(searches == 1 && hand.page?.spot?.name == "Houston")
    model.tapRadarPlay()
    model.radarPlayer.advance()
    model.land(R.build(tiles: []), isSelected: true)
    await hand.update()
    _ = (model.screen?.radarAskLineText, model.screen?.radarWarning)
    await hand.pan(to: MeshWXCoordinate(latitude: 29.8, longitude: -95.4))
    #expect(searches == 1)
  }

  // MARK: - What it says

  @Test
  func `the whole walk from Austin to Houston and back`() async throws {
    let austin = R.picture(minutesOld: 24, wet: [], receivedAt: F.now.addingTimeInterval(-1200))
    let model = R.model(tiles: [austin])
    let air = Air(model)
    let hand = await Hand.open(model)
    let home = [
      "Radar near Austin", "Picture from 10:56 PM · 24 min old", "Get a newer picture",
      "Dry at Austin. No precipitation in this area.", "Dry at Austin. No precipitation in this area."
    ]
    #expect(try words(model) == home)
    #expect(hand.page?.aim.isFilled == true)

    await hand.pan(to: R.houston)
    #expect(try words(model) == ["Radar near Houston", "Gray means no radar picture yet.", "Get radar here", Self.tap, "-"])
    #expect(hand.page?.aim.isFilled == true && air.sent.isEmpty)

    try await ask(model)
    #expect(try words(model)[3] == "Asking WX-AUS…")
    #expect(hand.line?.isBusy == true && model.screen?.canGetRadar == false)
    try await air.settle(.answered)
    await air.land([austin, R.picture(R.houstonClosest, minutesOld: 20, receivedAt: F.now)])
    let answered = try words(model)
    #expect(answered[0] == "Radar near Houston" && answered[1] == "Picture from 11:00 PM · 20 min old")
    #expect(answered[2] == "Get a newer picture" && answered[3] == "This is the newest picture WX-AUS has.")
    #expect(hand.page?.aim.isFilled == false, "old, but as new as it gets")

    model.showRadarHome()
    await hand.update()
    #expect(try words(model) == home)
    #expect(air.sent.count == 1)
  }

  @Test
  func `no word changes during a drag`() async throws {
    let model = R.model(tiles: [R.picture()])
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    try await ask(model)
    let asking = try words(model)
    #expect(asking[3] == "Asking WX-AUS…")
    hand.drag(over: R.dallas)
    try await air.settle(.notAvailable(.noData))
    await air.land([R.picture(minutesOld: 40)], after: 60)
    #expect(try words(model) == asking)
    await hand.rest()
    #expect(try words(model)[0] == "Radar near Dallas")
    #expect(hand.line == .elsewhereMissing(name: "Houston"))
  }

  @Test
  func `a chain of flicks changes the words once`() async throws {
    let model = R.model()
    let hand = await Hand.open(model)
    // Long enough for the next flick to come first.
    model.radarWordsWait = .milliseconds(200)
    let wordings = model.radarWordings
    for step in 1...4 {
      hand.drag(over: MeshWXCoordinate(latitude: 30, longitude: -97 + Double(step) * 0.4))
      hand.camera.settled()
      model.radarCameToRest(on: hand.ground)
      try await Task.sleep(for: .milliseconds(20))
      #expect(model.isRadarMoving && model.radarWordings == wordings)
    }
    await model.radarRefreshed()
    #expect(model.radarWordings == wordings + 1 && hand.page?.ground == hand.ground)
  }

  @Test
  func `at rest an arrival changes map and words in one update`() async throws {
    let model = R.model()
    let hand = await Hand.open(model)
    let drawn = model.radarShapes?.key
    model.land(R.build(tiles: [R.picture()]), isSelected: true)
    #expect(model.radarShapes?.key == drawn && hand.page?.middle == .gray)
    // Whatever turn it is looked at in, the two go together.
    while model.radarShapes?.key == drawn {
      #expect(hand.page?.middle == .gray)
      await Task.yield()
    }
    #expect(hand.page?.picture?.stored.tile == R.closest)
  }

  @Test
  func `during a drag an arrival changes the map at once and the words after the rest`() async throws {
    let model = R.model()
    let hand = await Hand.open(model)
    let drawn = model.radarShapes?.key
    hand.drag(over: MeshWXCoordinate(latitude: 30.2, longitude: -97.8))
    model.land(R.build(tiles: [R.picture()]), isSelected: true)
    await model.radarRefreshed()
    #expect(model.radarShapes?.key != drawn && hand.page?.middle == .gray)
    #expect(try words(model)[1] == "Gray means no radar picture yet.")
    await hand.rest()
    #expect(hand.page?.picture != nil)
  }

  @Test
  func `no arrival is lost and nothing older comes after something newer`() async throws {
    let model = R.model()
    let hand = await Hand.open(model)
    var tiles: [WeatherStoredRadarTile] = []
    for minute in (1...20).reversed() {
      tiles.append(R.picture(minutesOld: UInt32(minute)))
      model.land(R.build(tiles: tiles), isSelected: true)
      if minute.isMultiple(of: 3) { await Task.yield() }
    }
    await model.radarRefreshed()
    #expect(hand.page?.picture?.age.minutes == 1)
    #expect(model.radarMosaic?.key == WeatherRadarMosaic.key(tiles: tiles, now: F.now))
  }

  @Test
  func `a pan does not make the mosaic again`() async {
    let model = R.model(tiles: Self.hour)
    let hand = await Hand.open(model)
    let shape = model.radarShapes?.shape
    await hand.pan(to: R.houston)
    await hand.zoom(to: 4)
    model.land(R.build(tiles: Self.hour, now: F.now.addingTimeInterval(30)), isSelected: true)
    await hand.update()
    #expect(shape != nil && model.radarShapes?.shape === shape)
  }

  @Test
  func `during a drag Play's time goes with the map`() async throws {
    let model = R.model(tiles: Self.hour)
    let hand = await Hand.open(model)
    model.tapRadarPlay()
    model.radarPlayer.advance()
    let first = try words(model)
    #expect(first[1] == "10:32 PM · 1 of 4" && first[3] == "Radar, last hour")
    let run = model.radarPlayer.run
    hand.drag(over: MeshWXCoordinate(latitude: 30.4, longitude: -97.5))
    model.radarPlayer.advance()
    let second = try words(model)
    #expect(second[1] == "10:47 PM · 2 of 4" && second[0] == first[0] && Array(second[2...]) == Array(first[2...]))
    await hand.rest()
    #expect(model.radarPlayer.run == run && model.radarPlayer.isPlaying && model.radarPlayer.mark == 1)
  }

  @Test
  func `a coarser picture of somebody else's over the middle is said, and an own one is not`() async throws {
    let sharp = R.picture(minutesOld: 25)
    for isOwn in [false, true] {
      let model = R.model(tiles: [sharp])
      let air = Air(model)
      let hand = await Hand.open(model)
      if isOwn {
        await hand.zoom(to: 5)
        try await ask(model)
        #expect(air.sent.last.map { if case .radar(_, _, 2) = $0.request { true } else { false } } == true)
        try await air.settle(.answered)
        model.showRadarHome()
        await hand.update()
      }
      await air.land([sharp, R.picture(R.widest, minutesOld: 1, receivedAt: air.now)], after: 1)
      #expect(hand.page?.picture?.stored.tile == R.widest)
      #expect((hand.line == .wider) == !isOwn, "\(String(describing: hand.line))")
      await air.land([sharp, R.picture(R.widest, minutesOld: 1, receivedAt: F.now)], after: 301)
      #expect(hand.line != .wider)
    }
  }

  @Test
  func `a wider picture is news only over the ground it took`() async throws {
    let sharp = R.picture(minutesOld: 25)
    let model = R.model(tiles: [sharp])
    let air = Air(model)
    let hand = await Hand.open(model)
    // Over Dallas there is a coarse picture too, of 20 minutes ago.
    let other = R.picture(MeshWXRadarTile(south: 32, west: -100, zoom: 2), minutesOld: 20)
    let wide = R.picture(R.middle, minutesOld: 1, receivedAt: air.now)
    await air.land([sharp, other, wide])
    #expect(hand.line == .wider)
    await hand.pan(to: MeshWXCoordinate(latitude: 34, longitude: -96.797))
    #expect(hand.page?.picture?.stored == other && hand.page?.aim.isMiddleCoarse == true)
    #expect(hand.line != .wider)
    // Closed and opened again, nothing has just changed.
    model.showRadarHome()
    await hand.update()
    #expect(hand.line == .wider)
    await hand.close()
    await hand.tapRadar()
    #expect(hand.line != .wider)
  }

  @Test
  func `between an answer and its picture no word changes, and a tap sends nothing`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    try await ask(model)
    let asking = try words(model)
    try await air.settle(.answered)
    #expect(try words(model) == asking && asking[3] == "Asking WX-AUS…")
    #expect(hand.line?.isBusy == true && model.screen?.canGetRadar == false && model.screen?.isMapRefreshBusy == true)
    try await ask(model)
    #expect(air.sent.count == 1)
    model.land(R.build(tiles: [R.picture(minutesOld: 1, receivedAt: air.now)]), isSelected: true)
    // Whatever turn it is looked at in: one change, from asking to the picture.
    while hand.page?.picture == nil {
      #expect(try words(model) == asking)
      await Task.yield()
    }
    #expect(try words(model)[2] == "Up to date" && hand.line == .idle && model.screen?.isMapRefreshBusy == false)
  }

  @Test
  func `an answer whose picture never comes is told as an answer after a while`() async throws {
    let model = R.model()
    model.radarPictureWait = .milliseconds(50)
    let air = Air(model)
    let hand = await Hand.open(model)
    try await ask(model)
    try await air.settle(.answered)
    try await waitUntil("the wait is over") { hand.line == .own(.settled(.answered, at: F.now)) }
    #expect(model.screen?.canGetRadar == true)
  }

  @Test
  func `an answer with the picture that is held says that nothing new came`() async throws {
    let held = R.picture(minutesOld: 20, receivedAt: F.now.addingTimeInterval(-900))
    let older = R.picture(minutesOld: 35)
    for brings in [[held], [held, older]] {
      let model = R.model(tiles: [held])
      let air = Air(model)
      let hand = await Hand.open(model)
      try await ask(model)
      let request = try #require(air.sent.last?.request)
      func states(_ tiles: [WeatherStoredRadarTile]) -> [UInt16: WeatherBotState] {
        var state = WeatherBotState(botID: R.botID)
        state.radarTiles = tiles
        return [R.botID: state]
      }
      // As `send` keeps it, with a service to read it from.
      let before = try #require(WeatherToolModel.fingerprint(request, sourceBotID: R.botID, states: states([held])))
      model.recordFingerprint(.init(token: UUID(), value: before.value, kind: before.kind), for: request)
      var again = held
      again.receivedAt = air.now
      try await air.settle(.answered, states: states(brings))
      await air.land(brings.count == 1 ? [again] : brings)
      if brings.count == 1 {
        #expect(try words(model)[3].hasSuffix("nothing new") && hand.line == .own(.settled(.answered, at: F.now)))
        #expect(air.spoken.count == 1 && air.spoken[0].hasSuffix("nothing new"))
      } else {
        #expect(hand.line == .behind, "an older one came")
      }
    }
    let nothing = WeatherToolModel.fingerprint(WeatherRadarCard.ask(square: R.closest), sourceBotID: R.botID, states: [:])
    #expect(nothing == nil, "the first picture is always news")
  }

  @Test
  func `a picture held stays on the map when a place with an older page is picked`() async throws {
    let model = fresh(#function)
    let hand = await Hand.open(model)
    let picture = R.picture(minutesOld: 1)
    model.land(R.build(place: Self.town.place, pageID: Self.town.id, now: F.now.addingTimeInterval(-10)), isSelected: false)
    model.land(R.build(tiles: [picture]), isSelected: true)
    await hand.update()
    #expect(model.radarMosaic?.picture(at: R.austin.coordinate) == picture)
    let drawn = model.radarShapes?.key
    model.pick(Self.town)
    await hand.update()
    #expect(hand.page?.spot?.name == "Dallas" && model.radarShapes?.key == drawn)
    // Nor does a neighbor's build that was asked for earlier and lands late take it off.
    model.land(R.build(place: Self.town.place, pageID: Self.town.id, now: F.now.addingTimeInterval(-5)), isSelected: false)
    model.refreshRadar()
    await hand.update()
    #expect(model.radarShapes?.key == drawn && model.heldRadar == [picture])
  }

  @Test
  func `during a run VoiceOver hears the time of the mark, not of the newest picture, and no answer`() async throws {
    let model = R.model(tiles: Self.hour)
    let air = Air(model)
    let hand = await Hand.open(model)
    let screen = try #require(model.screen)
    #expect(screen.radarSpoken(namesButton: true).contains("precipitation"))
    await hand.zoom(to: 1.7)
    try await ask(model)
    model.tapRadarPlay()
    model.radarPlayer.advance()
    let spoken = F.plain(screen.radarSpoken(namesButton: true))
    #expect(spoken.contains("10:32 PM, 1 of 4") && !spoken.contains("recipitation") && !spoken.contains("Picture from"))
    let asked = try #require(model.radarAsked)
    try await air.settle(.answered)
    await air.land(Self.hour + [R.picture(asked.tile, minutesOld: 1, receivedAt: air.now)])
    #expect(air.spoken.isEmpty)
  }

  @Test
  func `in the side layout line 2 does not repeat the reading`() async throws {
    let model = R.model(tiles: [R.picture(wet: [])])
    let hand = await Hand.open(model)
    #expect(try words(model)[3] == "Dry at Austin. No precipitation in this area.")
    model.areRadarDetailsShown = true
    #expect(try words(model)[3] == "Pictures are made about every 15 minutes.")
    await hand.pan(to: R.houston)
    #expect(try words(model)[3] == Self.tap)
  }

  @Test
  func `the details have their rows in one order, and at least the key and the note`() async throws {
    typealias Row = WeatherRadarDetails.Row
    func rows(_ tiles: [WeatherStoredRadarTile], alert: WeatherAlertItem? = nil) async throws -> [Row] {
      let model = R.model(tiles: tiles, alert: alert)
      let hand = await Hand.open(model)
      return WeatherRadarDetails.rows(try #require(hand.page), hasWarning: model.screen?.radarWarning != nil)
    }
    let tornado = try R.alert("TO.W")
    #expect(try await rows([]) == [.key, .notes])
    #expect(try await rows([], alert: tornado) == [.warning, .key, .notes])
    #expect(try await rows([R.picture()]) == [.lastHour, .reading, .key, .notes])
    #expect(try await rows(Self.hour, alert: tornado) == [.warning, .strip, .lastHour, .reading, .key, .notes])
    #expect(try await rows(Self.hour + [R.picture(minutesOld: 59)]) == [.strip, .reading, .key, .notes])
  }

  @Test
  func `the slot is Play, else the way to the last hour, else empty`() async throws {
    func slot(_ page: WeatherRadarPage?) -> [Bool] {
      [WeatherRadarPlayButton.isOffered(on: page, isRunning: false), WeatherRadarLastHourButton.isOffered(on: page)]
    }
    #expect(slot(nil) == [false, false] && slot(R.page([])) == [false, false])
    #expect(slot(R.page([R.picture()])) == [false, true] && slot(R.page(Self.hour)) == [true, false])
  }

  // MARK: - The tap

  @Test
  func `the tap asks for the map as it is at the tap`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    // The words are still about Austin.
    hand.drag(over: R.houston)
    try await ask(model)
    #expect(air.sent.map(\.request) == [.radar(latitude: 30, longitude: -95, zoom: 0)])
    #expect(model.radarAsked?.tile == R.houstonClosest && model.radarAsked?.spot == hand.ground.spot)
    #expect(model.radarAsked?.name == nil, "Austin is the title, but not on screen any more")
    // The tap's own result shows at once, the rest waits.
    #expect(try words(model)[0] == "Radar near Austin" && words(model)[3] == "Asking WX-AUS…")
    #expect(hand.line?.isBusy == true && model.screen?.canGetRadar == false)
    await hand.rest()
    #expect(try words(model)[0] == "Radar near Houston" && words(model)[3] == "Asking WX-AUS…")
    // Over ground of the title's town the name goes with it.
    let near = R.model()
    let other = Air(near)
    let small = await Hand.open(near)
    small.drag(over: MeshWXCoordinate(latitude: 30.4, longitude: -97.6))
    try await ask(near)
    #expect(near.radarAsked?.name == "Austin" && other.sent.count == 1)
  }

  @Test
  func `after a rest the line changes with the rest of the words, and never by itself before them`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    try await ask(model)
    hand.drag(over: R.houston)
    try await air.settle(.notAvailable(.noData))
    hand.camera.settled()
    model.radarCameToRest(on: hand.ground)
    // Whatever turn it is looked at in.
    while hand.page?.spot?.name == "Austin" {
      #expect(try words(model)[3] == "Asking WX-AUS…")
      await Task.yield()
    }
    #expect(try words(model)[3] == "No radar came for Austin")
  }

  @Test
  func `VoiceOver hears of an answer once: what the picture shows, or why it is not news`() async throws {
    let cases: [(UInt32, String)] = [
      (1, "Picture from 11:19 PM, 1 minute old. Dry at Austin. No precipitation in this area."),
      (20, "This is the newest picture WX-AUS has.")
    ]
    for (minutes, text) in cases {
      let model = R.model()
      let air = Air(model)
      _ = await Hand.open(model)
      try await ask(model)
      try await air.settle(.answered)
      #expect(air.spoken.isEmpty, "the page has no picture to tell of yet")
      let tiles = [R.picture(minutesOld: minutes, wet: [], receivedAt: air.now)]
      await air.land(tiles)
      #expect(air.spoken == [text])
      await air.land(tiles, after: 5)
      #expect(air.spoken.count == 1)
    }
  }

  @Test
  func `a tap during a trip asks for the destination`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    model.showRadarHome()
    let trip = try #require(model.mapTrip)
    let destination = try #require(model.destination(of: trip))
    model.radarSetsOut(for: .flat(destination.spot(in: R.view), size: R.view))
    // The map is still over Houston.
    #expect(hand.ground.middle.longitude > -96)
    await model.radarRefreshed()
    try await ask(model)
    #expect(air.sent.map(\.request) == [WeatherRadarCard.ask(square: R.closest)])
  }

  @Test
  func `up to date and zoom in send nothing, also during a drag to gray ground`() async throws {
    for (tiles, width, button) in [([R.picture(minutesOld: 3)], 0.9, WeatherRadarAim.Button.upToDate), ([], 12.0, .zoomIn)] {
      let model = R.model(tiles: tiles)
      let probe = watch(model)
      let hand = await Hand.open(model)
      await hand.zoom(to: width)
      #expect(hand.page?.aim.button == button && model.screen?.canGetRadar == false)
      #expect(model.screen?.isMapRefreshEnabled == false)
      try await ask(model)
      hand.drag(over: R.houston, width: 1)
      try await ask(model)
      await model.tapMapRefresh(on: try #require(model.screen))
      #expect(probe.sent.isEmpty)
      await hand.rest()
      #expect(hand.page?.aim.button == .here && model.screen?.canGetRadar == true)
    }
  }

  @Test
  func `refresh asks for what Get asks for, is spoken with the cost, and says why when it cannot`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    let screen = try #require(model.screen)
    #expect(hand.page.map { WeatherCopy.radarGetSpoken($0.aim) } == "Get radar here, 1 packet")
    await model.tapMapRefresh(on: screen)
    await hand.update()
    #expect(air.sent.map(\.request) == [.radar(latitude: 30, longitude: -95, zoom: 0)])
    #expect(!screen.isMapRefreshEnabled && screen.isMapRefreshBusy)
    await model.tapMapRefresh(on: screen)
    #expect(air.sent.count == 1 && model.blockedPullNotice == L10n.Weather.Weather.Request.pending("WX-AUS"))

    let offline = R.model(isRadioConnected: false)
    let probe = watch(offline)
    _ = await Hand.open(offline)
    #expect(offline.screen?.canGetRadar == false && offline.screen?.isMapRefreshEnabled == true)
    await offline.tapMapRefresh(on: try #require(offline.screen))
    #expect(probe.sent.isEmpty && offline.blockedPullNotice?.hasPrefix("Connect your radio") == true)
  }

  @Test
  func `refresh on the list still asks what the list needs, and with no position says why`() async throws {
    let model = R.model(tiles: [R.picture()])
    let probe = watch(model)
    let screen = try #require(model.screen)
    model.openMap()
    await model.tapMapRefresh(on: screen)
    #expect(probe.sent == [screen.mapRefresh.request])

    let nowhere = R.model(place: nil)
    let none = watch(nowhere)
    _ = await Hand.open(nowhere)
    await nowhere.tapMapRefresh(on: try #require(nowhere.screen))
    #expect(none.sent.isEmpty && nowhere.blockedPullNotice == L10n.Weather.Weather.Place.choosePrompt)
  }

  @Test
  func `opening, closing, panning, Play, the strip, Show, home, every VoiceOver move and another place send nothing`() async throws {
    let model = fresh(#function, tiles: Self.hour)
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    try await ask(model)
    try await air.settle(.answered)
    #expect(air.sent.count == 1)
    let probe = watch(model)
    model.showRadarHome()
    await hand.update()
    for direction in WeatherRadarGround.Direction.allCases {
      #expect(model.moveRadar(direction))
      await hand.update()
    }
    #expect(model.zoomRadar(by: 2) && model.zoomRadar(by: 0.5))
    await hand.update()
    model.showAskedRadar()
    await hand.update()
    model.showRadarHome()
    await hand.update()
    model.tapRadarPlay()
    model.radarPlayer.advance()
    model.radarPlayer.show(2, of: hand.page?.run)
    model.toggleRadarDetails()
    await hand.zoom(to: 20)
    await hand.close()
    await hand.tapRadar()
    model.pick(Self.town)
    model.land(R.build(place: Self.town.place, pageID: Self.town.id), isSelected: true)
    await hand.update()
    model.showPage(Self.page)
    await hand.update()
    #expect(probe.sent.isEmpty && air.sent.count == 1)
  }

  @Test
  func `the VoiceOver moves are half the view and twice the scale, and stop at the ends`() async throws {
    let model = R.model()
    let hand = await Hand.open(model)
    let home = hand.ground
    #expect(model.moveRadar(.east))
    await hand.update()
    #expect(abs(hand.ground.middle.longitude - home.middle.longitude - home.width / 2) < 1e-6)
    #expect(hand.page?.ground == hand.ground)
    #expect(model.zoomRadar(by: 0.5))
    await hand.update()
    #expect(abs(hand.ground.width / home.width - 2) < 1e-6 && !hand.camera.isHeld)
    await hand.zoom(to: 40)
    #expect(!model.zoomRadar(by: 0.5))
    await hand.zoom(to: 0.08)
    #expect(!model.zoomRadar(by: 2))
    await hand.zoom(to: 2)
    await hand.pan(to: MeshWXCoordinate(latitude: 84.99, longitude: 0))
    #expect(!model.moveRadar(.north) && model.moveRadar(.south))
  }

  @Test
  func `the page of a place not built yet has nothing to tap`() async throws {
    let model = fresh(#function, tiles: [R.picture()])
    let hand = await Hand.open(model)
    let drawn = model.radarShapes?.key
    model.pick(Self.town)
    await hand.update()
    let waiting = try #require(model.waitingRadarScreen)
    #expect(waiting.pageID == Self.town.id && waiting.radarPage == nil)
    #expect(!waiting.canGetRadar && !waiting.isMapRefreshEnabled)
    #expect(model.radarShapes?.key == drawn && drawn != nil, "the pictures are on the map all the same")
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
        let hand = await Hand.open(model)
        await hand.pan(to: R.houston)
        try await ask(model)
        hand.drag(over: R.dallas)
        try await air.settle(outcome)
        if returns {
          hand.drag(over: R.houston)
          if case .answered = outcome { await air.land([R.picture(R.houstonClosest, minutesOld: 1, receivedAt: air.now)]) }
          await hand.rest()
          #expect(hand.line == (outcome == .answered ? .idle : .own(.settled(outcome, at: F.now))))
          await hand.pan(to: R.dallas)
          #expect(hand.line == .gray)
        } else {
          await hand.rest()
          #expect(hand.line == notice)
        }
      }
    }
  }

  @Test
  func `an answer for ground on screen raises no notice after a pan`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    try await ask(model)
    // A small move while waiting changes nothing.
    await hand.pan(to: MeshWXCoordinate(latitude: 30.4, longitude: -97.4))
    #expect(hand.line?.isBusy == true)
    try await air.settle(.answered)
    await air.land([R.picture(minutesOld: 1, receivedAt: air.now)])
    #expect(hand.line == .idle)
    await hand.pan(to: R.dallas)
    #expect(hand.line == .gray)
  }

  @Test
  func `an answer for ground the person left moves nothing, and offers Show`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    let asked = hand.ground.spot
    try await ask(model)
    await hand.pan(to: R.austin.coordinate)
    #expect(hand.line == .elsewherePending(name: "Houston") && hand.line?.canAsk == false)
    let frames = hand.frames
    air.now.addTimeInterval(20)
    try await air.settle(.answered)
    await air.land([R.picture(R.houstonClosest, minutesOld: 1, now: air.now)])
    #expect(hand.frames == frames)
    #expect(hand.line == .elsewhereArrived(name: "Houston"))
    #expect(hand.line?.offersShow == true && hand.line?.canAsk == true)
    #expect(air.spoken == ["Radar near Houston arrived"])
    model.showAskedRadar()
    await hand.update()
    #expect(hand.ground.spot == asked && hand.page?.picture != nil && hand.page?.spot?.name == "Houston")
    await hand.pan(to: R.austin.coordinate)
    #expect(hand.line == .gray, "the notice has ended")

    // The same for a refusal.
    await hand.pan(to: R.dallas)
    try await ask(model)
    await hand.pan(to: R.austin.coordinate)
    try await air.settle(.notAvailable(.noData))
    #expect(hand.line == .elsewhereMissing(name: "Dallas") && air.spoken.last == "No radar came for Dallas")
    model.showAskedRadar()
    await hand.update()
    #expect(hand.line == .own(.settled(.notAvailable(.noData), at: air.now)))
    #expect(air.sent.count == 2)
  }

  @Test
  func `Show brings back the map as it was at the tap, and home for an ask from Now`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    await hand.zoom(to: 2.4)
    let asked = hand.ground.spot
    try await ask(model)
    await hand.zoom(to: 1)
    await hand.pan(to: R.dallas)
    try await air.settle(.answered)
    model.showAskedRadar()
    await hand.update()
    #expect(hand.ground.spot == asked)

    await hand.close()
    model.section = .now
    await model.askRadarOnNow(WeatherRadarCard.ask(square: R.closest), square: R.closest, name: "Austin", home: R.austin.coordinate)
    model.section = .map
    await hand.pan(to: R.dallas)
    await hand.tapRadar()
    #expect(hand.line == .elsewherePending(name: "Austin"))
    air.now.addTimeInterval(5)
    try await air.settle(.notAvailable(.noData))
    #expect(hand.line == .elsewhereMissing(name: "Austin"))
    model.showAskedRadar()
    await hand.update()
    #expect(hand.ground.spot == hand.home())
  }

  @Test
  func `Show for an ask from Now goes to the place it was made for, whatever place is in front`() async throws {
    let model = fresh(#function)
    let air = Air(model)
    await model.askRadarOnNow(
      WeatherRadarCard.ask(square: R.closest), square: R.closest, name: "Austin", home: R.austin.coordinate)
    model.pick(Self.town)
    model.land(R.build(place: Self.town.place, pageID: Self.town.id), isSelected: true)
    let hand = await Hand.open(model)
    #expect(hand.ground.spot == hand.home(Self.town.place))
    try await air.settle(.answered)
    #expect(hand.line == .elsewhereArrived(name: "Austin"))
    model.showAskedRadar()
    await hand.update()
    #expect(hand.ground.spot == hand.home() && hand.page?.spot?.name == "Austin")
  }

  @Test
  func `an ask from Now is said on Now in its own words, also with the radar page left open on the Map`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    model.section = .now
    await model.askRadarOnNow(
      WeatherRadarCard.ask(square: R.closest), square: R.closest, name: "Austin", home: R.austin.coordinate)
    try await air.settle(.notAvailable(.rateLimited))
    #expect(air.spoken == ["WX-AUS sent this picture a few minutes ago and has nothing newer yet."])
  }

  @Test
  func `an ask from Now is said on the Map: on the air, refused and without an answer`() async throws {
    for outcome in [WeatherRequestOutcome.notAvailable(.rateLimited), .timedOut(botWasHeard: false)] {
      let model = R.model()
      let air = Air(model)
      await model.askRadarOnNow(WeatherRadarCard.ask(square: R.closest), square: R.closest, name: "Austin", home: R.austin.coordinate)
      let hand = await Hand.open(model)
      #expect(hand.line?.isBusy == true)
      try await air.settle(outcome)
      #expect(hand.line == .own(.settled(outcome, at: F.now)))
    }
  }

  @Test
  func `a patch refused to Now is left out on the Map`() async throws {
    let model = R.model(tiles: [R.picture(R.middle, minutesOld: 3)])
    let air = Air(model)
    await model.askRadarOnNow(WeatherRadarCard.ask(square: R.closest), square: R.closest, name: "Austin", home: R.austin.coordinate)
    try await air.settle(.notAvailable(.noData))
    let hand = await Hand.open(model)
    #expect(hand.page?.aim.button == .upToDate, "a sharper one would be offered otherwise")
    let other = await Hand.open(R.model(tiles: [R.picture(R.middle, minutesOld: 3)]))
    #expect(other.page?.aim.button == .sharper && other.page?.aim.tile == R.closest)
  }

  @Test
  func `Now's radar card, button and request are as before`() async throws {
    let model = R.model(tiles: [R.picture()])
    let air = Air(model)
    let screen = try #require(model.screen)
    let request = WeatherRadarCard.ask(square: R.closest)
    #expect(screen.radar.picture?.stored == R.picture())
    await model.askRadarOnNow(request, square: R.closest, name: "Austin", home: R.austin.coordinate)
    #expect(air.sent.map(\.request) == [request] && model.mapFocus == .list && model.mapTrip == nil)
    #expect(model.statusText(for: request) == "Asking WX-AUS…")
    try await air.settle(.notAvailable(.rateLimited))
    // On Now nobody is told of a picture that did not arrive on the Map.
    #expect(air.spoken == ["WX-AUS sent this picture a few minutes ago and has nothing newer yet."])
    #expect(model.radarMosaic == nil, "nothing of the Map is made for it")
  }

  @Test
  func `a refusal leaves the button plain, and says whether a picture was missed`() async throws {
    for holds in [false, true] {
      let held = R.picture(minutesOld: 24, receivedAt: F.now.addingTimeInterval(-1200))
      let model = R.model(tiles: holds ? [held] : [])
      let air = Air(model)
      let hand = await Hand.open(model)
      #expect(hand.page?.aim.isFilled == true)
      try await ask(model)
      try await air.settle(.notAvailable(.rateLimited))
      let text = holds
        ? "WX-AUS sent this picture a few minutes ago and has nothing newer yet."
        : "WX-AUS sent this recently, but it did not arrive here. Try again in 5 minutes."
      #expect(try words(model)[3] == text && air.spoken.last == text)
      #expect(hand.page?.aim.isFilled == false && model.screen?.canGetRadar == true)
    }
    // No answer at all is worth another tap.
    let other = R.model()
    let silence = Air(other)
    let hand = await Hand.open(other)
    try await ask(other)
    try await silence.settle(.timedOut(botWasHeard: false))
    #expect(hand.page?.aim.isFilled == true)
  }

  @Test
  func `a picture that comes after a time-out or a refusal is an answer`() async throws {
    let bad: [WeatherRequestOutcome] = [.timedOut(botWasHeard: false), .notAvailable(.rateLimited)]
    for outcome in bad {
      for isElsewhere in [false, true] {
        let model = R.model()
        let air = Air(model)
        let hand = await Hand.open(model)
        await hand.pan(to: R.houston)
        try await ask(model)
        if isElsewhere {
          model.showRadarHome()
          await hand.update()
        }
        air.now.addTimeInterval(20)
        try await air.settle(outcome)
        #expect(hand.line == (isElsewhere ? .elsewhereMissing(name: "Houston") : .own(.settled(outcome, at: air.now))))
        // One held from before the ask is no answer to it.
        let old = R.picture(R.houstonClosest, minutesOld: 40, receivedAt: F.now.addingTimeInterval(-60))
        await air.land([old])
        #expect(hand.line?.offersShow == isElsewhere && hand.line != .elsewhereArrived(name: "Houston"))

        let arrivedAt = F.now.addingTimeInterval(35)
        let late = R.picture(R.houstonClosest, minutesOld: 1, receivedAt: arrivedAt)
        await air.land([old, late], after: 20)
        #expect(hand.line == (isElsewhere ? .elsewhereArrived(name: "Houston") : .idle))
        #expect(air.spoken.count == 2)
        #expect(air.spoken.last == (isElsewhere
          ? "Radar near Houston arrived" : "Picture from 11:19 PM, 1 minute old. No precipitation in this area."))
        #expect(air.sent.count == 1 && model.radarAnswers.map(\.at) == [arrivedAt])
        // Once.
        await air.land([old, late], after: 5)
        #expect(air.spoken.count == 2)
      }
    }
  }

  @Test
  func `a late picture is an answer also when other ground has been asked for since`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    try await ask(model)
    let first = try #require(air.sent.first?.request)
    air.now.addTimeInterval(20)
    try await air.settle(.timedOut(botWasHeard: false))
    await hand.pan(to: R.dallas)
    try await ask(model)
    try await air.settle(.answered)
    let spoken = air.spoken.count
    air.now.addTimeInterval(10)
    let arrivedAt = air.now
    await air.land([R.picture(R.houstonClosest, minutesOld: 1, receivedAt: arrivedAt)])
    #expect(air.spoken.count == spoken, "only the last ask is announced")
    await hand.pan(to: R.houston)
    #expect(model.status(for: first) == .settled(.answered, at: arrivedAt))
    // The picture is there to see, so the line says what it shows and not that an answer came.
    #expect(hand.line == .idle)
  }

  @Test
  func `back on ground asked for before the last ask, its own outcome is said`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    try await ask(model)
    air.now.addTimeInterval(5)
    let houston = R.picture(R.houstonClosest, minutesOld: 20, now: air.now)
    await air.land([houston])
    try await air.settle(.answered)
    #expect(hand.line == .newest)
    await hand.pan(to: R.dallas)
    air.now.addTimeInterval(10)
    try await ask(model)
    try await air.settle(.notAvailable(.noData))
    await hand.pan(to: R.houston)
    #expect(model.radarAsked?.tile != R.houstonClosest && hand.line == .newest)
  }

  @Test
  func `what was read under the button is no notice elsewhere, and coming by while it is on the air ends nothing`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    try await ask(model)
    await hand.pan(to: R.dallas)
    await hand.pan(to: R.houston)
    await hand.pan(to: R.dallas)
    try await air.settle(.answered)
    await air.land([R.picture(R.houstonClosest, minutesOld: 1, receivedAt: air.now)])
    #expect(hand.line == .elsewhereArrived(name: "Houston"))
    await hand.pan(to: R.houston)
    await hand.pan(to: R.dallas)
    #expect(hand.line == .gray)
  }

  @Test
  func `an answer left before its picture was on the map is still told elsewhere`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    try await ask(model)
    try await air.settle(.answered)
    hand.drag(over: R.houston)
    await air.land([R.picture(minutesOld: 1, receivedAt: air.now)])
    await hand.rest()
    #expect(hand.line == .elsewhereArrived(name: "Austin"))
  }

  @Test
  func `a new ask and five minutes each end the notice`() async throws {
    for isAsked in [true, false] {
      let model = R.model()
      let air = Air(model)
      let hand = await Hand.open(model)
      await hand.pan(to: R.houston)
      try await ask(model)
      await hand.pan(to: R.dallas)
      try await air.settle(.answered)
      #expect(hand.line == .elsewhereArrived(name: "Houston"))
      if isAsked {
        try await ask(model)
        #expect(hand.line?.isBusy == true)
      } else {
        await air.land([], after: 299)
        #expect(hand.line == .elsewhereArrived(name: "Houston"))
        await air.land([], after: 1)
        #expect(hand.line == .gray)
      }
    }
  }

  @Test
  func `a second tap within five seconds of a refusal keeps its reason and the plain button`() async throws {
    let refused = WeatherRequestOutcome.notAvailable(.noData)
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    try await ask(model)
    air.now.addTimeInterval(3)
    try await air.settle(refused)
    air.refusal = .rateLimited(retryAfter: 1)
    try await ask(model)
    #expect(hand.line == .tooSoon && hand.page?.aim.isFilled == false)
    // Another send takes the hint away.
    model.beginRequest(.metar(station: "KAUS"))
    model.endRequest(.metar(station: "KAUS"))
    #expect(hand.line == .own(.settled(refused, at: air.now)))
  }

  @Test
  func `a tap within five seconds keeps the earlier notice`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    try await ask(model)
    await hand.pan(to: R.dallas)
    try await air.settle(.answered)
    let asked = model.radarAsked
    air.refusal = .rateLimited(retryAfter: 3)
    try await ask(model)
    #expect(hand.line == .tooSoon && hand.line?.canAsk == true)
    #expect(model.radarAsked == asked)
  }

  @Test
  func `two taps in one turn keep the first ask`() async throws {
    let model = R.model()
    let air = Air(model)
    let hand = await Hand.open(model)
    let screen = try #require(model.screen)
    async let first: Void = model.askRadar(on: screen)
    async let second: Void = model.askRadar(on: screen)
    _ = await (first, second)
    #expect(air.sent.count == 1 && model.radarAsked?.request == air.sent.first?.request)
    #expect(hand.line?.isBusy == true)
  }

  @Test
  func `an ask that never went out is not remembered, and one the radio would not send is`() async throws {
    let model = R.model()
    let hand = await Hand.open(model)
    try await ask(model)
    #expect(model.radarAsked == nil && hand.line == .gray)

    let air = Air(model)
    air.refusal = .transport("no route")
    try await ask(model)
    #expect(hand.line == .own(.settled(.failed("no route"), at: F.now)))
    await hand.pan(to: R.houston)
    #expect(hand.line == .gray, "it was read where it was asked")
  }

  @Test
  func `one picture on the air holds back the next`() async throws {
    let model = R.model(tiles: [R.picture(minutesOld: 20)])
    let air = Air(model)
    let hand = await Hand.open(model)
    try await ask(model)
    await hand.pan(to: R.houston)
    #expect(hand.line == .elsewherePending(name: "Austin"))
    try await ask(model)
    #expect(air.sent.count == 1)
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

  private func withSecondRadio(_ name: String) async -> WeatherToolModel {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(name))
    // The model holds it weakly: it goes again, and with it every rebuild.
    await model.attach(appState: AppState())
    var build = R.build()
    build.snapshot.coverage = WeatherCoverage(stations: [], stated: [Self.second.id: Self.second.stated])
    model.open(on: build)
    return model
  }

  @Test
  func `the second weather radio is asked for the patch tapped, and VoiceOver hears no verdict in between`() async throws {
    let model = await withSecondRadio(#function)
    let air = Air(model)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    try await ask(model)
    let request = try #require(air.sent.first?.request)
    await hand.pan(to: R.dallas)

    air.now.addTimeInterval(20)
    try await air.settle(.timedOut(botWasHeard: false), states: [Self.second.id: Self.second.state])
    #expect(hand.line == .elsewherePending(name: "Houston") && model.radarOnAir == [R.houstonClosest])
    for _ in 0..<200 where air.sent.count < 2 { try await Task.sleep(for: .milliseconds(10)) }
    #expect(air.sent.map(\.request) == [request, request] && air.sent.last?.botID == Self.second.id)
    #expect(hand.line == .elsewherePending(name: "Houston"))
    // Back on the ground it is for, it is that ground's own.
    await hand.pan(to: R.houston)
    #expect(hand.line?.isBusy == true)
    await hand.pan(to: R.dallas)
    #expect(air.spoken.isEmpty)

    air.now.addTimeInterval(20)
    try await air.settle(.timedOut(botWasHeard: false), states: [Self.second.id: Self.second.state])
    #expect(hand.line == .elsewhereMissing(name: "Houston"))
    #expect(air.spoken == ["No radar came for Houston"] && air.sent.count == 2)
  }

  @Test
  func `a second weather radio that could not be asked leaves the first one's silence`() async throws {
    let model = await withSecondRadio(#function)
    let air = Air(model)
    let hand = await Hand.open(model)
    try await ask(model)
    air.refusal = .transport("no route")
    air.now.addTimeInterval(20)
    try await air.settle(.timedOut(botWasHeard: false), states: [Self.second.id: Self.second.state])
    for _ in 0..<200 where air.spoken.isEmpty { try await Task.sleep(for: .milliseconds(10)) }
    #expect(model.radarAsked?.reaskedAt == nil)
    #expect(hand.line?.isBusy == false && hand.line?.canAsk == true && air.spoken.count == 1)
  }

  // MARK: - Places

  @Test
  func `a place without a coordinate puts the panel on the list`() async {
    let model = fresh(#function)
    _ = await Hand.open(model)
    model.pick(Self.town)
    model.land(R.build(place: nil, pageID: Self.town.id), isSelected: true)
    #expect(model.mapFocus == .list && model.mapTrip == nil)
    // Known already when it is picked.
    model.showPage(Self.page)
    model.openMap(.radar)
    model.showPage(Self.town.id)
    #expect(model.mapFocus == .list)
  }

  @Test
  func `the place already selected goes home, but not from Now or from another page of the panel`() async {
    let model = fresh(#function)
    let hand = await Hand.open(model)
    await hand.pan(to: R.houston)
    model.pickPage(Self.page)
    #expect(model.mapTrip?.destination == .home(pageID: Self.page))
    await hand.update()
    model.section = .now
    model.pickPage(Self.page)
    #expect(model.mapTrip == nil)
    model.section = .map
    model.showInPanel(.list)
    model.pickPage(Self.page)
    #expect(model.mapTrip == nil && model.mapFocus == .list)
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

  // MARK: - The last hour

  @Test
  func `a run ends with Get, Show, home, another place and closing, and is paused by leaving`() async throws {
    let ends: [(String, (WeatherToolModel) async throws -> Void)] = [
      ("Get", { try await ask($0) }), ("the last hour", { try await askHour($0) }), ("home", { $0.showRadarHome() }),
      ("closing", { $0.closeRadar() }), ("another place", { $0.pick(Self.town) }), ("opening it again", { $0.openMap(.radar) }),
      ("two hours", { $0.land(R.build(tiles: Self.hour, now: F.now.addingTimeInterval(119 * 60)), isSelected: true) })
    ]
    for (index, (name, end)) in ends.enumerated() {
      let model = fresh("\(#function)\(index)", tiles: Self.hour)
      let air = Air(model)
      let hand = await Hand.open(model)
      // With a strip of gray there is something to get.
      await hand.zoom(to: 1.7)
      model.tapRadarPlay()
      model.radarPlayer.advance()
      #expect(model.radarPlayer.isPlaying && model.radarPlayer.mark == 0)
      try await end(model)
      #expect(model.radarPlayer.run == nil && !model.radarPlayer.isPlaying, "\(name)")
      _ = air
    }
    let model = R.model(tiles: Self.hour)
    let air = Air(model)
    let hand = await Hand.open(model)
    model.tapRadarPlay()
    model.radarPlayer.advance()
    model.scenePhaseChanged(.inactive)
    #expect(!model.radarPlayer.isPlaying && model.radarPlayer.mark == 0)
    // Show, for an ask made elsewhere.
    await hand.pan(to: R.houston)
    try await ask(model)
    try await air.settle(.answered)
    await hand.pan(to: R.austin.coordinate)
    model.tapRadarPlay()
    model.showAskedRadar()
    #expect(model.radarPlayer.run == nil)
  }

  @Test
  func `the last hour asks for the patch its row was shown for`() async throws {
    let model = R.model(tiles: Self.hour)
    let air = Air(model)
    let hand = await Hand.open(model)
    let page = try #require(hand.page)
    #expect(page.hourTile == R.closest)
    let request = page.hour.ask(square: R.closest)
    try await askHour(model)
    #expect(air.sent.map(\.request) == [request] && model.radarLoopAsk?.square == R.closest)
    #expect(hand.line?.isBusy == true && model.screen?.canGetRadar == false)
  }

  @Test
  func `the last hour tapped during a drift to another patch, or at a higher cost, sends nothing and corrects the row`() async throws {
    let houston = R.picture(R.houstonClosest)
    let model = R.model(tiles: Self.hour + [houston])
    let probe = watch(model)
    let hand = await Hand.open(model)
    let screen = try #require(model.screen)
    let cost = screen.radarLoopCost(R.closest, try #require(hand.page).hour)
    hand.drag(over: R.houston)
    await model.askRadarLoop(on: screen, shown: R.closest, cost: cost)
    #expect(probe.sent.isEmpty && model.radarLoopAsk == nil)
    #expect(hand.page?.hourTile == R.houstonClosest && hand.page?.hour.held == [houston.takenMinutes])
    // Over ground without a picture the row goes.
    hand.drag(over: R.dallas)
    await model.askRadarLoop(on: screen, shown: R.houstonClosest, cost: 5)
    #expect(probe.sent.isEmpty && hand.page?.hourTile == nil)

    await hand.pan(to: R.austin.coordinate)
    #expect(hand.page?.hourTile == R.closest)
    await model.askRadarLoop(on: screen, shown: R.closest, cost: 0)
    #expect(probe.sent.isEmpty, "it would cost more than the row said")
  }

  @Test
  func `a last hour that is arriving is untouched by moving the map, and ends 15 seconds after its last picture`() async throws {
    let model = R.model(tiles: [R.picture()])
    let air = Air(model)
    let hand = await Hand.open(model)
    try await askHour(model)
    let asked = try #require(model.radarLoopAsk)
    air.now.addTimeInterval(10)
    try await air.settle(.answered)
    #expect(hand.line == .lastHour)
    await hand.pan(to: R.houston)
    #expect(model.radarLoopAsk == asked)
    #expect(hand.line == .elsewherePending(name: "Austin") && hand.line?.canAsk == false)
    #expect(model.screen?.isMapRefreshBusy == true)
    await hand.pan(to: R.austin.coordinate)
    #expect(hand.line == .lastHour)
    let last = R.picture(minutesOld: 27, receivedAt: air.now)
    await air.land([R.picture(), last], after: 14)
    #expect(model.screen?.arrivingRadarLoop != nil && hand.line == .lastHour)
    await air.land([R.picture(), last], after: 1)
    #expect(model.radarLoopAsk == nil && hand.line?.canAsk == true)
    #expect(air.sent.count == 1 && !model.radarPlayer.isPlaying)
  }

  @Test
  func `the build of a neighboring place does not hold the last hour for longer`() async throws {
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function))
    // The model holds it weakly: it goes again, and with it every rebuild.
    await model.attach(appState: AppState())
    model.open(on: R.build(tiles: [R.picture()]))
    let air = Air(model)
    _ = await Hand.open(model)
    try await askHour(model)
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
  func `a last hour that never went out holds nothing back`() async throws {
    let model = R.model(tiles: Self.hour)
    let probe = watch(model)
    _ = await Hand.open(model)
    try await askHour(model)
    #expect(probe.sent.count == 1)
    #expect(model.radarLoopAsk == nil && model.radarAsked == nil && model.screen?.arrivingRadarLoop == nil)
  }

  @Test
  func `the last hour is held from before it is sent, and refresh waits for it`() async throws {
    let model = R.model(tiles: Self.hour)
    let hand = await Hand.open(model)
    await hand.zoom(to: 1.7)
    let screen = try #require(model.screen)
    var sent: [WeatherRequest] = []
    var held: WeatherRadarLoopAsk?
    model.sendProbe = {
      sent.append($0)
      guard sent.count == 1 else { return }
      held = model.radarLoopAsk
      await model.tapMapRefresh(on: screen)
    }
    try await askHour(model)
    #expect(held?.square == R.closest && sent.count == 1 && held?.request == sent.first)
    #expect(model.blockedPullNotice == L10n.Weather.Weather.Request.waiting)
  }

  @Test
  func `a second tap on the last hour while it is being sent does nothing`() async throws {
    let model = R.model(tiles: Self.hour)
    let probe = watch(model)
    let hand = await Hand.open(model)
    let request = try #require(hand.page).hour.ask(square: R.closest)
    model.beginRequest(request)
    try await askHour(model)
    #expect(probe.sent.isEmpty)
    model.endRequest(request)
    try await askHour(model)
    #expect(probe.sent == [request])
  }
}
