import CoreLocation
import MapLibre
import MC1Services
import MeshWX
import UIKit

/// The blocks of one color and strength, which the map draws as one shape.
struct WeatherRadarPaint: Hashable {
  let kind: WeatherRadarMosaic.Kind
  let isFaint: Bool

  init(kind: WeatherRadarMosaic.Kind, isFaint: Bool = false) {
    self.kind = kind
    self.isFaint = isFaint
  }

  init(_ block: WeatherRadarMosaic.Block) { self.init(kind: block.kind, isFaint: block.isFaint) }

  /// The seven there are, in the order they are drawn.
  static let all = [WeatherRadarPaint(kind: .veil)] + [WeatherRadarMosaic.Kind.light, .moderate, .heavy].flatMap {
    [WeatherRadarPaint(kind: $0), WeatherRadarPaint(kind: $0, isFaint: true)]
  }

  /// What a shape carries for its color to be found by.
  var name: String {
    let name = switch kind {
    case .veil: "veil"
    case .light: "light"
    case .moderate: "moderate"
    case .heavy: "heavy"
    }
    return isFaint ? "\(name)-faint" : name
  }
}

/// A mosaic as the map takes it. Making one is work for a background task; handing it over is not.
///
/// `@unchecked Sendable` because the shape is made in one place and only read afterwards.
struct WeatherRadarShapes: @unchecked Sendable, Equatable {
  let key: WeatherRadarMosaic.Key
  let blocks: [WeatherRadarMosaic.Block]
  /// One feature to a color and strength, so seven at most.
  let shape: MLNShapeCollectionFeature

  static func == (lhs: WeatherRadarShapes, rhs: WeatherRadarShapes) -> Bool { lhs.key == rhs.key }

  init(_ mosaic: WeatherRadarMosaic) {
    key = mosaic.key
    blocks = mosaic.blocks
    let grouped = Dictionary(grouping: mosaic.blocks, by: WeatherRadarPaint.init)
    shape = MLNShapeCollectionFeature(shapes: WeatherRadarPaint.all.compactMap { paint in
      guard let blocks = grouped[paint] else { return nil }
      let feature = MLNMultiPolygonFeature(polygons: blocks.map { block in
        // An open ring is cut wrong at the edges of the map's tiles.
        var ring = MapOverlay.closedRing(WeatherRadarDrawing.ring(block.box))
        return MLNPolygon(coordinates: &ring, count: UInt(ring.count))
      })
      feature.attributes = [WeatherRadarMapLayer.paintAttribute: paint.name]
      return feature
    })
  }
}

/// The marks of a run, ready to be shown one after another.
struct WeatherRadarFilm: Sendable, Equatable {
  let key: WeatherRadarRun.Key
  let marks: [WeatherRadarShapes]

  static func == (lhs: WeatherRadarFilm, rhs: WeatherRadarFilm) -> Bool { lhs.key == rhs.key }

  /// Work for a background task.
  init(_ run: WeatherRadarRun) {
    key = run.key
    marks = run.marks.indices.map { WeatherRadarShapes(run.mosaic(at: $0)) }
  }
}

/// The radar on the tool's one map: the veil over ground without a picture and the rain, in sources and layers of its
/// own in the map's style (docs/MESHWX_UI.md §18.2).
///
/// The shared overlays do not serve here. They wait until the map rests, they lie over the names of places, and they
/// smooth their edges, which draws a line wherever two blocks meet. This is the only code of the tool that touches the
/// style. It takes the map from `WeatherAlertMapView` each time that comes to rest and right after a style has loaded,
/// and looks its own sources up by name each time: a style that was loaded anew has none of them.
@MainActor
final class WeatherRadarMapLayer {
  /// How the radar gets on the map.
  enum Way {
    /// Sources and layers of its own.
    case style
    /// The same blocks through the shared overlays (`WeatherRadarDrawing.mapOverlays(_:on:)`): over the names, and
    /// only while the map stands still.
    case overlays
  }

  /// The one switch between the two.
  static let way = Way.style

  /// How long a turned or tilted map takes to lie north up and flat before a trip.
  static let straightenSeconds = 0.25
  /// A map turned or tilted less than this, in degrees, counts as straight.
  static let straightDegrees = 1.0
  /// Has the map cut a mark's shapes where they are handed over and not in the background. It would hold up the main
  /// thread for as long.
  static let marksLoadAtOnce = false
  /// A layer that is not shown. At 0 the map may let its shapes go and blink when they come back.
  static let hiddenOpacity = 0.001

  nonisolated static let paintAttribute = "paint"

  enum ID {
    static let rest = "weather-radar-rest"
    static func mark(_ index: Int) -> String { "weather-radar-mark-\(index)" }
    static let marks = (0..<WeatherRadarLoop.maxFrames).map(mark)
    /// Sources and layers have the same names.
    static let all = [rest] + marks
  }

  private(set) weak var mapView: MLNMapView?
  /// The part of the map the person sees over the resting panel, in the map's own points.
  var view = CGRect.zero

