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
  /// Ground from which a pan from Austin's own squares goes to the two under it.
  static let overHouston = MeshWXCoordinate(latitude: 29.9, longitude: -95.3)
  /// The middle of Austin's closest and middle squares.
  static let overAustin = MeshWXCoordinate(latitude: 30, longitude: -98)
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
        square: square, point: austin.coordinate, isHome: true,
        spot: WeatherRadarSpot(name: "Austin", coordinate: austin.coordinate, isPlace: true)
      ),
      tiles: tiles, now: F.now
    )
  }

  /// A map in a room of an ordinary phone. The closest square is framed at 105 points to a degree, the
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
    pageID: String = WeatherPage.myLocationID, now: Date = F.now, isRadioConnected: Bool = true
  ) -> WeatherPageBuild {
    let bot = WeatherBot(
      publicKey: Data([0x1D, 0x04]) + Data(repeating: 0x55, count: 30), name: "WX-AUS", latitude: 30.2672,
      longitude: -97.7431, lastAdvert: F.now
    )
    var state = WeatherBotState(botID: botID)
    state.radarTiles = tiles
    let snapshot = WeatherScreenSnapshot.make(
      WeatherScreenSnapshot.Inputs(
        states: [botID: state], bots: [bot], pick: nil, place: place, pageID: pageID, isRadioConnected: isRadioConnected,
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
    place: WeatherPlace? = austin, tiles: [WeatherStoredRadarTile] = [], alert: WeatherAlertItem? = nil,
    isRadioConnected: Bool = true
  ) -> WeatherToolModel {
    let model = WeatherToolModel()
    model.open(on: build(place: place, tiles: tiles, alert: alert, isRadioConnected: isRadioConnected))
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
  func `the Radar button is unlit after X with no picture, and lit with one`() throws {
    for (tiles, isLit) in [([], false), ([R.picture()], true)] {
      let model = R.model(tiles: tiles)
      let screen = try #require(model.screen)
      func lit() -> Bool {
        let layer = WeatherMapRadarLayer.make(
          page: screen.radarPage, isOn: model.mapShowsRadar, isPageOpen: model.mapFocus == .radar)
        return WeatherRadarButtonTap.isLit(
          isOn: model.mapShowsRadar, isPageOpen: model.mapFocus == .radar, hasPicture: layer?.picture != nil)
      }
      #expect(!lit())
      model.tapRadarButton()
      #expect(lit())
      model.closeRadar()
      #expect(lit() == isLit)
      // One tap brings the page and the square back.
      model.tapRadarButton()
      #expect(lit() && model.mapFocus == .radar)
      model.tapRadarButton()
      #expect(!lit() && !model.mapShowsRadar)
    }
    // A picture that comes later lights it.
    let late = R.model()
    late.tapRadarButton()
    late.closeRadar()
    late.land(R.build(tiles: [R.picture()]), isSelected: true)
    #expect(WeatherMapRadarLayer.make(page: late.screen?.radarPage, isOn: late.mapShowsRadar, isPageOpen: false)?.picture != nil)
  }

  @Test
  func `with its page open the Radar button says Radar, and closed the time of the picture`() {
    func text(isPageOpen: Bool) -> String {
      F.plain(WeatherCopy.radarButton(
        isOn: true, isPageOpen: isPageOpen, page: R.page(R.closest, [R.picture()]), now: F.now, calendar: F.calendar,
        locale: F.locale).text)
    }
    #expect(text(isPageOpen: true) == "Radar" && text(isPageOpen: false) == "11:08 PM")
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
    #expect(header(R.page(R.closest, [])) == ("Move the map to choose the area.", false))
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

  /// The panel on a phone whose screen is 786 points high between the safe areas, with one row under the button.
  private func heights(
    available: CGFloat = 786, header: CGFloat = 155, tallest: CGFloat = 0, details: CGFloat = 0, isLarge: Bool = false
  ) -> WeatherRadarPanelHeights {
    WeatherRadarPanelHeights(
      available: available, nominal: 155, header: header, tallestHeader: tallest, details: details,
      isAccessibilitySize: isLarge)
  }

  @Test
  func `the resting panel is one height in every state`() {
    for details: CGFloat in [0, 90, 240, 900] {
      #expect(heights(details: details).resting == 223)
      #expect(heights(details: details).camera(isOpen: false) == 223)
    }
    // Before it has been laid out too.
    #expect(heights(header: 0).resting == 223)
  }

  @Test
  func `the open panel is as tall as its details and leaves a room of 200`() {
    #expect(heights(details: 180).open == 403)
    for available: CGFloat in [786, 724, 593] {
      let long = heights(available: available, details: 900)
      let room = available - WeatherRadarPanelHeights.top - WeatherRadarPanelHeights.credits - long.open
      #expect(room == 200 && long.camera(isOpen: true) == long.open)
    }
  }

  @Test
  func `an answer does not change the camera's room`() {
    let before = heights()
    // A long refusal adds a row to the header, and the panel grows upward by it.
    let after = heights(header: 171, tallest: 171)
    #expect(after.resting == before.resting + 16)
    #expect(after.camera(isOpen: false) == before.camera(isOpen: false))
    #expect(heights(header: 171, details: 180).camera(isOpen: true) == heights(details: 180).camera(isOpen: true))
  }

  @Test
  func `without details there is one height`() {
    let only = heights()
    #expect(only.open == only.resting && only.camera(isOpen: true) == only.camera(isOpen: false))
    #expect(only.height(isOpen: false, drag: 300) == 223 && only.height(isOpen: false, drag: -300) == 223)
    #expect(!only.release(from: false, predicted: 900))
  }

  @Test
  func `release takes the nearer height, and nothing blank is pulled up`() {
    let panel = heights(details: 200)
    #expect(panel.release(from: false, predicted: 101) && !panel.release(from: false, predicted: 99))
    #expect(!panel.release(from: true, predicted: -101) && panel.release(from: true, predicted: -99))
    #expect(panel.height(isOpen: false, drag: 60) == 283)
    #expect(panel.height(isOpen: false, drag: 500) == panel.open && panel.height(isOpen: true, drag: 40) == panel.open)
  }

  @Test
  func `at the largest text the room is 200 or half`() {
    // 490 of 786 leave 200, and on a short screen half is more.
    #expect(heights(header: 700, isLarge: true).resting == 490)
    #expect(heights(available: 500, header: 700, isLarge: true).resting == 250)
    #expect(heights(header: 300, isLarge: true).resting == 368)
    // Open, the details may cover the map, and the camera stays.
    let open = heights(header: 300, tallest: 300, details: 900, isLarge: true)
    #expect(open.open == 730 && open.camera(isOpen: true) == open.resting)
  }

  @Test
  func `at the largest text an ask and its answer do not change the camera's room once the tallest header has been seen`() {
    let seen = heights(header: 340, tallest: 340, isLarge: true).camera(isOpen: false)
    for header: CGFloat in [300, 340, 280] {
      #expect(heights(header: header, tallest: 340, isLarge: true).camera(isOpen: false) == seen)
    }
  }

  @Test
  func `the panel at the side is as tall as what it holds, at most as it is on the other pages`() {
    #expect(heights(header: 140, details: 200).card == 352)
    #expect(heights(header: 140, details: 2000).card == 774 && heights(header: 0).card == 774)
  }

  @Test
  func `a phone on its side has the panel at the side, upright and in a narrow window it is at the foot`() {
    func layout(_ width: CGFloat, _ height: CGFloat) -> WeatherMapLayout {
      .make(size: CGSize(width: width, height: height), wholeHeight: height + 74, nominal: 155)
    }
    #expect(layout(667, 343).isWide && layout(667, 343).panelWidth < 301)
    #expect(!layout(375, 593).isWide && !layout(507, 860).isWide && !layout(430, 786).isWide)
    #expect(layout(750, 340) == WeatherMapLayout(isWide: true, panelWidth: 380) && layout(1024, 900).isWide)
  }

  @Test
  func `the keyboard does not turn the layout of an upright phone`() {
    // 593 points between the safe areas, 260 of them under the keyboard.
    let small = WeatherMapLayout.make(size: CGSize(width: 375, height: 333), wholeHeight: 667, nominal: 155)
    #expect(!small.isWide)
    let onItsSide = WeatherMapLayout.make(size: CGSize(width: 667, height: 130), wholeHeight: 375, nominal: 155)
    #expect(onItsSide.isWide)
  }

  @Test
  func `a tap on the map does nothing on the radar page, and works on the others`() {
    #expect(!WeatherMapTap.counts(on: .radar, showsAlerts: true))
    #expect(WeatherMapTap.counts(on: .list, showsAlerts: true) && WeatherMapTap.counts(on: .states, showsAlerts: true))
    #expect(!WeatherMapTap.counts(on: .list, showsAlerts: false))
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
  func `a borrowed picture has an edge round its known ground and no gray`() {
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
    #expect(drawn.map(\.id) == ["radar-2", "radar-edge"])
    #expect(WeatherRadarDrawing.mapOverlays(layer([half])).first?.features.isEmpty == false, "its own square is gray there")
  }

  @Test
  func `with nothing held nothing is drawn`() {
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
  func `the radar is always the same six overlays in one order`() {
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
    // The page's square is the frame on the screen.
    #expect(drawn(layer([])) == [])
    #expect(drawn(layer([R.picture(wet: [])])) == [])
    #expect(drawn(layer([partial])) == ["radar-unknown", "radar-3"])
    #expect(drawn(layer([R.picture()], of: R.middle)) == ["radar-2", "radar-edge"])
    #expect(drawn(layer([R.picture()], of: R.middle, isOpen: false)) == ["radar-2", "radar-edge"])

    // The paint of an empty level is the paint it has with cells: a changed paint is made again, on top.
    let empty = WeatherRadarDrawing.mapOverlays(nil)
    let full = WeatherRadarDrawing.mapOverlays(layer([R.picture(wet: [.light, .moderate, .heavy])]))
    #expect(empty.map(\.paint) == full.map(\.paint))
    #expect(WeatherRadarDrawing.mapOverlays(layer([partial])).map(\.paint) == empty.map(\.paint))
  }

  // MARK: - The scenery

  private func key(
    _ focus: WeatherMapFocus = .list, alerts: [WeatherAlertItem] = [], mapOnly: [WeatherMapList.MapOnly] = [],
    isMapOld: Bool = false, states: [String] = ["TX"], showsAlerts: Bool = true, radar: WeatherMapRadarLayer? = nil
  ) -> WeatherMapSceneKey {
    WeatherMapSceneKey(
      alerts: alerts, mapOnly: mapOnly, isMapOld: isMapOld,
      selection: WeatherAreaSelection(isWholeCountry: false, states: states), showsAlerts: showsAlerts,
      drawsRadar: radar != nil || focus == .radar, radarSquare: focus == .radar ? nil : radar?.outline, place: R.austin,
      subject: WeatherMapSubject(pageID: "here", focus: focus)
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

  @Test
  func `alerts on the radar page are one gray, old ones fainter, with ids of their own`() async throws {
    let tornado = try R.alert("TO.W")
    let severe = try R.alert("SV.W", etn: 3, isHere: false)
    let shaded = [WeatherMapList.MapOnly(event: tornado.warning.event, codes: ["TXC453"], builtAt: .distantPast)]
    var seen: Set<String> = []
    for isMapOld in [false, true] {
      let made = await scenery(key(.radar, alerts: [tornado, severe], mapOnly: shaded, isMapOld: isMapOld, radar: layer([])))
      #expect(made.alerts.count == 3 && made.drawsRadar)
      for overlay in made.alerts {
        guard case let .weightedLine(line) = overlay.paint else {
          Issue.record("\(overlay.id) is not a line")
          continue
        }
        let isOld = isMapOld && overlay.id.contains("shaded")
        #expect(line.color == UIColor(white: 0.5, alpha: 1) && line.width == 1...1)
        #expect(line.opacity == (isOld ? 0.3...0.3 : 0.6...0.6), "\(overlay.id)")
        #expect(overlay.id.contains(isOld ? "old-radar-page" : "plain-radar-page"))
        seen.insert(overlay.id)
      }
      // Off, there are none. The six of the radar are still under where they would be.
      let off = await scenery(key(.radar, alerts: [tornado], isMapOld: isMapOld, showsAlerts: false, radar: layer([])))
      #expect(off.alerts.isEmpty)
      let ids = made.drawing(radar: WeatherRadarDrawing.mapOverlays(nil)).overlays.map(\.id)
      #expect(Array(ids.dropFirst().prefix(6)) == Self.layerIDs)
      // The other pages keep their colors, under other ids.
      let list = await scenery(key(alerts: [tornado, severe], mapOnly: shaded, isMapOld: isMapOld, radar: layer([R.picture()])))
      #expect(Set(list.alerts.map(\.id)).isDisjoint(with: seen))
    }
  }

  private func box(_ tile: MeshWXRadarTile) -> WeatherMapBounds {
    WeatherMapBounds(
      minLatitude: tile.south, maxLatitude: tile.north, minLongitude: tile.west, maxLongitude: tile.east
    )
  }

  @Test
  func `the drawing of the radar page has no box, and the picture's is framed while the alerts are off`() async throws {
    #expect(await scenery(key(.radar, radar: layer([]))).bounds == nil)
    #expect(await scenery(key(.radar, showsAlerts: false, radar: layer([R.picture()], of: R.middle))).bounds == nil)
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
    let list = WeatherMapSubject(pageID: "here", focus: .list, chosen: nil)
    let texas = WeatherAreaSelection(isWholeCountry: false, states: ["TX"])
    #expect(list != WeatherMapSubject(pageID: "here", focus: .list, chosen: texas))
    #expect(WeatherMapSubject(pageID: "here", focus: .states, chosen: texas) != WeatherMapSubject(pageID: "here", focus: .states))
    // Every square of the radar page is the same one: a pan does not draw the alerts again.
    let radar = WeatherMapSubject(pageID: "here", focus: .radar)
    #expect(radar == WeatherMapSubject(pageID: "here", focus: .radar, chosen: texas))
    #expect(radar != WeatherMapSubject(pageID: "at:32.777,-96.797", focus: .radar))
    #expect(radar != WeatherMapSubject(pageID: "here", focus: .radar, openings: 1))
    #expect(radar != list)
    let alert = WeatherMapFocus.alert(try R.alert("TO.W").identity)
    #expect(WeatherMapSubject(pageID: "here", focus: alert, chosen: texas) == WeatherMapSubject(pageID: "here", focus: alert))
  }

  @Test
  func `a map moved by hand stays until something else is opened`() throws {
    let list = WeatherMapSubject(pageID: "here", focus: .list)
    let states = WeatherMapSubject(pageID: "here", focus: .states)
    var camera = WeatherMapCamera()
    camera.landed(list)
    #expect(camera.frameRequest == 1)
    camera.moved()
    #expect(camera.isHeld)
    camera.landed(list)
    #expect(camera.isHeld && camera.frameRequest == 1)
    camera.landed(states)
    #expect(!camera.isHeld && camera.frameRequest == 2)
    camera.moved()
    camera.recenter()
    #expect(!camera.isHeld && camera.frameRequest == 3)
    // The radar page's drawing moves nothing: its map goes to the square by itself.
    camera.landed(WeatherMapSubject(pageID: "here", focus: .radar))
    #expect(camera.frameRequest == 3 && camera.framed?.focus == .radar)
  }

  // MARK: - Where the person left the map

  /// The map over Austin.
  private static func room(_ pointsPerDegree: Double, longitude: Double = -98) -> WeatherRadarRoom {
    R.room(pointsPerDegree, over: MeshWXCoordinate(latitude: 30, longitude: longitude))
  }

  /// The person's gestures as the shared map reports them.
  @MainActor
  private struct Gestures {
    var camera = WeatherMapCamera()
    var watch = WeatherMapRestWatch()
    var subject = WeatherMapSubject(pageID: "here", focus: .radar)

    mutating func settle(_ pointsPerDegree: Double, longitude: Double = -98) {
      watch.settled(WeatherMapRadarTests.room(pointsPerDegree, longitude: longitude), padding: .zero)
    }

    mutating func end() -> WeatherMapRest? { watch.userSettled(camera: camera, subject: subject) }

    mutating func gesture(to pointsPerDegree: Double, longitude: Double = -98) -> WeatherMapRest? {
      watch.began(camera: camera)
      settle(pointsPerDegree, longitude: longitude)
      return end()
    }
  }

  @Test
  func `a rest says where the gesture began, and whether it was a zoom`() {
    var map = Gestures()
    #expect(map.end() == nil, "nothing was touched")
    // On a map that had not come to rest before, there is no beginning.
    let first = map.gesture(to: 105, longitude: -97)
    #expect(first == WeatherMapRest(room: Self.room(105, longitude: -97), isZoom: false, start: nil))
    let pan = map.gesture(to: 105.5, longitude: -95)
    #expect(pan?.isZoom == false && pan?.start?.longitude == -97)
    #expect(map.gesture(to: 50, longitude: -95)?.isZoom == true)
    #expect(map.gesture(to: 80, longitude: -95)?.isZoom == true)
    // On another page it is nothing to the radar.
    map.subject = WeatherMapSubject(pageID: "here", focus: .list)
    #expect(map.gesture(to: 20) == nil)
  }

  @Test
  func `a gesture that catches a drift is judged with it, from where the first began`() {
    var map = Gestures()
    map.settle(105)
    map.watch.began(camera: map.camera)
    map.settle(50, longitude: -96)
    // The finger is down again before the shared map tells of the rest.
    map.watch.began(camera: map.camera)
    #expect(map.watch.isMoving && map.end() == nil)
    map.settle(50, longitude: -95)
    let whole = map.end()
    #expect(whole == WeatherMapRest(
      room: Self.room(50, longitude: -95), isZoom: true, start: MeshWXCoordinate(latitude: 30, longitude: -98)))
    // Once: the next one begins there.
    let next = map.gesture(to: 50, longitude: -94)
    #expect(next?.isZoom == false && next?.start?.longitude == -95)
  }

  @Test
  func `a wheel stroke that pauses gives a zoom each time`() {
    var map = Gestures()
    map.settle(105)
    map.watch.began(camera: map.camera)
    for scale in [80.0, 50] {
      map.settle(scale)
      let rest = map.end()
      #expect(rest?.isZoom == true && rest?.room.pointsPerDegree == scale)
    }
  }

  @Test
  func `a gesture under way when the app frames the map does nothing, and the next one counts`() {
    for settlesFirst in [false, true] {
      var map = Gestures()
      map.settle(40)
      map.watch.began(camera: map.camera)
      if settlesFirst { map.settle(20) }
      map.camera.recenter()
      if !settlesFirst { map.settle(20) }
      #expect(map.end() == nil)
      map.settle(105)
      #expect(map.gesture(to: 50)?.isZoom == true)
    }
  }

  // MARK: - The room

  private static let phone = CGSize(width: 393, height: 852)
  private static let safeArea = UIEdgeInsets(top: 103, left: 0, bottom: 34, right: 0)
  private static let half = UIEdgeInsets(top: 163, left: 16, bottom: 446, right: 16)
  private static let folded = UIEdgeInsets(top: 163, left: 16, bottom: 294, right: 16)

  private func isNear(_ one: MeshWXCoordinate, _ other: MeshWXCoordinate) -> Bool {
    let across = one.longitude - other.longitude
    return abs(one.latitude - other.latitude) < 1e-6 && abs(across - (across / 360).rounded() * 360) < 1e-6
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

  /// What a box looks like once the map has framed it between these edges.
  private static func framed(_ box: WeatherMapBounds, padding: UIEdgeInsets, size: CGSize) -> WeatherRadarRoom {
    let rect = WeatherAlertMapView.roomRect(bounds: CGRect(origin: .zero, size: size), padding: padding, safeArea: .zero)
    let (south, north) = (WeatherMapMercator.up(box.minLatitude), WeatherMapMercator.up(box.maxLatitude))
    return WeatherRadarRoom(
      width: rect.width, height: rect.height,
      pointsPerDegree: min(rect.width / (box.maxLongitude - box.minLongitude), rect.height / (north - south)),
      middle: MeshWXCoordinate(
        latitude: WeatherMapMercator.latitude((south + north) / 2), longitude: (box.minLongitude + box.maxLongitude) / 2)
    )
  }

  // MARK: - The frame

  /// A screen, its safe area, and the frame of Austin's closest square on it.
  private static let screens: [(size: CGSize, safeArea: UIEdgeInsets, frame: CGSize?)] = [
    (CGSize(width: 430, height: 932), UIEdgeInsets(top: 112, left: 0, bottom: 34, right: 0), CGSize(width: 394, height: 455)),
    (CGSize(width: 402, height: 874), UIEdgeInsets(top: 116, left: 0, bottom: 34, right: 0), CGSize(width: 351, height: 405)),
    (CGSize(width: 375, height: 667), UIEdgeInsets(top: 74, left: 0, bottom: 0, right: 0), CGSize(width: 237, height: 274)),
    // On its side, on a phone and on one with a notch, and a tablet.
    (CGSize(width: 667, height: 375), UIEdgeInsets(top: 32, left: 0, bottom: 0, right: 0), nil),
    (CGSize(width: 844, height: 390), UIEdgeInsets(top: 32, left: 47, bottom: 21, right: 47), nil),
    (CGSize(width: 1366, height: 1024), UIEdgeInsets(top: 74, left: 0, bottom: 20, right: 0), nil)
  ]

  private static func course(_ target: WeatherMapTarget?, on screen: (size: CGSize, safeArea: UIEdgeInsets, frame: CGSize?))
    -> (course: WeatherRadarCourse, layout: WeatherMapLayout) {
    let inside = CGRect(origin: .zero, size: screen.size).inset(by: screen.safeArea).size
    let layout = WeatherMapLayout.make(size: inside, wholeHeight: screen.size.height, nominal: 155)
    let panel = WeatherRadarPanelHeights(available: inside.height, nominal: 155, header: 155)
    let padding = WeatherRadarPanelHeights.padding(
      safeArea: screen.safeArea, layout: layout, panel: panel.camera(isOpen: false))
    return (WeatherRadarCourse(target: target, pageID: "here", padding: padding, size: screen.size), layout)
  }

  @Test
  func `the frame is inside the room and centered`() throws {
    for screen in Self.screens {
      for south in [24.0, 30, 47, 65] {
        for zoom in 0...2 {
          for farScale in [nil, 4.0] {
            let square = MeshWXRadarTile(south: south, west: -100, zoom: zoom)
            let target = WeatherMapTarget(square: square, farScale: farScale)
            let (course, layout) = Self.course(target, on: screen)
            let frame = try #require(WeatherRadarFrame.rect(target, in: course.room))
            #expect(course.room.insetBy(dx: -1e-6, dy: -1e-6).contains(frame))
            #expect(abs(frame.midX - course.room.midX) < 1e-6 && abs(frame.midY - course.room.midY) < 1e-6)
            // Clear of the panel at the side.
            if layout.isWide { #expect(frame.minX >= screen.safeArea.left + layout.panelWidth + 12) }
          }
        }
      }
      let (course, layout) = Self.course(WeatherMapTarget(square: R.closest), on: screen)
      let frame = try #require(course.target.flatMap { WeatherRadarFrame.rect($0, in: course.room) })
      if let expected = screen.frame {
        #expect(!layout.isWide && course.room.height >= 200)
        #expect(abs(frame.width - expected.width) <= 1 && abs(frame.height - expected.height) <= 1, "\(frame)")
      } else {
        #expect(layout.isWide && course.room.height > 150)
      }
    }
    // A very small window has none.
    let small = CGRect(x: 0, y: 0, width: 300, height: 50)
    #expect(WeatherRadarFrame.rect(WeatherMapTarget(square: R.closest), in: small) == nil)
  }

  @Test
  func `the target box framed gives the square its frame`() throws {
    let exact = [24.0, 30, 47, 65].flatMap { south in
      (0...2).map { WeatherMapTarget(square: MeshWXRadarTile(south: south, west: -100, zoom: $0)) }
    }
    // Seattle, Anchorage, Honolulu, and one that ends at 180 degrees.
    let far = [(44.0, -124.0), (56, -156), (16, -160), (48, 172), (48, -180)].flatMap { south, west in
      [1.5, 2.4, 4, 7, 10].map {
        WeatherMapTarget(square: MeshWXRadarTile(south: south, west: west, zoom: 2), farScale: $0)
      }
    }
    for screen in Self.screens {
      for target in exact + far {
        let course = Self.course(target, on: screen).course
        let box = try #require(WeatherAlertMapView.box(
          drawing: nil, target: target, framesTargetOnly: true, size: course.size, padding: course.padding))
        #expect(CLLocationCoordinate2DIsValid(box.mapLibre.sw) && CLLocationCoordinate2DIsValid(box.mapLibre.ne))
        let seen = Self.framed(box, padding: course.padding, size: course.size)
        #expect(isNear(seen.middle, WeatherRadarFit.middle(of: target.square)))
        if let farScale = target.farScale { #expect(abs(seen.pointsPerDegree - farScale) < 1e-6) }
        #expect(WeatherRadarFrame.isFramed(target, seen: seen, in: course.room) == true)
      }
    }
  }

  @Test
  func `frame and ground are compared to within two points`() {
    let target = WeatherMapTarget(square: R.closest)
    let course = Self.course(target, on: Self.screens[0]).course
    let middle = WeatherRadarFit.middle(of: R.closest)
    func isFramed(off points: Double, scale: Double = 197, height: Double? = nil) -> Bool? {
      let room = WeatherRadarRoom(
        width: course.room.width, height: height ?? course.room.height, pointsPerDegree: scale,
        middle: MeshWXCoordinate(latitude: middle.latitude, longitude: middle.longitude + points / scale + 360))
      return WeatherRadarFrame.isFramed(target, seen: room, in: course.room)
    }
    #expect(isFramed(off: 0) == true && isFramed(off: 1.9) == true && isFramed(off: 2.5) == false)
    #expect(isFramed(off: 0, scale: 200) == false)
    // Seen in a room of another size it says nothing.
    #expect(isFramed(off: 50, height: 100) == nil)
  }

  @Test
  func `a square that reaches past the end of the map is framed too`() throws {
    let target = WeatherMapTarget(square: MeshWXRadarTile(south: 80, west: -100, zoom: 2))
    for screen in Self.screens {
      let course = Self.course(target, on: screen).course
      // As the map frames it: as high as its part up to the end of the map.
      var seen = WeatherRadarRoom(
        width: course.room.width, height: course.room.height, pointsPerDegree: 1,
        middle: WeatherRadarFit.middle(of: target.square))
      seen.pointsPerDegree = try #require(WeatherRadarFit.scale(of: target.square, in: seen))
      #expect(WeatherRadarFrame.isFramed(target, seen: seen, in: course.room) == true)
    }
  }

  @Test
  func `the frame keeps its place under the finger, and goes to its new size when the map sets out`() throws {
    let room = Self.course(nil, on: Self.screens[0]).course.room
    let old = try #require(WeatherRadarFrame.rect(WeatherMapTarget(square: R.closest), in: room))
    let north = WeatherMapTarget(square: MeshWXRadarTile(south: 45, west: -98, zoom: 0))
    let new = try #require(WeatherRadarFrame.rect(north, in: room))
    #expect(old != new)
    func shown(_ target: WeatherMapTarget, _ phase: WeatherRadarMotion.Phase, seen: WeatherRadarRoom? = nil) -> CGRect? {
      WeatherRadarFrame.shown(target, phase: phase, seen: seen, in: room, last: old)
    }
    #expect(shown(north, .moving) == old && shown(north, .waiting) == old)
    #expect(shown(north, .gliding) == new && shown(north, .still) == new)
    // Far out the map has the scale already.
    let far = WeatherMapTarget(square: R.widest, farScale: 10)
    let small = try #require(shown(far, .waiting))
    #expect(abs(small.width - 80) < 1e-6 && abs(small.midX - old.midX) < 1e-6 && shown(far, .moving) == old)
    // Where the map could not bring the square into the middle, the frame is drawn round the square.
    let seen = WeatherRadarRoom(
      width: room.width, height: room.height, pointsPerDegree: new.width / 2,
      middle: MeshWXCoordinate(latitude: WeatherRadarFit.middle(of: north.square).latitude, longitude: -96.8))
    let there = try #require(shown(north, .still, seen: seen))
    #expect(abs(there.midX - (new.midX - 0.2 * new.width / 2)) < 1e-6 && abs(there.width - new.width) < 1e-6)
    // A map that is not there at all, closer in than the square: the frame stays in sight.
    var close = seen
    close.pointsPerDegree *= 8
    #expect(shown(north, .still, seen: close) == new)
    // Never without one: also before anything was drawn.
    #expect(WeatherRadarFrame.shown(north, phase: .moving, seen: nil, in: room, last: nil) == new)
  }

  @Test
  func `the ground outside is dimmed by what the map looks like`() {
    #expect(WeatherRadarFrame.dimming(style: .standard, isDarkBasemap: false) == 0.35)
    #expect(WeatherRadarFrame.dimming(style: .topo, isDarkBasemap: false) == 0.35)
    #expect(WeatherRadarFrame.dimming(style: .standard, isDarkBasemap: true) == 0.5)
    #expect(WeatherRadarFrame.dimming(style: .satellite, isDarkBasemap: false) == 0.45)
  }

  // MARK: - The map as the page moves it

  /// The canvas without its views: the page's own model, camera and watch, a map that goes where it is asked to, and
  /// the passes in which SwiftUI hands one to the other.
  @MainActor
  private final class Canvas {
    let model: WeatherToolModel
    var camera = WeatherMapCamera()
    var watch = WeatherMapRestWatch()
    var details: CGFloat = 200
    /// What the map shows.
    private(set) var seen: WeatherRadarRoom
    /// How often the map was sent somewhere, and to which square last.
    private(set) var frames = 0
    private(set) var target: WeatherMapTarget?
    /// The box of the drawing on the map.
    var drawing: WeatherMapBounds?
    /// The map ignores what it is asked.
    var isStuck = false
    /// A finger that touches the map stops it here, as a part of the way.
    var stopsAt: Double?
    private var last: WeatherRadarCourse?
    private var lastRequest = 0
    private let size = WeatherMapRadarTests.screens[0].size

    init(_ model: WeatherToolModel) {
      self.model = model
      seen = WeatherMapRadarTests.R.room(105)
    }

    var motion: WeatherRadarMotion { model.radarMotion }
    var isRadarPage: Bool { model.mapFocus == .radar }

    var course: WeatherRadarCourse {
      let look = isRadarPage ? model.radarLook(forPageID: model.selectedPageID) : nil
      let hasDetails = model.screen?.hasRadarDetails == true
      let panel = WeatherRadarPanelHeights(
        available: 786, nominal: 155, header: 155, details: hasDetails ? details : 0)
      var course = WeatherMapRadarTests.course(look.map(WeatherMapTarget.init), on: WeatherMapRadarTests.screens[0]).course
      course.padding.bottom = isRadarPage ? panel.camera(isOpen: model.isRadarOpen) + 34 + 36 : 486
      course.openings = model.mapOpenings
      course.cuts = motion.cuts
      return course
    }

    /// SwiftUI has seen the changes.
    func update() {
      for _ in 0..<3 {
        let new = course
        let phase = motion.phase
        let target = phase == .gliding || phase == .still ? new.target : nil
        let isNewRoom = last.map { $0.padding != new.padding } ?? false
        if isNewRoom || lastRequest != camera.frameRequest {
          let isAsked = lastRequest != camera.frameRequest
          lastRequest = camera.frameRequest
          let box = WeatherAlertMapView.box(
            drawing: drawing, target: target, framesTargetOnly: isRadarPage, size: size, padding: new.padding)
          if let box, isAsked || target != nil || !camera.isHeld {
            frames += 1
            self.target = target
            if !isStuck, !watch.isMoving {
              let end = WeatherMapRadarTests.framed(box, padding: new.padding, size: size)
              let part = stopsAt ?? 1
              seen.pointsPerDegree *= pow(end.pointsPerDegree / seen.pointsPerDegree, part)
              seen.middle.latitude += (end.middle.latitude - seen.middle.latitude) * part
              seen.middle.longitude += (end.middle.longitude - seen.middle.longitude) * part
              (seen.width, seen.height) = (end.width, end.height)
            }
            if target != nil { motion.glide() }
          }
        }
        if last != new { motion.steer(from: last, to: new, camera: &camera) }
        last = new
      }
    }

    /// The finger comes down and moves the map.
    func drag(east spans: Double = 0, scale: Double? = nil) {
      watch.began(camera: camera)
      if !camera.isHeld || camera.isParked { camera.moved() }
      if isRadarPage { motion.beginMoving() }
      update()
      let square = model.radarSquare(forPageID: model.selectedPageID)?.spanDegrees ?? 2
      seen = room(at: course.padding)
      seen.middle.longitude += spans * square
      if let scale { seen.pointsPerDegree = scale }
    }

    /// The map as it lies, in the room it has now.
    private func room(at padding: UIEdgeInsets) -> WeatherRadarRoom {
      let rect = WeatherAlertMapView.roomRect(bounds: CGRect(origin: .zero, size: size), padding: padding, safeArea: .zero)
      var room = seen
      (room.width, room.height) = (rect.width, rect.height)
      return room
    }

    /// The map stops, and the shared map tells of it: at once, and of the person's gesture a moment later.
    func rest(isGesture: Bool = true) {
      seen = room(at: course.padding)
      watch.settled(seen, padding: course.padding)
      switch motion.phase {
      case .waiting: motion.beginWaiting()
      case .gliding: endGlide()
      case .moving, .still: break
      }
      if isGesture, !watch.isMoving {
        let rest = watch.userSettled(camera: camera, subject: WeatherMapSubject(pageID: model.selectedPageID, focus: model.mapFocus))
        if isRadarPage { model.followMap(rest, forPageID: model.selectedPageID) }
      }
      update()
    }

    func endWait() {
      if motion.endWait(course: course, watch: watch, camera: &camera) { model.radarCameToRest(forPageID: model.selectedPageID) }
      update()
    }

    /// The move has come to rest, or half a second has gone by without one.
    func endGlide() {
      if motion.endGlide(course: course, watch: watch, camera: &camera) { model.radarCameToRest(forPageID: model.selectedPageID) }
      update()
    }

    /// The page opened and the map on its square.
    static func open(_ model: WeatherToolModel) -> Canvas {
      let canvas = Canvas(model)
      canvas.update()
      model.openMap(.radar)
      canvas.update()
      canvas.rest(isGesture: false)
      return canvas
    }

    var isFramed: Bool { course.isFramed(on: watch) == true }
    var square: MeshWXRadarTile? { model.radarSquare(forPageID: model.selectedPageID) }
    /// What the buttons go by.
    var canAsk: Bool { model.screen?.canAskRadar == true }

    /// The frame on the screen.
    var shown: CGRect? {
      let course = course
      return course.target.flatMap {
        WeatherRadarFrame.shown($0, phase: motion.phase, seen: watch.room(for: course.padding), in: course.room, last: nil)
      }
    }

    func closeRadar() {
      model.closeRadar(on: model.selectedPageID, camera: &camera, watch: &watch)
      update()
    }

    /// The Radar button with the page closed.
    func openRadar() {
      model.openRadar(
        on: model.selectedPageID, camera: camera, watch: watch,
        resting: WeatherMapRadarTests.course(nil, on: WeatherMapRadarTests.screens[0]).course.padding,
        present: course.padding)
      update()
    }
  }

  @Test
  func `the page opens with the square in its frame`() {
    let canvas = Canvas.open(R.model())
    #expect(canvas.motion.phase == .still && canvas.isFramed && canvas.square == R.closest && canvas.canAsk)
  }

  @Test
  func `a pan goes through its phases to the next square, and asks are off until still`() {
    let canvas = Canvas.open(R.model())
    let frames = canvas.frames
    canvas.drag(east: 0.13)
    #expect(canvas.motion.phase == .moving && !canvas.canAsk)
    canvas.rest()
    // The square is decided, and the map has not gone there yet.
    #expect(canvas.motion.phase == .waiting && !canvas.canAsk && canvas.frames == frames)
    let next = MeshWXRadarTile(south: 29, west: -98, zoom: 0)
    #expect(canvas.square == next)
    canvas.endWait()
    #expect(canvas.motion.phase == .gliding && !canvas.canAsk && canvas.frames == frames + 1)
    canvas.rest(isGesture: false)
    #expect(canvas.motion.phase == .still && canvas.canAsk && canvas.isFramed && canvas.square == next)
    // Its own move is not judged as one of the person's.
    canvas.endWait()
    canvas.endGlide()
    #expect(canvas.motion.phase == .still && canvas.frames == frames + 1 && canvas.square == next)
  }

  @Test
  func `a nudge that keeps the square still brings the map back`() {
    let canvas = Canvas.open(R.model())
    let frames = canvas.frames
    canvas.drag(east: 0.1)
    canvas.rest()
    #expect(canvas.square == R.closest && !canvas.isFramed)
    canvas.endWait()
    canvas.rest(isGesture: false)
    #expect(canvas.isFramed && canvas.frames == frames + 1 && canvas.canAsk)
    // One that leaves the square in its frame has nothing to bring back.
    canvas.drag(east: 0.001)
    canvas.rest()
    canvas.endWait()
    #expect(canvas.motion.phase == .still && canvas.frames == frames + 1)
  }

  @Test
  func `a chain of flicks waits after each, and the map goes once`() {
    let canvas = Canvas.open(R.model())
    let frames = canvas.frames
    canvas.drag(east: 0.4)
    canvas.rest()
    let waits = canvas.motion.waits
    canvas.drag(east: 0.4)
    #expect(canvas.motion.phase == .moving)
    // The wait of the first is over, and nothing moves under the finger.
    canvas.endWait()
    #expect(canvas.motion.phase == .moving && canvas.frames == frames)
    canvas.rest()
    #expect(canvas.motion.waits > waits && canvas.frames == frames)
    // A mouse wheel rests again and again.
    canvas.rest(isGesture: false)
    #expect(canvas.motion.phase == .waiting && canvas.motion.waits > waits + 1)
    canvas.endWait()
    canvas.rest(isGesture: false)
    #expect(canvas.frames == frames + 1 && canvas.isFramed)
    #expect(canvas.square == MeshWXRadarTile(south: 29, west: -97, zoom: 0))
  }

  @Test
  func `a glide without a rest ends too, and one that missed is tried once more`() {
    let canvas = Canvas.open(R.model())
    canvas.drag(east: 0.4)
    canvas.rest()
    canvas.isStuck = true
    canvas.endWait()
    let frames = canvas.frames
    canvas.endGlide()
    #expect(canvas.motion.phase == .gliding && canvas.frames == frames + 1)
    canvas.endGlide()
    #expect(canvas.motion.phase == .still && canvas.canAsk && canvas.frames == frames + 1)
  }

  @Test
  func `a glide that a touch stops halfway goes on until the square is in its frame`() {
    let canvas = Canvas.open(R.model())
    // Zoomed in to the streets, and the map is touched again and again on its way out.
    canvas.drag(scale: 197 * 32)
    canvas.rest()
    canvas.stopsAt = 0.3
    canvas.endWait()
    for touch in 1...4 {
      canvas.rest(isGesture: false)
      #expect(canvas.motion.phase == .gliding && !canvas.canAsk && !canvas.isFramed, "touch \(touch)")
    }
    canvas.stopsAt = nil
    canvas.rest(isGesture: false)
    canvas.rest(isGesture: false)
    #expect(canvas.motion.phase == .still && canvas.isFramed && canvas.canAsk)
  }

  @Test
  func `a glide that was caught does not use up the second try of the next one`() {
    let canvas = Canvas.open(R.model())
    canvas.drag(scale: 197 * 32)
    canvas.rest()
    canvas.isStuck = true
    canvas.endWait()
    canvas.endGlide()
    #expect(canvas.motion.phase == .gliding)
    canvas.drag()
    canvas.rest()
    canvas.endWait()
    // The first miss of this one, on the same square and the same map.
    canvas.endGlide()
    #expect(canvas.motion.phase == .gliding)
    canvas.isStuck = false
    canvas.camera.recenter()
    canvas.update()
    canvas.rest(isGesture: false)
    #expect(canvas.isFramed && canvas.canAsk)
  }

  @Test
  func `home while the map still drifts is not done before the square is in its frame`() throws {
    let canvas = Canvas.open(R.model())
    canvas.drag(east: 6)
    canvas.model.showRadarHome()
    canvas.update()
    #expect(canvas.motion.phase == .gliding)
    // The drift outlasts the wait for a rest, more than once.
    for _ in 0..<3 {
      let glides = canvas.motion.glides
      canvas.endGlide()
      #expect(canvas.motion.phase == .gliding && !canvas.canAsk && canvas.motion.glides > glides)
      let shown = try #require(canvas.shown)
      #expect(abs(shown.midX - canvas.course.room.midX) < 1e-6)
    }
    canvas.rest(isGesture: false)
    #expect(canvas.motion.phase == .gliding && !canvas.canAsk)
    canvas.rest(isGesture: false)
    #expect(canvas.motion.phase == .still && canvas.isFramed && canvas.square == R.closest)
  }

  @Test
  func `a finger that catches the glide has the map`() {
    let canvas = Canvas.open(R.model())
    canvas.drag(east: 0.5)
    canvas.rest()
    canvas.endWait()
    let frames = canvas.frames
    canvas.drag(east: 0.5)
    canvas.endGlide()
    #expect(canvas.motion.phase == .moving && canvas.frames == frames)
    canvas.rest()
    canvas.endWait()
    canvas.rest(isGesture: false)
    #expect(canvas.isFramed && canvas.canAsk)
  }

  @Test
  func `a room change in moving or waiting frames nothing, and in still the same square again`() {
    let canvas = Canvas.open(R.model(tiles: [R.picture()]))
    let frames = canvas.frames
    canvas.model.isRadarOpen = true
    canvas.update()
    #expect(canvas.motion.phase == .gliding && canvas.frames == frames + 1 && canvas.target?.square == R.closest)
    canvas.rest(isGesture: false)
    #expect(canvas.isFramed && canvas.canAsk)

    canvas.drag(east: 0.05)
    canvas.details = 150
    canvas.update()
    #expect(canvas.frames == frames + 1)
    canvas.rest()
    canvas.details = 100
    canvas.update()
    #expect(canvas.motion.phase == .waiting && canvas.frames == frames + 1)
    canvas.endWait()
    canvas.rest(isGesture: false)
    #expect(canvas.frames == frames + 2 && canvas.isFramed)
  }

  @Test
  func `details that fold as the square changes frame the map once, on the new square`() {
    let canvas = Canvas.open(R.model(tiles: [R.picture()]))
    canvas.model.isRadarOpen = true
    canvas.update()
    canvas.rest(isGesture: false)
    let frames = canvas.frames
    canvas.drag(east: 1)
    canvas.rest()
    #expect(!canvas.model.isRadarOpen && canvas.frames == frames)
    canvas.endWait()
    canvas.rest(isGesture: false)
    let next = MeshWXRadarTile(south: 29, west: -97, zoom: 0)
    #expect(canvas.frames == frames + 1 && canvas.target?.square == next && canvas.isFramed)

    // The same on the way home.
    let home = Canvas.open(R.model(tiles: [R.picture(), R.picture(next)]))
    home.drag(east: 1)
    home.rest()
    home.endWait()
    home.rest(isGesture: false)
    home.model.isRadarOpen = true
    home.update()
    home.rest(isGesture: false)
    let before = home.frames
    home.model.showRadarHome()
    home.update()
    home.rest(isGesture: false)
    #expect(home.frames == before + 1 && home.target?.square == R.closest && home.isFramed && home.canAsk)
  }

  @Test
  func `home, Show, a VoiceOver move and picking the place again move the map at once, also out of a wait`() {
    let ways: [(String, (WeatherToolModel) -> Void)] = [
      ("home", { $0.showRadarHome() }), ("VoiceOver", { $0.moveRadar(.north) }),
      ("the place again", { $0.pickPage($0.selectedPageID) }), ("opening it again", { $0.openMap(.radar) })
    ]
    for (name, way) in ways {
      for waits in [false, true] {
        let canvas = Canvas.open(R.model())
        canvas.drag(east: 0.05)
        if waits { canvas.rest() }
        let frames = canvas.frames
        way(canvas.model)
        canvas.update()
        #expect(canvas.motion.phase == .gliding && canvas.frames == frames + 1, "\(name)")
        // The map sets out when the drift is over.
        if !waits { canvas.rest(isGesture: false) }
        canvas.rest(isGesture: false)
        #expect(canvas.isFramed && canvas.canAsk, "\(name)")
      }
    }
  }

  @Test
  func `an ask, an answer, a refusal and an old picture do not move the map`() {
    let canvas = Canvas.open(R.model())
    let frames = canvas.frames
    canvas.model.beginRequest(.radar(latitude: 30, longitude: -98, zoom: 0))
    canvas.update()
    canvas.model.endRequest(.radar(latitude: 30, longitude: -98, zoom: 0))
    for minutesOld: UInt32 in [1, 29, 30, 80] {
      canvas.model.land(R.build(tiles: [R.picture(minutesOld: minutesOld)]), isSelected: true)
      canvas.update()
    }
    #expect(canvas.frames == frames && canvas.motion.phase == .still)
  }

  @Test
  func `leaving the radar page does not frame, not in the wait either, and Radar after X is the same square`() {
    for waits in [false, true] {
      let canvas = Canvas.open(R.model())
      canvas.drag(east: 0.5)
      canvas.rest()
      if !waits {
        canvas.endWait()
        canvas.rest(isGesture: false)
      }
      let (frames, square) = (canvas.frames, canvas.square)
      canvas.drawing = .lower48
      canvas.closeRadar()
      canvas.endWait()
      canvas.endGlide()
      #expect(canvas.frames == frames && canvas.canAsk && canvas.camera.isHeld && canvas.camera.isParked)
      // The way back to the chosen states is the round button.
      canvas.model.tapRadarButton()
      canvas.update()
      canvas.rest(isGesture: false)
      #expect(canvas.square == square && canvas.isFramed)
    }
  }

  @Test
  func `X, a gesture through the canvas's own condition, Radar: the ground on screen`() {
    let canvas = Canvas.open(R.model())
    canvas.closeRadar()
    #expect(canvas.camera.isParked, "left, and not moved")
    canvas.drag(east: 2)
    canvas.rest()
    #expect(canvas.camera.isHeld && !canvas.camera.isParked)
    canvas.openRadar()
    #expect(canvas.square?.west == -95 && canvas.square?.zoom == 0)
    canvas.rest(isGesture: false)
    #expect(canvas.isFramed)
  }

  @Test
  func `X with the details open, a nudge, Radar: the same square`() {
    let canvas = Canvas.open(R.model(tiles: [R.picture()]))
    canvas.model.isRadarOpen = true
    canvas.update()
    canvas.rest(isGesture: false)
    #expect(canvas.isFramed)
    canvas.closeRadar()
    for _ in 0..<2 {
      canvas.drag(east: 0.04)
      canvas.rest()
    }
    #expect(!canvas.camera.isParked)
    canvas.openRadar()
    #expect(canvas.square == R.closest)
    canvas.rest(isGesture: false)
    #expect(canvas.isFramed)
    // Nudges that add up are no nudge.
    canvas.closeRadar()
    for _ in 0..<4 {
      canvas.drag(east: 0.2)
      canvas.rest()
    }
    canvas.openRadar()
    #expect(canvas.square != R.closest)
  }

  @Test
  func `the round button after X, a nudge, Radar: the ground on screen and not the last square`() {
    let canvas = Canvas.open(R.model())
    canvas.drawing = WeatherMapBounds(minLatitude: 41, maxLatitude: 49, minLongitude: -124, maxLongitude: -116)
    canvas.closeRadar()
    canvas.camera.recenter()
    canvas.update()
    canvas.rest(isGesture: false)
    canvas.drag(east: 0.02)
    canvas.rest()
    canvas.openRadar()
    #expect(canvas.square?.contains(latitude: 45, longitude: -120) == true)
  }

  @Test
  func `X while the map still moves, Radar: the ground on screen`() {
    let canvas = Canvas.open(R.model())
    canvas.drag(east: 2)
    canvas.closeRadar()
    canvas.rest()
    #expect(canvas.camera.isHeld && canvas.motion.phase == .still)
    canvas.openRadar()
    #expect(canvas.square?.west == -95)
  }

  @Test
  func `an alert opened from the radar page is framed on the alert`() async throws {
    let tornado = try R.alert("TO.W")
    let canvas = Canvas.open(R.model(alert: tornado))
    let frames = canvas.frames
    canvas.model.openMap(.alert(tornado.identity))
    // The drawing on the map is still the radar page's, which has no box.
    canvas.update()
    #expect(canvas.frames == frames)
    let made = await scenery(key(.alert(tornado.identity), alerts: [tornado]))
    canvas.drawing = made.bounds
    canvas.camera.landed(made.subject)
    canvas.update()
    #expect(canvas.frames == frames + 1 && canvas.target == nil)
    #expect(abs(canvas.seen.middle.longitude + 97.75) < 0.1)
  }

  @Test
  func `without a target the radar page never frames the states`() {
    let padding = Self.half
    func box(_ target: WeatherMapTarget?, only: Bool) -> WeatherMapBounds? {
      WeatherAlertMapView.box(drawing: .lower48, target: target, framesTargetOnly: only, size: Self.phone, padding: padding)
    }
    #expect(box(nil, only: true) == nil)
    #expect(box(WeatherMapTarget(square: R.closest), only: true) == self.box(R.closest))
    // Every other map frames its drawing.
    #expect(box(nil, only: false) == .lower48)
  }

  @Test
  func `a gesture that zooms out to the country keeps its scale, and one on Houston to the streets goes back out`() throws {
    let canvas = Canvas.open(R.model())
    canvas.drag(scale: 6)
    canvas.rest()
    canvas.endWait()
    canvas.rest(isGesture: false)
    let far = try #require(WeatherRadarFrame.rect(canvas.course.target ?? WeatherMapTarget(square: R.closest), in: canvas.course.room))
    #expect(abs(canvas.seen.pointsPerDegree - 6) < 1e-6 && abs(far.width - 48) < 1e-6 && canvas.isFramed)
    canvas.drag(scale: 5000)
    canvas.rest()
    #expect(canvas.model.isRadarPastSmallest && canvas.square?.zoom == 0)
    canvas.endWait()
    canvas.rest(isGesture: false)
    #expect(canvas.isFramed && canvas.canAsk && canvas.seen.pointsPerDegree < 200)
  }

  // MARK: - The label in the frame

  @Test
  func `the label stands inside its ground and the room, or not at all`() throws {
    let label = CGSize(width: 180, height: 36)
    func spot(_ square: MeshWXRadarTile, _ room: WeatherRadarRoom) -> CGPoint? {
      WeatherRadarFrame.spot(for: label, over: ground(square), in: room)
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

    // A little wider than the words is not enough, and the square may not be in the room.
    #expect(spot(R.closest, R.room(95, over: WeatherRadarSquare.middle(R.closest))) == nil)
    #expect(spot(R.closest, R.room(105, over: R.houston)) == nil)
    #expect(WeatherRadarFrame.spot(for: .zero, over: ground(R.closest), in: framed) == nil)
    // A map panned round past the date line counts on.
    let past = R.room(105, over: MeshWXCoordinate(latitude: 30, longitude: -98 + 360))
    #expect(try abs(#require(spot(R.closest, past)).x) < 1e-6)
  }

  @Test
  func `the label stands under a frame that is too small for it`() throws {
    let label = CGSize(width: 180, height: 36)
    let room = CGRect(x: 20, y: 160, width: 394, height: 467)
    func spot(_ target: WeatherMapTarget, place: MeshWXCoordinate? = nil) throws -> (at: CGPoint, frame: CGRect) {
      let frame = try #require(WeatherRadarFrame.rect(target, in: room))
      return (try #require(WeatherRadarFrame.labelSpot(
        for: label, part: nil, place: place, square: target.square, frame: frame, room: room)), frame)
    }
    let far = try spot(WeatherMapTarget(square: R.widest, farScale: 6))
    #expect(far.at.x == far.frame.midX && far.at.y == far.frame.maxY + 12 + 18)
    let whole = try spot(WeatherMapTarget(square: R.closest))
    #expect(whole.at == CGPoint(x: whole.frame.midX, y: whole.frame.midY))
    // The place's dot in the middle sends it down, and one farther off does not.
    let dot = try spot(WeatherMapTarget(square: R.closest), place: MeshWXCoordinate(latitude: 30.05, longitude: -98.1))
    #expect(abs(dot.at.y - (dot.frame.minY + dot.frame.height * 0.72)) < 1e-6)
    #expect(try spot(WeatherMapTarget(square: R.closest), place: R.austin.coordinate).at.y == whole.frame.midY)
    // Not measured yet.
    #expect(WeatherRadarFrame.labelSpot(
      for: .zero, part: nil, place: nil, square: R.closest, frame: whole.frame, room: room) == nil)
  }

  @Test
  func `the words for a part without a picture stand on that part, or nowhere`() throws {
    let page = R.page(R.houstonMiddle, [R.picture(R.middle, column: 20)])
    #expect(page.reach == .part && page.emptyLabel == .partMissing)
    let part = try #require(page.emptyLabelGround.first)
    #expect(part.west == -96 && part.east == -94)
    let room = CGRect(x: 20, y: 160, width: 394, height: 467)
    let frame = try #require(WeatherRadarFrame.rect(WeatherMapTarget(square: R.houstonMiddle), in: room))
    func spot(_ width: CGFloat) -> CGPoint? {
      WeatherRadarFrame.labelSpot(
        for: CGSize(width: width, height: 36), part: part, place: nil, square: R.houstonMiddle, frame: frame, room: room)
    }
    let at = try #require(spot(170))
    #expect(at.x - 85 > frame.midX && at.x + 85 < frame.maxX)
    #expect(spot(220) == nil)
  }

  @Test
  func `the label says what clear ground means`() {
    func words(_ label: WeatherRadarPage.EmptyLabel) -> String {
      F.plain(WeatherCopy.radarEmptyLabel(label, now: F.now, calendar: F.calendar, locale: F.locale))
    }
    #expect(words(.noPicture) == "No radar picture here")
    #expect(words(.partMissing) == "No picture for this part")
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
  func `the strip over the app always shows on the radar page`() throws {
    let tornado = try R.alert("TO.W").identity
    let other = try R.alert("SV.W").identity
    func isSaid(_ focus: WeatherMapFocus, section: WeatherToolSection = .map) -> Bool {
      WeatherWarningStripModifier.isSaid(tornado, section: section, focus: focus)
    }
    #expect(!isSaid(.radar))
    #expect(isSaid(.radar, section: .now))
    #expect(isSaid(.list) && isSaid(.alert(tornado)))
    #expect(!isSaid(.alert(other)) && !isSaid(.states))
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
