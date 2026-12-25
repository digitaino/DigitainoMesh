import CoreLocation
import MapLibre
import MC1Services
import MeshWX
import SwiftUI

/// The camera box around what a map draws, as plain numbers.
struct WeatherMapBounds: Sendable, Equatable {
  var minLatitude: Double
  var maxLatitude: Double
  var minLongitude: Double
  var maxLongitude: Double

  var mapLibre: MLNCoordinateBounds {
    MLNCoordinateBounds(
      sw: CLLocationCoordinate2D(latitude: minLatitude, longitude: minLongitude),
      ne: CLLocationCoordinate2D(latitude: maxLatitude, longitude: maxLongitude))
  }
}

extension WeatherMapBounds {
  /// The lower 48. Alaska, Hawaii and the territories are a pan away on the full map: framing them
  /// too made the country a strip across the bottom of a map of the Arctic.
  static let lower48 = WeatherMapBounds(
    minLatitude: 24.4, maxLatitude: 49.5, minLongitude: -125, maxLongitude: -66.8
  )

  /// The box around what somebody chose to look at: their states, or the lower 48 for the whole
  /// country (docs/MESHWX_UI.md §17.2). Never the box around what happens to be shaded.
  static func make(
    selection: WeatherAreaSelection, tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> WeatherMapBounds {
    guard !selection.isWholeCountry, !selection.states.isEmpty else { return .lower48 }
    let corners = tables.counties(inStates: Set(selection.states)).flatMap { county in
      let outline = geometry.isLoaded ? geometry.rings(for: county.ugc)?.flatMap(\.self) : nil
      return (outline ?? [MeshWXCoordinate(latitude: county.lat, longitude: county.lon)])
        // The Aleutians cross the date line, and a box around both sides of it is the world.
        .filter { county.state != "AK" || $0.longitude < 0 }
        .map(WeatherMapDrawing.coordinate)
    }
    return WeatherMapDrawing.bounds(corners, padding: 0.06) ?? .lower48
  }
}

/// What the map frames on the radar page: a square and, on a map that is far out, the scale it keeps
/// (docs/MESHWX_UI.md §18.2). A value and never a finished box, which would be wrong in another room.
struct WeatherMapTarget: Equatable {
  var square: MeshWXRadarTile
  /// Points to one degree of longitude. Nil frames the square exactly.
  var farScale: Double?

  init(square: MeshWXRadarTile, farScale: Double? = nil) {
    self.square = square
    self.farScale = farScale
  }

  init(_ look: WeatherRadarLook) {
    self.init(square: look.square, farScale: look.farScale)
  }
}

extension WeatherMapBounds {
  /// The box that brings a target into the middle of a room this large, at the scale it is to have there. Nil
  /// for a room with nothing left in it.
  ///
  /// Far out the box is as high as the room and as wide as the square. The height alone sets the scale, and no
  /// corner can lie past 180 degrees, which the shared map would drop without a word.
  static func around(_ target: WeatherMapTarget, room: CGSize) -> WeatherMapBounds? {
    let square = target.square
    let measured = WeatherRadarRoom(
      width: room.width, height: room.height, pointsPerDegree: 1, middle: WeatherRadarFit.middle(of: square))
    guard let fit = WeatherRadarFit.scale(of: square, in: measured) else { return nil }
    var box = WeatherMapBounds(
      minLatitude: square.south, maxLatitude: square.north, minLongitude: square.west, maxLongitude: square.east)
    guard let scale = target.farScale, scale > 0, scale < fit else { return box }
    let up = WeatherMapMercator.up(measured.middle.latitude)
    box.minLatitude = WeatherMapMercator.latitude(up - room.height / 2 / scale)
    box.maxLatitude = WeatherMapMercator.latitude(up + room.height / 2 / scale)
    return box.minLatitude.isFinite && box.maxLatitude.isFinite ? box : nil
  }
}

/// What to key a drawing on: the warnings, the place, and whether outlines have loaded. Never the
/// clock: an unchanged set of alerts is not redrawn every 30 seconds.
struct WeatherMapKey: Hashable {
  var warnings: [MeshWXWarning]
  var place: WeatherPlace?
  var isGeometryLoaded: Bool
}

/// Everything a weather map draws, built off the main actor: overlays, pins and the camera box.
///
/// `@unchecked Sendable` because `MapOverlay` carries `UIColor`, which is immutable; the values
/// are built in a detached task and only read afterwards.
struct WeatherMapDrawing: @unchecked Sendable, Equatable {
  var overlays: [MapOverlay] = []
  var points: [MapPoint] = []
  var bounds: WeatherMapBounds?

