import CoreLocation
import MC1Services
import MeshWX
import SwiftUI
import UIKit

/// What the map's panel is about, which is also what the map frames (docs/MESHWX_UI.md §23).
enum WeatherMapFocus: Hashable {
  /// Every alert in the chosen states.
  case list
  /// Choosing the states.
  case states
  /// The radar picture. The map frames its square and not the drawing (`WeatherMapTarget`).
  case radar
  case alert(MeshWXWarningIdentity)
  /// A kind of alert known only from the map's shading, and the area that was tapped, if one was.
  case mapOnly(event: UInt8, area: String?)
}

/// What the map is about: when a drawing of a new subject lands, the map frames it, moved by hand or not
/// (docs/MESHWX_UI.md §23).
///
/// New alerts, a new picture and a new panel height are the same subject. So is another state by default,
/// which follows the phone: only states the person chose count.
struct WeatherMapSubject: Hashable {
  private(set) var pageID: String
  fileprivate(set) var focus: WeatherMapFocus
  /// `WeatherToolModel.mapOpenings`: opening what is already open is a new subject.
  private(set) var openings: Int
  /// The states the person chose, on the pages that are about them.
  private(set) var chosen: WeatherAreaSelection?

  init(pageID: String, focus: WeatherMapFocus, openings: Int = 0, chosen: WeatherAreaSelection? = nil) {
    self.pageID = pageID
    self.focus = focus
    self.openings = openings
    self.chosen = focus == .list || focus == .states ? chosen : nil
  }
}

/// Whether the map stays where the person left it, and when it frames its subject again.
struct WeatherMapCamera: Equatable {
  /// The person has moved the map.
  private(set) var isHeld = false
  /// Raised to frame the drawing in hand.
  private(set) var frameRequest = 0
  private(set) var framed: WeatherMapSubject?

  /// The panel turned away from the radar page without the map being framed: where the map is, it was left and
  /// not moved.
  private(set) var isParked = false

  mutating func moved() {
    isHeld = true
    isParked = false
  }

  /// A drawing is on the map. One of a new subject is framed; the same subject drawn again is not. The radar
  /// page's map goes to its square on its own (`WeatherRadarMotion`), so its drawing moves nothing.
  mutating func landed(_ subject: WeatherMapSubject) {
    guard subject != framed else { return }
    framed = subject
    if subject.focus != .radar { recenter() }
  }

  /// The details of the open alert arrived and the panel turned to them by itself: the same subject under
  /// its other name.
  mutating func promoted(from old: WeatherMapFocus, to new: WeatherMapFocus) {
    guard framed?.focus == old else { return }
    framed?.focus = new
  }

  /// The panel turns to something that is about the ground the map already shows: it is not framed.
  mutating func stay(on subject: WeatherMapSubject) {
    framed = subject
    isHeld = true
    isParked = true
  }

  mutating func recenter() {
    isHeld = false
    isParked = false
    frameRequest += 1
  }
}

/// Where a gesture of the person's left the map.
struct WeatherMapRest: Equatable {
  var room: WeatherRadarRoom
  /// The scale changed. False for a pan, and for a zoom too small to count.
  var isZoom: Bool
  /// The ground in the middle of the same room where the gesture began, its drift included. Nil on a map that
  /// had not come to rest before.
  var start: MeshWXCoordinate?
}

/// Tells the person's own moves of the map from the app's, and a zoom from a pan (docs/MESHWX_UI.md §18.2).
///
/// It is told when the map comes to rest, whoever moved it, and when a gesture of the person's begins and
/// comes to rest. It keeps the map a gesture began on: a pan ends at the same scale.
struct WeatherMapRestWatch: Equatable {
  /// Less than this, either way, is a pan.
  static let leastZoom = 1.01

  /// A room, and the padding it was measured with. It is good for that padding alone.
  private struct Measured: Equatable {
    var room: WeatherRadarRoom
    var padding: UIEdgeInsets

    func room(for padding: UIEdgeInsets) -> WeatherRadarRoom {
      room.brought(from: self.padding, to: padding)
    }
  }

  /// The map a gesture began on, nil before one has been seen at rest, and the framing it was seen under. A
  /// later framing makes it worthless.
  private struct Mark: Equatable {
    var map: Measured?
    var frameRequest: Int
  }

