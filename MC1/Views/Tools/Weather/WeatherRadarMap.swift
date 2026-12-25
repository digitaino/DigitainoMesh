import CoreLocation
import MC1Services
import MeshWX
import SwiftUI
import UIKit

/// The three colours a radar picture is drawn in, and the grey for ground the picture never
/// covered (docs/MESHWX_UI.md §18).
///
/// **Their own constants, never the alert tints.** Precipitation and a warning are two different
/// claims, and a screen that draws both has to say which is which without a legend being read: a
/// heavy cell in the Tornado Warning red would make every squall line look like a warning polygon.
/// Literal sRGB rather than system colours for the same reason the NWS greens are
/// (``WeatherFormatting/color(for:)``), and because the bot, the web client and this app have to
/// agree on one picture — a colour that shifted with the theme would make three clients three
/// pictures.
enum WeatherRadarPalette {
  /// 20 dBZ and up: drizzle to light rain.
  static let light = UIColor(red: 0.20, green: 0.70, blue: 0.36, alpha: 1)
  /// 35 dBZ and up.
  static let moderate = UIColor(red: 0.96, green: 0.70, blue: 0.11, alpha: 1)
  /// 50 dBZ and up: the cores.
  static let heavy = UIColor(red: 0.85, green: 0.17, blue: 0.20, alpha: 1)
  /// Inside the tile, outside the radar picture. Deliberately colourless and deliberately
  /// **not** absent: a cell the mosaic never covered drawn as dry claims clear weather over
  /// ground nobody looked at (spec revision 11, §13).
  static let unknown = UIColor(white: 0.55, alpha: 1)

  /// How solid a cell reads. 0.55 leaves the state and county lines under it legible, which is
  /// what tells a reader where the picture is of.
  static let fillOpacity = 0.55
  /// The same for a picture half an hour old or older, on the Map.
  static let oldOpacity = 0.28
  /// The unknown grey sits under the caution line that names it, so it is quieter than the cells.
  static let unknownOpacity = 0.35

  /// What the map under the radar page looks like, which decides the grays over it and where they lie.
  enum Basemap: Hashable, CaseIterable {
    case light, dark, satellite, topographic

    /// - Parameter isDarkMode: the maps' own look (`resolvedMapIsDark(preference:colorScheme:)`), not the app's.
    init(style: MapStyleSelection, isDarkMode: Bool, isOffline: Bool) {
      self = switch style {
      case .satellite: .satellite
      case .topo: .topographic
      case .standard: style.usesDarkBasemap(isDarkMode: isDarkMode, isOffline: isOffline) ? .dark : .light
      }
    }

    /// An image lies over the whole of the drawn map.
    var isImage: Bool { self == .satellite || self == .topographic }
  }

  /// The gray over ground without a picture, and how solid it is.
  static func veil(_ basemap: Basemap) -> (white: Double, opacity: Double) {
    switch basemap {
    case .light, .topographic: (0.45, 0.30)
    case .dark: (0.75, 0.22)
    case .satellite: (0.85, 0.35)
    }
  }

  /// One color of the Map's radar, with its opacity in it.
  static func color(of kind: WeatherRadarMosaic.Kind, isFaint: Bool, on basemap: Basemap) -> UIColor {
    let color = switch kind {
    case .light: light
    case .moderate: moderate
    case .heavy: heavy
    case .veil: UIColor(white: veil(basemap).white, alpha: 1)
    }
    if kind == .veil { return color.withAlphaComponent(veil(basemap).opacity) }
    return color.withAlphaComponent(isFaint ? oldOpacity : fillOpacity)
  }

  static func uiColor(for level: MeshWXRadarLevel) -> UIColor {
    switch level {
    case .none: unknown
    case .light: light
    case .moderate: moderate
    case .heavy: heavy
    }
  }

  /// The same colour for a legend swatch.
  static func color(for level: MeshWXRadarLevel) -> Color {
    Color(uiColor: uiColor(for: level))
  }
}

/// What to redraw the still on Now on. Never the clock: an unchanged picture is not re-shaded every 30
/// seconds, and a tile is a thousand cells.
struct WeatherRadarMapKey: Hashable {
  /// The picture itself, or nil for a square nothing is held for, which is still outlined and framed.
  var radar: MeshWXRadar?
  var tile: MeshWXRadarTile
  var place: WeatherPlace?
}

/// A radar tile as a map draws it (docs/MESHWX_UI.md §18).
///
/// Cells at the bottom, the outline of the square over them, the place on top. The tool's one map draws
/// its radar in layers of its own (``WeatherRadarMapLayer``).
///
/// Built from ``WeatherRadarCells``, which has already turned 1,024 cells into a few hundred runs:
/// MapLibre redraws every overlay on every pan, and a thousand of them is the difference between
/// a map that moves and one that does not.
enum WeatherRadarDrawing {
  /// The still on Now: one picture in its outline, and the place.
  static func make(_ key: WeatherRadarMapKey) -> WeatherMapDrawing {
    var points: [MapPoint] = []
    if let place = key.place, place.kind != .current {
      // The neutral dot, the same one §3.1 U-17 chose for the alert maps: on a map of coloured
      // weather a hot-pink dropped pin for *you* reads as one more piece of weather. A place that
      // is where the phone is gets the map's own location dot instead.
      points.append(MapPoint(
        id: WeatherMapDrawing.pointID("radar-place"),
        coordinate: WeatherMapDrawing.coordinate(place.coordinate),
        pinStyle: .locationFix, label: nil, isClusterable: false, hopIndex: 0, badgeText: nil))
    }
    // Framed on the **tile**, exactly, with none of the alert map's padding: the square is the
    // answer, and the place sits at least a quarter of the span inside it by the lattice rule.
    let tile = key.tile
    return WeatherMapDrawing(
      overlays: (key.radar.map(cellOverlays(radar:)) ?? []) + [lineOverlay(id: "radar-outline", around: rectangle(tile), thinLine)],
      points: points,
      bounds: WeatherMapBounds(
        minLatitude: tile.south, maxLatitude: tile.north,
        minLongitude: tile.west, maxLongitude: tile.east))
  }

