import MapKit
import MapLibre
import OSLog
import SwiftUI

private let logger = Logger(subsystem: "com.mc1", category: "MapPins")

/// How a map places the name pills above its pins.
enum MapLabelPlacement {
  /// Every pill draws, whatever it covers — the behaviour every screen has
  /// always had.
  case overlap
  /// Pills enter MapLibre's collision index; of two that would overlap, the
  /// one with the lower `MapPoint.labelPriority` draws. Pins themselves never
  /// disappear.
  case collide
}

struct MC1MapView: UIViewRepresentable {
  @Environment(\.mapColorSchemePreference) private var mapColorSchemePreference
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.colorSchemeContrast) private var colorSchemeContrast

  // Data
  let points: [MapPoint]
  let lines: [MapLine]
  /// Weighted data layers contributed by a tool, drawn beneath `lines` and `points`.
  /// See ``MapOverlay``.
  var overlays: [MapOverlay] = []
  let mapStyle: MapStyleSelection
  var isOffline: Bool = false

  private var basemapIsDark: Bool {
    resolvedMapIsDark(preference: mapColorSchemePreference, colorScheme: colorScheme)
  }

  enum GeometryObserver {
    case onSettle((MLNMapView) -> Void)
    case everyFrame((MLNMapView) -> Void)

    var reportsEveryFrame: Bool {
      if case .everyFrame = self { true } else { false }
    }

    func notify(_ mapView: MLNMapView) {
      switch self {
      case let .onSettle(handler), let .everyFrame(handler):
        handler(mapView)
      }
    }
  }

  // Configuration
  let showLabels: Bool
  /// Whether name pills force-draw or collide. Defaults to today's behaviour.
  var labelPlacement: MapLabelPlacement = .overlap
  var showsGrid: Bool = false
  var clusteringEnabled: Bool = true
  let showsUserLocation: Bool
  let isInteractive: Bool
  let showsScale: Bool
  var isNorthLocked: Bool = false
  var isPitchEnabled: Bool = true

  /// Camera
  @Binding var cameraRegion: MKCoordinateRegion?
  /// MapLibre-native camera target, honored ahead of `cameraRegion` when set and driven by the
  /// same version counter. It exists so a screen built on the MapLibre stack can frame the map
  /// without taking on MapKit's geometry types (§2.3); callers that already hold an
  /// `MKCoordinateRegion` keep using `cameraRegion` and leave this nil.
  var cameraBounds: MLNCoordinateBounds?
  let cameraRegionVersion: Int
  var fitPadding: UIEdgeInsets = .zero
  /// When set, the MapLibre logo and attribution sit this far above the safe-area bottom so overlay chrome does not cover them.
  var legalOrnamentBottomMargin: CGFloat?

  // A point ID and version reproject programmatic selection after camera changes.
  // Retained callers can update the anchor without changing logical selection.
  var selectionRequestID: UUID?
  var selectionRequestVersion: Int = 0

  var viewportHandoff: MapViewportHandoff?

  // Output callbacks
  let onPointTap: ((MapPoint, CGPoint) -> Void)?
  var onSelectionProjection: ((MapPoint, CGPoint) -> Void)?
  var onLineTap: ((MapLine) -> Void)?
  let onMapTap: ((CLLocationCoordinate2D) -> Void)?
  var onMapLongPress: ((CLLocationCoordinate2D) -> Void)?
  let onCameraRegionChange: ((MKCoordinateRegion) -> Void)?
  /// A tap on a `.badge` point's pill. Nil keeps today's behaviour, where a
  /// badge tap counts as a map tap.
  var onBadgeTap: ((MapPoint) -> Void)?
  /// The user took the camera somewhere by gesture. `isCenteredOnUser` cannot
  /// stand in for this: a gesture sets it to *false*, which is not a signal a
  /// host can act on.
  var onUserCameraMove: (() -> Void)?
  var geometryObserver: GeometryObserver?

  /// Optional features
  var isStyleLoaded: Binding<Bool> = .constant(true)

  /// Reports whether the camera is currently centered on the user's location.
  var isCenteredOnUser: Binding<Bool> = .constant(false)

  func makeCoordinator() -> Coordinator {
    OfflineMapNetwork.configureIfNeeded()
    return Coordinator()
  }

  func makeUIView(context: Context) -> MLNMapView {
    let mapView = context.coordinator.mapView
    mapView.delegate = context.coordinator

    mapView.showsUserLocation = showsUserLocation
    mapView.compassViewPosition = .topRight
    mapView.compassViewMargins = OrnamentLayout.compassMargins
    mapView.attributionButtonPosition = .bottomLeft
    Self.applyOrnamentMargins(to: mapView, bottomClearance: legalOrnamentBottomMargin)

    if showsScale {
      mapView.showsScale = true
    }

    if isInteractive {
      mapView.isPitchEnabled = isPitchEnabled
    } else {
      mapView.isScrollEnabled = false
      mapView.isZoomEnabled = false
      mapView.isRotateEnabled = false
      mapView.isPitchEnabled = false
      mapView.compassView.isHidden = true
      context.coordinator.scrollWheelZoomGesture.isEnabled = false
    }

    // Disable quick-zoom (tap-then-hold-drag) gesture
    mapView.gestureRecognizers?
      .compactMap { $0 as? UILongPressGestureRecognizer }
      .filter { $0.numberOfTapsRequired == 1 && $0.minimumPressDuration == 0 }
      .forEach { $0.isEnabled = false }

    // Tap gesture for feature queries
    let tap = UITapGestureRecognizer(
      target: context.coordinator,
      action: #selector(Coordinator.handleTap(_:))
    )
    tap.delegate = context.coordinator
    mapView.addGestureRecognizer(tap)

    // Long-press gesture for dropping a pin at the pressed coordinate
    let longPress = UILongPressGestureRecognizer(
      target: context.coordinator,
      action: #selector(Coordinator.handleLongPress(_:))
    )
    longPress.delegate = context.coordinator
    mapView.addGestureRecognizer(longPress)
    context.coordinator.attach(viewportHandoff: viewportHandoff)

    return mapView
  }

  static func dismantleUIView(_ mapView: MLNMapView, coordinator: Coordinator) {
    coordinator.captureViewport()
    coordinator.attach(viewportHandoff: nil)
    coordinator.isDismantled = true
    coordinator.pendingRegionTask?.cancel()
    coordinator.tearDownIdleFrameRate()
    mapView.delegate = nil
  }

  func updateUIView(_ mapView: MLNMapView, context: Context) {
    let coordinator = context.coordinator
    coordinator.isUpdatingFromSwiftUI = true
    defer { coordinator.isUpdatingFromSwiftUI = false }

    // Refresh callbacks
    coordinator.onPointTap = onPointTap
    coordinator.onSelectionProjection = onSelectionProjection
    coordinator.onLineTap = onLineTap
    coordinator.onMapTap = onMapTap
    coordinator.onMapLongPress = onMapLongPress
    coordinator.onCameraRegionChange = onCameraRegionChange
    coordinator.onBadgeTap = onBadgeTap
    coordinator.onUserCameraMove = onUserCameraMove
    coordinator.geometryObserver = geometryObserver
    coordinator.attach(viewportHandoff: viewportHandoff)
    coordinator.currentNorthLocked = isNorthLocked
    coordinator.setIsStyleLoaded = { isStyleLoaded.wrappedValue = $0 }
    coordinator.setIsCenteredOnUser = { isCenteredOnUser.wrappedValue = $0 }
    coordinator.currentPoints = points
    coordinator.currentLines = lines
    coordinator.currentOverlays = overlays
    // Before the style loads: the name-pill layers are created from `updatePointSource`
    // inside `didFinishLoading`, and read this then.
    coordinator.currentLabelPlacement = labelPlacement
    coordinator.currentShowsGrid = showsGrid
    coordinator.currentGridPalette = Coordinator.GridPalette(
      isDarkBasemap: mapStyle.usesDarkBasemap(isDarkMode: basemapIsDark, isOffline: isOffline),
      isHighContrast: colorSchemeContrast == .increased
    )
    // Set before the styleURL below: a theme switch changes the styleURL and triggers
    // a reload, so didFinishLoading -> renderAll must already see the new theme.
    coordinator.currentIsDarkMode = basemapIsDark
    coordinator.currentShowLabels = showLabels
    coordinator.currentClusteringEnabled = clusteringEnabled
    coordinator.pendingCameraCommand = cameraCommand

    // Style URL change — compare against our tracked value, not mapView.styleURL
    // which MapLibre may transiently nil during layout/rotation.
    let newStyleURL = mapStyle.styleURL(isDarkMode: basemapIsDark, isOffline: isOffline)
    if coordinator.lastAppliedStyleURL != newStyleURL {
      coordinator.lastAppliedStyleURL = newStyleURL
      coordinator.isStyleLoaded = false
      coordinator.wakeFrameRate()
      mapView.styleURL = newStyleURL
    }
    coordinator.currentMapStyle = mapStyle

    // User location
    if mapView.showsUserLocation != showsUserLocation {
      mapView.showsUserLocation = showsUserLocation
    }

    // North lock and pitch
    if isInteractive {
      mapView.isRotateEnabled = !isNorthLocked
      if isNorthLocked, mapView.direction != 0 {
        coordinator.wakeFrameRate()
        mapView.setDirection(0, animated: true)
      }
      if mapView.isPitchEnabled != isPitchEnabled {
        mapView.isPitchEnabled = isPitchEnabled
      }
    }

    Self.applyOrnamentMargins(to: mapView, bottomClearance: legalOrnamentBottomMargin)

    // Camera region (version-number pattern) before style sync so grid shapes read the updated bounds.
    coordinator.restoreViewportIfNeeded()
    updateCameraRegion(in: mapView, coordinator: coordinator)

    coordinator.syncStyleLayersIfReady(in: mapView)

    // Programmatic selection (version-number pattern). Runs once per bump, after the
    // camera update so the projection reads the just-applied camera. Dispatched async
    // so it never mutates SwiftUI state during this representable update, matching how
    // `onCameraRegionChange` defers its write-back.
    if coordinator.isStyleLoaded,
       coordinator.lastAppliedSelectionVersion != selectionRequestVersion {
      coordinator.lastAppliedSelectionVersion = selectionRequestVersion
      if let id = selectionRequestID,
         let point = coordinator.currentPoints.first(where: { $0.id == id }) {
        DispatchQueue.main.async {
          guard !coordinator.isDismantled,
                coordinator.lastAppliedSelectionVersion == selectionRequestVersion else { return }
          coordinator.selectPoint(point, isProgrammatic: true)
        }
      }
    }
  }

  /// Maximum absolute latitude MapLibre's `mbgl::LatLng` accepts; it throws an
  /// uncaught `std::domain_error` (aborting the app) for any value beyond ±90.
  private static let latitudeLimit = 90.0

  static func selectionBounds(in mapView: MLNMapView, padding: CGFloat) -> MLNCoordinateBounds? {
    guard mapView.bounds.width > padding * 2, mapView.bounds.height > padding * 2 else { return nil }
    let selectionRect = mapView.bounds.insetBy(dx: padding, dy: padding)
    return mapView.convert(selectionRect, toCoordinateBoundsFrom: mapView)
  }

  /// The camera this update asks for. `cameraBounds` wins when a caller supplies it. A caller
  /// with no camera at all gets no command, which leaves the version unrecorded, so a target
  /// arriving later under the same version still lands.
  private var cameraCommand: Coordinator.CameraCommand? {
    guard cameraBounds != nil || cameraRegion != nil else { return nil }
    return Coordinator.CameraCommand(
      region: cameraRegion,
      version: cameraRegionVersion,
      fitPadding: fitPadding,
      isInteractive: isInteractive,
      bounds: cameraBounds
    )
  }

  func updateCameraRegion(in mapView: MLNMapView, coordinator: Coordinator) {
    coordinator.pendingCameraCommand = cameraCommand
    coordinator.applyCameraRegionIfNeeded()
  }

  enum OrnamentLayout {
    static let compassMargins = CGPoint(x: 8, y: 8)
    static let defaultLogoMargins = CGPoint(x: 8, y: 8)
    static let defaultAttributionMargins = CGPoint(x: 4, y: 30)
    static let clusterSpacing: CGFloat = 8

    static func logoMargins(bottomClearance: CGFloat?) -> CGPoint {
      guard let bottomClearance else { return defaultLogoMargins }
      return CGPoint(x: defaultLogoMargins.x, y: max(defaultLogoMargins.y, bottomClearance))
    }

    static func attributionMargins(bottomClearance: CGFloat?, logoWidth: CGFloat) -> CGPoint {
      guard let bottomClearance else { return defaultAttributionMargins }
      let y = max(defaultLogoMargins.y, bottomClearance)
      if logoWidth > 0 {
        return CGPoint(
          x: defaultLogoMargins.x + logoWidth + clusterSpacing,
          y: y
        )
      }
      let lift = max(0, y - defaultLogoMargins.y)
      return CGPoint(
        x: defaultAttributionMargins.x,
        y: defaultAttributionMargins.y + lift
      )
    }
  }

  private static func applyOrnamentMargins(to mapView: MLNMapView, bottomClearance: CGFloat?) {
    let logoWidth = mapView.logoView.image?.size.width ?? 0
    let logo = OrnamentLayout.logoMargins(bottomClearance: bottomClearance)
    let attribution = OrnamentLayout.attributionMargins(
      bottomClearance: bottomClearance,
      logoWidth: logoWidth
    )
    if mapView.logoViewMargins != logo {
      mapView.logoViewMargins = logo
    }
    if mapView.attributionButtonMargins != attribution {
      mapView.attributionButtonMargins = attribution
    }
  }
}