  /// The room when the map last came to rest.
  private var measured: Measured?
  /// Where the gesture being watched began.
  private var start: Mark?
  /// A gesture began and has not been judged.
  private var isWaiting = false
  /// A gesture has begun and the map has not come to rest since.
  private(set) var isMoving = false
  /// The map as the radar page was left on it, and the framing it was left under. The map is nil until a gesture
  /// begins on it: until then it can still be on its way to the square.
  private var parked: Mark?

  /// The room as the map at rest shows it between these edges. Nil until the map has come to rest once.
  func room(for padding: UIEdgeInsets) -> WeatherRadarRoom? {
    measured?.room(for: padding)
  }

  /// The map came to rest, whoever moved it.
  mutating func settled(_ new: WeatherRadarRoom, padding: UIEdgeInsets) {
    isMoving = false
    measured = Measured(room: new, padding: padding)
  }

  /// A gesture of the person's began. One that catches the drift of the last goes on from where that began.
  mutating func began(camera: WeatherMapCamera) {
    isMoving = true
    if parked?.map == nil, parked?.frameRequest == camera.frameRequest { parked?.map = measured }
    if isWaiting, start?.frameRequest == camera.frameRequest { return }
    start = Mark(map: measured, frameRequest: camera.frameRequest)
    isWaiting = true
  }

  /// The panel turned away from the radar page, and the map stays where it is.
  mutating func park(camera: WeatherMapCamera) {
    parked = Mark(map: nil, frameRequest: camera.frameRequest)
  }

  /// Nothing is known of how the radar page was left.
  mutating func unpark() { parked = nil }

  /// Whether the person has hardly moved the map since the radar page was left on it: the same scale, and the
  /// middle within a nudge on both axes. Judged against the map as it was and not against the square framed, which
  /// had less room with the details open.
  ///
  /// - Parameter span: the side of the page's square, in degrees.
  func isNudged(for padding: UIEdgeInsets, span: Double) -> Bool {
    guard let left = parked?.map?.room(for: padding), let now = room(for: padding),
          !Self.isZoom(from: left.pointsPerDegree, to: now.pointsPerDegree) else { return false }
    let east = now.middle.longitude - left.middle.longitude
    let least = WeatherRadarLook.leastPan * span
    return abs(now.middle.latitude - left.middle.latitude) < least && abs(east - (east / 360).rounded() * 360) < least
  }

  /// The person's gesture came to rest: where it left the map, or nil when it counts for nothing.
  ///
  /// The shared map reports this a moment after the rest, and the next gesture can have begun by then. It
  /// counts for nothing then, and that gesture is judged with this one in it.
  mutating func userSettled(camera: WeatherMapCamera, subject: WeatherMapSubject) -> WeatherMapRest? {
    guard !isMoving, let end = measured, let from = start else { return nil }
    isWaiting = false
    // The app framed the map after the gesture began, so it is not where the person left it.
    guard from.frameRequest == camera.frameRequest else {
      start = nil
      return nil
    }
    // A mouse wheel that pauses goes on without beginning again.
    start?.map = end
    guard subject.focus == .radar else { return nil }
    return WeatherMapRest(
      room: end.room,
      isZoom: from.map.map { Self.isZoom(from: $0.room.pointsPerDegree, to: end.room.pointsPerDegree) } ?? false,
      start: from.map?.room(for: end.padding).middle
    )
  }

  private static func isZoom(from old: Double, to new: Double) -> Bool {
    let change = new / old
    guard change.isFinite, change > 0 else { return false }
    return max(change, 1 / change) >= leastZoom
  }
}

/// What the app's own moves of the radar page's map go by (docs/MESHWX_UI.md §18.2).
struct WeatherRadarCourse: Equatable {
  /// What the map frames. Nil with the page closed, and while the place's page is being built.
  var target: WeatherMapTarget?
  var pageID: String
  /// `WeatherToolModel.mapOpenings`.
  var openings = 0
  /// `WeatherRadarMotion.cuts`.
  var cuts = 0
  var padding: UIEdgeInsets = .zero
  /// Of the whole map.
  var size: CGSize = .zero

  /// The part of the map the square is framed in. The padding reaches past the safe area.
  var room: CGRect {
    WeatherAlertMapView.roomRect(bounds: CGRect(origin: .zero, size: size), padding: padding, safeArea: .zero)
  }

  /// Whether the map at rest shows the target in its frame. Nil when that is not known.
  func isFramed(on watch: WeatherMapRestWatch) -> Bool? {
    target.flatMap { target in
      watch.room(for: padding).flatMap { WeatherRadarFrame.isFramed(target, seen: $0, in: room) }
    }
  }
}

