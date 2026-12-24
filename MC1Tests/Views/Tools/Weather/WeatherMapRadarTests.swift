import CoreLocation
import Foundation
import MC1Services
import MeshWX
import Testing

@testable import MC1

/// Austin with whatever pictures and warnings a test hands it, as the model holds a page.
@MainActor
enum WeatherRadarFixture {
  typealias F = WeatherFormattingTests

  static let botID: UInt16 = 0x041D
  static let austin = WeatherPlace(
    kind: .searched, coordinate: MeshWXCoordinate(latitude: 30.2672, longitude: -97.7431), label: "Austin, TX",
    uncertaintyKilometres: 5
  )
  static let closest = MeshWXRadarTile(south: 29, west: -99, zoom: 0)
  static let middle = MeshWXRadarTile(south: 28, west: -100, zoom: 1)
  static let widest = MeshWXRadarTile(south: 28, west: -100, zoom: 2)

  static func picture(
    _ square: MeshWXRadarTile = closest, minutesOld: UInt32 = 12, wet: [MeshWXRadarLevel] = [.moderate],
    bounds: MeshWXRadarBounds? = nil
  ) -> WeatherStoredRadarTile {
    var cells = [UInt8](repeating: 0, count: 1024)
    for (index, level) in wet.enumerated() { cells[index * 3] = level.rawValue }
    return WeatherStoredRadarTile(
      tile: square,
      radar: MeshWXRadar(
        takenMinutes: MeshWXPresentation.unixMinutes(for: F.now) - minutesOld, south: square.south, west: square.west,
        zoom: square.zoom, product: 1, isCoarse: false, bounds: bounds, cells: cells
      ),
      receivedAt: F.now, source: .goesSatellite
    )
  }

  static func page(_ square: MeshWXRadarTile, _ tiles: [WeatherStoredRadarTile]) -> WeatherRadarPage {
    .make(square: square, place: austin, tiles: tiles, now: F.now)
  }

  /// A warning, watch or advisory by its code, over Austin or two hundred miles north of it.
  static func alert(_ code: String, etn: UInt16 = 17, isHere: Bool = true) throws -> WeatherAlertItem {
    let event = try #require((UInt8.min...UInt8.max).first { MeshWXTables.shared.vtec(for: $0) == code })
    let south = isHere ? 30.0 : 33.5
    let warning = MeshWXWarning(
      identity: MeshWXWarningIdentity(event: event, office: 40, etn: etn),
      expiresMinutes: MeshWXPresentation.unixMinutes(for: F.now) + 60,
      polygon: [
        MeshWXCoordinate(latitude: south, longitude: -98), MeshWXCoordinate(latitude: south + 0.5, longitude: -98),
        MeshWXCoordinate(latitude: south + 0.5, longitude: -97.5), MeshWXCoordinate(latitude: south, longitude: -97.5)
      ]
    )
    var state = WeatherBotState(botID: botID)
    state.warnings[warning.identity] = WeatherStoredWarning(warning: warning, receivedAt: F.now)
    return try #require(WeatherAlertItems.make(
      states: [botID: state], place: austin, geometry: MeshWXGeometry.shared, tables: .shared, now: F.now
    ).first)
  }

  static func build(
    place: WeatherPlace? = austin, tiles: [WeatherStoredRadarTile] = [], alert: WeatherAlertItem? = nil,
    pageID: String = WeatherPage.myLocationID
  ) -> WeatherPageBuild {
    let bot = WeatherBot(
      publicKey: Data([0x1D, 0x04]) + Data(repeating: 0x55, count: 30), name: "WX-AUS", latitude: 30.2672,
      longitude: -97.7431, lastAdvert: F.now
    )
    var state = WeatherBotState(botID: botID)
    state.radarTiles = tiles
    let snapshot = WeatherScreenSnapshot.make(
      WeatherScreenSnapshot.Inputs(
        states: [botID: state], bots: [bot], pick: nil, place: place, pageID: pageID, isRadioConnected: true,
        firmwareSupportsWeather: true, firmwareVersion: "v1.15.0", hasWeatherChannel: true,
        session: WeatherSessionInfo(startedAt: F.now), now: F.now, calendar: F.calendar
      ),
      geometry: MeshWXGeometry.shared, tables: .shared
    )
    var context = WeatherScreenContext()
    context.radarTiles = tiles
    context.banner = alert.map { WeatherWarningBanner(item: $0, more: 0) }
    return WeatherPageBuild(snapshot: snapshot, context: context)
  }

  static func model(
    place: WeatherPlace? = austin, tiles: [WeatherStoredRadarTile] = [], alert: WeatherAlertItem? = nil
  ) -> WeatherToolModel {
    let model = WeatherToolModel()
    model.open(on: build(place: place, tiles: tiles, alert: alert))
    return model
  }
}