// MARK: - Coordinator

extension MC1MapView {
  @MainActor
  class Coordinator: NSObject, @preconcurrency MLNMapViewDelegate, UIGestureRecognizerDelegate {
    /// A non-zero frame avoids MapLibre's zero-size Metal initialization.
    let idleMapView = IdleAwareMapView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
    let scrollWheelZoomGesture = UIPanGestureRecognizer()
    let rendererID = UUID()
    let idleClock: any Clock<Duration>

    var mapView: MLNMapView {
      idleMapView
    }

    init(idleClock: (any Clock<Duration>)? = nil) {
      self.idleClock = idleClock ?? ContinuousClock()
      super.init()
      configureScrollWheelZoom()
      configureIdleFrameRate()
      idleMapView.onBoundsSizeChange = { [weak self] in
        self?.handleBoundsSizeChange()
      }
    }

    // Callbacks
    var onPointTap: ((MapPoint, CGPoint) -> Void)?
    var onSelectionProjection: ((MapPoint, CGPoint) -> Void)?
    var onLineTap: ((MapLine) -> Void)?
    var onMapTap: ((CLLocationCoordinate2D) -> Void)?
    var onMapLongPress: ((CLLocationCoordinate2D) -> Void)?
    var onCameraRegionChange: ((MKCoordinateRegion) -> Void)?
    var geometryObserver: GeometryObserver?
    var viewportHandoff: MapViewportHandoff?
    var setIsStyleLoaded: ((Bool) -> Void)?
    var setIsCenteredOnUser: ((Bool) -> Void)?
    var onBadgeTap: ((MapPoint) -> Void)?
    var onUserCameraMove: (() -> Void)?