  // What is to be on the map.
  private var basemap = WeatherRadarPalette.Basemap.light
  /// Nil takes everything off.
  private var rest: WeatherRadarShapes?
  private var film: WeatherRadarFilm?
  private var mark: Int?

  // What is in the style, as long as its layers are.
  private var drawnBasemap: WeatherRadarPalette.Basemap?
  private var drawnRest: WeatherRadarMosaic.Key?
  private var drawnFilm: WeatherRadarRun.Key?
  private var drawnID: String?
  /// How often shapes were handed to the map.
  private(set) var handovers = 0

  // MARK: - What to show

  /// The map as it is now: at rest, or with a style that has just loaded.
  func attach(_ mapView: MLNMapView) {
    self.mapView = mapView
    sync()
  }

  func show(on basemap: WeatherRadarPalette.Basemap) {
    guard self.basemap != basemap else { return }
    self.basemap = basemap
    sync()
  }

  /// The merged pictures, on the map at once and also while it moves. The same ones again are nothing to do.
  func show(rest: WeatherRadarShapes) {
    self.rest = rest
    sync()
  }

  /// Hands the marks of a run over ahead of time: the map tells nobody when it has them ready.
  func prepare(_ film: WeatherRadarFilm?) {
    self.film = film
    sync()
  }

  /// One mark of the run that was prepared, or the pictures at rest.
  func show(mark: Int?) {
    self.mark = mark
    sync()
  }

  /// Takes the radar off the map, with everything it has in the style.
  func clear() {
    (rest, film, mark) = (nil, nil, nil)
    sync()
  }

  // MARK: - The style

  private func sync() {
    guard Self.way == .style, let style = mapView?.style else { return }
    apply(to: style)
  }

  /// Brings a style in line with what is to be shown.
  func apply(to style: MLNStyle) {
    guard let rest else {
      remove(from: style)
      return
    }
    if style.layer(withIdentifier: ID.rest) == nil {
      remove(from: style)
      wake()
      add(to: style)
    } else if drawnBasemap != basemap {
      wake()
      if drawnBasemap?.isImage != basemap.isImage { place(in: style) }
      paint(in: style)
    }
    drawnBasemap = basemap

    if drawnRest != rest.key {
      hand(rest.shape, to: ID.rest, in: style)
      drawnRest = rest.key
    }
    // The pictures at rest are back before the marks of a run that has ended are emptied.
    if mark == nil { reveal(ID.rest, in: style) }
    if drawnFilm != film?.key {
      for (index, id) in ID.marks.enumerated() {
        let shapes = film.flatMap { $0.marks.indices.contains(index) ? $0.marks[index] : nil }
        if shapes != nil || drawnFilm != nil { hand(shapes?.shape, to: id, in: style) }
      }
      drawnFilm = film?.key
    }
    if let mark { reveal(film?.marks.indices.contains(mark) == true ? ID.mark(mark) : ID.rest, in: style) }
  }

  private func hand(_ shape: MLNShape?, to id: String, in style: MLNStyle) {
    guard let source = style.source(withIdentifier: id) as? MLNShapeSource else { return }
    wake()
    source.shape = shape
    handovers += 1
  }

  /// Shows one of the six and hides the others, between two frames of the map.
  private func reveal(_ id: String, in style: MLNStyle) {
    guard drawnID != id else { return }
    wake()
    for other in ID.all {
      (style.layer(withIdentifier: other) as? MLNFillStyleLayer)?.fillOpacity = Self.opacity(isShown: other == id)
    }
    drawnID = id
  }

  private func add(to style: MLNStyle) {
    for id in ID.all {
      // The corners stay where they are: neighboring blocks share them. And each of the map's own tiles ends at its
      // edge, or a gray that can be seen through would be laid down twice where two of them overlap.
      var options: [MLNShapeSourceOption: Any] = [.simplificationTolerance: 0, .buffer: 0]
      if Self.marksLoadAtOnce, id != ID.rest { options[.synchronousUpdate] = true }
      style.addSource(MLNShapeSource(identifier: id, shape: nil, options: options))
    }
    place(in: style)
  }

  private func remove(from style: MLNStyle) {
    let layers = ID.all.compactMap { style.layer(withIdentifier: $0) }
    let sources = ID.all.compactMap { style.source(withIdentifier: $0) }
    (drawnBasemap, drawnRest, drawnFilm, drawnID) = (nil, nil, nil, nil)
    guard !layers.isEmpty || !sources.isEmpty else { return }
    wake()
    layers.forEach(style.removeLayer)
    sources.forEach(style.removeSource)
  }

