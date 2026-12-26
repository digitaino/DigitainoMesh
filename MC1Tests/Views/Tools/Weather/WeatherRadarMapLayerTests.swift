import CoreLocation
import MapLibre
@testable import MC1
import MC1Services
import MeshWX
import Testing
import UIKit

/// The radar's own sources and layers in the map's style (docs/MESHWX_UI.md §18.2), on a real map with the shared
/// map's own set-up, and the two styles as the map provider has them, without their data.
@Suite("Weather radar map layer", .serialized)
@MainActor
struct WeatherRadarMapLayerTests {
  typealias R = WeatherRadarFixture
  typealias F = WeatherFormattingTests
  typealias ID = WeatherRadarMapLayer.ID

  private final class FixtureBundle {}

  enum Style: String, CaseIterable {
    case light, dark

    func url() throws -> URL {
      try #require(Bundle(for: FixtureBundle.self).url(forResource: "radar-style-\(rawValue)", withExtension: "json"))
    }
  }

  /// The shared map on a phone's screen.
  @MainActor
  final class Stage {
    let coordinator = MC1MapView.Coordinator()
    let layer = WeatherRadarMapLayer()
    private let window: UIWindow
    var map: MLNMapView { coordinator.mapView }

    /// The images stay hidden, or the test would fetch them: where the radar lies does not depend on it.
    init(_ style: Style) async throws {
      let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
      window = UIWindow(windowScene: scene)
      window.frame = CGRect(x: 0, y: 0, width: 430, height: 932)
      let root = UIViewController()
      window.rootViewController = root
      window.isHidden = false
      map.frame = window.bounds
      root.view.addSubview(map)
      map.delegate = coordinator
      coordinator.currentMapStyle = .standard
      try await load(style)
      map.setCenter(CLLocationCoordinate2D(latitude: 30, longitude: -98), zoomLevel: 5, animated: false)
    }

    func load(_ style: Style) async throws {
      coordinator.isStyleLoaded = false
      map.styleURL = try style.url()
      try await waitUntil("the style is there") { self.coordinator.isStyleLoaded }
    }

    func close() { window.isHidden = true }

    var names: [String] { map.style?.layers.map(\.identifier) ?? [] }
    var own: [String] { names.filter { $0.hasPrefix("weather-radar") } }
    var ownSources: [String] {
      map.style?.sources.map(\.identifier).filter { $0.hasPrefix("weather-radar") }.sorted() ?? []
    }

    func under(_ id: String) -> String? {
      let names = names
      return names.firstIndex(of: id).flatMap { $0 > 0 ? names[$0 - 1] : nil }
    }

    func over(_ id: String) -> String? {
      let names = names
      return names.firstIndex(of: id).flatMap { $0 + 1 < names.count ? names[$0 + 1] : nil }
    }

    func fill(_ id: String) -> MLNFillStyleLayer? { map.style?.layer(withIdentifier: id) as? MLNFillStyleLayer }

    /// What MapLibre itself has ready of a source where the map stands. Only at the scale the stage opens with: at others
    /// one of its tiles can hold a polygon without corners, which MapLibre cannot hand back.
    func paints(_ id: String) -> Set<String> {
      let source = map.style?.source(withIdentifier: id) as? MLNShapeSource
      return Set((source?.features(matching: nil) ?? [])
        .compactMap { $0.attribute(forKey: WeatherRadarMapLayer.paintAttribute) as? String })
    }

    /// The color of each paint, as the style has it.
    func colors(_ id: String) -> [String: String] { WeatherRadarMapLayerTests.colors(fill(id)?.fillColor) }

    /// The layers that are not hidden.
    var shown: [String] {
      ID.all.filter { (fill($0)?.fillOpacity.constantValue as? NSNumber)?.doubleValue == 1 }
    }
  }

  private static func shapes(_ tiles: [WeatherStoredRadarTile]) -> WeatherRadarShapes {
    WeatherRadarShapes(.make(tiles: tiles, now: F.now))
  }