    struct CameraCommand {
      let region: MKCoordinateRegion?
      let version: Int
      let fitPadding: UIEdgeInsets
      let isInteractive: Bool
      /// MapLibre-native corners, honored ahead of `region`.
      var bounds: MLNCoordinateBounds?
    }

    // State
    var isUserInteracting = false
    var isUpdatingFromSwiftUI = false
    var isStyleLoaded = false
    var isDismantled = false
    var hasInitializedViewport = false
    var hasAppliedCameraCommandInRenderer = false
    var currentNorthLocked = false
    var lastAppliedRegionVersion = 0
    var lastAppliedSelectionVersion = 0
    var pendingCameraCommand: CameraCommand?
    var pendingRegionTask: Task<Void, Never>?
    var idleFrameRateTask: Task<Void, Never>?
    var idleActivityGeneration: UInt64 = 0
    var idleTaskToken: UInt64 = 0
    var currentShowLabels = true
    /// The placement the view asks for, read when the name-pill layers are
    /// created; `lastApplied` mirrors `currentShowLabels`' idiom for live changes.
    var currentLabelPlacement: MapLabelPlacement = .overlap
    var lastAppliedLabelPlacement: MapLabelPlacement = .overlap
    var lastAppliedShowLabels: Bool?
    var currentClusteringEnabled = true
    var lastAppliedClusteringEnabled: Bool?
    /// The basemap theme in force, mirrored from the view so `renderAll` can pick the
    /// location-dot recency palette at style-load time. Kept current by `updateUIView`.
    var currentIsDarkMode = false
    var currentShowsGrid = false
    var lastAppliedShowsGrid: Bool?
    var currentGridPalette = GridPalette(isDarkBasemap: false, isHighContrast: false)
    var lastAppliedGridPalette: GridPalette?
    var gridPad: MaidenheadGrid?
    var lastAppliedStyleURL: URL?
    var currentMapStyle: MapStyleSelection?
    var lastAppliedMapStyle: MapStyleSelection?
    var currentPoints: [MapPoint] = []
    var currentLines: [MapLine] = []
    var currentOverlays: [MapOverlay] = []
    var lastAppliedPoints: [MapPoint] = []
    var lastAppliedClusterablePoints: [MapPoint] = []
    var lastAppliedFixedPoints: [MapPoint] = []
    var lastAppliedLines: [MapLine] = []
    var lastAppliedOverlays: [MapOverlay] = []
    var clusterSource: MLNShapeSource?
    var fixedSource: MLNShapeSource?
    /// Shape sources for tool-contributed overlays, keyed by ``MapOverlay/id``.
    var overlaySources: [String: MLNShapeSource] = [:]