  /// A storm-based product's own polygon; otherwise the outlines of the areas it names, or,
  /// while outlines are not loaded and for any area the bundle has no outline for, a pin at the
  /// area's centre.
  ///
  /// - Parameters:
  ///   - loadOutlines: parse the outlines if they are not loaded yet. False draws outlines only
  ///     when they already are.
  ///   - framesPlace: include the place in the camera box, not only the alerts.
  static func make(
    warnings: [MeshWXWarning],
    place: WeatherPlace?,
    framesPlace: Bool,
    loadOutlines: Bool,
    tables: MeshWXTables,
    geometry: MeshWXGeometry
  ) -> WeatherMapDrawing {
    let gathered = self.shapes(
      warnings: warnings, loadOutlines: loadOutlines, tables: tables, geometry: geometry)
    var points = gathered.points
    var framed = gathered.framed

    // The phone's own location is the map's location dot; only a place that is not where the
    // phone is now gets a pin, and no callout over the map's own labels.
    if let place {
      let centre = coordinate(place.coordinate)
      if place.kind != .current {
        // A neutral dot, never the pink dropped pin: on a map whose whole subject is warning
        // polygons in red and orange, a hot-pink marker for *you* reads as one more warning
        // (docs/MESHWX_UI.md §3.1 U-17). The freshest location-fix dot is the one marker in the
        // app's palette that is deliberately not an alert colour.
        points.append(MapPoint(
          id: pointID("place"), coordinate: centre, pinStyle: .locationFix,
          label: nil, isClusterable: false, hopIndex: 0, badgeText: nil))
      }
      if framesPlace || framed.isEmpty { framed.append(centre) }
    }

    return WeatherMapDrawing(
      overlays: overlays(gathered.shapes), points: points, bounds: bounds(framed))
  }

  /// The rings every warning is drawn as and the colour each is drawn in, plus a pin for any area
  /// this bundle has no outline for and every coordinate the camera has to fit.
  ///
  /// Pulled out of ``make(warnings:place:framesPlace:loadOutlines:tables:geometry:)`` so the tool's
  /// one map (``WeatherMapScene``) draws the *same* shapes from the *same* lookup: the alert outlines
  /// over a radar picture have to be the alert outlines.
  static func shapes(
    warnings: [MeshWXWarning],
    loadOutlines: Bool,
    tables: MeshWXTables,
    geometry: MeshWXGeometry
  ) -> (
    shapes: [(MeshWXEventTint, [[CLLocationCoordinate2D]])],
    points: [MapPoint],
    framed: [CLLocationCoordinate2D]
  ) {
    var shapes: [(MeshWXEventTint, [[CLLocationCoordinate2D]])] = []
    var points: [MapPoint] = []
    var framed: [CLLocationCoordinate2D] = []
    let useOutlines = loadOutlines || geometry.isLoaded

    for warning in warnings {
      let tint = MeshWXPresentation.tint(forVTEC: tables.vtec(for: warning.event) ?? "")
      if let polygon = warning.polygon, polygon.count >= 3 {
        let ring = polygon.map(coordinate)
        shapes.append((tint, [ring]))
        framed.append(contentsOf: ring)
        continue
      }
      var rings: [[CLLocationCoordinate2D]] = []
      for area in WeatherFormatting.uniqueAreas(tables.namedAreas(for: warning)) {
        if useOutlines, let outline = geometry.rings(for: area.ugc) {
          rings.append(contentsOf: outline.filter { $0.count >= 3 }.map { $0.map(coordinate) })
        } else if let lat = area.lat, let lon = area.lon {
          let centre = CLLocationCoordinate2D(latitude: lat, longitude: lon)
          points.append(MapPoint(
            id: pointID("area-\(area.ugc)"), coordinate: centre, pinStyle: .droppedPin,
            label: area.name, isClusterable: false, hopIndex: nil, badgeText: nil))
          framed.append(centre)
        }
      }
      if !rings.isEmpty {
        shapes.append((tint, rings))
        framed.append(contentsOf: rings.flatMap { $0 })
      }
    }
    return (shapes, points, framed)
  }

