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
  /// The radar picture, framed on its own square.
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
  /// The radar page's square.
  fileprivate(set) var square: MeshWXRadarTile?

  init(
    pageID: String, focus: WeatherMapFocus, openings: Int = 0, chosen: WeatherAreaSelection? = nil,
    square: MeshWXRadarTile? = nil
  ) {
    self.pageID = pageID
    self.focus = focus
    self.openings = openings
    self.chosen = focus == .list || focus == .states ? chosen : nil
    self.square = focus == .radar ? square : nil
  }
}

/// Whether the map stays where the person left it, and when it frames its subject again.
struct WeatherMapCamera: Equatable {
  /// The person has moved the map.
  private(set) var isHeld = false
  /// Raised to frame the drawing in hand.
  private(set) var frameRequest = 0
  private(set) var framed: WeatherMapSubject?

  mutating func moved() {
    isHeld = true
  }

  /// A drawing is on the map. One of a new subject is framed; the same subject drawn again is not.
  mutating func landed(_ subject: WeatherMapSubject) {
    guard subject != framed else { return }
    framed = subject
    recenter()
  }

  /// The details of the open alert arrived and the panel turned to them by itself: the same subject under
  /// its other name.
  mutating func promoted(from old: WeatherMapFocus, to new: WeatherMapFocus) {
    guard framed?.focus == old else { return }
    framed?.focus = new
  }

  /// The person's gesture took the radar page to another square: the same subject, still held where they left
  /// it.
  mutating func follow(to square: MeshWXRadarTile, pageID: String) {
    isHeld = true
    guard framed?.focus == .radar, framed?.pageID == pageID else { return }
    framed?.square = square
  }

  /// The panel turns to something that is about the ground the map already shows: it is not framed.
  mutating func stay(on subject: WeatherMapSubject) {
    framed = subject
    isHeld = true
  }

  mutating func recenter() {
    isHeld = false
    frameRequest += 1
  }
}

/// Where a gesture of the person's left the map.
struct WeatherMapRest: Equatable {
  var room: WeatherRadarRoom
  /// Which way they zoomed. Nil for a pan, a turn or a tilt, and for a zoom too small to count.
  var zoom: WeatherRadarZoom?
}

/// Tells the person's own moves of the map from the app's, and a zoom from a pan (docs/MESHWX_UI.md §18.2).
///
/// It is told when the map comes to rest, whoever moved it, and when a gesture of the person's begins and
/// comes to rest. It keeps the scale a gesture began at: a pan ends at the same one.
struct WeatherMapRestWatch: Equatable {
  /// Less than this, either way, is a pan, a turn or a tilt.
  static let leastZoom = 1.01
  /// The same once the room has changed under a map held by hand: the square then fits the room
  /// differently without any zooming, and a nudge must not change the size for that.
  static let leastZoomAfterResize = 1.25

  /// A scale, nil before the map has been seen at rest, and the framing it was seen under. A later framing
  /// makes it worthless.
  private struct Mark: Equatable {
    var scale: Double?
    var frameRequest: Int
  }

  /// A room, and the padding it was measured with. It is good for that padding alone.
  private struct Measured: Equatable {
    var room: WeatherRadarRoom
    var padding: UIEdgeInsets
  }

  /// The room when the map last came to rest.
  private var measured: Measured?
  /// Where the gesture being watched began.
  private var start: Mark?
  /// A gesture began and has not been judged.
  private var isWaiting = false
  /// The scale at which the room changed under a map held by hand.
  private var resized: Mark?
  /// A gesture has begun and the map has not come to rest since.
  private(set) var isMoving = false

  /// The room as the map at rest shows it between these edges. Nil until the map has come to rest once.
  func room(for padding: UIEdgeInsets) -> WeatherRadarRoom? {
    measured.map { $0.room.brought(from: $0.padding, to: padding) }
  }

  /// The map came to rest, whoever moved it.
  mutating func settled(_ new: WeatherRadarRoom, padding: UIEdgeInsets, camera: WeatherMapCamera) {
    isMoving = false
    if camera.isHeld, let room = measured?.room,
       abs(new.width - room.width) >= 1 || abs(new.height - room.height) >= 1 {
      resized = Mark(scale: room.pointsPerDegree, frameRequest: camera.frameRequest)
    }
    measured = Measured(room: new, padding: padding)
  }

  /// A gesture of the person's began. One that catches the drift of the last goes on from where that began.
  mutating func began(camera: WeatherMapCamera) {
    isMoving = true
    if isWaiting, start?.frameRequest == camera.frameRequest { return }
    start = Mark(scale: measured?.room.pointsPerDegree, frameRequest: camera.frameRequest)
    isWaiting = true
  }

  /// The person's gesture came to rest: where it left the map, or nil when it counts for nothing.
  ///
  /// The shared map reports this a moment after the rest, and the next gesture can have begun by then. It
  /// counts for nothing then, and that gesture is judged with this one in it.
  mutating func userSettled(camera: WeatherMapCamera, subject: WeatherMapSubject) -> WeatherMapRest? {
    guard !isMoving, let room = measured?.room, let from = start else { return nil }
    isWaiting = false
    // The app framed the map after the gesture began, so it is not where the person left it.
    guard from.frameRequest == camera.frameRequest else {
      start = nil
      return nil
    }
    // A mouse wheel that pauses goes on without beginning again.
    start?.scale = room.pointsPerDegree
    guard subject.focus == .radar, camera.framed == subject else { return nil }
    let pan = WeatherMapRest(room: room, zoom: nil)
    guard let scale = from.scale, Self.isZoom(from: scale, to: room.pointsPerDegree, least: Self.leastZoom)
    else { return pan }
    if let resized, resized.frameRequest == camera.frameRequest, let before = resized.scale,
       !Self.isZoom(from: before, to: room.pointsPerDegree, least: Self.leastZoomAfterResize) {
      return pan
    }
    resized = nil
    return WeatherMapRest(room: room, zoom: room.pointsPerDegree > scale ? .zoomIn : .zoomOut)
  }

  private static func isZoom(from old: Double, to new: Double, least: Double) -> Bool {
    let change = new / old
    guard change.isFinite, change > 0 else { return false }
    return max(change, 1 / change) >= least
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

/// The radar on the map: the square that is outlined and the picture that is drawn.
struct WeatherMapRadarLayer: Hashable {
  var outline: MeshWXRadarTile
  /// The radar page is open and `outline` is the square it is about, in the page's own line. Else it is the
  /// edge of the picture, thin and gray.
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
  /// The square outlined, which the map frames on the radar page and while only the radar is on.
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
      func styled(_ style: Style) -> Style { key.drawsRadar ? style.overRadar : style }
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

  /// One alert while one is open; the radar page's square; the picture's while only the rain is on; else
  /// what was chosen.
  private static func bounds(
    _ key: WeatherMapSceneKey, focused: [Shape], tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> WeatherMapBounds {
    let ground = focused.flatMap { $0.rings.flatMap(\.self) }
    if let box = WeatherMapDrawing.bounds(ground) { return box }
    if key.subject.focus == .radar || !key.showsAlerts, let tile = key.radarSquare {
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
      let color = WeatherFormatting.uiColor(for: tint)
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