    // MARK: - Style loading

    func mapView(_ mapView: MLNMapView, viewFor annotation: any MLNAnnotation) -> MLNAnnotationView? {
      guard annotation is MLNUserLocation else { return nil }
      return StaticUserLocationAnnotationView(frame: .zero)
    }

    func mapViewWillStartLoadingMap(_ mapView: MLNMapView) {
      wakeFrameRate()
    }

    func mapViewWillStartRenderingMap(_ mapView: MLNMapView) {
      wakeFrameRate()
    }

    func mapViewWillStartRenderingFrame(_ mapView: MLNMapView) {
      wakeFrameRate()
    }

    func mapView(_ mapView: MLNMapView, didFinishLoading style: MLNStyle) {
      wakeFrameRate()
      MapLabelLocalizer.localize(
        style.layers,
        languageCode: Bundle.main.preferredLocalizations.first ?? MapLabelLocalizer.defaultLanguageCode
      )
      isStyleLoaded = true

      // Clear stale source/layer tracking refs from the previous style.
      clusterSource = nil
      fixedSource = nil
      lastAppliedPoints = []
      lastAppliedClusterablePoints = []
      lastAppliedFixedPoints = []
      lastAppliedLines = []
      lastAppliedMapStyle = nil
      lastAppliedClusteringEnabled = nil
      resetOverlayState()
      lastAppliedShowLabels = nil
      gridPad = nil
      lastAppliedShowsGrid = nil
      lastAppliedGridPalette = nil

      PinSpriteRenderer.renderAll(into: style, isDarkMode: currentIsDarkMode)
      style.performsPlacementTransitions = false
      setupRasterSources(style: style, mapView: mapView)
      setupLineLayers(style: style)

      updatePointSource(mapView: mapView)
      updateLineSource(mapView: mapView)
      // After the line layers exist, so overlays find their insertion anchor.
      updateOverlays(mapView: mapView)
      lastAppliedOverlays = currentOverlays
      lastAppliedLabelPlacement = currentLabelPlacement
      lastAppliedMapStyle = currentMapStyle
      lastAppliedPoints = currentPoints
      lastAppliedClusteringEnabled = currentClusteringEnabled
      lastAppliedShowLabels = currentShowLabels
      lastAppliedLines = currentLines

      restoreViewportIfNeeded()
      applyCameraRegionIfNeeded()
      syncGrid(in: mapView)
      setIsStyleLoaded?(true)
      reportMapGeometry()
    }

