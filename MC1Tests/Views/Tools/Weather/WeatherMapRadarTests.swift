import CoreLocation
import Foundation
import MapLibre
import MC1Services
import MeshWX
import Testing
import UIKit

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
  static let houston = MeshWXCoordinate(latitude: 29.7604, longitude: -95.3698)
  /// The squares of the map with Houston in the middle.
  static let houstonClosest = MeshWXRadarTile(south: 29, west: -96, zoom: 0)
  static let houstonMiddle = MeshWXRadarTile(south: 28, west: -98, zoom: 1)

  /// - Parameters:
  ///   - wet: the cells of the northern row, every third one from `column` on.
  ///   - now: what the picture's age is counted from, and when it came unless `receivedAt` says.
  static func picture(
    _ square: MeshWXRadarTile = closest, minutesOld: UInt32 = 12, wet: [MeshWXRadarLevel] = [.moderate],
    column: Int = 0, bounds: MeshWXRadarBounds? = nil, now: Date = F.now, receivedAt: Date? = nil
  ) -> WeatherStoredRadarTile {
    var cells = [UInt8](repeating: 0, count: 1024)
    for (index, level) in wet.enumerated() { cells[column + index * 3] = level.rawValue }
    return WeatherStoredRadarTile(
      tile: square,
      radar: MeshWXRadar(
        takenMinutes: MeshWXPresentation.unixMinutes(for: now) - minutesOld, south: square.south, west: square.west,
        zoom: square.zoom, product: 1, isCoarse: false, bounds: bounds, cells: cells
      ),
      receivedAt: receivedAt ?? now, source: .goesSatellite
    )
  }

  /// The page as the app frames a square for Austin.
  static func page(_ square: MeshWXRadarTile, _ tiles: [WeatherStoredRadarTile]) -> WeatherRadarPage {
    .make(
      look: WeatherRadarLook(
        square: square, point: austin.coordinate, seenFrom: WeatherRadarSquare.middle(square), isHome: true,
        spot: WeatherRadarSpot(name: "Austin", coordinate: austin.coordinate)
      ),
      tiles: tiles, now: F.now
    )
  }

  /// The map on a phone with the panel at half. The closest square is framed at 105 points to a degree, the
  /// middle one at 53 and the widest at 26.
  static func room(
    _ pointsPerDegree: Double, over middle: MeshWXCoordinate = austin.coordinate, height: Double = 243
  ) -> WeatherRadarRoom {
    WeatherRadarRoom(width: 357, height: height, pointsPerDegree: pointsPerDegree, middle: middle)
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
    pageID: String = WeatherPage.myLocationID, now: Date = F.now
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
        session: WeatherSessionInfo(startedAt: F.now), now: now, calendar: F.calendar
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

  static let layerIDs = ["radar-unknown", "radar-1", "radar-2", "radar-3", "radar-edge", "radar-outline"]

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
    for hasPage in [false, true] {
      #expect(WeatherMapRefreshTap.make(isRadarPage: false, hasPage: hasPage) == .asToday)
    }
    #expect(WeatherMapRefreshTap.make(isRadarPage: true, hasPage: true) == .askRadar)
    #expect(WeatherMapRefreshTap.make(isRadarPage: true, hasPage: false) == .sayNoPlace)
  }

  // MARK: - The header

  private func header(_ page: WeatherRadarPage?) -> (text: String, isCaution: Bool) {
    let line = WeatherCopy.radarHeader(page: page, now: F.now, calendar: F.calendar, locale: F.locale)
    return (F.plain(line.text), line.isCaution)
  }

  @Test
  func `the header is the picture's time and age, in caution from half an hour`() {
    #expect(header(nil) == ("", false))
    #expect(header(R.page(R.closest, [])) == ("No radar picture here", false))
    #expect(header(R.page(R.closest, [R.picture()])) == ("Picture from 11:08 PM · 12 min old", false))
    #expect(header(R.page(R.closest, [R.picture(minutesOld: 29)])).isCaution == false)
    #expect(header(R.page(R.closest, [R.picture(minutesOld: 30)])).isCaution)
    #expect(header(R.page(R.closest, [R.picture(minutesOld: 42)])) == ("Picture from 10:38 PM · 42 min old", true))
    // Another square's picture drawn for all of this one says the same, and for only part of it that.
    #expect(header(R.page(R.closest, [R.picture(R.widest)])) == ("Picture from 11:08 PM · 12 min old", false))
    #expect(header(R.page(R.widest, [R.picture()])) == ("Only part of this area · 11:08 PM", true))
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

  // MARK: - The Get button and the panel under it

  @Test
  func `at the largest text the whole header is over the switch, folded and at half`() {
    func heights(_ available: CGFloat, ask: CGFloat? = 170, header: CGFloat = 469, isLarge: Bool = true) -> WeatherMapPanelHeights {
      WeatherMapPanelHeights(available: available, peek: 280, ask: ask, header: header, isAccessibilitySize: isLarge)
    }
    let whole = 469 + WeatherMapView.switchHeight
    #expect(heights(700).folded == whole && heights(700).half == whole && heights(700).full == 644)
    // On the smallest phone half leaves the buttons over the map their room, and full height shows all of it.
    #expect(heights(600).half == 480 && heights(600).folded == 480 && heights(600).full >= whole)
    // The other pages of the panel, and a header that has not been laid out.
    #expect(heights(700, ask: nil).folded == 280 && heights(700, ask: nil).half == 700 * 0.56)
    #expect(heights(700, header: 0).folded == 700 * 0.56 - 40 && heights(700, header: 0).half == 700 * 0.56)
  }

  @Test
  func `at ordinary text the panel folds to one height, and gives the longest line under the button its room`() {
    func heights(_ header: CGFloat, ask: CGFloat? = 92) -> WeatherMapPanelHeights {
      WeatherMapPanelHeights(available: 700, peek: 156, ask: ask, header: header, isAccessibilitySize: false)
    }
    #expect(heights(120).folded == 248 && heights(173).folded == 248 && heights(173).half == 700 * 0.56)
    #expect(heights(189).folded == 257)
    #expect(heights(189, ask: nil).folded == 156)
  }

  @Test
  func `a drag that began on the Get button does not ask, and the next tap does`() {
    var touch = WeatherPanelTouch()
    touch.began()
    #expect(!touch.isDrag)
    touch.moved()
    touch.moved()
    #expect(touch.isDrag)
    // Let go, and VoiceOver's own tap, which no finger comes before.
    touch.ended()
    #expect(!touch.isDrag)
    // A drag the system took away is over with the next finger.
    touch.moved()
    touch.began()
    #expect(!touch.isDrag)
  }

  // MARK: - The layer

  private func layer(
    _ tiles: [WeatherStoredRadarTile], of square: MeshWXRadarTile = WeatherRadarFixture.closest, isOpen: Bool = true
  ) -> WeatherMapRadarLayer? {
    .make(page: R.page(square, tiles), isOn: true, isPageOpen: isOpen)
  }

  private func ground(_ square: MeshWXRadarTile) -> WeatherRadarRectangle {
    WeatherRadarRectangle(
      level: .none, south: square.south, west: square.west, north: square.north, east: square.east)
  }

  @Test
  func `a borrowed picture has an edge round its known ground and no gray, and the box is the square`() {
    let own = layer([R.picture()])
    #expect(own?.outline == R.closest && own?.isBox == true)
    #expect(own?.picture != nil && own?.edge == nil && own?.showsUnknown == true)

    let other = layer([R.picture()], of: R.middle)
    #expect(other?.outline == R.middle && other?.isBox == true)
    #expect(other?.picture?.zoom == 0)
    #expect(other?.edge == ground(R.closest) && other?.showsUnknown == false)

    // The northern half of the square is all the radar covered of it.
    let half = R.picture(bounds: MeshWXRadarBounds(row0: 0, row1: 15, col0: 0, col1: 31))
    #expect(layer([half], of: R.middle)?.edge
      == WeatherRadarRectangle(level: .none, south: 30, west: -99, north: 31, east: -97))
    let drawn = WeatherRadarDrawing.mapOverlays(layer([half], of: R.middle)).filter { !$0.features.isEmpty }
    #expect(drawn.map(\.id) == ["radar-2", "radar-edge", "radar-outline"])
    #expect(WeatherRadarDrawing.mapOverlays(layer([half])).first?.features.isEmpty == false, "its own square is gray there")
  }

  @Test
  func `with nothing held only the box is drawn`() {
    let none = layer([])
    #expect(none?.outline == R.closest && none?.isBox == true)
    #expect(none?.picture == nil && none?.edge == nil)
    // A dry picture of part of the square is not drawn either.
    #expect(layer([R.picture(wet: [])], of: R.middle)?.picture == nil)
  }

  @Test
  func `with the page closed only a picture is drawn, in its own outline`() {
    let other = layer([R.picture()], of: R.middle, isOpen: false)
    #expect(other?.outline == R.closest && other?.isBox == false && other?.edge == nil)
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
    #expect(drawn(layer([])) == ["radar-outline"])
    #expect(drawn(layer([R.picture(wet: [])])) == ["radar-outline"])
    #expect(drawn(layer([partial])) == ["radar-unknown", "radar-3", "radar-outline"])
    #expect(drawn(layer([R.picture()], of: R.middle)) == ["radar-2", "radar-edge", "radar-outline"])
    #expect(drawn(layer([R.picture()], of: R.middle, isOpen: false)) == ["radar-2", "radar-edge"])

    // The paint of an empty level is the paint it has with cells: a changed paint is made again, on top.
    let empty = WeatherRadarDrawing.mapOverlays(nil)
    let full = WeatherRadarDrawing.mapOverlays(layer([R.picture(wet: [.light, .moderate, .heavy])]))
    #expect(empty.map(\.paint) == full.map(\.paint))
    #expect(WeatherRadarDrawing.mapOverlays(layer([partial])).map(\.paint) == empty.map(\.paint))

    let outline = try #require(WeatherRadarDrawing.mapOverlays(layer([R.picture()], of: R.middle)).last)
    guard case let .weightedLine(line) = outline.paint else {
      Issue.record("expected a line, got \(outline.paint)")
      return
    }
    #expect(line.color == .black && line.casing != nil)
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

  private func radarSubject(_ square: MeshWXRadarTile, openings: Int = 0) -> WeatherMapSubject {
    WeatherMapSubject(pageID: "here", focus: .radar, openings: openings, square: square)
  }

  @Test
  func `a square the person's pan changed is not framed`() {
    var camera = WeatherMapCamera()
    camera.landed(radarSubject(R.closest))
    camera.moved()
    var panned = camera
    panned.follow(to: R.houstonClosest, pageID: "here")
    panned.landed(radarSubject(R.houstonClosest))
    #expect(panned.isHeld && panned.frameRequest == 1)
    // It holds the map by itself.
    var free = WeatherMapCamera()
    free.landed(radarSubject(R.closest))
    free.follow(to: R.middle, pageID: "here")
    #expect(free.isHeld && free.framed == radarSubject(R.middle))
    // Another page's square is another subject.
    var elsewhere = camera
    elsewhere.follow(to: R.middle, pageID: "at:32.777,-96.797")
    #expect(elsewhere.framed == radarSubject(R.closest))

    // One that Show, home or VoiceOver changed is.
    camera.landed(radarSubject(R.middle))
    #expect(!camera.isHeld && camera.frameRequest == 2)
  }

  @Test
  func `opening radar on a map moved by hand does not frame it`() {
    var camera = WeatherMapCamera()
    camera.landed(WeatherMapSubject(pageID: "here", focus: .list))
    camera.moved()
    camera.stay(on: radarSubject(R.houstonClosest, openings: 3))
    camera.landed(radarSubject(R.houstonClosest, openings: 3))
    #expect(camera.isHeld && camera.frameRequest == 1)
    // The next pan is one of the radar page's.
    camera.follow(to: R.closest, pageID: "here")
    camera.landed(radarSubject(R.closest, openings: 3))
    #expect(camera.isHeld && camera.frameRequest == 1)
  }

  // MARK: - Where the person left the map

  private static let radarSubject = WeatherMapSubject(pageID: "here", focus: .radar, square: R.closest)

  /// The map over Austin on a phone, with the panel at half unless a height is given.
  private static func room(_ pointsPerDegree: Double, height: Double = 243, longitude: Double = -97.7431) -> WeatherRadarRoom {
    WeatherRadarRoom(
      width: 357, height: height, pointsPerDegree: pointsPerDegree,
      middle: MeshWXCoordinate(latitude: 30.2672, longitude: longitude)
    )
  }

  /// The map as the page wires it: the same signals, in the order the shared map gives them.
  @MainActor
  private struct Map {
    var camera = WeatherMapCamera()
    var watch = WeatherMapRestWatch()
    var subject = WeatherMapRadarTests.radarSubject

    mutating func land(_ subject: WeatherMapSubject? = nil) {
      if let subject { self.subject = subject }
      camera.landed(self.subject)
    }

    mutating func settle(_ pointsPerDegree: Double, height: Double = 243, longitude: Double = -97.7431) {
      watch.settled(
        WeatherMapRadarTests.room(pointsPerDegree, height: height, longitude: longitude), padding: .zero, camera: camera)
    }

    mutating func begin() {
      watch.began(camera: camera)
      if !camera.isHeld { camera.moved() }
    }

    mutating func end() -> WeatherMapRest? {
      watch.userSettled(camera: camera, subject: subject)
    }

    mutating func gesture(
      to pointsPerDegree: Double, height: Double = 243, longitude: Double = -97.7431
    ) -> WeatherMapRest? {
      begin()
      settle(pointsPerDegree, height: height, longitude: longitude)
      return end()
    }
  }

  /// The radar page, framed on the closest square and at rest.
  private static func framed() -> Map {
    var map = Map()
    map.land()
    map.settle(105)
    return map
  }

  @Test
  func `the app's own moves are never the person's`() {
    var untouched = Map()
    #expect(untouched.end() == nil)

    var map = Self.framed()
    #expect(map.end() == nil)
    map.land(WeatherMapSubject(pageID: "here", focus: .radar, square: R.middle))
    map.settle(53)
    #expect(map.end() == nil)
    // The panel folds on a map nobody moved, which is framed again in the larger room.
    map.settle(89, height: 487)
    #expect(map.end() == nil)
  }

  @Test
  func `a pan is a rest without a zoom`() {
    for scale in [105.0, 20, 400] {
      var map = Self.framed()
      map.settle(scale)
      #expect(map.gesture(to: scale, longitude: -90) == .init(room: Self.room(scale, longitude: -90), zoom: nil))
      #expect(map.gesture(to: scale * 1.005, longitude: -85)?.zoom == nil)
    }
    // Also on a map that had not come to rest before.
    var early = Map()
    early.land()
    #expect(early.gesture(to: 105, longitude: -95) == .init(room: Self.room(105, longitude: -95), zoom: nil))
  }

  @Test
  func `a rest reported after the next gesture began counts for nothing`() {
    var map = Self.framed()
    map.begin()
    map.settle(105, longitude: -96)
    // The finger is down again before the shared map tells of the rest.
    map.begin()
    #expect(map.watch.isMoving)
    #expect(map.end() == nil)
    map.settle(50, longitude: -95)
    #expect(!map.watch.isMoving)
    // The whole movement, from where the first one began.
    #expect(map.end() == .init(room: Self.room(50, longitude: -95), zoom: .zoomOut))
  }

  @Test
  func `a pinch is a zoom with the room it ended in, and small ones are judged on where they end`() {
    var map = Self.framed()
    #expect(map.gesture(to: 50) == .init(room: Self.room(50), zoom: .zoomOut))
    #expect(map.gesture(to: 80) == .init(room: Self.room(80), zoom: .zoomIn))

    var small = Self.framed()
    #expect(small.gesture(to: 75) == .init(room: Self.room(75), zoom: .zoomOut))
    #expect(small.gesture(to: 55) == .init(room: Self.room(55), zoom: .zoomOut))
  }

  @Test
  func `a gesture under way when the app frames the map does nothing, and the next one counts`() {
    for settlesFirst in [false, true] {
      var map = Map()
      map.land(WeatherMapSubject(pageID: "here", focus: .list))
      map.settle(40)
      map.begin()
      if settlesFirst { map.settle(20) }
      map.land(Self.radarSubject)
      if !settlesFirst { map.settle(20) }
      #expect(map.end() == nil)
      map.settle(105)
      #expect(map.gesture(to: 50)?.zoom == .zoomOut)
    }
  }

  @Test
  func `a gesture before the radar page is framed, or on another page, does not count`() {
    var early = Map()
    early.land(WeatherMapSubject(pageID: "here", focus: .list))
    early.settle(40)
    // The panel has turned to the radar, and its drawing has not landed yet.
    early.subject = Self.radarSubject
    #expect(early.gesture(to: 20) == nil)

    var list = Map()
    list.land(WeatherMapSubject(pageID: "here", focus: .list))
    list.settle(40)
    #expect(list.gesture(to: 20) == nil)
    #expect(list.gesture(to: 20, longitude: -95) == nil)
  }

  @Test
  func `a pinch that interrupts the opening is measured from where the map was caught`() throws {
    var map = Map()
    map.settle(20)
    map.land()
    map.settle(90)
    let judged = map.gesture(to: 50)
    let rest = try #require(judged)
    #expect(rest.zoom == .zoomOut)
    #expect(WeatherRadarFit.size(current: 0, room: rest.room, isZoomIn: false) == 1)
  }

  @Test
  func `a pinch whose drift a pan catches is counted, once`() {
    var map = Self.framed()
    map.begin()
    map.settle(50)
    map.begin()
    map.settle(50, longitude: -96)
    #expect(map.end() == .init(room: Self.room(50, longitude: -96), zoom: .zoomOut))
    #expect(map.gesture(to: 50, longitude: -95)?.zoom == nil)
  }

  @Test
  func `a wheel stroke that pauses gives a zoom each time`() {
    var map = Self.framed()
    map.begin()
    map.settle(80)
    #expect(map.end() == .init(room: Self.room(80), zoom: .zoomOut))
    map.settle(50)
    #expect(map.end() == .init(room: Self.room(50), zoom: .zoomOut))
  }

  @Test
  func `after a fold of a map held by hand a nudge is a pan, and a real zoom counts`() {
    var map = Self.framed()
    #expect(map.gesture(to: 100)?.zoom == .zoomOut)
    // The slide after the fold shows the new room.
    map.settle(100, height: 395)
    #expect(map.end()?.zoom == nil)
    #expect(map.gesture(to: 100 / 1.05, height: 395)?.zoom == .some(nil))
    #expect(map.gesture(to: 100 / 1.3, height: 395) == .init(room: Self.room(100 / 1.3, height: 395), zoom: .zoomOut))
    // Once: the next small one counts again.
    #expect(map.gesture(to: 100 / 1.4, height: 395)?.zoom == .zoomOut)

    // A map nobody moved is framed again by the fold.
    var free = Self.framed()
    free.settle(178, height: 487)
    #expect(free.gesture(to: 178 / 1.05, height: 487)?.zoom == .zoomOut)
  }

  // MARK: - The room when the panel changes height

  private static let phone = CGSize(width: 393, height: 852)
  private static let safeArea = UIEdgeInsets(top: 103, left: 0, bottom: 34, right: 0)
  private static let half = UIEdgeInsets(top: 163, left: 16, bottom: 446, right: 16)
  private static let folded = UIEdgeInsets(top: 163, left: 16, bottom: 294, right: 16)

  private func isNear(_ one: MeshWXCoordinate, _ other: MeshWXCoordinate) -> Bool {
    abs(one.latitude - other.latitude) < 1e-6 && abs(one.longitude - other.longitude) < 1e-6
  }

  @Test
  func `a room is brought to another padding by half the difference`() {
    let room = R.room(105)
    let brought = room.brought(from: Self.half, to: Self.folded)
    #expect(brought.width == 357 && brought.height == 395 && brought.pointsPerDegree == 105)
    // The room grows downward by 152 points, so its middle is 76 points farther south.
    let south = (WeatherMapMercator.up(room.middle.latitude) - WeatherMapMercator.up(brought.middle.latitude)) * 105
    #expect(abs(south - 76) < 1e-6)
    #expect(brought.middle.longitude == room.middle.longitude)
    #expect(isNear(brought.brought(from: Self.folded, to: Self.half).middle, room.middle))
    // A panel at the side.
    let wide = UIEdgeInsets(top: 163, left: 216, bottom: 446, right: 16)
    #expect(abs(room.brought(from: Self.half, to: wide).middle.longitude - (room.middle.longitude + 100 / 105)) < 1e-9)
  }

  /// The list's map does not move when the panel folds, so what is in the middle is not what was there when
  /// the map last came to rest.
  @Test
  func `pan, fold, Radar: the square is round the middle of what is on screen`() throws {
    var camera = WeatherMapCamera()
    var watch = WeatherMapRestWatch()
    #expect(watch.room(for: Self.half) == nil)
    camera.landed(WeatherMapSubject(pageID: "here", focus: .list))
    camera.moved()
    watch.settled(R.room(105, over: MeshWXCoordinate(latitude: 30.2, longitude: -95.37)), padding: Self.half, camera: camera)

    let model = R.model()
    model.openMap()
    let open = try #require(watch.room(for: Self.half))
    let folded = try #require(watch.room(for: Self.folded))
    #expect(open.middle.latitude > 29.5 && folded.middle.latitude < 29.6)
    #expect(model.tapRadarButton(room: folded) == R.houstonClosest)
    #expect(model.radarLook(forPageID: WeatherPage.myLocationID)?.point == folded.middle)
  }

  /// What a box looks like once the map has framed it between these edges.
  private func framed(_ box: WeatherMapBounds, padding: UIEdgeInsets, size: CGSize) -> WeatherRadarRoom {
    let rect = WeatherAlertMapView.roomRect(
      bounds: CGRect(origin: .zero, size: size), padding: padding, safeArea: Self.safeArea)
    let (south, north) = (WeatherMapMercator.up(box.minLatitude), WeatherMapMercator.up(box.maxLatitude))
    return WeatherRadarRoom(
      width: rect.width, height: rect.height,
      pointsPerDegree: min(rect.width / (box.maxLongitude - box.minLongitude), rect.height / (north - south)),
      middle: MeshWXCoordinate(
        latitude: WeatherMapMercator.latitude((south + north) / 2), longitude: (box.minLongitude + box.maxLongitude) / 2)
    )
  }

  private func rest(_ room: WeatherRadarRoom, _ padding: UIEdgeInsets, size: CGSize = phone, turned: Double = 0) -> WeatherMapMiddle.Rest {
    WeatherMapMiddle.Rest(room: room, padding: padding, size: size, safeArea: Self.safeArea, direction: turned)
  }

  /// `WeatherMapMiddle` where `#require` can call it.
  @MainActor
  private final class Kept {
    var middle = WeatherMapMiddle()

    func box(from old: UIEdgeInsets, to new: UIEdgeInsets, size: CGSize) -> WeatherMapBounds? {
      middle.bounds(from: old, to: new, size: size)
    }
  }

  @Test
  func `the slide keeps middle and scale`() throws {
    let room = R.room(105, over: R.houston)
    let kept = Kept()
    #expect(kept.box(from: Self.half, to: Self.folded, size: Self.phone) == nil)
    kept.middle.rested(rest(room, Self.half), isKept: true)
    let slid = framed(
      try #require(kept.box(from: Self.half, to: Self.folded, size: Self.phone)), padding: Self.folded, size: Self.phone)
    #expect(slid.height == 395)
    #expect(isNear(slid.middle, R.houston) && abs(slid.pointsPerDegree - 105) < 1e-6)

    // Raised again before that has come to rest.
    let back = framed(
      try #require(kept.box(from: Self.folded, to: Self.half, size: Self.phone)), padding: Self.half, size: Self.phone)
    #expect(isNear(back.middle, R.houston) && abs(back.pointsPerDegree - 105) < 1e-6)

    // Once the person has moved on, their new ground counts.
    kept.middle.released()
    kept.middle.rested(rest(R.room(60), Self.half), isKept: true)
    let next = framed(
      try #require(kept.box(from: Self.half, to: Self.folded, size: Self.phone)), padding: Self.folded, size: Self.phone)
    #expect(isNear(next.middle, R.austin.coordinate) && abs(next.pointsPerDegree - 60) < 1e-6)
  }

  @Test
  func `a panel that changes while the person's gesture drifts does not take the map back`() throws {
    let kept = Kept()
    kept.middle.rested(rest(R.room(105), Self.half), isKept: true)
    // Flicked from Austin toward Houston, and folded before the map has stopped.
    kept.middle.began()
    #expect(kept.box(from: Self.half, to: Self.folded, size: Self.phone) == nil)
    kept.middle.rested(rest(R.room(105, over: R.houston, height: 395), Self.folded), isKept: true)
    #expect(kept.middle == {
      var only = WeatherMapMiddle()
      only.rested(rest(R.room(105, over: R.houston, height: 395), Self.folded), isKept: true)
      return only
    }(), "nothing of Austin is kept")
    let raised = framed(
      try #require(kept.box(from: Self.folded, to: Self.half, size: Self.phone)), padding: Self.half, size: Self.phone)
    #expect(isNear(raised.middle, R.houston) && abs(raised.pointsPerDegree - 105) < 1e-6)
  }

  @Test
  func `a phone that is turned keeps the ground that was in the middle`() throws {
    let kept = Kept()
    kept.middle.rested(rest(R.room(105, over: R.houston), Self.half), isKept: true)
    let across = CGSize(width: 852, height: 393)
    let wide = UIEdgeInsets(top: 100, left: 404, bottom: 92, right: 24)
    // The map comes to rest by itself at its new size, with other ground in the middle.
    kept.middle.rested(rest(R.room(105, over: R.austin.coordinate), wide, size: across), isKept: true)
    let slid = framed(try #require(kept.box(from: wide, to: wide, size: across)), padding: wide, size: across)
    #expect(isNear(slid.middle, R.houston) && abs(slid.pointsPerDegree - 105) < 1e-6)
  }

  @Test
  func `on a turned map the box still fits at the same scale`() throws {
    let kept = Kept()
    kept.middle.rested(rest(R.room(105), Self.half, turned: 90), isKept: true)
    let box = try #require(kept.box(from: Self.half, to: Self.folded, size: Self.phone))
    // A quarter turn lays its width along the height of the room, 357 by 395.
    let width = (box.maxLongitude - box.minLongitude) * 105
    let height = (WeatherMapMercator.up(box.maxLatitude) - WeatherMapMercator.up(box.minLatitude)) * 105
    #expect(width <= 395.001 && height <= 357.001)
    #expect(max(width / 395, height / 357) > 0.999)
  }

  // MARK: - The label in the square

  @Test
  func `the label stands inside its ground and the room, or not at all`() throws {
    let label = CGSize(width: 180, height: 36)
    func spot(_ square: MeshWXRadarTile, _ room: WeatherRadarRoom) -> CGPoint? {
      WeatherRadarEmptyLabel.spot(for: label, over: ground(square), in: room)
    }
    // Framed exactly: in the middle of the square.
    let framed = R.room(105, over: WeatherRadarSquare.middle(R.closest))
    let center = try #require(spot(R.closest, framed))
    #expect(abs(center.x) < 1e-6 && abs(center.y) < 1)

    // The square off center, with its left edge in the room and its right edge out of it.
    let aside = R.room(105, over: MeshWXCoordinate(latitude: 30, longitude: -98.7))
    let moved = try #require(spot(R.closest, aside))
    let left = max((-99 + 98.7) * 105, -357.0 / 2)
    let right = min((-97 + 98.7) * 105, 357.0 / 2)
    #expect(moved.x - 90 >= left + 8 - 1e-6 && moved.x + 90 <= right - 8 + 1e-6)

    // Far out the square is smaller than the words, and a little wider than them is not enough.
    #expect(spot(R.widest, R.room(5)) == nil)
    #expect(spot(R.closest, R.room(95, over: WeatherRadarSquare.middle(R.closest))) == nil)
    // The square is not in the room.
    #expect(spot(R.closest, R.room(105, over: R.houston)) == nil)
    // Not measured yet.
    #expect(WeatherRadarEmptyLabel.spot(for: .zero, over: ground(R.closest), in: framed) == nil)

    // Part of the square has a picture: the words are on the rest.
    let page = R.page(R.houstonMiddle, [R.picture(R.middle, column: 20)])
    #expect(page.reach == .part && page.emptyLabel == .noPicture)
    let rest = try #require(page.emptyLabelGround.first)
    #expect(rest.west == -96 && rest.east == -94)
    let room = R.room(105, over: MeshWXCoordinate(latitude: 30, longitude: -95.7))
    let onRest = try #require(WeatherRadarEmptyLabel.spot(for: label, over: rest, in: room))
    #expect(onRest.x - 90 > (-96 + 95.7) * 105 && onRest.x + 90 < 357.0 / 2)

    // A map panned round past the date line counts on.
    let past = R.room(105, over: MeshWXCoordinate(latitude: 30, longitude: -98 + 360))
    #expect(try abs(#require(spot(R.closest, past)).x) < 1e-6)
  }

  @Test
  func `a map that is turned or tilted has no label`() {
    #expect(WeatherAlertMapView.isNorthUp(direction: 0, pitch: 0))
    #expect(WeatherAlertMapView.isNorthUp(direction: 356, pitch: 0))
    #expect(!WeatherAlertMapView.isNorthUp(direction: 350, pitch: 0))
    #expect(!WeatherAlertMapView.isNorthUp(direction: 90, pitch: 0))
    #expect(!WeatherAlertMapView.isNorthUp(direction: 0, pitch: 30))
  }

  @Test
  func `the label says what clear ground means`() {
    func words(_ label: WeatherRadarPage.EmptyLabel) -> String {
      F.plain(WeatherCopy.radarEmptyLabel(label, now: F.now, calendar: F.calendar, locale: F.locale))
    }
    #expect(words(.noPicture) == "No radar picture here")
    #expect(words(.clear(F.now)) == "No precipitation at 11:20 PM")
    #expect(words(.farOut) == "Radar may not reach this far")
  }

  // MARK: - What the shared map tells

  @Test
  func `the shared map reports the person's gestures, and of its own moves only the rest`() async throws {
    let coordinator = MC1MapView.Coordinator()
    let map = coordinator.mapView
    var rests = 0
    var moves = 0
    var userRests = 0
    coordinator.geometryObserver = .onSettle { _ in rests += 1 }
    coordinator.onUserCameraMove = { moves += 1 }
    coordinator.onCameraRegionChange = { _ in userRests += 1 }

    coordinator.mapView(map, regionWillChangeWith: .programmatic, animated: false)
    coordinator.mapView(map, regionDidChangeWith: .programmatic, animated: false)
    try await Task.sleep(for: .milliseconds(200))
    #expect((rests, moves, userRests) == (1, 0, 0))

    coordinator.mapView(map, regionWillChangeWith: .gesturePinch, animated: false)
    coordinator.mapView(map, regionDidChangeWith: .gesturePinch, animated: false)
    try await waitUntil("the gesture is reported") { userRests == 1 }
    #expect((rests, moves, userRests) == (2, 1, 1))
  }

  @Test
  func `the room is what the camera frames into`() {
    let phone = CGRect(x: 0, y: 0, width: 393, height: 852)
    let safe = UIEdgeInsets(top: 103, left: 0, bottom: 34, right: 0)
    let half = UIEdgeInsets(top: 163, left: 16, bottom: 446, right: 16)
    #expect(WeatherAlertMapView.roomRect(bounds: phone, padding: half, safeArea: safe)
      == CGRect(x: 20, y: 163, width: 357, height: 243))
    let folded = UIEdgeInsets(top: 163, left: 16, bottom: 202, right: 16)
    #expect(WeatherAlertMapView.roomRect(bounds: phone, padding: folded, safeArea: safe)
      == CGRect(x: 20, y: 163, width: 357, height: 487))
    // Right of the panel.
    let wide = UIEdgeInsets(top: 134, left: 404, bottom: 92, right: 24)
    #expect(WeatherAlertMapView.roomRect(
      bounds: CGRect(x: 0, y: 0, width: 1366, height: 1024), padding: wide, safeArea: UIEdgeInsets(top: 74, left: 0, bottom: 20, right: 0)
    ) == CGRect(x: 404, y: 134, width: 938, height: 798))
    // A safe area larger than the padding.
    #expect(WeatherAlertMapView.roomRect(
      bounds: phone, padding: UIEdgeInsets(top: 10, left: 10, bottom: 100, right: 10),
      safeArea: UIEdgeInsets(top: 60, left: 50, bottom: 0, right: 0)
    ) == CGRect(x: 70, y: 80, width: 313, height: 672))
    // Nothing left.
    let none = WeatherAlertMapView.roomRect(
      bounds: CGRect(x: 0, y: 0, width: 300, height: 200), padding: half, safeArea: safe
    )
    #expect(none.height == 0)
  }

  @Test
  func `points to a degree follow the map's zoom level`() {
    let map = MLNMapView(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
    for level in [3.0, 6.2, 9] {
      map.setCenter(CLLocationCoordinate2D(latitude: 30, longitude: -97), zoomLevel: level, animated: false)
      let expected = 512 * pow(2, map.zoomLevel) / 360
      #expect(abs(WeatherAlertMapView.pointsPerDegree(of: map) / expected - 1) < 0.001)
    }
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
    // The way home, also while the page is about other ground.
    #expect(model.moveRadar(.east))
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

  @Test
  func `the warning row and the strip over the app are never both away while a warning covers the place`() throws {
    let tornado = try R.alert("TO.W")
    let model = R.model(alert: tornado)
    let screen = try #require(model.screen)
    func isStripUp(isFolded: Bool) -> Bool {
      !WeatherWarningStripModifier.isSaid(
        tornado.identity, section: model.section, focus: model.mapFocus, isMapOnScreen: true, isPanelFolded: isFolded,
        radarWarning: screen.radarWarning?.identity
      )
    }
    model.openMap(.radar)
    #expect(screen.radarWarning == tornado)
    #expect(!isStripUp(isFolded: false) && isStripUp(isFolded: true))
    // The square leaves Austin, and the row with it.
    #expect(model.followMap(
      WeatherMapRest(room: R.room(105, over: R.houston), zoom: nil), forPageID: screen.pageID) == R.houstonClosest)
    #expect(screen.radarWarning == nil)
    #expect(isStripUp(isFolded: false) && isStripUp(isFolded: true))
    model.showRadarHome()
    #expect(screen.radarWarning == tornado && !isStripUp(isFolded: false))
  }
}
