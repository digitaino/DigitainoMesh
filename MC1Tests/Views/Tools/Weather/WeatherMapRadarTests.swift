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
  static let dallas = MeshWXCoordinate(latitude: 32.7767, longitude: -96.797)
  static let houstonClosest = MeshWXRadarTile(south: 29, west: -96, zoom: 0)
  static let houstonMiddle = MeshWXRadarTile(south: 28, west: -98, zoom: 1)
  /// The part of the map a phone shows over the resting panel.
  static let view = CGSize(width: 430, height: 563)

  /// - Parameters:
  ///   - wet: the cells of the northern row, every third one from `column` on.
  ///   - product: the mosaic it was cut from.
  ///   - now: what the picture's age is counted from, and when it came unless `receivedAt` says.
  static func picture(
    _ square: MeshWXRadarTile = closest, minutesOld: UInt32 = 12, wet: [MeshWXRadarLevel] = [.moderate],
    column: Int = 0, bounds: MeshWXRadarBounds? = nil, product: UInt8 = 1, now: Date = F.now, receivedAt: Date? = nil
  ) -> WeatherStoredRadarTile {
    var cells = [UInt8](repeating: 0, count: 1024)
    for (index, level) in wet.enumerated() { cells[column + index * 3] = level.rawValue }
    return WeatherStoredRadarTile(
      tile: square,
      radar: MeshWXRadar(
        takenMinutes: MeshWXPresentation.unixMinutes(for: now) - minutesOld, south: square.south, west: square.west,
        zoom: square.zoom, product: product, isCoarse: false, bounds: bounds, cells: cells
      ),
      receivedAt: receivedAt ?? now, source: .goesSatellite
    )
  }

  /// The page as the map shows it over one place, on the home view's scale unless `width` says how many degrees are
  /// across.
  static func page(
    _ tiles: [WeatherStoredRadarTile], over middle: MeshWXCoordinate = austin.coordinate, width: Double? = nil,
    named spot: WeatherRadarSpot? = austinSpot, hasUSPlace: Bool? = true
  ) -> WeatherRadarPage {
    let home = WeatherRadarGround.Spot.home(for: middle, size: view)
    let scale = width.map { Double(view.width) / $0 } ?? home.pointsPerDegree
    return .make(
      ground: .flat(middle: middle, pointsPerDegree: scale, size: view), mosaic: .make(tiles: tiles, now: F.now),
      tiles: tiles, place: austin, spot: spot, hasUSPlace: hasUSPlace, now: F.now)
  }

  static let austinSpot = WeatherRadarSpot(name: "Austin", coordinate: austin.coordinate, isPlace: true)
  static let houstonSpot = WeatherRadarSpot(name: "Houston", coordinate: houston)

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

  /// What a weather radio near Austin says of its area.
  static func coverage(offersFine: Bool) -> MeshWXCoverage {
    MeshWXCoverage(
      latitude: 30.27, longitude: -97.74, radiusKilometres: 100, stationCap: 5, officeIndices: [1], areas: [],
      areasCut: false, officesCut: false, abilities: offersFine ? MeshWXWire.coverageAbilityRadarFine : nil)
  }

  /// - Parameter offersFine: the weather radio has said that it can send the 1 degree patch.
  static func build(
    place: WeatherPlace? = austin, tiles: [WeatherStoredRadarTile] = [], alert: WeatherAlertItem? = nil,
    pageID: String = WeatherPage.myLocationID, now: Date = F.now, isRadioConnected: Bool = true, offersFine: Bool = false
  ) -> WeatherPageBuild {
    let bot = WeatherBot(
      publicKey: Data([0x1D, 0x04]) + Data(repeating: 0x55, count: 30), name: "WX-AUS", latitude: 30.2672,
      longitude: -97.7431, lastAdvert: F.now
    )
    var state = WeatherBotState(botID: botID)
    state.radarTiles = tiles
    if offersFine { state.coverage = WeatherStoredCoverage(coverage: coverage(offersFine: true), receivedAt: F.now) }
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
    context.sourceState = snapshot.source == nil ? nil : state
    context.banner = alert.map { WeatherWarningBanner(item: $0, more: 0) }
    return WeatherPageBuild(snapshot: snapshot, context: context)
  }

  static func model(
    place: WeatherPlace? = austin, tiles: [WeatherStoredRadarTile] = [], alert: WeatherAlertItem? = nil,
    isRadioConnected: Bool = true, offersFine: Bool = false
  ) -> WeatherToolModel {
    let model = WeatherToolModel()
    model.open(on: build(
      place: place, tiles: tiles, alert: alert, isRadioConnected: isRadioConnected, offersFine: offersFine))
    return model
  }
}