    func syncStyleLayersIfReady(in mapView: MLNMapView) {
      guard !isDismantled,
            isStyleLoaded,
            !isUserInteracting,
            mapView.style != nil else { return }

      if let currentMapStyle, lastAppliedMapStyle != currentMapStyle {
        wakeFrameRate()
        updateRasterLayerVisibility(mapView: mapView)
        lastAppliedMapStyle = currentMapStyle
      }
      if lastAppliedPoints != currentPoints
        || lastAppliedClusteringEnabled != currentClusteringEnabled {
        wakeFrameRate()
        updatePointSource(mapView: mapView)
        lastAppliedPoints = currentPoints
        lastAppliedClusteringEnabled = currentClusteringEnabled
      }
      if lastAppliedLines != currentLines {
        wakeFrameRate()
        updateLineSource(mapView: mapView)
        lastAppliedLines = currentLines
      }
      if lastAppliedOverlays != currentOverlays {
        // An idle map draws once a second, so new overlay data would crawl in without this.
        wakeFrameRate()
        updateOverlays(mapView: mapView)
        lastAppliedOverlays = currentOverlays
      }
      if lastAppliedLabelPlacement != currentLabelPlacement {
        wakeFrameRate()
        updateLabelPlacement(mapView: mapView, placement: currentLabelPlacement)
        lastAppliedLabelPlacement = currentLabelPlacement
      }
      if lastAppliedShowLabels != currentShowLabels {
        wakeFrameRate()
        updateLabelVisibility(mapView: mapView, showLabels: currentShowLabels)
        lastAppliedShowLabels = currentShowLabels
      }
      syncGrid(in: mapView)
    }

    func handleBoundsSizeChange() {
      wakeFrameRate()
      if !isUserInteracting {
        syncGrid(in: mapView)
      }
    }

    /// The corners a command wants framed, or nil for a value MapLibre would abort on; the
    /// caller records such a version as applied, so it is skipped rather than retried on every
    /// render.
    private static func requestedBounds(for command: CameraCommand) -> MLNCoordinateBounds? {
      if let bounds = command.bounds {
        guard CLLocationCoordinate2DIsValid(bounds.sw),
              CLLocationCoordinate2DIsValid(bounds.ne) else { return nil }
        return bounds
      }
      guard let region = command.region, CLLocationCoordinate2DIsValid(region.center) else { return nil }

      // Corners are center ± span/2, so a non-finite span makes MapLibre's LatLng
      // constructor throw and abort the process — and the latitude clamp below can't
      // catch it because Swift's max/min propagate NaN. Skip the update when non-finite.
      guard region.span.latitudeDelta.isFinite,
            region.span.longitudeDelta.isFinite else { return nil }

      // Clamp latitude so a near-pole center can't push a corner past ±90 (another
      // LatLng abort). Longitude is left unclamped because MapLibre wraps it.
      let limit = MC1MapView.latitudeLimit
      return MLNCoordinateBounds(
        sw: CLLocationCoordinate2D(
          latitude: max(-limit, region.center.latitude - region.span.latitudeDelta / 2),
          longitude: region.center.longitude - region.span.longitudeDelta / 2
        ),
        ne: CLLocationCoordinate2D(
          latitude: min(limit, region.center.latitude + region.span.latitudeDelta / 2),
          longitude: region.center.longitude + region.span.longitudeDelta / 2
        )
      )
    }