/// The radar on the tool's one map: its buttons, its words, what is drawn and when the map frames it
/// (docs/MESHWX_UI.md §18, §23).
@Suite("Weather map radar")
@MainActor
struct WeatherMapRadarTests {
  typealias F = WeatherFormattingTests
  typealias R = WeatherRadarFixture

  static let layerIDs = ["radar-empty", "radar-unknown", "radar-1", "radar-2", "radar-3", "radar-outline"]

  // MARK: - The buttons

  @Test
  func `the Radar button opens its page before it turns radar off`() {
    #expect(WeatherRadarButtonTap.make(isOn: false, isPageOpen: false) == .turnOn)
    #expect(WeatherRadarButtonTap.make(isOn: false, isPageOpen: true) == .turnOn)
    #expect(WeatherRadarButtonTap.make(isOn: true, isPageOpen: false) == .openPage)
    #expect(WeatherRadarButtonTap.make(isOn: true, isPageOpen: true) == .turnOff)
  }

  private func button(isOn: Bool = true, _ tiles: [WeatherStoredRadarTile]) -> (text: String, isTime: Bool, isCaution: Bool) {
    let label = WeatherCopy.radarButton(isOn: isOn, page: R.page(R.closest, tiles), now: F.now, calendar: F.calendar, locale: F.locale)
    return (F.plain(label.text), label.isTime, label.isCaution)
  }

  @Test
  func `the Radar button says the time only while a picture is drawn`() {
    #expect(button([R.picture()]) == ("11:08 PM", true, false))
    #expect(button([R.picture(minutesOld: 29)]) == ("10:51 PM", true, false))
    #expect(button([R.picture(minutesOld: 30)]) == ("10:50 PM", true, true))
    #expect(button([]) == ("Radar", false, false))
    #expect(button(isOn: false, [R.picture()]) == ("Radar", false, false))
  }

  @Test
  func `refresh on the radar page never asks for the alert map`() {
    for isFolded in [false, true] {
      for hasPage in [false, true] {
        #expect(WeatherMapRefreshTap.make(isRadarPage: false, isFolded: isFolded, hasPage: hasPage) == .asToday)
        #expect(WeatherMapRefreshTap.make(isRadarPage: true, isFolded: true, hasPage: hasPage) == .raise)
      }
    }
    #expect(WeatherMapRefreshTap.make(isRadarPage: true, isFolded: false, hasPage: true) == .askRadar)
    #expect(WeatherMapRefreshTap.make(isRadarPage: true, isFolded: false, hasPage: false) == .sayNoPlace)
  }

  // MARK: - The header

  private func header(_ page: WeatherRadarPage?) -> (text: String, isCaution: Bool) {
    let line = WeatherCopy.radarHeader(page: page, now: F.now, calendar: F.calendar, locale: F.locale)
    return (F.plain(line.text), line.isCaution)
  }

  @Test
  func `the header is the picture's time and age, in caution from half an hour`() {
    #expect(header(nil) == ("No recent radar", false))
    #expect(header(R.page(R.closest, [])) == ("No recent radar", false))
    #expect(header(R.page(R.closest, [R.picture()])) == ("Picture from 11:08 PM · 12 min old", false))
    #expect(header(R.page(R.closest, [R.picture(minutesOld: 29)])).isCaution == false)
    #expect(header(R.page(R.closest, [R.picture(minutesOld: 30)])).isCaution)
    #expect(header(R.page(R.closest, [R.picture(minutesOld: 42)])) == ("Picture from 10:38 PM · 42 min old", true))
    // With another square's picture drawn, the line is about that picture.
    #expect(header(R.page(R.widest, [R.picture()])) == ("Picture from 11:08 PM · 12 min old", false))
  }

  /// 10:20, 10:50, 11:05 and 11:20 PM, which is now.
  private static let hour: [WeatherStoredRadarTile] = [60, 30, 15, 0].map { R.picture(minutesOld: $0) }

