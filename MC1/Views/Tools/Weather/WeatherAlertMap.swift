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
  /// A held map slides when `fitPadding` or its own size changes, so that the ground in the middle of its room
  /// stays in the middle at the same scale. Off, a held map does not move. It needs `onSettle`.
  var keepsMiddle = false

  @State private var cameraBounds: MLNCoordinateBounds?
  @State private var cameraVersion = 0
  @State private var isStyleLoaded = false
  @State private var size = CGSize.zero
  /// Raised once each time the view has stopped changing size.
  @State private var settled = 0
  /// Written each time the map comes to rest, so the body never reads it.
  @State private var middle = WeatherMapMiddle()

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
      isNorthLocked: isNorthLocked,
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
      onUserCameraMove: onUserCameraMove.map { report in
        {
          middle.began()
          report()
        }
      },
      geometryObserver: onSettle.map { report in
        .onSettle { mapView in
          let room = Self.room(of: mapView, fitPadding: fitPadding)
          let rest = WeatherMapMiddle.Rest(
            room: room, padding: fitPadding, size: mapView.bounds.size, safeArea: mapView.safeAreaInsets,
            direction: mapView.direction
          )
          let isKept = holdsCamera && keepsMiddle
          // A turn later, since the map reports the beginning of a gesture a turn late: one that is over within
          // it would otherwise end before it began.
          DispatchQueue.main.async { middle.rested(rest, isKept: isKept) }
          report(room)
        }
      },
      isStyleLoaded: $isStyleLoaded
    )
    .onChange(of: isStyleLoaded) { _, loaded in
      if loaded { frameUnlessHeld() }
    }
    .onChange(of: drawing.bounds) {
      frameUnlessHeld()
    }
    .onChange(of: fitPadding) { old, _ in
      frameOrSlide(from: old)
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
      frameOrSlide(from: fitPadding)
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
      middle: MeshWXCoordinate(latitude: middle.latitude, longitude: middle.longitude),
      isNorthUp: isNorthUp(direction: mapView.direction, pitch: mapView.camera.pitch)
    )
  }

  /// Flat, and north within five degrees of up.
  static func isNorthUp(direction: Double, pitch: Double) -> Bool {
    abs(direction - (direction / 360).rounded() * 360) <= 5 && pitch < 1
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

  private func frameUnlessHeld() {
    if !holdsCamera { frame() }
  }

  private func frame() {
    guard let bounds = drawing.bounds else { return }
    middle.released()
    cameraBounds = bounds.mapLibre
    cameraVersion += 1
  }

  /// The room has changed. The slide goes the way every frame goes, so the shared map sees a move of the
  /// app's own and not one of the person's.
  private func frameOrSlide(from old: UIEdgeInsets) {
    guard holdsCamera, keepsMiddle else {
      frameUnlessHeld()
      return
    }
    guard let bounds = middle.bounds(from: old, to: fitPadding, size: size) else { return }
    cameraBounds = bounds.mapLibre
    cameraVersion += 1
  }
}

/// The ground in the middle of a map moved by hand, kept while the room round it changes
/// (docs/MESHWX_UI.md §23).
struct WeatherMapMiddle: Equatable {
  /// The map at rest.
  struct Rest: Equatable {
    var room: WeatherRadarRoom
    var padding: UIEdgeInsets
    /// Of the whole map view.
    var size: CGSize
    var safeArea: UIEdgeInsets
    /// Degrees the map is turned from north.
    var direction: Double
  }

  /// What stays: the ground in the middle, and the scale it is seen at.
  private struct Ground: Equatable {
    var middle: MeshWXCoordinate
    var pointsPerDegree: Double
  }

  /// Nil before the map has come to rest once, and from the start of a gesture until it has come to rest.
  private var rest: Rest?
  /// From the first change of the room until the person moves the map or the app frames it, so that several
  /// changes, or one that comes before the last slide has ended, add no drift.
  private var kept: Ground?

  /// The map came to rest. One that has changed size has moved its ground out of the middle by itself, and
  /// what was there before is kept.
  ///
  /// - Parameter isKept: the ground in the middle is to stay there.
  mutating func rested(_ new: Rest, isKept: Bool) {
    if isKept, kept == nil, let rest, rest.size != new.size { kept = ground(at: rest.padding) }
    rest = new
  }

  /// The person moves the map. Until it stops, its drift included, there is no ground to keep: a slide would
  /// take the map back to where the gesture began.
  mutating func began() {
    kept = nil
    rest = nil
  }

  /// The app frames the map: whatever is in the middle next is what counts.
  mutating func released() {
    kept = nil
  }

  /// The box to frame so that the ground in the middle between the old edges is in the middle between the new
  /// ones, at the same scale. Nil until the map has come to rest, and when no room is left.
  mutating func bounds(from old: UIEdgeInsets, to new: UIEdgeInsets, size: CGSize) -> WeatherMapBounds? {
    guard let rest, let ground = kept ?? ground(at: old), ground.pointsPerDegree > 0 else { return nil }
    kept = ground
    let room = WeatherAlertMapView.roomRect(
      bounds: CGRect(origin: .zero, size: size), padding: new, safeArea: rest.safeArea)
    guard room.width > 0, room.height > 0 else { return nil }
    // On a turned map a box that just fits is smaller, by how far its corners reach.
    let turn = rest.direction * .pi / 180
    let (across, along) = (abs(cos(turn)), abs(sin(turn)))
    let fit = min(
      room.width / (room.width * across + room.height * along),
      room.height / (room.width * along + room.height * across)
    )
    let halfWidth = room.width * fit / 2 / ground.pointsPerDegree
    let halfHeight = room.height * fit / 2 / ground.pointsPerDegree
    let up = WeatherMapMercator.up(ground.middle.latitude)
    let box = WeatherMapBounds(
      minLatitude: WeatherMapMercator.latitude(up - halfHeight),
      maxLatitude: WeatherMapMercator.latitude(up + halfHeight),
      minLongitude: ground.middle.longitude - halfWidth, maxLongitude: ground.middle.longitude + halfWidth
    )
    guard box.minLatitude.isFinite, box.maxLatitude.isFinite, box.minLongitude.isFinite else { return nil }
    return box
  }

  private func ground(at padding: UIEdgeInsets) -> Ground? {
    rest.map {
      Ground(
        middle: $0.room.brought(from: $0.padding, to: padding).middle, pointsPerDegree: $0.room.pointsPerDegree)
    }
  }
}