    func applyCameraRegionIfNeeded() {
      if viewportHandoff != nil, !isStyleLoaded { return }
      guard let command = pendingCameraCommand,
            command.version != lastAppliedRegionVersion else { return }
      // A programmatic camera landing mid-pan yanks the map out from under the user's
      // finger (M3.5 UI review S2 — the mapper's follow-me loop made this constant).
      // The version stays unapplied, and `regionDidChangeWith` applies it when the
      // movement ends. Data-layer updates already gate on this.
      guard !isUserInteracting else { return }
      guard let bounds = Self.requestedBounds(for: command) else {
        lastAppliedRegionVersion = command.version
        return
      }

      let isInflated = mapView.window.map { mapView.bounds.height > $0.bounds.height * 1.5 } ?? false
      let canAnimate = viewportHandoff == nil || hasAppliedCameraCommandInRenderer
      let animated = lastAppliedRegionVersion > 0 && canAnimate && !isInflated
        && !UIAccessibility.isReduceMotionEnabled
      lastAppliedRegionVersion = command.version

      let limit = MC1MapView.latitudeLimit
      var padding = command.fitPadding
      if command.isInteractive {
        let insets = mapView.safeAreaInsets
        padding.top = max(padding.top, insets.top + 20)
        padding.left = max(padding.left, insets.left + 20)
      }

      wakeFrameRate()
      if let windowSize = mapView.window?.bounds.size,
         mapView.bounds.height > windowSize.height * 1.5 {
        let centerLat = min(limit, max(-limit, (bounds.sw.latitude + bounds.ne.latitude) / 2))
        let centerLon = (bounds.sw.longitude + bounds.ne.longitude) / 2
        let latSpanMeters = abs(bounds.ne.latitude - bounds.sw.latitude) * 111_000
        let lonSpanMeters = abs(bounds.ne.longitude - bounds.sw.longitude) * 111_000
          * cos(centerLat * .pi / 180)

        let usableWidth = max(1, Double(windowSize.width) - Double(padding.left + padding.right))
        let usableHeight = max(1, Double(windowSize.height) - Double(padding.top + padding.bottom))

        let mppForLat = latSpanMeters / usableHeight
        let mppForLon = lonSpanMeters / usableWidth
        let requiredMPP = max(mppForLat, mppForLon)

        let currentMPP = mapView.metersPerPoint(atLatitude: centerLat)
        if requiredMPP > 0, currentMPP > 0 {
          let targetZoom = mapView.zoomLevel + log2(currentMPP / requiredMPP)

          let pixelOffset = (Double(padding.top) - Double(padding.bottom)) / 2
          let offsetDeg = pixelOffset * requiredMPP / 111_000
          let center = CLLocationCoordinate2D(
            latitude: min(limit, max(-limit, centerLat + offsetDeg)),
            longitude: centerLon
          )

          mapView.setCenter(center, zoomLevel: targetZoom, animated: false)
        } else {
          mapView.setVisibleCoordinateBounds(
            bounds,
            edgePadding: padding,
            animated: animated,
            completionHandler: nil
          )
        }
      } else {
        mapView.setVisibleCoordinateBounds(
          bounds,
          edgePadding: padding,
          animated: animated,
          completionHandler: nil
        )
      }
      didApplyCameraCommand()
    }

    func mapView(_ mapView: MLNMapView, didFailToLoadImage imageName: String) -> UIImage? {
      if let image = PinSpriteRenderer.image(named: imageName) {
        return image
      }
      logger.error("didFailToLoadImage: \(imageName)")
      return nil
    }

    func mapView(_ mapView: MLNMapView, shouldRemoveStyleImage imageName: String) -> Bool {
      !PinSpriteRenderer.shouldRetainStyleImage(imageName)
    }

    // MARK: - Region changes

    func mapViewDidFinishRenderingFrame(_ mapView: MLNMapView, fullyRendered: Bool) {
      wakeFrameRate()
      guard let geometryObserver, geometryObserver.reportsEveryFrame else { return }
      reportMapGeometry()
    }

    private func reportMapGeometry() {
      guard !isDismantled, let geometryObserver else { return }
      if isUpdatingFromSwiftUI {
        DispatchQueue.main.async { [weak self] in
          self?.reportMapGeometry()
        }
      } else {
        geometryObserver.notify(mapView)
      }
    }

    func attach(viewportHandoff newHandoff: MapViewportHandoff?) {
      guard viewportHandoff !== newHandoff else { return }
      viewportHandoff?.unmount(rendererID)
      viewportHandoff = newHandoff
      newHandoff?.mount(rendererID)
    }

    func restoreViewportIfNeeded() {
      guard !isDismantled, isStyleLoaded, !hasInitializedViewport,
            let viewport = viewportHandoff?.viewport else { return }
      wakeFrameRate()
      viewport.apply(to: mapView, northLocked: currentNorthLocked)
      lastAppliedRegionVersion = viewport.appliedCameraCommandVersion
      hasInitializedViewport = true
      captureViewport()
    }

    func didApplyCameraCommand() {
      guard viewportHandoff != nil else { return }
      hasAppliedCameraCommandInRenderer = true
      hasInitializedViewport = true
      captureViewport()
    }