extension WeatherRadarMotion {
  /// The page has opened, or what its map frames has changed. The map then goes there by itself, unless it is
  /// under the person's finger or waiting after it: the glide that ends the wait takes the change up.
  ///
  /// - Parameter old: nil when the map has just come on screen.
  func steer(from old: WeatherRadarCourse?, to new: WeatherRadarCourse, camera: inout WeatherMapCamera) {
    guard new.target != nil, old != new, phase == .still || phase == .gliding else { return }
    // The map frames its target by itself in a new room, and once more when it has stopped changing size.
    // Asked for as well, it would set out twice.
    if let old, old.padding != new.padding || old.size != new.size {
      glide()
    } else {
      glide(camera: &camera)
    }
  }

  /// The map has rested for long enough after the person's gesture.
  ///
  /// - Returns: Whether that is the end of it: the square is in its frame already. Else the map goes there.
  func endWait(course: WeatherRadarCourse, watch: WeatherMapRestWatch, camera: inout WeatherMapCamera) -> Bool {
    guard phase == .waiting else { return false }
    guard course.target != nil, course.isFramed(on: watch) != true else { return true }
    glide(camera: &camera)
    return false
  }

  /// The app's own move has come to rest, or no rest was reported in good time.
  ///
  /// - Returns: Whether that is the end of it. A square that is not in its frame is framed once more, and again as
  ///   long as the map moves: a finger that only touches the map stops it halfway. When the map stays where it is,
  ///   as at the edge of its world, the frame is drawn where the square is.
  func endGlide(course: WeatherRadarCourse, watch: WeatherMapRestWatch, camera: inout WeatherMapCamera) -> Bool {
    guard phase == .gliding else { return false }
    // The map still drifts after the person's gesture, and sets out for the square when that is over.
    if watch.isMoving {
      glide()
      return false
    }
    guard let target = course.target, let room = watch.room(for: course.padding),
          course.isFramed(on: watch) == false else {
      miss = nil
      return true
    }
    if let miss, miss.square == target.square, miss.room.isSameMap(as: room) { return true }
    miss = (target.square, room)
    glide(camera: &camera)
    return false
  }

  /// The one place the radar page asks for a move of the map.
  private func glide(camera: inout WeatherMapCamera) {
    camera.recenter()
    glide()
  }
}

extension WeatherToolModel {
  /// What the map's panel is about on a page.
  func mapSubject(forPageID pageID: String) -> WeatherMapSubject {
    WeatherMapSubject(pageID: pageID, focus: mapFocus, openings: mapOpenings, chosen: chosenAreas[pageID])
  }

  /// X, and the Radar button with its page open: back to the list, on the map as it is. A gesture that is not over
  /// yet has moved the map all the same.
  func closeRadar(on pageID: String, camera: inout WeatherMapCamera, watch: inout WeatherMapRestWatch) {
    let isUnderWay = watch.isMoving || radarMotion.phase == .moving
    closeRadar()
    camera.stay(on: mapSubject(forPageID: pageID))
    if isUnderWay {
      camera.moved()
      watch.unpark()
    } else {
      watch.park(camera: camera)
    }
  }

  /// The Radar button with its page closed. On a map moved by hand since the page was left, radar opens on what it
  /// shows; one that was only nudged still shows the last square.
  ///
  /// - Parameters:
  ///   - resting: the edges of the radar page's own room at rest: the page the panel is on leaves another one.
  ///   - present: the edges of the room the person sees.
  func openRadar(
    on pageID: String, camera: WeatherMapCamera, watch: WeatherMapRestWatch, resting: UIEdgeInsets, present: UIEdgeInsets
  ) {
    let span = radarLooks[pageID]?.square.spanDegrees
    let isMoved = camera.isHeld && !camera.isParked && !(span.map { watch.isNudged(for: resting, span: $0) } ?? false)
    tapRadarButton(
      room: isMoved ? watch.room(for: resting) : nil, seen: isMoved ? watch.room(for: present)?.middle : nil)
    // Tapped while the map still drifts: the square is decided when it stops.
    if watch.isMoving { radarMotion.beginMoving() }
  }
}

/// Latitudes as the map lays them out: in degrees of longitude up from the equator, so that both ways across
/// the map measure alike.
enum WeatherMapMercator {
  static func up(_ latitude: Double) -> Double {
    180 / .pi * log(tan(.pi / 4 + latitude * .pi / 360))
  }

