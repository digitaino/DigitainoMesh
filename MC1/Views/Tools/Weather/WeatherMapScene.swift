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
  /// The radar. The map goes where the person takes it, and frames no drawing.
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

/// Whether the map stays where the person left it, and when it goes somewhere by itself.
///
/// On the radar page a map that comes to rest never sets out by itself, but for a trip that was asked for while it
/// still drifted (docs/MESHWX_UI.md §18.2).
struct WeatherMapCamera: Equatable {
  /// Where the app takes the radar page's map. The way home is worked out for the size the view has when it is
  /// framed.
  enum Destination: Equatable {
    case home(MeshWXCoordinate)
    case spot(WeatherRadarGround.Spot)

    func spot(in size: CGSize) -> WeatherRadarGround.Spot {
      switch self {
      case let .home(place): .home(for: place, size: size)
      case let .spot(spot): spot
      }
    }
  }

  /// The person has moved the map.
  private(set) var isHeld = false
  /// Raised to frame the drawing in hand, or `destination`.
  private(set) var frameRequest = 0
  private(set) var framed: WeatherMapSubject?
  /// Where the app last took the radar page's map, which it frames again in a new size as long as the map is not
  /// held.
  private(set) var destination: Destination?
  /// The map is under the person's finger, or drifts after it.
  private(set) var isMoving = false
  /// A trip the map has not set out on: it still drifts, or is being turned north up and flat.
  private(set) var trip: Destination?
  /// The map is being turned for `trip`.
  private(set) var isTurning = false
  /// The map is on its way to `destination`. Until it is there, a rest elsewhere is the end of the turn before the trip
  /// or of the trip before this one.
  private(set) var isUnderWay = false
  /// Raised by every trip, so that the end of a turn is not taken for that of a later one.
  private(set) var trips = 0

  /// A gesture of the person's. It ends a trip that has not set out.
  mutating func moved() {
    isHeld = true
    isMoving = true
    isUnderWay = false
    drop()
  }

  /// The map came to rest, whoever moved it.
  mutating func settled() {
    isMoving = false
  }

  /// A trip was asked for.
  mutating func plan(_ destination: Destination) {
    trip = destination
    isTurning = false
    isUnderWay = false
    trips += 1
  }

  /// The map is being turned for the trip.
  mutating func turn() {
    isTurning = true
  }

  /// The trip does not take place.
  mutating func drop() {
    trip = nil
    isTurning = false
  }

  /// The map sets out.
  mutating func go() {
    guard let trip else { return }
    drop()
    destination = trip
    isHeld = false
    isUnderWay = true
    frameRequest += 1
  }

  /// The trip is over: the map is there, or stands still elsewhere.
  mutating func arrived() {
    isUnderWay = false
  }

  /// The map stands where the app put it, and on no alert: opening radar takes it to the home view, and leaves it where
  /// it is otherwise.
  func isUntouched(on focus: WeatherMapFocus) -> Bool {
    switch focus {
    case .alert, .mapOnly: false
    case .list, .states, .radar: !isHeld
    }
  }

  /// A drawing is on the map. One of a new subject is framed; the same subject drawn again is not, and neither is
  /// one of the radar page.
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
    destination = nil
    isUnderWay = false
    drop()
  }

  /// Frames the drawing.
  mutating func recenter() {
    isHeld = false
    destination = nil
    isUnderWay = false
    drop()
    frameRequest += 1
  }
}

extension WeatherToolModel {
  /// What the map's panel is about on a page.
  func mapSubject(forPageID pageID: String) -> WeatherMapSubject {
    WeatherMapSubject(pageID: pageID, focus: mapFocus, openings: mapOpenings, chosen: chosenAreas[pageID])
  }
}

/// Everything on the map but the radar, and when to draw it again. Never the clock, and never a radar picture.
struct WeatherMapSceneKey: Hashable {
  /// What the alerts are drawn in.
  enum AlertLook: Hashable {
    /// Each kind in its own color, filled.
    case colored
    /// On the radar page color means precipitation only, so every alert is a thin gray line, dark or light by the map
    /// under it.
    case grayOnLight, grayOnDark