  /// One overlay per level, plus one for the cells outside a partial picture. Colour is per
  /// overlay in this map's vocabulary (``MapOverlay``), which is why the runs are grouped by level
  /// rather than drawn one shape at a time.
  ///
  /// No outline on the fills: the rectangles are *runs*, not cells, so a hairline would draw the
  /// seams where a run happened to end rather than anything in the weather.
  static func cellOverlays(radar: MeshWXRadar) -> [MapOverlay] {
    var overlays: [MapOverlay] = []
    let unknown = WeatherRadarCells.unknownRectangles(radar: radar)
    if !unknown.isEmpty {
      overlays.append(overlay(
        id: "radar-unknown", rectangles: unknown, color: WeatherRadarPalette.unknown,
        opacity: WeatherRadarPalette.unknownOpacity))
    }
    let byLevel = Dictionary(grouping: WeatherRadarCells.rectangles(radar: radar), by: \.level)
    for level in [MeshWXRadarLevel.light, .moderate, .heavy] {
      guard let rectangles = byLevel[level], !rectangles.isEmpty else { continue }
      overlays.append(overlay(
        id: "radar-\(level.rawValue)", rectangles: rectangles,
        color: WeatherRadarPalette.uiColor(for: level), opacity: WeatherRadarPalette.fillOpacity))
    }
    return overlays
  }

  /// The Map's radar through the shared overlays, for `WeatherRadarMapLayer.Way.overlays`: always the same seven in
  /// one order, the veil and the three levels full and faint, empty where there is nothing to draw. The map stacks
  /// overlays in the order they are first created, so a level that only came with a later picture would lie over the
  /// alerts.
  static func mapOverlays(
    _ blocks: [WeatherRadarMosaic.Block], on basemap: WeatherRadarPalette.Basemap
  ) -> [MapOverlay] {
    let grouped = Dictionary(grouping: blocks, by: WeatherRadarPaint.init)
    return WeatherRadarPaint.all.map { paint in
      let opacity = switch paint.kind {
      case .veil: WeatherRadarPalette.veil(basemap).opacity
      case .light, .moderate, .heavy: paint.isFaint ? WeatherRadarPalette.oldOpacity : WeatherRadarPalette.fillOpacity
      }
      return overlay(
        id: "weather-radar-\(paint.name)", rectangles: grouped[paint]?.map(\.box) ?? [],
        color: WeatherRadarPalette.color(of: paint.kind, isFaint: paint.isFaint, on: basemap).withAlphaComponent(1),
        opacity: opacity)
    }
  }

  /// Where a picture stops: inside it clear ground is dry.
  private static let thinLine = MapOverlay.WeightedLine(
    color: WeatherRadarPalette.unknown, width: 1.5...1.5, opacity: 1...1)

  private static func rectangle(_ square: MeshWXRadarTile) -> WeatherRadarRectangle {
    WeatherRadarRectangle(
      level: .none, south: square.south, west: square.west, north: square.north, east: square.east)
  }

  private static func lineOverlay(
    id: String, around box: WeatherRadarRectangle, _ line: MapOverlay.WeightedLine
  ) -> MapOverlay {
    MapOverlay(
      id: id,
      features: [MapOverlay.Feature(id: "\(id)-0", geometry: .polyline(MapOverlay.closedRing(ring(box))), weight: 1)],
      paint: .weightedLine(line))
  }

  private static func overlay(
    id: String, rectangles: [WeatherRadarRectangle], color: UIColor, opacity: Double
  ) -> MapOverlay {
    MapOverlay(
      id: id,
      features: rectangles.enumerated().map { index, box in
        MapOverlay.Feature(id: "\(id)-\(index)", geometry: .polygon(ring(box)), weight: 1)
      },
      // Every cell of one level is the same cell of that level: the weight ramp carries nothing
      // here, so both ends of it are the one opacity.
      paint: .weightedFill(MapOverlay.WeightedFill(color: color, opacity: opacity...opacity)))
  }

  /// A box as a ring, anticlockwise from its south-west corner. The map closes it.
  static func ring(_ box: WeatherRadarRectangle) -> [CLLocationCoordinate2D] {
    [
      CLLocationCoordinate2D(latitude: box.south, longitude: box.west),
      CLLocationCoordinate2D(latitude: box.south, longitude: box.east),
      CLLocationCoordinate2D(latitude: box.north, longitude: box.east),
      CLLocationCoordinate2D(latitude: box.north, longitude: box.west)
    ]
  }
}