/// The radar on the tool's one map: its buttons, the panel's heights, the scenery and when the app moves the map
/// (docs/MESHWX_UI.md §18, §23).
@Suite("Weather map radar")
@MainActor
struct WeatherMapRadarTests {
  typealias F = WeatherFormattingTests
  typealias R = WeatherRadarFixture

  // MARK: - The buttons

  @Test
  func `the button is lit only with the page open`() async throws {
    let model = R.model(tiles: [R.picture()])
    let hand = WeatherRadarHand(model)
    #expect(model.mapFocus == .list && model.radarShapes == nil)
    await hand.tapRadar()
    #expect(model.mapFocus == .radar && model.radarShapes != nil)
    // One tap opens it and one closes it, whatever is held.
    model.tapRadarButton()
    #expect(model.mapFocus == .list && model.radarPage == nil)
  }

  @Test
  func `X and the Radar button leave the same state`() async throws {
    var states: [[String]] = []
    for close in [{ $0.closeRadar() }, { $0.tapRadarButton() }] as [(WeatherToolModel) -> Void] {
      let model = R.model(tiles: Self.hour)
      let hand = await WeatherRadarHand.open(model)
      model.isRadarOpen = true
      model.tapRadarPlay()
      let ground = hand.ground
      close(model)
      await hand.update()
      #expect(hand.ground == ground)
      states.append(["\(model.mapFocus)", "\(model.mapDetent)", "\(model.radarPlayer.run == nil)", "\(model.mapTrip == nil)"])
    }
    #expect(states[0] == states[1])
  }

  @Test
  func `open, close, open gives the same map and the same layer`() async throws {
    let model = R.model(tiles: [R.picture(), R.picture(R.houstonClosest)])
    let hand = await WeatherRadarHand.open(model)
    await hand.pan(to: R.houston)
    let (ground, drawn, page) = (hand.ground, model.radarShapes?.key, hand.page)
    let frames = hand.frames
    await hand.close()
    await hand.tapRadar()
    #expect(hand.ground == ground && hand.frames == frames)
    #expect(model.radarShapes?.key == drawn && hand.page == page && page != nil)
    #expect(!model.isRadarOpen)
  }

  @Test
  func `a picture that arrives with the page closed draws and lights nothing, and is on the map at the next opening`() async {
    let model = R.model()
    let hand = await WeatherRadarHand.open(model)
    #expect(hand.page?.middle == .gray)
    await hand.close()
    let before = model.radarMosaic?.key
    model.land(R.build(tiles: [R.picture()]), isSelected: true)
    await hand.update()
    #expect(model.mapFocus == .list && model.radarMosaic?.key == before && model.radarPage == nil)
    await hand.tapRadar()
    #expect(model.radarMosaic?.key != before && hand.page?.picture?.stored.tile == R.closest)
  }

  @Test
  func `refresh on the radar page never asks for the alert map`() {
    for hasPlace in [false, true] {
      #expect(WeatherMapRefreshTap.make(isRadarPage: false, hasPlace: hasPlace) == .asToday)
    }
    #expect(WeatherMapRefreshTap.make(isRadarPage: true, hasPlace: true) == .askRadar)
    #expect(WeatherMapRefreshTap.make(isRadarPage: true, hasPlace: false) == .sayNoPlace)
  }