  /// One fill and one outline overlay per colour: the map colours per overlay, not per feature.
  /// Overlays draw in the order given and alerts arrive most urgent first, so they are laid down in
  /// reverse: a tornado warning's polygon sits on top of the heat advisory zones under it.
  ///
  /// For a map of alerts alone. The tool's one map has its own (``WeatherMapScene``).
  static func overlays(_ shapes: [(MeshWXEventTint, [[CLLocationCoordinate2D]])]) -> [MapOverlay] {
    var order: [MeshWXEventTint] = []
    var byTint: [MeshWXEventTint: [[CLLocationCoordinate2D]]] = [:]
    for (tint, rings) in shapes.reversed() {
      if byTint[tint] == nil { order.append(tint) }
      byTint[tint, default: []].append(contentsOf: rings)
    }
    return order.flatMap { tint -> [MapOverlay] in
      let rings = byTint[tint] ?? []
      let color = WeatherFormatting.uiColor(for: tint)
      let fill = MapOverlay(
        id: "weather-fill-\(tint.rawValue)",
        features: rings.enumerated().map { MapOverlay.Feature(id: "fill-\($0.offset)", geometry: .polygon($0.element), weight: 1) },
        paint: .weightedFill(MapOverlay.WeightedFill(color: color, opacity: 0.3...0.3)))
      // A separate outline above the fill: the fill's own hairline vanishes over imagery.
      let outline = MapOverlay(
        id: "weather-outline-\(tint.rawValue)",
        features: rings.enumerated().map {
          MapOverlay.Feature(id: "outline-\($0.offset)", geometry: .polyline(MapOverlay.closedRing($0.element)), weight: 1)
        },
        paint: .weightedLine(MapOverlay.WeightedLine(color: color, width: 2...2, opacity: 0.9...0.9)))
      return [fill, outline]
    }
  }

  static func coordinate(_ value: MeshWXCoordinate) -> CLLocationCoordinate2D {
    CLLocationCoordinate2D(latitude: value.latitude, longitude: value.longitude)
  }

