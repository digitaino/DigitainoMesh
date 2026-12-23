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

/// Everything the one map draws, and when to draw it again. Never the clock.
struct WeatherMapSceneKey: Hashable {
  var alerts: [WeatherAlertItem]
  var mapOnly: [WeatherMapList.MapOnly]
  var isMapOld: Bool
  var selection: WeatherAreaSelection
  var focus: WeatherMapFocus
  var showsAlerts: Bool
  /// The picture and the square it is of, while the radar is on.
  var radar: MeshWXRadar?
  var place: WeatherPlace?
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
    /// Over the rain an alert is its outline: a filled one hides the cells that made it issue.
    static let overRadar = Style(id: "over-radar", fill: 0, line: 0.95, width: 2)
    /// Shaded by a map three hours old: a record of what was.
    static let old = Style(id: "old", fill: 0.12, line: 0.45, width: 1)
    /// Beside the one alert being looked at.
    static let aside = Style(id: "aside", fill: 0.06, line: 0.2, width: 1)
  }

  static func make(_ key: WeatherMapSceneKey, tables: MeshWXTables, geometry: MeshWXGeometry) -> WeatherMapDrawing {
    var focused: [Shape] = []
    var held: [Shape] = []
    var shaded: [Shape] = []
    var points: [MapPoint] = []
    let hasFocus = switch key.focus {
    case .alert, .mapOnly: true
    case .list, .states, .radar: false
    }
    for item in key.alerts where !item.isEnded {
      let drawn = WeatherMapDrawing.shapes(warnings: [item.warning], loadOutlines: true, tables: tables, geometry: geometry)
      if key.showsAlerts { points += drawn.points }
      let shapes = drawn.shapes.map { Shape(tint: $0.0, rings: $0.1) }
      if key.focus == .alert(item.identity) { focused += shapes } else { held += shapes }
    }
    for group in key.mapOnly {
      let shape = Shape(
        tint: WeatherFormatting.tint(for: group.event, tables: tables), rings: rings(group.codes, geometry: geometry)
      )
      if case .mapOnly(group.event, _) = key.focus { focused.append(shape) } else { shaded.append(shape) }
    }

    var overlays = chosenStates(key.selection, tables: tables, geometry: geometry).map { [$0] } ?? []
    if let radar = key.radar { overlays += WeatherRadarDrawing.cellOverlays(radar: radar) }
    if key.showsAlerts {
      let normal: Style = key.radar == nil ? .plain : .overRadar
      overlays += layers(shaded, hasFocus ? .aside : key.isMapOld ? .old : normal, prefix: "shaded")
      overlays += layers(held, hasFocus ? .aside : normal, prefix: "held")
      overlays += layers(focused, normal, prefix: "focused")
    }
    if let place = key.place, place.kind != .current {
      // The neutral dot of every weather map (docs/MESHWX_UI.md §3.1 U-17). Where the phone is, the
      // map draws its own.
      points.append(MapPoint(
        id: WeatherMapDrawing.pointID("map-place"), coordinate: WeatherMapDrawing.coordinate(place.coordinate),
        pinStyle: .locationFix, label: nil, isClusterable: false, hopIndex: 0, badgeText: nil
      ))
    }
    return WeatherMapDrawing(
      overlays: overlays, points: points,
      bounds: bounds(key, focused: focused, tables: tables, geometry: geometry)
    )
  }

  /// One alert while one is open; the rain while only the rain is on; else what was chosen.
  private static func bounds(
    _ key: WeatherMapSceneKey, focused: [Shape], tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> WeatherMapBounds {
    let ground = focused.flatMap { $0.rings.flatMap(\.self) }
    if let box = WeatherMapDrawing.bounds(ground) { return box }
    if key.focus == .radar || !key.showsAlerts, let tile = key.radar?.tile {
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

  /// The chosen states, a little lighter than the rest: what the list and its count are about.
  private static func chosenStates(
    _ selection: WeatherAreaSelection, tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> MapOverlay? {
    guard !selection.isWholeCountry, !selection.states.isEmpty else { return nil }
    let land = rings(tables.counties(inStates: Set(selection.states)).map(\.ugc), geometry: geometry)
    guard !land.isEmpty else { return nil }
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