  /// The minute on a picture so many minutes old.
  private func taken(_ minutesOld: UInt32) -> UInt32 {
    MeshWXPresentation.unixMinutes(for: F.now) - minutesOld
  }

  @Test
  func `with a loop picture the header says which of the pictures held it is`() {
    let page = R.page(R.closest, Self.hour)
    func header(_ minutesOld: UInt32?, isPlaying: Bool = false) -> (text: String, isCaution: Bool) {
      let line = WeatherCopy.radarHeader(
        page: page, shown: minutesOld.map(taken), isPlaying: isPlaying, now: F.now, calendar: F.calendar,
        locale: F.locale
      )
      return (F.plain(line.text), line.isCaution)
    }
    #expect(header(60) == ("10:20 PM · 1 of 4", true))
    #expect(header(30) == ("10:50 PM · 2 of 4", true))
    #expect(header(15) == ("11:05 PM · 3 of 4", false))
    #expect(header(0, isPlaying: true) == ("11:20 PM · 4 of 4", false))
    // Paused on the newest is at rest.
    #expect(header(0) == ("Picture from 11:20 PM", false))
    #expect(header(nil) == ("Picture from 11:20 PM", false))
  }

  @Test
  func `the Radar button follows the loop`() {
    let label = WeatherCopy.radarButton(
      isOn: true, page: R.page(R.closest, Self.hour), shown: taken(30), now: F.now, calendar: F.calendar,
      locale: F.locale
    )
    #expect((F.plain(label.text), label.isCaution) == ("10:50 PM", true))
  }

  @Test
  func `the last hour says one packet when only one can be missing`() {
    #expect(WeatherCopy.radarLoopCost(5) == "Up to 5 packets")
    #expect(WeatherCopy.radarLoopCost(2) == "Up to 2 packets")
    #expect(WeatherCopy.radarLoopCost(1) == "1 packet")
  }

  @Test
  func `a finger on the strip is on one of five marks`() {
    #expect(WeatherRadarStripView.index(at: 0, width: 300) == 0)
    #expect(WeatherRadarStripView.index(at: 61, width: 300) == 1)
    #expect(WeatherRadarStripView.index(at: 299, width: 300) == 4)
    #expect(WeatherRadarStripView.index(at: -20, width: 300) == 0)
    #expect(WeatherRadarStripView.index(at: 400, width: 300) == 4)
    #expect(WeatherRadarStripView.index(at: 10, width: 0) == nil)
  }

  // MARK: - The two rows