  static func latitude(_ up: Double) -> Double {
    360 / .pi * atan(exp(up * .pi / 180)) - 90
  }
}

extension WeatherRadarRoom {
  /// The map has not moved between the two, by so much as a tenth of a point.
  func isSameMap(as other: WeatherRadarRoom) -> Bool {
    let east = middle.longitude - other.middle.longitude
    let north = WeatherMapMercator.up(middle.latitude) - WeatherMapMercator.up(other.middle.latitude)
    return abs(pointsPerDegree / other.pointsPerDegree - 1) < 1e-4
      && abs(east - (east / 360).rounded() * 360) * pointsPerDegree < 0.1 && abs(north) * pointsPerDegree < 0.1
  }

  /// The same map between other edges: its ground stays where it is, so the middle moves by half of what the
  /// edges moved. North is taken to be up.
  func brought(from old: UIEdgeInsets, to new: UIEdgeInsets) -> WeatherRadarRoom {
    guard old != new, pointsPerDegree > 0 else { return self }
    let right = ((new.left - old.left) - (new.right - old.right)) / 2
    let down = ((new.top - old.top) - (new.bottom - old.bottom)) / 2
    var room = self
    room.width = max(0, width - (new.left - old.left) - (new.right - old.right))
    room.height = max(0, height - (new.top - old.top) - (new.bottom - old.bottom))
    room.middle = MeshWXCoordinate(
      latitude: WeatherMapMercator.latitude(WeatherMapMercator.up(middle.latitude) - down / pointsPerDegree),
      longitude: middle.longitude + right / pointsPerDegree
    )
    return room
  }
}

/// The radar on the map: the square it is about and the picture that is drawn.
struct WeatherMapRadarLayer: Hashable {
  var outline: MeshWXRadarTile
  /// The radar page is open and `outline` is the square it is about, which stands in the frame on the screen
  /// (`WeatherRadarFrameView`) and is not drawn on the map. Else it is the edge of the picture, thin and gray.
  var isBox: Bool
  var picture: MeshWXRadar?
  /// Where a picture made for other ground stops, inside or outside the square.
  var edge: WeatherRadarRectangle?
  /// Ground the radar did not cover is gray. Only inside the outline of the picture itself: one made for other
  /// ground is drawn as far as it goes and no farther.
  var showsUnknown = true

  /// With the radar page open the outline is the page's square, with a picture or not. With it closed only a
  /// picture is drawn, in its own outline.
  static func make(page: WeatherRadarPage?, isOn: Bool, isPageOpen: Bool) -> WeatherMapRadarLayer? {
    guard isOn, let page else { return nil }
    let stored = page.picture?.stored
    guard isPageOpen else {
      return stored.map { WeatherMapRadarLayer(outline: $0.tile, isBox: false, picture: $0.radar) }
    }
    let isOwn = page.reach == .own
    return WeatherMapRadarLayer(
      outline: page.square, isBox: true, picture: stored?.radar, edge: isOwn ? nil : stored?.knownGround,
      showsUnknown: isOwn
    )
  }
}

/// Everything under and over the rain, and when to draw it again. Never the clock, and never the radar
/// picture: a new one changes the cells alone.
struct WeatherMapSceneKey: Hashable {
  var alerts: [WeatherAlertItem]
  var mapOnly: [WeatherMapList.MapOnly]
  var isMapOld: Bool
  var selection: WeatherAreaSelection
  var showsAlerts: Bool
  /// Something of the radar is on the map: cells or an outline.
  var drawsRadar = false
  /// The square of the picture, which the map frames while only the radar is on. Nil on the radar page, whose
  /// square changes with every pan and frames itself.
  var radarSquare: MeshWXRadarTile?
  var place: WeatherPlace?
  var subject: WeatherMapSubject
}

/// The parts of the map, kept apart so that a picture can change without the alerts being drawn again.
///
/// `@unchecked Sendable` for the reason ``WeatherMapDrawing`` is.
struct WeatherMapScenery: @unchecked Sendable, Equatable {
  /// Under the rain.
  var ground: [MapOverlay]
  /// Over it.
  var alerts: [MapOverlay]
  var points: [MapPoint]
  /// Nil on the radar page.
  var bounds: WeatherMapBounds?
  /// The alerts were drawn to go over the radar: its overlays have to be on the map with them.
  var drawsRadar: Bool
  var subject: WeatherMapSubject