    func captureViewport() {
      guard !isDismantled, hasInitializedViewport, let viewportHandoff else { return }
      viewportHandoff.markReady(renderer: rendererID)
      viewportHandoff.capture(
        MapViewportSnapshot(mapView: mapView, appliedCameraCommandVersion: lastAppliedRegionVersion),
        renderer: rendererID
      )
    }

    private static let userGestureReasons: MLNCameraChangeReason = [
      .gesturePan, .gesturePinch, .gestureZoomIn, .gestureZoomOut,
      .gestureRotate, .gestureTilt, .gestureOneFingerZoom
    ]

    func mapViewRegionIsChanging(_ mapView: MLNMapView) {
      isUserInteracting = true
      wakeFrameRate()
    }

    func mapView(_ mapView: MLNMapView, regionWillChangeWith reason: MLNCameraChangeReason, animated: Bool) {
      wakeFrameRate()
      // A user drag/zoom/rotate moves the camera off the user's location, so clear the
      // centered-on-user flag. Programmatic recenters keep it — the location button sets
      // it back to true when it centers the map.
      guard !reason.isDisjoint(with: Self.userGestureReasons) else { return }
      let report = setIsCenteredOnUser
      let moved = onUserCameraMove
      DispatchQueue.main.async {
        report?(false)
        moved?()
      }
    }

    func mapView(_ mapView: MLNMapView, regionDidChangeWith reason: MLNCameraChangeReason, animated: Bool) {
      isUserInteracting = false
      syncStyleLayersIfReady(in: mapView)
      wakeFrameRate()
      reportMapGeometry()
      let isUserGesture = !reason.isDisjoint(with: Self.userGestureReasons)
      if isUserGesture {
        userCameraDidChange()
      } else {
        captureViewport()
      }
      // A camera asked for while the map was moving waited for this. It goes on the next turn:
      // MapLibre keeps its reason for this movement until the call returns, and a camera set inside
      // it would be reported as the user's own.
      DispatchQueue.main.async { [weak self] in
        guard let self, !self.isDismantled else { return }
        self.applyCameraRegionIfNeeded()
      }
    }

    func userCameraDidChange() {
      if viewportHandoff != nil, isStyleLoaded {
        hasInitializedViewport = true
      }
      captureViewport()
      guard !isUpdatingFromSwiftUI else { return }

      // Debounce: cancel previous pending write-back
      pendingRegionTask?.cancel()
      pendingRegionTask = Task {
        try? await Task.sleep(for: .milliseconds(50))
        guard !Task.isCancelled else { return }
        let region = mapView.mlnRegion
        self.onCameraRegionChange?(region)
      }
    }

    // MARK: - Gesture recognizer delegate