  @Test
  func `the two rows say when the picture of their square was taken, in caution from half an hour`() throws {
    #expect(L10n.Weather.Weather.Radar.further == "See further out")
    #expect(L10n.Weather.Weather.Radar.closer == "See closer")
    func time(_ step: WeatherRadarPage.Step?) throws -> (text: String, isCaution: Bool)? {
      WeatherCopy.radarStepTime(try #require(step), now: F.now, calendar: F.calendar, locale: F.locale)
        .map { (F.plain($0.text), $0.isCaution) }
    }
    let page = R.page(R.middle, [R.picture(minutesOld: 29), R.picture(R.widest, minutesOld: 30)])
    #expect(try #require(try time(page.closer)) == ("10:51 PM", false))
    #expect(try #require(try time(page.further)) == ("10:50 PM", true))
    #expect(try time(R.page(R.middle, []).further) == nil)
  }

  // MARK: - The layer

  private func layer(
    _ tiles: [WeatherStoredRadarTile], of square: MeshWXRadarTile = WeatherRadarFixture.closest, isOpen: Bool = true
  ) -> WeatherMapRadarLayer? {
    .make(page: R.page(square, tiles), isOn: true, isPageOpen: isOpen)
  }

  @Test
  func `the open page outlines its square and grays what no picture covers`() {
    let own = layer([R.picture()])
    #expect(own?.outline == R.closest)
    #expect(own?.picture != nil)
    #expect(own?.empty == [])

    let other = layer([R.picture()], of: R.middle)
    #expect(other?.outline == R.middle)
    #expect(other?.picture?.zoom == 0)
    #expect(other?.empty == WeatherRadarSquare.uncovered(R.middle, by: R.closest))

    let none = layer([])
    #expect(none?.outline == R.closest)
    #expect(none?.picture == nil)
    #expect(none?.empty.count == 1)
  }

  @Test
  func `with the page closed only a picture is drawn, in its own outline`() {
    let other = layer([R.picture()], of: R.middle, isOpen: false)
    #expect(other?.outline == R.closest)
    #expect(other?.empty == [])
    #expect(layer([], isOpen: false) == nil)
    #expect(WeatherMapRadarLayer.make(page: R.page(R.closest, [R.picture()]), isOn: false, isPageOpen: true) == nil)
    #expect(WeatherMapRadarLayer.make(page: nil, isOn: true, isPageOpen: true) == nil)
  }

  /// The map stacks overlays in the order they are first created, so all six are always there.
  @Test
  func `the radar is always the same six overlays in one order`() throws {
    let partial = R.picture(wet: [.heavy], bounds: MeshWXRadarBounds(row0: 0, row1: 15, col0: 0, col1: 15))
    let layers = [
      nil, layer([]), layer([R.picture(wet: [])]), layer([R.picture(wet: [.light, .moderate, .heavy])]), layer([partial]),
      layer([R.picture()], of: R.middle), layer([R.picture()], of: R.middle, isOpen: false)
    ]
    for layer in layers {
      #expect(WeatherRadarDrawing.mapOverlays(layer).map(\.id) == Self.layerIDs)
    }
    func drawn(_ layer: WeatherMapRadarLayer?) -> [String] {
      WeatherRadarDrawing.mapOverlays(layer).filter { !$0.features.isEmpty }.map(\.id)
    }
    #expect(drawn(nil) == [])
    #expect(drawn(layer([])) == ["radar-empty", "radar-outline"])
    #expect(drawn(layer([R.picture(wet: [])])) == ["radar-outline"])
    #expect(drawn(layer([partial])) == ["radar-unknown", "radar-3", "radar-outline"])
    #expect(drawn(layer([R.picture()], of: R.middle)) == ["radar-empty", "radar-2", "radar-outline"])
    #expect(drawn(layer([R.picture()], of: R.middle, isOpen: false)) == ["radar-2", "radar-outline"])

    // The paint of an empty level is the paint it has with cells: a changed paint is made again, on top.
    let empty = WeatherRadarDrawing.mapOverlays(nil)
    let full = WeatherRadarDrawing.mapOverlays(layer([R.picture(wet: [.light, .moderate, .heavy])]))
    #expect(empty.map(\.paint) == full.map(\.paint))
    #expect(WeatherRadarDrawing.mapOverlays(layer([partial])).map(\.paint) == empty.map(\.paint))

    let outline = try #require(WeatherRadarDrawing.mapOverlays(layer([R.picture()], of: R.middle)).last)
    guard case let .polyline(ring) = outline.features.first?.geometry else {
      Issue.record("expected a line, got \(outline.features)")
      return
    }
    #expect(ring.count == 5)
    #expect(ring.map(\.latitude).min() == 28 && ring.map(\.latitude).max() == 32)
    #expect(ring.map(\.longitude).min() == -100 && ring.map(\.longitude).max() == -96)
  }

  // MARK: - The scenery

  private func key(
    _ focus: WeatherMapFocus = .list, alerts: [WeatherAlertItem] = [], mapOnly: [WeatherMapList.MapOnly] = [],
    isMapOld: Bool = false, states: [String] = ["TX"], showsAlerts: Bool = true, radar: WeatherMapRadarLayer? = nil
  ) -> WeatherMapSceneKey {
    WeatherMapSceneKey(
      alerts: alerts, mapOnly: mapOnly, isMapOld: isMapOld,
      selection: WeatherAreaSelection(isWholeCountry: false, states: states), showsAlerts: showsAlerts,
      drawsRadar: radar != nil, radarSquare: radar?.outline, place: R.austin,
      subject: WeatherMapSubject(pageID: "here", focus: focus, square: radar?.outline)
    )
  }

  private func scenery(_ key: WeatherMapSceneKey) async -> WeatherMapScenery {
    await MeshWXGeometry.shared.preload()
    return WeatherMapScene.make(key, tables: .shared, geometry: .shared)
  }

  private func isFill(_ overlay: MapOverlay) -> Bool {
    if case .weightedFill = overlay.paint { true } else { false }
  }

  @Test
  func `over the radar every alert is an outline, with an id of its own`() async throws {
    let tornado = try R.alert("TO.W")
    let severe = try R.alert("SV.W", etn: 3, isHere: false)
    let shaded = [WeatherMapList.MapOnly(event: tornado.warning.event, codes: ["TXC453"], builtAt: .distantPast)]
    let rain = layer([R.picture()])
    for isMapOld in [false, true] {
      // The list, with every alert in its ordinary style, then one alert open and the rest set aside.
      for focus in [WeatherMapFocus.list, .alert(tornado.identity)] {
        let dry = await scenery(key(focus, alerts: [tornado, severe], mapOnly: shaded, isMapOld: isMapOld))
        let wet = await scenery(key(focus, alerts: [tornado, severe], mapOnly: shaded, isMapOld: isMapOld, radar: rain))
        #expect(dry.alerts.contains(where: isFill))
        #expect(!wet.alerts.isEmpty)
        #expect(!wet.alerts.contains(where: isFill))
        #expect(wet.alerts.count == dry.alerts.count / 2)
        #expect(Set(wet.alerts.map(\.id)).isDisjoint(with: dry.alerts.map(\.id)))
        #expect(wet.drawsRadar && !dry.drawsRadar)
      }
    }
  }

  @Test
  func `the chosen states lie under the rain and the rain under the alerts`() async throws {
    let tornado = try R.alert("TO.W")
    let rain = layer([R.picture()])
    for states in [["TX"], []] {
      let made = await scenery(key(alerts: [tornado], states: states, radar: rain))
      #expect(made.ground.first?.id == "weather-map-chosen")
      #expect(made.ground.first?.features.isEmpty == states.isEmpty)
      let ids = made.drawing(radar: WeatherRadarDrawing.mapOverlays(rain)).overlays.map(\.id)
      #expect(ids.first == "weather-map-chosen")
      #expect(Array(ids.dropFirst().prefix(6)) == Self.layerIDs)
      #expect(ids.dropFirst(7).allSatisfy { $0.hasPrefix("weather-map-") })
      #expect(ids.count > 7)
    }
    // Made without the radar, it leaves the radar out.
    let dry = await scenery(key(alerts: [tornado]))
    #expect(!dry.drawing(radar: WeatherRadarDrawing.mapOverlays(rain)).overlays.contains { $0.id.hasPrefix("radar-") })
  }

  private func box(_ tile: MeshWXRadarTile) -> WeatherMapBounds {
    WeatherMapBounds(
      minLatitude: tile.south, maxLatitude: tile.north, minLongitude: tile.west, maxLongitude: tile.east
    )
  }

  @Test
  func `the radar page frames its square, whatever picture is drawn`() async throws {
    #expect(await scenery(key(.radar, radar: layer([]))).bounds == box(R.closest))
    #expect(await scenery(key(.radar, radar: layer([R.picture()], of: R.middle))).bounds == box(R.middle))
    // On the list the chosen states are framed, and the picture only while the alerts are off.
    let closed = layer([R.picture()], of: R.middle, isOpen: false)
    #expect(await scenery(key(radar: closed)).bounds != box(R.closest))
    #expect(await scenery(key(showsAlerts: false, radar: closed)).bounds == box(R.closest))
    // An open alert is framed over either.
    let tornado = try R.alert("TO.W")
    let alert = await scenery(key(.alert(tornado.identity), alerts: [tornado], showsAlerts: false, radar: closed)).bounds
    #expect(alert.map { $0.maxLatitude - $0.minLatitude < 1.5 } == true)
  }

  // MARK: - What the map is about

  @Test
  func `new alerts, a new picture and another default state are the same subject`() throws {
    let square = R.closest
    let list = WeatherMapSubject(pageID: "here", focus: .list, chosen: nil, square: square)
    // Nothing the person chose, so the state the phone is in does not count, and neither does the
    // square of a picture drawn with its page closed.
    #expect(list == WeatherMapSubject(pageID: "here", focus: .list, chosen: nil, square: R.middle))
    let texas = WeatherAreaSelection(isWholeCountry: false, states: ["TX"])
    #expect(list != WeatherMapSubject(pageID: "here", focus: .list, chosen: texas))
    #expect(WeatherMapSubject(pageID: "here", focus: .states, chosen: texas) != WeatherMapSubject(pageID: "here", focus: .states))
    let radar = WeatherMapSubject(pageID: "here", focus: .radar, square: square)
    #expect(radar == WeatherMapSubject(pageID: "here", focus: .radar, chosen: texas, square: square))
    #expect(radar != WeatherMapSubject(pageID: "here", focus: .radar, square: R.middle))
    #expect(radar != WeatherMapSubject(pageID: "at:32.777,-96.797", focus: .radar, square: square))
    #expect(radar != WeatherMapSubject(pageID: "here", focus: .radar, openings: 1, square: square))
    #expect(radar != list)
    let alert = WeatherMapFocus.alert(try R.alert("TO.W").identity)
    #expect(WeatherMapSubject(pageID: "here", focus: alert, chosen: texas) == WeatherMapSubject(pageID: "here", focus: alert))
  }

  @Test
  func `a map moved by hand stays until something else is opened`() throws {
    let list = WeatherMapSubject(pageID: "here", focus: .list)
    let radar = WeatherMapSubject(pageID: "here", focus: .radar, square: R.closest)
    var camera = WeatherMapCamera()
    camera.landed(list)
    #expect(camera.frameRequest == 1)
    camera.moved()
    #expect(camera.isHeld)
    camera.landed(list)
    #expect(camera.isHeld && camera.frameRequest == 1)
    camera.landed(radar)
    #expect(!camera.isHeld && camera.frameRequest == 2)
    camera.moved()
    camera.recenter()
    #expect(!camera.isHeld && camera.frameRequest == 3)
  }

  @Test
  func `details that arrive for an open alert do not move the map`() throws {
    let tornado = try R.alert("TO.W")
    let shaded = WeatherMapFocus.mapOnly(event: tornado.warning.event, area: "TXC453")
    let full = WeatherMapFocus.alert(tornado.identity)
    var camera = WeatherMapCamera()
    camera.landed(WeatherMapSubject(pageID: "here", focus: shaded, openings: 2))
    camera.moved()
    camera.promoted(from: shaded, to: full)
    camera.landed(WeatherMapSubject(pageID: "here", focus: full, openings: 2))
    #expect(camera.isHeld && camera.frameRequest == 1)
    // Opening the same warning again does.
    camera.landed(WeatherMapSubject(pageID: "here", focus: full, openings: 3))
    #expect(!camera.isHeld && camera.frameRequest == 2)
  }

  @Test
  func `the round button names what it frames`() throws {
    let tornado = try R.alert("TO.W")
    let model = R.model(tiles: [R.picture()])
    let screen = try #require(model.screen)
    model.openMap(.radar)
    #expect(screen.framedName(drawsRadar: true) == "Austin")
    model.openMap(.alert(tornado.identity))
    #expect(screen.framedName(drawsRadar: true) == "Tornado Warning")
    model.setAreaSelection(WeatherAreaSelection(isWholeCountry: false, states: ["OK"]), forPageID: screen.pageID)
    model.openMap()
    #expect(screen.framedName(drawsRadar: true) == "Oklahoma")
    model.mapShowsAlerts = false
    #expect(screen.framedName(drawsRadar: true) == "Austin")
  }

  // MARK: - The warning, once

  @Test
  func `the strip over the app stands down only for the warning the radar page names`() throws {
    let tornado = try R.alert("TO.W").identity
    let other = try R.alert("SV.W").identity
    func isSaid(
      _ focus: WeatherMapFocus, section: WeatherToolSection = .map, onScreen: Bool = true, folded: Bool = false,
      row: MeshWXWarningIdentity?
    ) -> Bool {
      WeatherWarningStripModifier.isSaid(
        tornado, section: section, focus: focus, isMapOnScreen: onScreen, isPanelFolded: folded, radarWarning: row
      )
    }
    #expect(isSaid(.radar, row: tornado))
    #expect(!isSaid(.radar, row: other))
    #expect(!isSaid(.radar, row: nil))
    #expect(!isSaid(.radar, folded: true, row: tornado))
    #expect(!isSaid(.radar, onScreen: false, row: tornado))
    #expect(isSaid(.radar, section: .now, row: nil))
    #expect(isSaid(.list, row: nil))
    #expect(isSaid(.alert(tornado), row: nil))
    #expect(!isSaid(.alert(other), row: tornado))
    #expect(!isSaid(.states, row: tornado))
  }

  @Test
  func `the radar page leads with a warning, never with a watch or an advisory`() throws {
    let tornado = try R.alert("TO.W")
    #expect(R.model(alert: tornado).screen?.radarWarning == tornado)
    #expect(R.model(alert: try R.alert("TO.A")).screen?.radarWarning == nil)
    #expect(R.model(alert: try R.alert("HT.Y")).screen?.radarWarning == nil)
    #expect(R.model().screen?.radarWarning == nil)
  }
}
