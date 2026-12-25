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

  // MARK: - The size for VoiceOver

  @Test
  func `after a step VoiceOver says which picture is up, and that the square's own can be asked for`() {
    #expect(L10n.Weather.Weather.Radar.further == "See further out")
    #expect(L10n.Weather.Weather.Radar.closer == "See closer")
    func spoken(_ page: WeatherRadarPage?) -> String {
      F.plain(WeatherCopy.radarSizeSpoken(page: page, now: F.now, calendar: F.calendar, locale: F.locale))
    }
    #expect(spoken(R.page(R.middle, [R.picture(R.middle)])) == "Picture from 11:08 PM · 12 min old")
    #expect(spoken(R.page(R.middle, [R.picture()])) == "Picture from 11:08 PM · 12 min old. Ask for radar")
    #expect(spoken(R.page(R.middle, [])) == "No recent radar. Ask for radar")
    #expect(spoken(nil) == "No recent radar")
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
  func `a size the person's zoom changed is not framed, and one VoiceOver changed is`() {
    func radar(_ square: MeshWXRadarTile) -> WeatherMapSubject {
      WeatherMapSubject(pageID: "here", focus: .radar, square: square)
    }
    var camera = WeatherMapCamera()
    camera.landed(radar(R.closest))
    camera.moved()
    var zoomed = camera
    zoomed.resized(to: R.middle, pageID: "here")
    zoomed.landed(radar(R.middle))
    #expect(zoomed.isHeld && zoomed.frameRequest == 1)
    // It holds the map by itself.
    var free = WeatherMapCamera()
    free.landed(radar(R.closest))
    free.resized(to: R.middle, pageID: "here")
    #expect(free.isHeld && free.framed == radar(R.middle))
    // Another page's square is another subject.
    var elsewhere = camera
    elsewhere.resized(to: R.middle, pageID: "at:32.777,-96.797")
    #expect(elsewhere.framed == radar(R.closest))

    camera.landed(radar(R.middle))
    #expect(!camera.isHeld && camera.frameRequest == 2)
  }

  // MARK: - Whose zoom it was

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
    var watch = WeatherMapZoomWatch()
    var subject = WeatherMapRadarTests.radarSubject

    mutating func land(_ subject: WeatherMapSubject? = nil) {
      if let subject { self.subject = subject }
      camera.landed(self.subject)
    }

    mutating func settle(_ pointsPerDegree: Double, height: Double = 243, longitude: Double = -97.7431) {
      watch.settled(WeatherMapRadarTests.room(pointsPerDegree, height: height, longitude: longitude), camera: camera)
    }

    mutating func begin() {
      watch.began(camera: camera)
      if !camera.isHeld { camera.moved() }
    }

    mutating func end() -> WeatherMapZoomWatch.Zoom? {
      watch.userSettled(camera: camera, subject: subject)
    }

    mutating func gesture(
      to pointsPerDegree: Double, height: Double = 243, longitude: Double = -97.7431
    ) -> WeatherMapZoomWatch.Zoom? {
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
  func `the app's own moves are never a zoom`() {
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
  func `a pan is never a zoom, whatever the square fills`() {
    for scale in [105.0, 20, 400] {
      var map = Self.framed()
      map.settle(scale)
      #expect(map.gesture(to: scale, longitude: -90) == nil)
      #expect(map.gesture(to: scale * 1.005, longitude: -85) == nil)
    }
  }

  @Test
  func `a pinch is a zoom with the room it ended in, and small ones are judged on where they end`() {
    var map = Self.framed()
    #expect(map.gesture(to: 50) == .init(room: Self.room(50), isZoomIn: false))
    #expect(map.gesture(to: 80) == .init(room: Self.room(80), isZoomIn: true))

    var small = Self.framed()
    #expect(small.gesture(to: 75) == .init(room: Self.room(75), isZoomIn: false))
    #expect(small.gesture(to: 55) == .init(room: Self.room(55), isZoomIn: false))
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
      #expect(map.gesture(to: 50)?.isZoomIn == false)
    }
  }

  @Test
  func `a zoom before the radar page is framed, or on another page, does not count`() {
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
  }

  @Test
  func `a pinch that interrupts the opening is measured from where the map was caught`() throws {
    var map = Map()
    map.settle(20)
    map.land()
    map.settle(90)
    let judged = map.gesture(to: 50)
    let zoom = try #require(judged)
    #expect(!zoom.isZoomIn)
    #expect(WeatherRadarFit.size(current: 0, place: R.austin, room: zoom.room, isZoomIn: false) == 1)
  }

  @Test
  func `a pinch whose drift a pan catches is counted, once`() {
    var map = Self.framed()
    map.begin()
    map.settle(50)
    map.begin()
    #expect(map.end() == .init(room: Self.room(50), isZoomIn: false))
    #expect(map.end() == nil)
    #expect(map.gesture(to: 50, longitude: -95) == nil)
  }

  @Test
  func `a wheel stroke that pauses gives a zoom each time`() {
    var map = Self.framed()
    map.begin()
    map.settle(80)
    #expect(map.end() == .init(room: Self.room(80), isZoomIn: false))
    map.settle(50)
    #expect(map.end() == .init(room: Self.room(50), isZoomIn: false))
  }

  @Test
  func `after a fold of a map held by hand a nudge does not count, and a real zoom does`() {
    var map = Self.framed()
    #expect(map.gesture(to: 100) != nil)
    // The room is seen anew when the next gesture ends.
    #expect(map.gesture(to: 100 / 1.05, height: 487) == nil)
    #expect(map.gesture(to: 100 / 1.3, height: 487) == .init(room: Self.room(100 / 1.3, height: 487), isZoomIn: false))
    // Once: the next small one counts again.
    #expect(map.gesture(to: 100 / 1.4, height: 487) != nil)

    // A map nobody moved is framed again by the fold.
    var free = Self.framed()
    free.settle(178, height: 487)
    #expect(free.gesture(to: 178 / 1.05, height: 487) != nil)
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