  /// 10:32, 10:47, 11:02 and 11:17 PM, on Austin's own square.
  private static let hour: [WeatherStoredRadarTile] = [48, 33, 18, 3].map { R.picture(minutesOld: $0) }

  @Test
  func `the last hour says one packet when only one can be missing`() {
    #expect(WeatherCopy.radarLoopCost(5) == "Up to 5 packets")
    #expect(WeatherCopy.radarLoopCost(2) == "Up to 2 packets")
    #expect(WeatherCopy.radarLoopCost(1) == "1 packet")
  }

  @Test
  func `a finger on the strip is on one of the marks there are`() {
    #expect(WeatherRadarStripView.index(at: 0, width: 300, count: 5) == 0)
    #expect(WeatherRadarStripView.index(at: 61, width: 300, count: 5) == 1)
    #expect(WeatherRadarStripView.index(at: 299, width: 300, count: 5) == 4)
    #expect(WeatherRadarStripView.index(at: 149, width: 300, count: 2) == 0)
    #expect(WeatherRadarStripView.index(at: 151, width: 300, count: 2) == 1)
    #expect(WeatherRadarStripView.index(at: -20, width: 300, count: 3) == 0)
    #expect(WeatherRadarStripView.index(at: 400, width: 300, count: 3) == 2)
    #expect(WeatherRadarStripView.index(at: 10, width: 0, count: 5) == nil)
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
      #expect(heights(details: details).camera == 223, "opened details do not change the view")
    }
    // Before it has been laid out too.
    #expect(heights(header: 0).resting == 223)
  }

  @Test
  func `a pan does not change the panel's height, open or resting`() {
    var details = WeatherRadarHeight()
    func size(_ height: CGFloat) -> CGSize { CGSize(width: 402, height: height) }
    details.measured(size(110))
    let open = heights(details: details.taken).height(isOpen: true, drag: 0)
    // Pulled up, a pan brings more to see, and another less.
    for height: CGFloat in [230, 90, 260] {
      details.measured(size(height), isHeld: true)
      #expect(heights(details: details.taken).height(isOpen: true, drag: 0) == open)
      #expect(heights(details: details.taken).height(isOpen: false, drag: 0) == 223)
    }
    // What an answer adds is shown, and nothing makes the open panel shorter.
    details.measured(size(200))
    details.measured(size(100))
    #expect(heights(details: details.taken).height(isOpen: true, drag: 0) == open + 90)
    // Folded, the next pull goes as far as there is something.
    details.measured(size(300), isHeld: true)
    details.folded()
    #expect(details.taken == 300)
  }

  @Test
  func `a panel turned on its side and back, or opened as high as before, still has its details`() {
    // Nothing reports a height that has not changed.
    var header = WeatherRadarHeight()
    var details = WeatherRadarHeight()
    header.measured(CGSize(width: 402, height: 155))
    details.measured(CGSize(width: 402, height: 180))
    header.startAnew()
    details.startAnew()
    let same = heights(header: header.measured, tallest: header.taken, details: details.taken)
    #expect(same.open == same.resting + 180 && same.card == 155 + 180 + 12)
    // At another width, lower or higher, it starts from what is laid out there.
    for height: CGFloat in [120, 240, 180] {
      details.measured(CGSize(width: height, height: height), isHeld: true)
      #expect(details.taken == height)
    }
    header.measured(CGSize(width: 380, height: 140))
    #expect(header.taken == 140)
    // Another text size: the old one's height does not stay.
    header.startAnew()
    header.measured(CGSize(width: 380, height: 130))
    #expect(header.taken == 130)
  }

  @Test
  func `what a pan brings is told from what an answer brings`() async {
    let model = R.model()
    let hand = await WeatherRadarHand.open(model)
    await hand.pan(to: R.houston)
    #expect(model.isRadarGroundNew)
    model.land(R.build(tiles: [R.picture(R.houstonClosest)]), isSelected: true)
    await hand.update()
    #expect(!model.isRadarGroundNew && hand.page?.picture != nil)
  }

  @Test
  func `the open panel leaves 200 points and scrolls`() {
    #expect(heights(details: 180).open == 403)
    for available: CGFloat in [786, 724, 593] {
      let long = heights(available: available, details: 900)
      let room = available - WeatherRadarPanelHeights.top - WeatherRadarPanelHeights.credits - long.open
      #expect(room == 200 && long.camera == 223)
    }
  }

  @Test
  func `an answer does not change what counts as on screen`() {
    let before = heights()
    // A long refusal adds a row to the header, and the panel grows upward by it.
    let after = heights(header: 171, tallest: 171)
    #expect(after.resting == before.resting + 16)
    #expect(after.camera == before.camera && heights(header: 171, details: 180).camera == before.camera)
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
    #expect(open.open == 730 && open.camera == open.resting)
  }

  @Test
  func `at the largest text an ask and its answer change neither patch nor title once the tallest header has been seen`() {
    let seen = heights(header: 340, tallest: 340, isLarge: true).camera
    for header: CGFloat in [300, 340, 280] {
      #expect(heights(header: header, tallest: 340, isLarge: true).camera == seen)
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
  func `the view is the whole map between the bar and the resting panel, and the camera's middle is its middle`() {
    let safe = UIEdgeInsets(top: 112, left: 0, bottom: 34, right: 0)
    let upright = WeatherRadarPanelHeights.edges(
      safeArea: safe, layout: WeatherMapLayout(isWide: false, panelWidth: 380), panel: 223)
    let view = CGRect(x: 0, y: 0, width: 430, height: 932).inset(by: upright)
    #expect(view == CGRect(x: 0, y: 112, width: 430, height: 563))
    let padding = UIEdgeInsets(top: upright.top + 20, left: 20, bottom: upright.bottom + 20, right: 20)
    let room = WeatherAlertMapView.roomRect(bounds: CGRect(x: 0, y: 0, width: 430, height: 932), padding: padding, safeArea: safe)
    #expect(room.midX == view.midX && room.midY == view.midY)
    // Beside the panel, down to the switch.
    let wide = WeatherRadarPanelHeights.edges(
      safeArea: UIEdgeInsets(top: 32, left: 47, bottom: 21, right: 47), layout: WeatherMapLayout(isWide: true, panelWidth: 338),
      panel: 223)
    #expect(wide == UIEdgeInsets(top: 32, left: 397, bottom: 89, right: 47))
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

  // MARK: - The scenery

  private func key(
    _ focus: WeatherMapFocus = .list, alerts: [WeatherAlertItem] = [], mapOnly: [WeatherMapList.MapOnly] = [],
    isMapOld: Bool = false, states: [String] = ["TX"], showsAlerts: Bool = true, on basemap: WeatherRadarPalette.Basemap = .light
  ) -> WeatherMapSceneKey {
    WeatherMapSceneKey(
      alerts: alerts, mapOnly: mapOnly, isMapOld: isMapOld,
      selection: WeatherAreaSelection(isWholeCountry: false, states: states), showsAlerts: showsAlerts,
      showsStates: focus != .radar, alertLook: focus == .radar ? .onRadarPage(basemap) : .colored, place: R.austin,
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
  func `veil and opacity for light, dark, topographic and satellite`() {
    func veil(_ style: MapStyleSelection, isDark: Bool = false, isOffline: Bool = false) -> [Double] {
      let gray = WeatherRadarPalette.veil(.init(style: style, isDarkMode: isDark, isOffline: isOffline))
      return [gray.white, gray.opacity]
    }
    #expect(veil(.standard) == [0.45, 0.30] && veil(.topo) == [0.45, 0.30] && veil(.topo, isDark: true) == [0.45, 0.30])
    #expect(veil(.standard, isDark: true) == [0.75, 0.22])
    #expect(veil(.standard, isDark: true, isOffline: true) == [0.45, 0.30], "offline there is only the light map")
    #expect(veil(.satellite) == [0.85, 0.35] && veil(.satellite, isDark: true) == [0.85, 0.35])
    for level in [WeatherRadarMosaic.Kind.light, .moderate, .heavy] {
      #expect(WeatherRadarPalette.color(of: level, isFaint: false, on: .dark).cgColor.alpha == 0.55)
      #expect(WeatherRadarPalette.color(of: level, isFaint: true, on: .dark).cgColor.alpha == 0.28)
    }
  }

  @Test
  func `the chosen states are not shaded on the radar page`() async throws {
    let list = await scenery(key())
    #expect(list.ground.map(\.id) == ["weather-map-chosen"] && !list.ground[0].features.isEmpty)
    let radar = await scenery(key(.radar))
    // Still there, or it would come back over everything else.
    #expect(radar.ground.map(\.id) == ["weather-map-chosen"] && radar.ground[0].features.isEmpty)
    #expect(await scenery(key(states: [])).ground[0].features.isEmpty)
  }

  @Test
  func `alerts on the radar page are gray for the map under them and not tappable`() async throws {
    let tornado = try R.alert("TO.W")
    let severe = try R.alert("SV.W", etn: 3, isHere: false)
    let shaded = [WeatherMapList.MapOnly(event: tornado.warning.event, codes: ["TXC453"], builtAt: .distantPast)]
    var seen: [String: MapOverlay.Paint] = [:]
    for (basemap, white) in [(WeatherRadarPalette.Basemap.light, 0.35), (.topographic, 0.35), (.dark, 0.8), (.satellite, 0.8)] {
      for isMapOld in [false, true] {
        let made = await scenery(key(.radar, alerts: [tornado, severe], mapOnly: shaded, isMapOld: isMapOld, on: basemap))
        #expect(made.alerts.count == 3 && made.bounds == nil)
        for overlay in made.alerts {
          guard case let .weightedLine(line) = overlay.paint else {
            Issue.record("\(overlay.id) is not a line")
            continue
          }
          let isOld = isMapOld && overlay.id.contains("shaded")
          #expect(line.color == UIColor(white: white, alpha: 1) && line.width == 1...1)
          #expect(line.opacity == (isOld ? 0.35...0.35 : 0.7...0.7), "\(overlay.id)")
          // One id has one paint, or the map would make it again on top.
          #expect(seen[overlay.id] ?? overlay.paint == overlay.paint)
          seen[overlay.id] = overlay.paint
        }
      }
    }
    // The other pages keep their colors, under other ids, and off there are none.
    let list = await scenery(key(alerts: [tornado, severe], mapOnly: shaded))
    #expect(list.alerts.contains(where: isFill) && Set(list.alerts.map(\.id)).isDisjoint(with: seen.keys))
    #expect(await scenery(key(.radar, alerts: [tornado], showsAlerts: false)).alerts.isEmpty)
    #expect(!WeatherMapTap.counts(on: .radar, showsAlerts: true))
  }

  @Test
  func `the states lie under the alerts, and the radar between them where it goes through the overlays`() async throws {
    let made = await scenery(key(alerts: [try R.alert("TO.W")]))
    let radar = WeatherRadarDrawing.mapOverlays([], on: .light)
    let ids = made.drawing(radar: radar).overlays.map(\.id)
    #expect(ids.first == "weather-map-chosen" && Array(ids.dropFirst().prefix(7)) == radar.map(\.id) && ids.count > 8)
    #expect(!made.drawing().overlays.contains { $0.id.hasPrefix("weather-radar") })
  }

  @Test
  func `an open alert is framed over the choice, also with the alerts off`() async throws {
    let tornado = try R.alert("TO.W")
    let choice = await scenery(key(showsAlerts: false)).bounds
    let whole = await scenery(key()).bounds
    #expect(choice != nil && choice == whole)
    let alert = await scenery(key(.alert(tornado.identity), alerts: [tornado], showsAlerts: false)).bounds
    #expect(alert.map { $0.maxLatitude - $0.minLatitude < 1.5 } == true)
  }

  // MARK: - What the map is about

  @Test
  func `new alerts, a new picture and another default state are the same subject`() throws {
    let list = WeatherMapSubject(pageID: "here", focus: .list, chosen: nil)
    let texas = WeatherAreaSelection(isWholeCountry: false, states: ["TX"])
    #expect(list != WeatherMapSubject(pageID: "here", focus: .list, chosen: texas))
    #expect(WeatherMapSubject(pageID: "here", focus: .states, chosen: texas) != WeatherMapSubject(pageID: "here", focus: .states))
    // All ground of the radar page is the same one: a pan does not draw the alerts again.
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
    // The radar page's drawing moves nothing.
    camera.landed(WeatherMapSubject(pageID: "here", focus: .radar))
    #expect(camera.frameRequest == 3 && camera.framed?.focus == .radar)
  }

  // MARK: - When the app moves the map

  /// A move of the person's that ends over Houston, at the scale the map has.
  private func moveAway(_ hand: WeatherRadarHand) async { await hand.pan(to: R.houston) }

  private func isAt(_ spot: WeatherRadarGround.Spot, _ hand: WeatherRadarHand) -> Bool {
    let now = hand.ground.spot
    return abs(now.middle.latitude - spot.middle.latitude) < 1e-6 && abs(now.middle.longitude - spot.middle.longitude) < 1e-6
      && abs(now.pointsPerDegree / spot.pointsPerDegree - 1) < 1e-6
  }

  @Test
  func `radar opened from Now goes to the home view`() async {
    let model = R.model()
    let hand = await WeatherRadarHand.open(model)
    #expect(isAt(hand.home(), hand) && hand.frames > 0 && !hand.camera.isHeld)
    await moveAway(hand)
    model.section = .now
    model.openMap(.radar)
    await hand.update()
    #expect(isAt(hand.home(), hand))
  }

  @Test
  func `the Radar button goes home on a map the app has placed`() async {
    let model = R.model()
    let hand = WeatherRadarHand(model)
    await hand.tapRadar()
    #expect(isAt(hand.home(), hand))
  }

  @Test
  func `a map moved by hand stays when radar opens, at any zoom`() async {
    for width in [0.3, 2, 9, 40.0] {
      let hand = WeatherRadarHand(R.model())
      await hand.zoom(to: width)
      let (ground, frames) = (hand.ground, hand.frames)
      await hand.tapRadar()
      #expect(hand.ground == ground && hand.frames == frames && hand.camera.isHeld)
      #expect(hand.page?.ground == ground && hand.page?.isTooWide == (width > 8))
    }
  }

  @Test
  func `radar opened with an alert open stays on the alert`() async throws {
    let tornado = try R.alert("TO.W")
    for focus in [WeatherMapFocus.alert(tornado.identity), .mapOnly(event: tornado.warning.event, area: nil)] {
      let model = R.model(alert: tornado)
      let hand = WeatherRadarHand(model)
      model.openMap(focus)
      let ground = hand.ground
      await hand.tapRadar()
      #expect(hand.ground == ground && hand.page?.ground == ground)
    }
    // From the choice of states it goes home.
    let model = R.model()
    let hand = WeatherRadarHand(model)
    model.showInPanel(.states)
    await hand.tapRadar()
    #expect(isAt(hand.home(), hand))
  }

  @Test
  func `Back to, the place picked again and another place go to the home view`() async {
    let town = WeatherSavedPlace(label: "Dallas, TX", latitude: 32.7767, longitude: -96.797, chosenAt: F.now)
    let model = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function))
    model.open(on: R.build())
    let hand = await WeatherRadarHand.open(model)
    for way in [{ $0.showRadarHome() }, { $0.pickPage($0.selectedPageID) }] as [(WeatherToolModel) -> Void] {
      await moveAway(hand)
      #expect(hand.page?.offersWayHome == true)
      way(model)
      await hand.update()
      #expect(isAt(hand.home(), hand) && hand.page?.offersWayHome == false)
    }
    // Another place waits for its page.
    let frames = hand.frames
    model.pick(town)
    await hand.update()
    #expect(hand.frames == frames && hand.page == nil && model.mapFocus == .radar)
    model.land(R.build(place: town.place, pageID: town.id), isSelected: true)
    await hand.update()
    #expect(isAt(hand.home(town.place), hand) && hand.page?.spot?.name == "Dallas")
    // Not once the person has moved the map meanwhile.
    model.showPage(WeatherPage.myLocationID)
    await hand.update()
    model.showPage(town.id)
    let model2 = WeatherToolModel(savedPlacesStore: WeatherPlaceSearchTests.emptyStore(#function + "2"))
    model2.open(on: R.build())
    let other = await WeatherRadarHand.open(model2)
    model2.pick(town)
    await other.pan(to: R.houston)
    let ground = other.ground
    model2.land(R.build(place: town.place, pageID: town.id), isSelected: true)
    await other.update()
    #expect(other.ground == ground && other.page?.ground == ground)
  }

  @Test
  func `Now and back shows what was left, and a new visit the home view`() async {
    let model = R.model()
    let hand = await WeatherRadarHand.open(model)
    await moveAway(hand)
    let left = hand.ground.spot
    model.section = .now
    model.section = .map
    // The Map is made anew, with a map that has been nowhere.
    let again = WeatherRadarHand(model)
    model.resumeRadarMap()
    await again.update()
    #expect(isAt(left, again) && again.page?.ground.spot == again.ground.spot)
    await again.close()
    #expect(model.radarSpot == nil)
  }

  @Test
  func `an arrival, a refusal, a tick, an old picture, opened details, a longer line and a new position of the phone move no camera`() async {
    for isHeld in [false, true] {
      let model = R.model()
      let hand = await WeatherRadarHand.open(model)
      if isHeld { await moveAway(hand) }
      let (frames, ground) = (hand.frames, hand.ground)
      func after(_ what: String) async {
        await hand.update()
        #expect(hand.frames == frames && hand.ground == ground && model.mapTrip == nil && hand.camera.trip == nil, "\(what)")
      }
      for minutesOld: UInt32 in [1, 29, 30, 119, 121] {
        model.land(R.build(tiles: [R.picture(minutesOld: minutesOld)]), isSelected: true)
        await after("a picture \(minutesOld) minutes old")
      }
      let request = WeatherRequest.radar(latitude: 30, longitude: -98, zoom: 0)
      let pending = WeatherPendingRequest(request: request, botID: R.botID, botPublicKey: Data(), sentAt: F.now)
      await model.settle(pending, outcome: .notAvailable(.noData), states: { [:] }, pending: { [] })
      await after("a refusal")
      model.toggleRadarDetails()
      #expect(model.isRadarOpen)
      await after("the details")
      var moved = R.austin
      moved.coordinate = R.dallas
      model.land(R.build(place: moved), isSelected: true)
      await after("a new position")
      #expect(model.isRadarOpen, "the details never fold by themselves")
    }
  }

  @Test
  func `Back to folds the details`() async {
    let model = R.model()
    let hand = await WeatherRadarHand.open(model)
    model.toggleRadarDetails()
    await moveAway(hand)
    #expect(model.isRadarOpen)
    model.showRadarHome()
    #expect(!model.isRadarOpen)
  }

  @Test
  func `the page opens resting`() async {
    let model = R.model()
    let hand = await WeatherRadarHand.open(model)
    #expect(!model.isRadarOpen)
    model.toggleRadarDetails()
    await hand.close()
    await hand.tapRadar()
    #expect(!model.isRadarOpen)
    model.toggleRadarDetails()
    model.openMap(.radar)
    #expect(!model.isRadarOpen)
  }

  @Test
  func `a map that comes to rest raises nothing but a trip that waited`() {
    var camera = WeatherMapCamera()
    camera.landed(WeatherMapSubject(pageID: "here", focus: .radar))
    camera.plan(.home(R.austin.coordinate))
    camera.go()
    #expect(camera.frameRequest == 1 && !camera.isHeld && camera.destination == .home(R.austin.coordinate))
    for _ in 0..<3 {
      camera.moved()
      camera.settled()
      camera.go()
      #expect(camera.frameRequest == 1 && camera.isHeld)
    }
    // Asked for during a drift, and dropped by a touch.
    camera.moved()
    camera.plan(.home(R.austin.coordinate))
    camera.moved()
    camera.settled()
    camera.go()
    #expect(camera.frameRequest == 1 && camera.isHeld)
    camera.plan(.home(R.austin.coordinate))
    camera.turn()
    camera.moved()
    #expect(camera.trip == nil && !camera.isTurning)
    // Left without a trip.
    camera.plan(.home(R.austin.coordinate))
    camera.stay(on: WeatherMapSubject(pageID: "here", focus: .list))
    camera.go()
    #expect(camera.frameRequest == 1 && camera.destination == nil)
  }

  @Test
  func `a spot is framed exactly, also at 180 degrees and 60 wide`() throws {
    let room = CGSize(width: 390, height: 523)
    for longitude in [-179.9, 179.9, -97.7, 0] {
      for latitude in [-60.0, 0, 30, 60] {
        for width in [0.05, 1.2, 8, 60] {
          let spot = WeatherRadarGround.Spot(
            middle: MeshWXCoordinate(latitude: latitude, longitude: longitude), pointsPerDegree: 430 / width)
          let box = try #require(WeatherMapBounds.around(spot, room: room))
          #expect(CLLocationCoordinate2DIsValid(box.mapLibre.sw) && CLLocationCoordinate2DIsValid(box.mapLibre.ne))
          let (south, north) = (WeatherRadarMercator.up(box.minLatitude), WeatherRadarMercator.up(box.maxLatitude))
          let scale = min(room.width / (box.maxLongitude - box.minLongitude), room.height / (north - south))
          #expect(abs((south + north) / 2 - WeatherRadarMercator.up(latitude)) < 1e-6, "\(latitude), \(width)")
          #expect(abs((box.minLongitude + box.maxLongitude) / 2 - longitude) < 1e-6)
          #expect(abs(scale / spot.pointsPerDegree - 1) < 1e-6 || abs(latitude) == 60 && width == 60, "\(latitude), \(longitude), \(width)")
        }
      }
    }
    #expect(WeatherMapBounds.around(WeatherRadarGround.Spot(middle: R.houston, pointsPerDegree: 100), room: .zero) == nil)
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
    model.openMap(.alert(tornado.identity))
    #expect(screen.framedName == "Tornado Warning")
    model.setAreaSelection(WeatherAreaSelection(isWholeCountry: false, states: ["OK"]), forPageID: screen.pageID)
    model.openMap()
    #expect(screen.framedName == "Oklahoma")
    model.mapShowsAlerts = false
    #expect(screen.framedName == "Oklahoma")
  }

  // MARK: - The warning, once

  @Test
  func `the red warning strip stays with the radar page open`() throws {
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
  func `the radar page leads with a warning, never with a watch or an advisory, and only with the place on screen`() async throws {
    for (code, leads) in [("TO.W", true), ("TO.A", false), ("HT.Y", false)] {
      let alert = try R.alert(code)
      let model = R.model(alert: alert)
      #expect(model.screen?.radarWarning == (leads ? alert : nil))
      let hand = await WeatherRadarHand.open(model)
      #expect(model.screen?.radarWarning == (leads ? alert : nil))
      await hand.pan(to: R.houston)
      #expect(model.screen?.radarWarning == nil)
    }
  }
}
