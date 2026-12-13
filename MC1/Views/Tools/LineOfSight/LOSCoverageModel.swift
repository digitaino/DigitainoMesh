import CoreLocation
import MC1Services
import os.log
import SwiftUI

/// "Where can point A be heard?" — a terrain viewshed around point A, drawn on the LOS map.
///
/// Terrain comes from downloaded elevation tiles rather than the per-point elevation API the
/// A↔B analysis uses: a sweep needs on the order of 100 000 heights, which that API could
/// only serve a hundred at a time.
@Observable
@MainActor
final class LOSCoverageModel {
  enum State: Equatable {
    case idle
    case loadingTerrain(loaded: Int, total: Int)
    case computing
    case ready
    case failed(String)
  }

  /// A repeater the sweep says can see point A.
  struct VisibleRepeater: Identifiable {
    let contact: ContactDTO
    let clearance: ViewshedClearance
    let distanceMeters: Double
    var id: UUID { contact.id }
  }

  private(set) var state: State = .idle
  private(set) var result: ViewshedResult?
  private(set) var overlays: [MapOverlay] = []
  private(set) var visibleRepeaters: [VisibleRepeater] = []

  /// Sweep radius, one of ``radiusOptions``.
  var radiusMeters: Double = LOSCoverageModel.radiusOptions[1]
  /// Height of the receiving antenna above the ground everywhere on the map.
  var receiverHeightMeters: Double = LOSCoverageModel.defaultReceiverHeight

  /// A handheld at about head height, as a round number in the user's unit (2 m or 6 ft).
  static var defaultReceiverHeight: Double {
    Locale.current.measurementSystem == .metric
      ? 2
      : Measurement(value: 6, unit: UnitLength.feet).converted(to: .meters).value
  }

  @ObservationIgnored private var task: Task<Void, Never>?
  @ObservationIgnored private let tileProvider: TerrainTileProviding
  @ObservationIgnored private let logger = Logger(subsystem: "com.mc1", category: "LOSCoverage")

  init(tileProvider: TerrainTileProviding = TerrainTileService.shared) {
    self.tileProvider = tileProvider
  }

  /// Radius choices in round numbers of the user's own unit.
  static var radiusOptions: [Double] {
    if Locale.current.measurementSystem == .metric {
      [5, 10, 25, 50].map { $0 * 1000 }
    } else {
      [3, 6, 15, 30].map { Measurement(value: $0, unit: UnitLength.miles).converted(to: .meters).value }
    }
  }

  var isWorking: Bool {
    switch state {
    case .loadingTerrain, .computing: true
    default: false
    }
  }

  // MARK: - Run

  func run(
    origin: CLLocationCoordinate2D,
    originHeightAboveGround: Double,
    frequencyMHz: Double,
    refractionK: Double,
    repeaters: [ContactDTO],
    excluding excludedContactID: UUID?,
    onReady: @escaping (ViewshedResult) -> Void
  ) {
    task?.cancel()
    overlays = []
    result = nil
    visibleRepeaters = []
    state = .loadingTerrain(loaded: 0, total: 0)

    let radius = radiusMeters
    let receiverHeight = receiverHeightMeters
    let provider = tileProvider

    task = Task { [weak self] in
      do {
        let zoom = TerrainTiles.zoom(for: origin, radiusMeters: radius)
        let mosaic = try await provider.mosaic(covering: origin, radiusMeters: radius, zoom: zoom) { [weak self] loaded, total in
          Task { @MainActor [weak self] in
            guard let self, case .loadingTerrain = state else { return }
            state = .loadingTerrain(loaded: loaded, total: total)
          }
        }
        try Task.checkCancellation()
        self?.state = .computing

        // Sample about once per terrain pixel, and never more than 600 times per bearing.
        let pixel = TerrainTiles.metersPerPixel(latitude: origin.latitude, zoom: zoom)
        let parameters = ViewshedParameters(
          origin: origin,
          originHeightAboveGround: originHeightAboveGround,
          receiverHeightAboveGround: receiverHeight,
          radiusMeters: radius,
          radialCount: 360,
          sampleSpacingMeters: max(pixel, radius / 600),
          frequencyMHz: frequencyMHz,
          refractionK: refractionK
        )
        let computed = await Task.detached(priority: .userInitiated) {
          Viewshed.compute(parameters) { mosaic.elevation(at: $0) }
        }.value
        try Task.checkCancellation()

        guard let self else { return }
        guard let computed else {
          state = .failed(L10n.Tools.Tools.LineOfSight.Coverage.failed)
          return
        }
        apply(computed, repeaters: repeaters, excluding: excludedContactID)
        onReady(computed)
      } catch is CancellationError {
        // Superseded or cleared; whoever cancelled owns the state now.
      } catch {
        self?.logger.error("Coverage failed: \(error.localizedDescription)")
        self?.state = .failed(L10n.Tools.Tools.LineOfSight.Coverage.failed)
      }
    }
  }