  /// A stable id from a string, so pins keep their identity across updates.
  static func pointID(_ key: String) -> UUID {
    var bytes = [UInt8](key.utf8.suffix(16))
    bytes.append(contentsOf: repeatElement(0, count: 16 - bytes.count))
    return UUID(uuid: (
      bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
      bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
  }

  static func bounds(_ coordinates: [CLLocationCoordinate2D], padding: Double = 0.2) -> WeatherMapBounds? {
    guard let first = coordinates.first else { return nil }
    var box = WeatherMapBounds(
      minLatitude: first.latitude, maxLatitude: first.latitude,
      minLongitude: first.longitude, maxLongitude: first.longitude)
    for coordinate in coordinates.dropFirst() {
      box.minLatitude = min(box.minLatitude, coordinate.latitude)
      box.maxLatitude = max(box.maxLatitude, coordinate.latitude)
      box.minLongitude = min(box.minLongitude, coordinate.longitude)
      box.maxLongitude = max(box.maxLongitude, coordinate.longitude)
    }
    let latitudePad = max((box.maxLatitude - box.minLatitude) * padding, 0.05)
    let longitudePad = max((box.maxLongitude - box.minLongitude) * padding, 0.05)
    return WeatherMapBounds(
      minLatitude: max(-90, box.minLatitude - latitudePad), maxLatitude: min(90, box.maxLatitude + latitudePad),
      minLongitude: max(-180, box.minLongitude - longitudePad), maxLongitude: min(180, box.maxLongitude + longitudePad))
  }
}

// MARK: - The national sweep

/// The shared map showing a prepared drawing, framed on it.
struct WeatherAlertMapView: View {
  @Environment(\.appState) private var appState

  let drawing: WeatherMapDrawing
  let isInteractive: Bool
  /// A tap on the map itself, in plain degrees. Nil — the default, and what every existing caller
  /// passes — leaves the map exactly as it was: taps do nothing.
  var onTap: ((MeshWXCoordinate) -> Void)?
  /// What stands over the map: the camera fits its box into the rest.
  var fitPadding: UIEdgeInsets = .zero
  /// How far up the map's own credits have to be to stay in sight.
  var ornamentMargin: CGFloat?
  /// The person has moved the map: it stays where it is until `frameRequest` changes.
  var holdsCamera = false
  /// Raised to frame the drawing whether or not the camera is held.
  var frameRequest = 0
  /// The person took the map somewhere by hand.
  var onUserCameraMove: (() -> Void)?
  /// The map came to rest, whoever moved it, with the room it shows.
  var onSettle: ((WeatherRadarRoom) -> Void)?
  /// A gesture of the person's came to rest.
  var onUserCameraSettle: (() -> Void)?
  /// What the map frames in place of the drawing. A change of it alone frames nothing.
  var target: WeatherMapTarget?
  /// The map never frames the drawing: without a target it stays where it is.
  var framesTargetOnly = false
  /// The map has been asked to go to `target`.
  var onTargetFrame: (() -> Void)?
  /// North is up on this map, whatever the setting for the other maps says.
  var locksNorth = false
  var allowsPitch = true

  @State private var cameraBounds: MLNCoordinateBounds?
  @State private var cameraVersion = 0
  @State private var isStyleLoaded = false
  @State private var size = CGSize.zero
  /// Raised once each time the view has stopped changing size.
  @State private var settled = 0

  @AppStorage(AppStorageKey.mapStyleSelection.rawValue)
  private var mapStyleSelection: MapStyleSelection = .standard
  @AppStorage(AppStorageKey.mapShowLabels.rawValue)
  private var showLabels = AppStorageKey.defaultMapShowLabels
  @AppStorage(AppStorageKey.mapNorthLocked.rawValue)
  private var isNorthLocked = AppStorageKey.defaultMapNorthLocked

  var body: some View {
    MC1MapView(
      points: drawing.points,
      lines: [],
      overlays: drawing.overlays,
      mapStyle: mapStyleSelection,
      isOffline: !appState.offlineMapService.isNetworkAvailable,
      showLabels: showLabels,
      // The map asks for permission by itself when this is true while undetermined.
      showsUserLocation: appState.locationService.isAuthorized,
      isInteractive: isInteractive,
      showsScale: false,
      isNorthLocked: isNorthLocked || locksNorth,
      isPitchEnabled: allowsPitch,
      cameraRegion: .constant(nil),
      cameraBounds: cameraBounds,
      cameraRegionVersion: cameraVersion,
      fitPadding: fitPadding,
      legalOrnamentBottomMargin: ornamentMargin,
      onPointTap: nil,
      onMapTap: onTap.map { handler in
        { coordinate in
          handler(MeshWXCoordinate(latitude: coordinate.latitude, longitude: coordinate.longitude))
        }
      },
      // The region it carries can already be that of a camera move of the app's own.
      onCameraRegionChange: onUserCameraSettle.map { report in { _ in report() } },
      onUserCameraMove: onUserCameraMove,
      geometryObserver: onSettle.map { report in
        .onSettle { mapView in report(Self.room(of: mapView, fitPadding: fitPadding)) }
      },
      isStyleLoaded: $isStyleLoaded
    )
    .onChange(of: isStyleLoaded) { _, loaded in
      if loaded { frameUnlessHeld() }
    }
    .onChange(of: drawing.bounds) {
      if !framesTargetOnly { frameUnlessHeld() }
    }
    .onChange(of: fitPadding) {
      frameUnlessHeld()
    }
    .onChange(of: frameRequest) {
      frame()
    }
    // Once more when the view has stopped changing size. A camera set while a screen is still
    // growing into place is dropped by the resize: a tapped warning opened on a map of the world.
    .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
    .task(id: size) {
      try? await Task.sleep(for: .milliseconds(450))
      guard !Task.isCancelled, size != .zero else { return }
      // Framed from `onChange`: this closure keeps the drawing and the padding it started with.
      settled += 1
    }
    .onChange(of: settled) {
      frameUnlessHeld()
    }
    .onAppear {
      frameUnlessHeld()
    }
  }

  /// The part of the map the camera frames into, read from the map itself.
  static func room(of mapView: MLNMapView, fitPadding: UIEdgeInsets) -> WeatherRadarRoom {
    let rect = roomRect(bounds: mapView.bounds, padding: fitPadding, safeArea: mapView.safeAreaInsets)
    let middle = mapView.convert(CGPoint(x: rect.midX, y: rect.midY), toCoordinateFrom: mapView)
    return WeatherRadarRoom(
      width: rect.width, height: rect.height, pointsPerDegree: pointsPerDegree(of: mapView),
      middle: MeshWXCoordinate(latitude: middle.latitude, longitude: middle.longitude)
    )
  }

  /// Screen points to one degree of longitude, from the length of that degree on the equator.
  static func pointsPerDegree(of mapView: MLNMapView) -> Double {
    111_319.4908 / mapView.metersPerPoint(atLatitude: 0)
  }

  /// The view less the padding, as `MC1MapView` applies it when it frames a box. Empty when nothing is left.
  static func roomRect(bounds: CGRect, padding: UIEdgeInsets, safeArea: UIEdgeInsets) -> CGRect {
    let top = max(padding.top, safeArea.top + 20)
    let left = max(padding.left, safeArea.left + 20)
    return CGRect(
      x: bounds.minX + left, y: bounds.minY + top, width: max(0, bounds.width - left - padding.right),
      height: max(0, bounds.height - top - padding.bottom)
    )
  }

  /// The box a map of this size frames: the target's in the room it has now, else the drawing's. Nil frames
  /// nothing.
  static func box(
    drawing: WeatherMapBounds?, target: WeatherMapTarget?, framesTargetOnly: Bool, size: CGSize, padding: UIEdgeInsets
  ) -> WeatherMapBounds? {
    guard let target else { return framesTargetOnly ? nil : drawing }
    // The padding of a map with a target always reaches past the safe area.
    let room = roomRect(bounds: CGRect(origin: .zero, size: size), padding: padding, safeArea: .zero)
    return .around(target, room: room.size)
  }

  /// A map held where the person left it is not framed again by itself. One with a target is: the person's
  /// gesture has chosen it.
  private func frameUnlessHeld() {
    if target != nil || !holdsCamera { frame() }
  }

  private func frame() {
    let box = Self.box(
      drawing: drawing.bounds, target: target, framesTargetOnly: framesTargetOnly, size: size, padding: fitPadding)
    guard let box else { return }
    cameraBounds = box.mapLibre
    cameraVersion += 1
    if target != nil { onTargetFrame?() }
  }
}