    nonisolated func gestureRecognizer(
      _ gestureRecognizer: UIGestureRecognizer,
      shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool {
      true
    }

    // MARK: - Tap handling

    /// Projects the callout anchor; retained callers handle re-projection separately
    /// so an old callback cannot restore a cleared selection.
    func selectPoint(_ mapPoint: MapPoint, isProgrammatic: Bool = false) {
      let pinScreenPos = mapView.convert(mapPoint.coordinate, toPointTo: mapView)
      let calloutAnchor = CGPoint(
        x: pinScreenPos.x,
        y: pinScreenPos.y - PinSpriteRenderer.calloutLift(for: mapPoint.pinStyle)
      )
      if isProgrammatic, let onSelectionProjection {
        onSelectionProjection(mapPoint, calloutAnchor)
      } else {
        onPointTap?(mapPoint, calloutAnchor)
      }
    }

    @objc func handleTap(_ sender: UITapGestureRecognizer) {
      guard sender.state == .ended else { return }
      let point = sender.location(in: mapView)
      let clusterRect = Self.hitTargetRect(around: point)
      logger.debug("handleTap at \(point.x, privacy: .public), \(point.y, privacy: .public)")

      // 1. Check cluster layers
      let clusterFeatures = mapView.visibleFeatures(
        in: clusterRect,
        styleLayerIdentifiers: [MapLayerID.clusterCircles]
      )
      if let cluster = clusterFeatures.first(where: { $0 is MLNPointFeatureCluster }) as? MLNPointFeatureCluster,
         let source = mapView.style?.source(withIdentifier: MapSourceID.points) as? MLNShapeSource {
        let zoom = source.zoomLevel(forExpanding: cluster)
        guard zoom >= 0 else { return }
        wakeFrameRate()
        mapView.setCenter(
          cluster.coordinate,
          zoomLevel: zoom + 2.0,
          animated: !UIAccessibility.isReduceMotionEnabled
        )
        return
      }

      // 2. Pin icons, within the same 44 pt square the cluster probe uses, so a
      //    pin is a 44 pt target rather than an exact-pixel one; the nearest
      //    wins when several fall inside. Badges are decoration, not pins —
      //    their icon is a transparent 1×1 sprite — so they never match here.
      let iconFeatures = mapView.visibleFeatures(
        in: clusterRect,
        styleLayerIdentifiers: [MapLayerID.unclusteredIcons, MapLayerID.fixedIcons]
      )
      let candidates = iconFeatures.compactMap(mapPoint(for:)).filter { !Self.decorativePinStyles.contains($0.pinStyle) }
      logger.debug("iconFeatures: \(iconFeatures.count, privacy: .public), clusterFeatures: \(clusterFeatures.count, privacy: .public)")
      // Only a host that listens gets the tap; otherwise it stays a map tap,
      // so a screen whose whole job is tapping the map (the location picker,
      // with its one marker) keeps working next to its own pin.
      if onPointTap != nil, let nearest = candidates.min(by: { lhs, rhs in
        distanceSquared(from: point, toDrawn: lhs) < distanceSquared(from: point, toDrawn: rhs)
      }) {
        logger.debug("Matched pin: \(nearest.label ?? "unnamed", privacy: .public)")
        selectPoint(nearest)
        return
      }

      // 3. Name pills, at the exact point and only after the icons: a pill
      //    sits 46 pt above its pin, so a rect probe here could let it beat a
      //    directly-tapped neighbour.
      let labelFeatures = mapView.visibleFeatures(
        at: point,
        styleLayerIdentifiers: [MapLayerID.nameLabels, MapLayerID.fixedNameLabels]
      )
      if let mapPoint = labelFeatures.lazy.compactMap(self.mapPoint(for:)).first {
        logger.debug("Matched pill: \(mapPoint.label ?? "unnamed", privacy: .public)")
        selectPoint(mapPoint)
        return
      }
      if let mapPoint = nearestExpandedTargetPoint(to: point) {
        selectPoint(mapPoint)
        return
      }

      // 4. Badge pills: a host that listens gets the badge's point; otherwise
      //    the tap counts as a map tap, as it always has.
      let badgeFeatures = mapView.visibleFeatures(
        at: point,
        styleLayerIdentifiers: [MapLayerID.badgeText, MapLayerID.fixedBadgeText]
      )
      if let badge = badgeFeatures.lazy.compactMap(self.mapPoint(for:)).first {
        if let onBadgeTap {
          onBadgeTap(badge)
        } else {
          onMapTap?(mapView.convert(point, toCoordinateFrom: mapView))
        }
        return
      }
      if badgeFeatures.first != nil {
        onMapTap?(mapView.convert(point, toCoordinateFrom: mapView))
        return
      }

      // 5. Lines, for a host that listens
      if let onLineTap, let line = tappedLine(at: point) {
        onLineTap(line)
        return
      }

      // 6. Map background tap
      let coordinate = mapView.convert(point, toCoordinateFrom: mapView)
      onMapTap?(coordinate)
    }

    /// The `MapPoint` a rendered feature stands for, by its `pointId`.
    private func mapPoint(for feature: MLNFeature) -> MapPoint? {
      guard let idString = feature.attribute(forKey: "pointId") as? String,
            let id = UUID(uuidString: idString) else { return nil }
      return currentPoints.first { $0.id == id }
    }

    /// Pins that carry no selectable identity on any host: a badge's pill, a
    /// crosshair, an obstruction marker. They never win a tap.
    private static let decorativePinStyles: Set<MapPoint.PinStyle> = [.badge, .crosshair, .obstruction]

    /// Distance from the tap to the middle of the pin as drawn — a
    /// bottom-anchored teardrop stands a full sprite above its coordinate, so
    /// ranking by the anchor alone would hand a tap on its head to whatever
    /// pin's anchor happens to sit under it.
    private func distanceSquared(from point: CGPoint, toDrawn mapPoint: MapPoint) -> CGFloat {
      var projected = mapView.convert(mapPoint.coordinate, toPointTo: mapView)
      if iconAnchor(for: mapPoint) == "bottom" {
        projected.y -= PinSpriteRenderer.calloutLift(for: mapPoint.pinStyle) / 2
      }
      let dx = projected.x - point.x
      let dy = projected.y - point.y
      return dx * dx + dy * dy
    }

    @objc func handleLongPress(_ sender: UILongPressGestureRecognizer) {
      guard sender.state == .began else { return }
      let point = sender.location(in: mapView)
      let coordinate = mapView.convert(point, toCoordinateFrom: mapView)
      onMapLongPress?(coordinate)
    }
  }
}

// MARK: - MLNMapView region helper

extension MLNMapView {
  var mlnRegion: MKCoordinateRegion {
    let bounds = visibleCoordinateBounds
    let center = CLLocationCoordinate2D(
      latitude: (bounds.sw.latitude + bounds.ne.latitude) / 2,
      longitude: (bounds.sw.longitude + bounds.ne.longitude) / 2
    )
    let span = MKCoordinateSpan(
      latitudeDelta: bounds.ne.latitude - bounds.sw.latitude,
      longitudeDelta: bounds.ne.longitude - bounds.sw.longitude
    )
    return MKCoordinateRegion(center: center, span: span)
  }
}