  /// Drops the result and stops any run in progress.
  func clear() {
    task?.cancel()
    task = nil
    state = .idle
    result = nil
    overlays = []
    visibleRepeaters = []
  }

  private func apply(_ computed: ViewshedResult, repeaters: [ContactDTO], excluding excludedContactID: UUID?) {
    result = computed
    overlays = LOSCoverageRenderer.overlays(for: computed)
    visibleRepeaters = repeaters
      .filter { $0.id != excludedContactID }
      .compactMap { contact in
        guard let clearance = computed.clearance(at: contact.coordinate),
              clearance == .clear || clearance == .partial else { return nil }
        let distance = RFCalculator.distance(from: computed.parameters.origin, to: contact.coordinate)
        return VisibleRepeater(contact: contact, clearance: clearance, distanceMeters: distance)
      }
      .sorted { $0.distanceMeters < $1.distanceMeters }
    state = .ready
  }
}

// MARK: - Rendering

/// Turns a viewshed into map overlays: one filled wedge per unbroken run of visible cells
/// along each bearing, coloured by clearance, and a ring marking the swept radius. Blocked
/// ground is left undrawn so the map shows through.
enum LOSCoverageRenderer {
  static let clearOverlayID = "los-coverage-clear"
  static let partialOverlayID = "los-coverage-partial"
  static let ringOverlayID = "los-coverage-ring"

  static let clearColor = UIColor.systemGreen
  static let partialColor = UIColor.systemOrange

  static func overlays(for result: ViewshedResult) -> [MapOverlay] {
    var clear: [MapOverlay.Feature] = []
    var partial: [MapOverlay.Feature] = []
    let parameters = result.parameters
    let halfStep = parameters.bearingStepDegrees / 2
    let spacing = parameters.sampleSpacingMeters
    let sampleCount = result.sampleCount

    for radial in 0..<parameters.radialCount {
      let bearing = Double(radial) * parameters.bearingStepDegrees
      var runStart = 0
      while runStart < sampleCount {
        let kind = result.clearance(radial: radial, sample: runStart)
        var runEnd = runStart
        while runEnd + 1 < sampleCount, result.clearance(radial: radial, sample: runEnd + 1) == kind {
          runEnd += 1
        }
        if kind == .clear || kind == .partial {
          let inner = max(0, result.distance(ofSample: runStart) - spacing / 2)
          let outer = result.distance(ofSample: runEnd) + spacing / 2
          let ring = [
            Viewshed.destination(from: parameters.origin, bearingDegrees: bearing - halfStep, distanceMeters: inner),
            Viewshed.destination(from: parameters.origin, bearingDegrees: bearing + halfStep, distanceMeters: inner),
            Viewshed.destination(from: parameters.origin, bearingDegrees: bearing + halfStep, distanceMeters: outer),
            Viewshed.destination(from: parameters.origin, bearingDegrees: bearing - halfStep, distanceMeters: outer),
          ]
          let feature = MapOverlay.Feature(id: "\(radial)-\(runStart)", geometry: .polygon(ring), weight: 1)
          if kind == .clear {
            clear.append(feature)
          } else {
            partial.append(feature)
          }
        }
        runStart = runEnd + 1
      }
    }

    let ringPoints = stride(from: 0.0, through: 360.0, by: 3.0).map {
      Viewshed.destination(from: parameters.origin, bearingDegrees: $0, distanceMeters: parameters.radiusMeters)
    }

    return [
      MapOverlay(
        id: partialOverlayID,
        features: partial,
        paint: .weightedFill(MapOverlay.WeightedFill(color: partialColor, opacity: 0.35...0.35))
      ),
      MapOverlay(
        id: clearOverlayID,
        features: clear,
        paint: .weightedFill(MapOverlay.WeightedFill(color: clearColor, opacity: 0.4...0.4))
      ),
      MapOverlay(
        id: ringOverlayID,
        features: [MapOverlay.Feature(id: "ring", geometry: .polyline(ringPoints), weight: 1)],
        paint: .weightedLine(MapOverlay.WeightedLine(
          color: .systemBlue,
          width: 1.5...1.5,
          opacity: 0.8...0.8,
          casing: MapOverlay.Casing(extraWidth: 1.5, opacity: 0.6)
        ))
      ),
    ]
  }
}