  static func colors(_ expression: NSExpression?) -> [String: String] {
    guard let json = expression?.mgl_jsonExpressionObject as? [Any], json.count > 3 else { return [:] }
    return stride(from: 2, to: json.count - 1, by: 2).reduce(into: [:]) { colors, index in
      let names = (json[index] as? [String]) ?? (json[index] as? String).map { [$0] } ?? []
      for name in names { colors[name] = "\(json[index + 1])" }
    }
  }

  private static func expected(_ basemap: WeatherRadarPalette.Basemap) -> [String: String] {
    colors(WeatherRadarMapLayer.color(on: basemap))
  }

  private static let allRain: Set = ["veil", "light", "moderate", "heavy", "moderate-faint"]
  private static let rain = shapes([R.picture(wet: [.light, .moderate, .heavy]), R.picture(R.houstonMiddle, minutesOld: 40)])
  private static let hour = [48, 33, 18, 3].map { R.picture(minutesOld: $0) }

  private static func film() throws -> WeatherRadarFilm {
    let ground = WeatherRadarGround.flat(.home(for: R.austin.coordinate, size: R.view), size: R.view)
    return WeatherRadarFilm(try #require(WeatherRadarRun.make(ground: ground, tiles: hour, now: F.now)))
  }

  // MARK: - Where it lies

  @Test
  func `the layer lies over buildings, roads and borders and under place names, on light and on dark`() async throws {
    for (style, basemap, border, name) in [
      (Style.light, WeatherRadarPalette.Basemap.light, "boundary_disputed", "waterway_line_label"),
      (.dark, .dark, "boundary_country_z5-", "place_other")
    ] {
      let stage = try await Stage(style)
      defer { stage.close() }
      stage.layer.show(on: basemap)
      stage.layer.show(rest: Self.rain)
      stage.layer.attach(stage.map)
      #expect(stage.own == ID.all && stage.ownSources == ID.all.sorted())
      #expect(stage.under(ID.rest) == border && stage.over(ID.mark(4)) == name)
      // Nothing but names is over it, up to the images and the shared overlays.
      let layers = try #require(stage.map.style?.layers)
      let last = try #require(layers.lastIndex { $0.identifier.hasPrefix("weather-radar") })
      let base = layers[(last + 1)...].prefix { $0.identifier != MapLayerID.satelliteLayer }
      #expect(!base.isEmpty && base.allSatisfy { $0 is MLNSymbolStyleLayer }, "\(style)")
    }
  }

  @Test
  func `over the image on satellite, and on topographic`() async throws {
    for basemap in [WeatherRadarPalette.Basemap.satellite, .topographic] {
      let stage = try await Stage(.light)
      defer { stage.close() }
      stage.layer.show(on: basemap)
      stage.layer.show(rest: Self.rain)
      stage.layer.attach(stage.map)
      #expect(stage.under(ID.rest) == MapLayerID.topoLayer)
      #expect(stage.over(ID.mark(4)) == MapLayerID.overlayBaseAnchor)
    }
  }

  @Test
  func `every shared overlay is above it`() async throws {
    let line = MapOverlay(
      id: "test", features: [MapOverlay.Feature(
        id: "a", geometry: .polyline([CLLocationCoordinate2D(latitude: 30, longitude: -98), CLLocationCoordinate2D(latitude: 31, longitude: -98)]),
        weight: 1)],
      paint: .weightedLine(MapOverlay.WeightedLine(color: .gray, width: 1...1)))
    for look in MapStyleSelection.allCases {
      for isFirst in [false, true] {
        let stage = try await Stage(.light)
        defer { stage.close() }
        stage.layer.show(on: WeatherRadarPalette.Basemap(style: look, isDarkMode: false, isOffline: false))
        func addOverlay() {
          stage.coordinator.currentOverlays = [line]
          stage.coordinator.syncStyleLayersIfReady(in: stage.map)
        }
        if isFirst { addOverlay() }
        stage.layer.show(rest: Self.rain)
        stage.layer.attach(stage.map)
        if !isFirst { addOverlay() }
        let names = stage.names
        let radar = try #require(names.lastIndex { $0.hasPrefix("weather-radar") })
        let overlay = try #require(names.firstIndex(of: MapOverlayID.lineLayer("test")))
        #expect(radar < overlay, "\(look), \(isFirst)")
      }
    }
  }

  // MARK: - Staying there

  @Test
  func `it is there again after a style reload`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    // As the shared map tells of it.
    stage.coordinator.geometryObserver = .onSettle { stage.layer.attach($0) }
    stage.layer.show(rest: Self.rain)
    stage.layer.attach(stage.map)
    try await waitUntil("it is drawn") { stage.paints(ID.rest) == Self.allRain }
    #expect(Self.expected(.light).count == 7 && Self.expected(.light) != Self.expected(.dark))
    for (style, basemap, border) in [
      (Style.dark, WeatherRadarPalette.Basemap.dark, "boundary_country_z5-"), (.light, .light, "boundary_disputed")
    ] {
      stage.layer.show(on: basemap)
      try await stage.load(style)
      #expect(stage.own == ID.all && stage.under(ID.rest) == border)
      #expect(stage.shown == [ID.rest] && stage.colors(ID.rest) == Self.expected(basemap))
      try await waitUntil("it is drawn in \(style)") { stage.paints(ID.rest) == Self.allRain }
    }
    // With radar closed a new style gets nothing of it.
    stage.layer.clear()
    try await stage.load(.dark)
    #expect(stage.own.isEmpty && stage.ownSources.isEmpty)
  }