  /// - Parameter radar: `WeatherRadarDrawing.mapOverlays`, left out when this scenery was made without
  ///   the radar.
  func drawing(radar: [MapOverlay]) -> WeatherMapDrawing {
    WeatherMapDrawing(overlays: ground + (drawsRadar ? radar : []) + alerts, points: points, bounds: bounds)
  }
}

/// The tool's one map: the chosen states, the rain, the alerts and the place, in that order.
enum WeatherMapScene {
  private typealias Shape = (tint: MeshWXEventTint, rings: [[CLLocationCoordinate2D]])

  /// How a set of alerts is laid down.
  private struct Style {
    var id: String
    var fill: Double
    var line: Double
    var width: Double

    static let plain = Style(id: "plain", fill: 0.3, line: 0.95, width: 1.6)
    /// Shaded by a map three hours old: a record of what was.
    static let old = Style(id: "old", fill: 0.12, line: 0.45, width: 1)
    /// Beside the one alert being looked at.
    static let aside = Style(id: "aside", fill: 0.06, line: 0.2, width: 1)

    /// The color of every alert on the radar page. It is seen on light, dark and satellite maps.
    private static let radarPageColor = UIColor(white: 0.5, alpha: 1)
    /// The one color of all kinds of alert; nil gives each its own.
    var color: UIColor?

    /// On the radar page color means precipitation only, so every alert is a thin gray line.
    static func onRadarPage(isOld: Bool) -> Style {
      Style(
        id: isOld ? "old-radar-page" : "plain-radar-page", fill: 0, line: isOld ? 0.3 : 0.6, width: 1,
        color: radarPageColor)
    }

    /// Over the rain an alert is its outline: a filled one hides the cells that made it issue. The id
    /// is its own, so the map makes these again above the cells when the radar comes on.
    var overRadar: Style {
      Style(id: "\(id)-over-radar", fill: 0, line: line, width: width + 0.4)
    }
  }

  static func make(_ key: WeatherMapSceneKey, tables: MeshWXTables, geometry: MeshWXGeometry) -> WeatherMapScenery {
    var focused: [Shape] = []
    var held: [Shape] = []
    var shaded: [Shape] = []
    var points: [MapPoint] = []
    let focus = key.subject.focus
    let hasFocus = switch focus {
    case .alert, .mapOnly: true
    case .list, .states, .radar: false
    }
    for item in key.alerts where !item.isEnded {
      let drawn = WeatherMapDrawing.shapes(warnings: [item.warning], loadOutlines: true, tables: tables, geometry: geometry)
      if key.showsAlerts { points += drawn.points }
      let shapes = drawn.shapes.map { Shape(tint: $0.0, rings: $0.1) }
      if focus == .alert(item.identity) { focused += shapes } else { held += shapes }
    }
    for group in key.mapOnly {
      let shape = Shape(
        tint: WeatherFormatting.tint(for: group.event, tables: tables), rings: rings(group.codes, geometry: geometry)
      )
      if case .mapOnly(group.event, _) = focus { focused.append(shape) } else { shaded.append(shape) }
    }

    var alerts: [MapOverlay] = []
    if key.showsAlerts {
      func styled(_ style: Style) -> Style {
        if focus == .radar { return .onRadarPage(isOld: style.id == Style.old.id) }
        return key.drawsRadar ? style.overRadar : style
      }
      alerts += layers(shaded, styled(hasFocus ? .aside : key.isMapOld ? .old : .plain), prefix: "shaded")
      alerts += layers(held, styled(hasFocus ? .aside : .plain), prefix: "held")
      alerts += layers(focused, styled(.plain), prefix: "focused")
    }
    if let place = key.place, place.kind != .current {
      // The neutral dot of every weather map (docs/MESHWX_UI.md §3.1 U-17). Where the phone is, the
      // map draws its own.
      points.append(MapPoint(
        id: WeatherMapDrawing.pointID("map-place"), coordinate: WeatherMapDrawing.coordinate(place.coordinate),
        pinStyle: .locationFix, label: nil, isClusterable: false, hopIndex: 0, badgeText: nil
      ))
    }
    return WeatherMapScenery(
      ground: [chosenStates(key.selection, tables: tables, geometry: geometry)], alerts: alerts, points: points,
      bounds: bounds(key, focused: focused, tables: tables, geometry: geometry), drawsRadar: key.drawsRadar,
      subject: key.subject
    )
  }