    static func onRadarPage(_ basemap: WeatherRadarPalette.Basemap) -> AlertLook {
      switch basemap {
      case .light, .topographic: .grayOnLight
      case .dark, .satellite: .grayOnDark
      }
    }
  }

  var alerts: [WeatherAlertItem]
  var mapOnly: [WeatherMapList.MapOnly]
  var isMapOld: Bool
  var selection: WeatherAreaSelection
  var showsAlerts: Bool
  /// The chosen states are shaded. On the radar page gray is ground without a picture.
  var showsStates = true
  var alertLook = AlertLook.colored
  var place: WeatherPlace?
  var subject: WeatherMapSubject
}

/// What the map shows of a key.
///
/// `@unchecked Sendable` for the reason ``WeatherMapDrawing`` is.
struct WeatherMapScenery: @unchecked Sendable, Equatable {
  /// Under the alerts, and under the radar where that goes through the overlays.
  var ground: [MapOverlay]
  var alerts: [MapOverlay]
  var points: [MapPoint]
  /// Nil on the radar page.
  var bounds: WeatherMapBounds?
  var subject: WeatherMapSubject

  /// - Parameter radar: `WeatherRadarDrawing.mapOverlays(_:on:)`, for `WeatherRadarMapLayer.Way.overlays` alone.
  func drawing(radar: [MapOverlay] = []) -> WeatherMapDrawing {
    WeatherMapDrawing(overlays: ground + radar + alerts, points: points, bounds: bounds)
  }
}

/// The tool's one map: the chosen states, the alerts and the place, in that order.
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

    /// The one color of all kinds of alert; nil gives each its own.
    var color: UIColor?

    /// One gray for all, by the map under it. The ids are the look's own: the map makes an overlay again, on top,
    /// when its paint changes.
    static func gray(white: Double, name: String, isOld: Bool) -> Style {
      Style(
        id: "\(isOld ? "old" : "plain")-\(name)", fill: 0, line: isOld ? 0.35 : 0.7, width: 1,
        color: UIColor(white: white, alpha: 1))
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
        let isOld = style.id == Style.old.id
        return switch key.alertLook {
        case .colored: style
        case .grayOnLight: .gray(white: 0.35, name: "gray-on-light", isOld: isOld)
        case .grayOnDark: .gray(white: 0.80, name: "gray-on-dark", isOld: isOld)
        }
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
      ground: [chosenStates(key.showsStates ? key.selection : nil, tables: tables, geometry: geometry)],
      alerts: alerts, points: points, bounds: bounds(key, focused: focused, tables: tables, geometry: geometry),
      subject: key.subject
    )
  }

  /// One alert while one is open, else what was chosen. Nothing on the radar page: when it is left, a box of its
  /// drawing would be framed for a moment.
  private static func bounds(
    _ key: WeatherMapSceneKey, focused: [Shape], tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> WeatherMapBounds? {
    if key.subject.focus == .radar { return nil }
    let ground = focused.flatMap { $0.rings.flatMap(\.self) }
    if let box = WeatherMapDrawing.bounds(ground) { return box }
    return .make(selection: key.selection, tables: tables, geometry: geometry)
  }

  private static func rings(_ codes: [String], geometry: MeshWXGeometry) -> [[CLLocationCoordinate2D]] {
    codes.flatMap { geometry.rings(for: $0) ?? [] }.filter { $0.count >= 3 }
      .map { $0.map(WeatherMapDrawing.coordinate) }
  }

  /// The chosen states, a little lighter than the rest: what the list and its count are about. With none to shade it
  /// is still there and empty: made first, it stays under everything else.
  private static func chosenStates(
    _ selection: WeatherAreaSelection?, tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> MapOverlay {
    let states = selection.map { $0.isWholeCountry ? [] : $0.states } ?? []
    let land = states.isEmpty ? [] : rings(tables.counties(inStates: Set(states)).map(\.ugc), geometry: geometry)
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