  /// Puts the six layers where they belong on this map, one directly over the other.
  private func place(in style: MLNStyle) {
    for id in ID.all {
      if let layer = style.layer(withIdentifier: id) { style.removeLayer(layer) }
    }
    var below = anchor(in: style)
    for id in ID.all {
      guard let source = style.source(withIdentifier: id) else { continue }
      let layer = MLNFillStyleLayer(identifier: id, source: source)
      layer.fillAntialiased = NSExpression(forConstantValue: false)
      layer.fillColor = Self.color(on: basemap)
      layer.fillOpacity = Self.opacity(isShown: id == drawnID)
      let atOnce = MLNTransition(duration: 0, delay: 0)
      layer.fillOpacityTransition = atOnce
      layer.fillColorTransition = atOnce
      if let below {
        style.insertLayer(layer, above: below)
      } else if let shared = style.layer(withIdentifier: MapLayerID.overlayBaseAnchor) {
        style.insertLayer(layer, below: shared)
      } else {
        style.addLayer(layer)
      }
      below = layer
    }
  }

  private func paint(in style: MLNStyle) {
    for id in ID.all {
      (style.layer(withIdentifier: id) as? MLNFillStyleLayer)?.fillColor = Self.color(on: basemap)
    }
  }

  /// What the radar lies directly over: the image on a map that is one; else the last layer of the drawn map that is
  /// not made of names, so all ground, water, buildings, roads and borders are under it. The dark map draws the names
  /// of waters before its roads, so the first layer of names would be too low.
  private func anchor(in style: MLNStyle) -> MLNStyleLayer? {
    if basemap.isImage, let image = style.layer(withIdentifier: MapLayerID.topoLayer) { return image }
    return style.layers.prefix { $0.identifier != MapLayerID.satelliteLayer }.last { layer in
      !(layer is MLNSymbolStyleLayer) && !ID.all.contains(layer.identifier)
    }
  }

  /// The colors with their opacity in them, by what each shape carries.
  static func color(on basemap: WeatherRadarPalette.Basemap) -> NSExpression {
    var colors: [NSExpression: NSExpression] = [:]
    for paint in WeatherRadarPaint.all {
      let color = WeatherRadarPalette.color(of: paint.kind, isFaint: paint.isFaint, on: basemap)
      colors[NSExpression(forConstantValue: paint.name)] = NSExpression(forConstantValue: color)
    }
    return NSExpression(
      forMLNMatchingKey: NSExpression(forKeyPath: paintAttribute), in: colors,
      default: NSExpression(forConstantValue: UIColor.clear))
  }

  private static func opacity(isShown: Bool) -> NSExpression {
    NSExpression(forConstantValue: isShown ? 1 : hiddenOpacity)
  }

  /// The shared map draws one frame a second while nothing happens on it, and a change of the style wakes it only
  /// when it makes the change itself.
  private func wake() {
    (mapView as? MC1MapView.IdleAwareMapView)?.onUserActivity?()
  }

  // MARK: - Where the map is

  /// The ground on screen at this moment, also in the middle of a drag. Nil before the map has a size.
  func ground() -> WeatherRadarGround? {
    guard let mapView, view.width > 0, view.height > 0, mapView.bounds.contains(CGPoint(x: view.midX, y: view.midY))
    else { return nil }
    func ground(_ point: CGPoint) -> MeshWXCoordinate {
      let place = CGPoint(x: view.minX + point.x, y: view.minY + point.y)
      let coordinate = mapView.convert(place, toCoordinateFrom: mapView)
      return MeshWXCoordinate(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }
    let middle = ground(CGPoint(x: view.width / 2, y: view.height / 2))
    let scale = WeatherAlertMapView.pointsPerDegree(of: mapView)
    guard middle.latitude.isFinite, middle.longitude.isFinite, scale.isFinite, scale > 0 else { return nil }
    let places = WeatherRadarGround.spread(over: view.size)
    return WeatherRadarGround(
      spot: WeatherRadarGround.Spot(middle: middle, pointsPerDegree: scale), size: view.size,
      points: places.points.map(ground), corners: places.corners.map(ground))
  }

  /// Turns the map north up and flat about its middle, and says when it is. False when a touch has stopped it.
  func straighten(then go: @escaping @MainActor (_ isStraight: Bool) -> Void) {
    guard let mapView, !Self.isStraight(mapView) else { return go(true) }
    wake()
    // The map gives its center within the edges it was last framed in, and takes one within its own insets. So the
    // middle is read from the screen.
    let inside = mapView.bounds.inset(by: mapView.contentInset)
    let middle = mapView.convert(CGPoint(x: inside.midX, y: inside.midY), toCoordinateFrom: mapView)
    let camera = MLNMapCamera(
      lookingAtCenter: middle,
      altitude: MLNAltitudeForZoomLevel(mapView.zoomLevel, 0, middle.latitude, mapView.frame.size), pitch: 0, heading: 0)
    mapView.setCamera(
      camera, withDuration: UIAccessibility.isReduceMotionEnabled ? 0 : Self.straightenSeconds,
      animationTimingFunction: CAMediaTimingFunction(name: .easeInEaseOut)
    ) { [weak mapView] in
      MainActor.assumeIsolated { go(mapView.map(Self.isStraight) ?? true) }
    }
  }

  static func isStraight(_ mapView: MLNMapView) -> Bool {
    let turn = mapView.direction.truncatingRemainder(dividingBy: 360)
    return min(abs(turn), 360 - abs(turn)) < straightDegrees && mapView.camera.pitch < straightDegrees
  }
}