  /// One alert while one is open; the picture's square while only the rain is on; else what was chosen. Nothing
  /// on the radar page: when it is left, a box of its drawing would be framed for a moment.
  private static func bounds(
    _ key: WeatherMapSceneKey, focused: [Shape], tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> WeatherMapBounds? {
    if key.subject.focus == .radar { return nil }
    let ground = focused.flatMap { $0.rings.flatMap(\.self) }
    if let box = WeatherMapDrawing.bounds(ground) { return box }
    if !key.showsAlerts, let tile = key.radarSquare {
      return WeatherMapBounds(
        minLatitude: tile.south, maxLatitude: tile.north, minLongitude: tile.west, maxLongitude: tile.east
      )
    }
    return .make(selection: key.selection, tables: tables, geometry: geometry)
  }

  private static func rings(_ codes: [String], geometry: MeshWXGeometry) -> [[CLLocationCoordinate2D]] {
    codes.flatMap { geometry.rings(for: $0) ?? [] }.filter { $0.count >= 3 }
      .map { $0.map(WeatherMapDrawing.coordinate) }
  }

  /// The chosen states, a little lighter than the rest: what the list and its count are about. With none
  /// chosen it is still there and empty: made first, it stays under the rain, where its gray would mean
  /// ground the radar did not cover.
  private static func chosenStates(
    _ selection: WeatherAreaSelection, tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> MapOverlay {
    let land = selection.isWholeCountry || selection.states.isEmpty
      ? [] : rings(tables.counties(inStates: Set(selection.states)).map(\.ugc), geometry: geometry)
    return MapOverlay(
      id: "weather-map-chosen",
      features: land.enumerated().map { MapOverlay.Feature(id: "chosen-\($0.offset)", geometry: .polygon($0.element), weight: 1) },
      paint: .weightedFill(MapOverlay.WeightedFill(color: .systemGray, opacity: 0.12...0.12))
    )
  }

  /// One fill and one outline per color, the most severe laid down last.
  private static func layers(_ shapes: [Shape], _ style: Style, prefix: String) -> [MapOverlay] {
    var order: [MeshWXEventTint] = []
    var byTint: [MeshWXEventTint: [[CLLocationCoordinate2D]]] = [:]
    for shape in shapes.reversed() where !shape.rings.isEmpty {
      if byTint[shape.tint] == nil { order.append(shape.tint) }
      byTint[shape.tint, default: []] += shape.rings
    }
    return order.flatMap { tint -> [MapOverlay] in
      let rings = byTint[tint] ?? []
      let color = style.color ?? WeatherFormatting.uiColor(for: tint)
      let id = "weather-map-\(prefix)-\(style.id)-\(tint.rawValue)"
      let line = MapOverlay(
        id: "\(id)-line",
        features: rings.enumerated().map { index, ring in
          MapOverlay.Feature(id: "line-\(index)", geometry: .polyline(ring + ring.prefix(1)), weight: 1)
        },
        paint: .weightedLine(MapOverlay.WeightedLine(
          color: color, width: style.width...style.width, opacity: style.line...style.line
        ))
      )
      guard style.fill > 0 else { return [line] }
      return [
        MapOverlay(
          id: "\(id)-fill",
          features: rings.enumerated().map { MapOverlay.Feature(id: "fill-\($0.offset)", geometry: .polygon($0.element), weight: 1) },
          paint: .weightedFill(MapOverlay.WeightedFill(color: color, opacity: style.fill...style.fill))
        ),
        line
      ]
    }
  }

  /// What a tap on the map is on: an alert this phone holds first, then what the map shades.
  static func hit(
    _ point: MeshWXCoordinate, alerts: [WeatherAlertItem], mapOnly: [WeatherMapList.MapOnly],
    tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> WeatherMapFocus? {
    let spot = WeatherPlace(kind: .searched, coordinate: point, label: "", uncertaintyKilometres: 0.5)
    if let alert = alerts.first(where: {
      !$0.isEnded && WeatherAlertPlacement.place($0.warning, at: spot, geometry: geometry, tables: tables) == .here
    }) {
      return .alert(alert.identity)
    }
    let areas = Set(geometry.areaCodes(containing: point))
    for group in mapOnly {
      if let area = group.codes.first(where: areas.contains) { return .mapOnly(event: group.event, area: area) }
    }
    return nil
  }
}