  @Test
  func `light to satellite moves it and changes its colors, and back`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    stage.layer.show(rest: Self.rain)
    stage.layer.attach(stage.map)
    let handovers = stage.layer.handovers
    for (basemap, under) in [
      (WeatherRadarPalette.Basemap.satellite, MapLayerID.topoLayer), (.light, "boundary_disputed")
    ] {
      stage.layer.show(on: basemap)
      #expect(stage.own == ID.all && stage.under(ID.rest) == under)
      #expect(ID.all.allSatisfy { stage.colors($0) == Self.expected(basemap) })
      #expect(stage.shown == [ID.rest])
    }
    #expect(stage.layer.handovers == handovers, "the shapes stay where they are")
  }

  @Test
  func `clear leaves nothing`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    let before = stage.names
    stage.layer.attach(stage.map)
    #expect(stage.names == before, "with radar closed nothing is added")
    stage.layer.show(rest: Self.rain)
    stage.layer.prepare(try Self.film())
    stage.layer.show(mark: 1)
    stage.layer.clear()
    #expect(stage.names == before && stage.ownSources.isEmpty)
    // Opened again it is as it was.
    stage.layer.show(rest: Self.rain)
    #expect(stage.own == ID.all && stage.shown == [ID.rest])
    try await waitUntil("it is drawn") { stage.paints(ID.rest) == Self.allRain }
  }

  // MARK: - What it draws

  @Test
  func `the same mosaic is not set twice`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    stage.layer.attach(stage.map)
    let tiles = [R.picture(minutesOld: 12)]
    stage.layer.show(rest: Self.shapes(tiles))
    let handovers = stage.layer.handovers
    stage.layer.show(rest: Self.shapes(tiles))
    stage.layer.attach(stage.map)
    #expect(stage.layer.handovers == handovers)
    stage.layer.show(rest: Self.shapes(tiles + [R.picture(R.houstonClosest)]))
    #expect(stage.layer.handovers == handovers + 1)
  }

  @Test
  func `at most seven features to a source`() throws {
    let all = Self.shapes([
      R.picture(wet: [.light, .moderate, .heavy]),
      R.picture(R.houstonClosest, minutesOld: 40, wet: [.light, .moderate, .heavy])
    ])
    let names = all.shape.shapes.compactMap { ($0 as? MLNFeature)?.attribute(forKey: WeatherRadarMapLayer.paintAttribute) as? String }
    #expect(names == ["veil", "light", "light-faint", "moderate", "moderate-faint", "heavy", "heavy-faint"])
    // Every block is one ring, closed, at the very corners the mosaic has: neighbors share theirs.
    let rings = all.shape.shapes.compactMap { $0 as? MLNMultiPolygonFeature }.flatMap(\.polygons)
    #expect(rings.count == all.blocks.count)
    func corners(_ ring: MLNPolygon) -> [Double] {
      let points = (0..<Int(ring.pointCount)).map { ring.coordinates[$0] }
      return [points.map(\.latitude).min(), points.map(\.longitude).min(), points.map(\.latitude).max(), points.map(\.longitude).max()]
        .compactMap(\.self)
    }
    let drawn = Set(rings.map(corners))
    #expect(drawn == Set(all.blocks.map { [$0.box.south, $0.box.west, $0.box.north, $0.box.east] }))
    #expect(rings.allSatisfy { $0.pointCount == 5 })
  }

  @Test
  func `a 1 degree patch in a 2 degree one is drawn on 1/32 degree, in at most seven features`() throws {
    let fine = MeshWXRadarTile(south: 30, west: -98, zoom: -1)
    let all = Self.shapes([
      R.picture(MeshWXRadarTile(south: 30, west: -98, zoom: 0), minutesOld: 40, wet: [.light, .moderate, .heavy], column: 20),
      R.picture(fine, minutesOld: 3, wet: [.light, .moderate, .heavy], column: 1)
    ])
    #expect(all.shape.shapes.count == 7)
    let corners = all.blocks.flatMap { [$0.box.south, $0.box.west, $0.box.north, $0.box.east] }
    // But for the ends of the map.
    #expect(corners.filter { abs($0) < 85 }.allSatisfy { ($0 * 32).rounded() == $0 * 32 })
    // Cells of 1/32 degree, whose edges no larger patch has.
    let small = all.blocks.filter { $0.kind != .veil && !$0.isFaint }
    #expect(small.count == 3 && small.allSatisfy { $0.box.east - $0.box.west == 1.0 / 32 && $0.box.north == 31 })
    #expect(small.contains { ($0.box.west * 16).rounded() != $0.box.west * 16 })
    // The map gets them as they are.
    let rings = all.shape.shapes.compactMap { $0 as? MLNMultiPolygonFeature }.flatMap(\.polygons)
    #expect(rings.count == all.blocks.count)
    let drawn = rings.flatMap { ring in
      (0..<Int(ring.pointCount)).flatMap { [ring.coordinates[$0].latitude, ring.coordinates[$0].longitude] }
    }
    #expect(Set(drawn) == Set(corners))
  }

  @Test
  func `a picture is set while the map moves`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    stage.layer.show(rest: Self.shapes([]))
    stage.layer.attach(stage.map)
    try await waitUntil("the veil is drawn") { stage.paints(ID.rest) == ["veil"] }
    stage.coordinator.isUserInteracting = true
    stage.layer.show(rest: Self.rain)
    try await waitUntil("it is drawn") { stage.paints(ID.rest) == Self.allRain }
    #expect(stage.coordinator.isUserInteracting)
  }

  @Test
  func `every change on an idle map sets the frame rate back to default`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    stage.layer.attach(stage.map)
    let film = try Self.film()
    let changes: [(String, () -> Void)] = [
      ("opening", { stage.layer.show(rest: Self.rain) }),
      ("a picture", { stage.layer.show(rest: Self.shapes([R.picture()])) }),
      ("the marks", { stage.layer.prepare(film) }),
      ("a step", { stage.layer.show(mark: 0) }), ("the next", { stage.layer.show(mark: 1) }),
      ("the end of a run", { stage.layer.show(mark: nil) }),
      ("another map", { stage.layer.show(on: .satellite) }), ("closing", { stage.layer.clear() })
    ]
    for (name, change) in changes {
      stage.map.preferredFramesPerSecond = MC1MapView.IdleFrameRate.idleFramesPerSecond
      change()
      #expect(stage.map.preferredFramesPerSecond == .default, "\(name)")
    }
    // And nothing to change does not wake it.
    stage.map.preferredFramesPerSecond = MC1MapView.IdleFrameRate.idleFramesPerSecond
    stage.layer.clear()
    #expect(stage.map.preferredFramesPerSecond == MC1MapView.IdleFrameRate.idleFramesPerSecond)
  }

  @Test
  func `a mark switches one layer on and one off`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    let film = try Self.film()
    #expect(film.marks.count == 4)
    stage.layer.show(rest: Self.rain)
    stage.layer.prepare(film)
    stage.layer.attach(stage.map)
    #expect(stage.shown == [ID.rest], "the pictures at rest stay until the first mark")
    // The marks are cut and ready while they are still hidden.
    try await waitUntil("every mark is ready") { (0..<4).allSatisfy { stage.paints(ID.mark($0)).contains("veil") } }
    let handovers = stage.layer.handovers
    for mark in [0, 1, 2, 3, 0] {
      stage.layer.show(mark: mark)
      #expect(stage.shown == [ID.mark(mark)] && stage.own == ID.all)
    }
    // A step hands nothing over, and neither does the same run prepared again.
    stage.layer.prepare(film)
    #expect(stage.layer.handovers == handovers)
    // A picture that comes meanwhile is under it when the run ends.
    stage.layer.show(rest: Self.shapes([R.picture(), R.picture(R.houstonClosest)]))
    #expect(stage.shown == [ID.mark(0)])
    stage.layer.show(mark: nil)
    #expect(stage.shown == [ID.rest])
    // Without a run the marks are empty, and the layers stay.
    stage.layer.prepare(nil)
    #expect(stage.own == ID.all)
    try await waitUntil("the marks are empty") { ID.marks.allSatisfy { stage.paints($0).isEmpty } }
    #expect((stage.fill(ID.mark(0))?.fillOpacity.constantValue as? NSNumber)?.doubleValue ?? 0 > 0, "never quite nothing")
  }

  /// MapLibre's own answer to what it has drawn where.
  @Test
  func `gray, rain and dry ground are each drawn where they are`() async throws {
    let stage = try await Stage(.dark)
    defer { stage.close() }
    stage.layer.show(on: .dark)
    // The northern row of Austin's square, a cell in three.
    stage.layer.show(rest: Self.shapes([R.picture(wet: [.light, .moderate, .heavy])]))
    stage.layer.attach(stage.map)
    func drawn(_ latitude: Double, _ longitude: Double) -> [String] {
      let point = stage.map.convert(CLLocationCoordinate2D(latitude: latitude, longitude: longitude), toPointTo: stage.map)
      return stage.map.visibleFeatures(at: point, styleLayerIdentifiers: [ID.rest])
        .compactMap { $0.attribute(forKey: WeatherRadarMapLayer.paintAttribute) as? String }
    }
    stage.map.setCenter(CLLocationCoordinate2D(latitude: 30.5, longitude: -98.5), zoomLevel: 7, animated: false)
    let cell = 1.0 / 16
    let north = 31 - cell / 2
    try await waitUntil("the map has drawn it") { drawn(north, -99 + cell / 2) == ["light"] }
    #expect(drawn(north, -99 + 3.5 * cell) == ["moderate"] && drawn(north, -99 + 6.5 * cell) == ["heavy"])
    #expect(drawn(north, -99 + 1.5 * cell) == [] && drawn(30, -98.5) == [], "dry ground is clear")
    #expect(drawn(31.4, -98.5) == ["veil"] && drawn(30, -99.4) == ["veil"])
  }

  /// The veil has to look like one sheet: every point of the screen is one of the colors there are, and none is a line
  /// where two blocks, or two of the map's own tiles, meet or lie over each other.
  @Test
  func `the veil is one sheet, with no line where two blocks meet`() async throws {
    let wet: [MeshWXRadarLevel] = [.light, .moderate, .heavy]
    let tiles = [
      R.picture(wet: wet), R.picture(R.houstonClosest, minutesOld: 40, wet: wet),
      R.picture(MeshWXRadarTile(south: 28, west: -104, zoom: 1), wet: wet),
      R.picture(
        MeshWXRadarTile(south: 31, west: -98, zoom: 0), wet: wet, bounds: MeshWXRadarBounds(row0: 0, row1: 12, col0: 3, col1: 20))
    ]
    let stage = try await Stage(.light)
    defer { stage.close() }
    stage.layer.show(rest: Self.shapes(tiles))
    stage.layer.attach(stage.map)
    let map = stage.map
    for (zoom, direction, pitch) in [
      (2.2, 0.0, 0.0), (3.6, 0, 0), (4.3, 0, 0), (5.5, 0, 0), (6.1, 0, 0), (6.1, 33, 0), (6.1, 33, 45), (7.7, 0, 0), (8.4, 0, 0)
    ] {
      map.setCenter(CLLocationCoordinate2D(latitude: 31, longitude: -98.6), zoomLevel: zoom, animated: false)
      let camera = map.camera
      camera.heading = direction
      camera.pitch = pitch
      map.setCamera(camera, animated: false)
      try await Task.sleep(for: .milliseconds(600))
      let counts = try Self.colors(of: Self.picture(of: map))
      // White, the veil, the three colors, and those of the old picture.
      #expect(counts.count <= 8, "zoom \(zoom), turned \(direction), tilted \(pitch): \(counts.sorted { $0.value > $1.value }.prefix(12))")
      #expect(counts.count >= 2, "zoom \(zoom): nothing was drawn, \(counts)")
    }
  }

  /// The frame after a step has the whole next mark, and so has the one after the end of a run: Play does not blink.
  @Test
  func `a step of Play shows the next mark whole at once`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    let film = try Self.film()
    stage.layer.show(rest: Self.rain)
    stage.layer.prepare(film)
    stage.layer.attach(stage.map)
    stage.map.setCenter(CLLocationCoordinate2D(latitude: 30.6, longitude: -98.6), zoomLevel: 7, animated: false)
    try await Task.sleep(for: .milliseconds(600))
    func gray() throws -> Int { try Self.colors(of: Self.picture(of: stage.map))[0xFFD5_D5D5] ?? 0 }
    let atRest = try gray()
    var seen: [Int] = []
    for mark in [0, 1, 2, 3, 0, 1, nil] {
      stage.layer.show(mark: mark)
      // What is on the screen can be the frame before, or the one after: never one with less on it.
      seen.append(try gray())
      try await Task.sleep(for: .milliseconds(30))
      seen.append(try gray())
    }
    let played = try #require(seen.first { $0 != atRest })
    #expect(atRest > 100_000 && played > atRest, "Houston's picture is no part of the film")
    #expect(Set(seen) == [atRest, played] && seen.last == atRest, "\(seen)")
  }

  /// The most a phone holds. The simulator says little of a phone, so this only guards against far too much.
  @Test
  func `a full store of pictures is handed over without holding up the map`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    stage.layer.attach(stage.map)
    let pattern = (0..<10).map { [MeshWXRadarLevel.light, .moderate, .heavy][$0 % 3] }
    let tiles = (0..<80).map { index in
      R.picture(
        MeshWXRadarTile(south: 24 + Double(index % 8) * 2, west: -110 + Double(index / 8) * 2, zoom: index % 2), minutesOld: UInt32(index % 50),
        wet: pattern, column: index % 3)
    }
    let ready = Self.shapes(tiles)
    let handing = ContinuousClock().measure { stage.layer.show(rest: ready) }
    #expect(handing < .milliseconds(100))
  }

  private static func picture(of view: UIView) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = view.window?.screen.scale ?? 3
    format.preferredRange = .standard
    return UIGraphicsImageRenderer(bounds: view.bounds, format: format).image { _ in
      _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
  }

  /// How many points have each color, but for its head and foot with the map's compass and credits.
  private static func colors(of image: UIImage) throws -> [UInt32: Int] {
    let cg = try #require(image.cgImage)
    let (width, height) = (cg.width, cg.height)
    var pixels = [UInt32](repeating: 0, count: width * height)
    let context = try #require(CGContext(
      data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
      space: cg.colorSpace ?? CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
    context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    return Dictionary(pixels[(width * height / 5)..<(width * height * 4 / 5)].map { ($0, 1) }, uniquingKeysWith: +)
  }

  // MARK: - The ground, and turning

  @Test
  func `the ground is what the map shows in the view, turned or not`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    #expect(stage.layer.ground() == nil, "no map yet")
    stage.layer.attach(stage.map)
    stage.layer.view = CGRect(x: 0, y: 112, width: 430, height: 563)
    let ground = try #require(stage.layer.ground())
    let expected = WeatherRadarGround.flat(ground.spot, size: ground.size)
    #expect(abs(ground.width - expected.width) < 1e-9 && ground.points.count == 576)
    #expect(abs(ground.box.north - expected.box.north) < 0.01 && abs(ground.box.west - expected.box.west) < 0.01)
    // The middle of the view, and not that of the map.
    let middle = stage.map.convert(CGPoint(x: 215, y: 112 + 281.5), toCoordinateFrom: stage.map)
    #expect(abs(ground.middle.latitude - middle.latitude) < 1e-9)

    stage.map.setDirection(40, animated: false)
    let turned = try #require(stage.layer.ground())
    #expect(abs(turned.side - ground.side) < 0.05 && WeatherRadarAim.size(for: turned) == WeatherRadarAim.size(for: ground))
    #expect(turned.box.east - turned.box.west > ground.box.east - ground.box.west)
  }

  @Test
  func `straightening turns the map about its middle, keeps its scale, and tells when it is done`() async throws {
    let stage = try await Stage(.light)
    defer { stage.close() }
    stage.layer.attach(stage.map)
    let map = stage.map
    var done: [Bool] = []
    stage.layer.straighten { done.append($0) }
    #expect(done == [true], "a straight map has nothing to wait for")

    let camera = map.camera
    camera.heading = 70
    camera.pitch = 40
    map.setCamera(camera, animated: false)
    #expect(!WeatherRadarMapLayer.isStraight(map))
    let zoom = map.zoomLevel
    let inside = map.bounds.inset(by: map.contentInset)
    let center = CGPoint(x: inside.midX, y: inside.midY)
    let middle = map.convert(center, toCoordinateFrom: map)
    stage.layer.straighten { done.append($0) }
    #expect(done.count == 1)
    try await waitUntil("the map is straight") { done.count == 2 }
    #expect(done == [true, true] && WeatherRadarMapLayer.isStraight(map))
    let after = map.convert(center, toCoordinateFrom: map)
    #expect(abs(after.latitude - middle.latitude) < 0.02 && abs(after.longitude - middle.longitude) < 0.02)
    #expect(abs(map.zoomLevel - zoom) < 0.02)

    // A touch stops it.
    map.setDirection(90, animated: false)
    stage.layer.straighten { done.append($0) }
    try await Task.sleep(for: .milliseconds(60))
    map.touchesBegan([], with: nil)
    try await waitUntil("the turn is over") { done.count == 3 }
    #expect(done.last == false)
  }

  // MARK: - The other way

  @Test
  func `through the shared overlays it is always the same seven, of the same blocks`() throws {
    let ids = ["veil", "light", "light-faint", "moderate", "moderate-faint", "heavy", "heavy-faint"].map { "weather-radar-\($0)" }
    let full = WeatherRadarDrawing.mapOverlays(Self.rain.blocks, on: .light)
    let none = WeatherRadarDrawing.mapOverlays([], on: .light)
    #expect(full.map(\.id) == ids && none.map(\.id) == ids)
    #expect(full.map(\.paint) == none.map(\.paint), "a changed paint is made again, on top")
    #expect(full.flatMap(\.features).count == Self.rain.blocks.count && none.allSatisfy(\.features.isEmpty))
    #expect(WeatherRadarMapLayer.way == .style)
  }
}
