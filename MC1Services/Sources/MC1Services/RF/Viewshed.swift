import CoreLocation
import Foundation

/// What a receiver at one place around the transmitter would see.
public enum ViewshedClearance: UInt8, Sendable {
  /// Terrain clears the direct line and at least the "marginal" share of the first Fresnel
  /// zone (``RFCalculator/marginalClearanceThreshold``, 60 %).
  case clear
  /// The direct line clears the terrain, but the first Fresnel zone is partly blocked.
  case partial
  /// Terrain blocks the direct line.
  case blocked
  /// No terrain data for this place.
  case unknown
}

/// Inputs for a coverage sweep around one transmitter.
public struct ViewshedParameters: Sendable {
  public var origin: CLLocationCoordinate2D
  /// Antenna height above the ground at `origin`, in meters.
  public var originHeightAboveGround: Double
  /// Height of the receiving antenna above the ground at every place tested, in meters.
  public var receiverHeightAboveGround: Double
  public var radiusMeters: Double
  /// Number of bearings swept, evenly spaced from north.
  public var radialCount: Int
  /// Distance between samples along each bearing, in meters.
  public var sampleSpacingMeters: Double
  public var frequencyMHz: Double
  /// Effective earth radius factor (1.0 none, 1.33 standard atmosphere).
  public var refractionK: Double

  public init(
    origin: CLLocationCoordinate2D,
    originHeightAboveGround: Double,
    receiverHeightAboveGround: Double,
    radiusMeters: Double,
    radialCount: Int = 360,
    sampleSpacingMeters: Double,
    frequencyMHz: Double,
    refractionK: Double
  ) {
    self.origin = origin
    self.originHeightAboveGround = originHeightAboveGround
    self.receiverHeightAboveGround = receiverHeightAboveGround
    self.radiusMeters = radiusMeters
    self.radialCount = radialCount
    self.sampleSpacingMeters = sampleSpacingMeters
    self.frequencyMHz = frequencyMHz
    self.refractionK = refractionK
  }

  public var sampleCount: Int {
    guard sampleSpacingMeters > 0, radiusMeters > 0 else { return 0 }
    return max(1, Int((radiusMeters / sampleSpacingMeters).rounded(.down)))
  }

  public var bearingStepDegrees: Double {
    360 / Double(max(radialCount, 1))
  }
}

/// A polar grid of clearances: `radialCount` bearings × `sampleCount` distances.
public struct ViewshedResult: Sendable {
  public let parameters: ViewshedParameters
  /// Ground height at the transmitter, from the same terrain the sweep used.
  public let originGroundElevation: Double
  /// Row-major by bearing: index `radial * sampleCount + sample`.
  public let cells: [ViewshedClearance]

  public var sampleCount: Int { parameters.sampleCount }

  /// Distance from the transmitter of sample `index` (the first sample is one spacing out).
  public func distance(ofSample index: Int) -> Double {
    Double(index + 1) * parameters.sampleSpacingMeters
  }

  public func clearance(radial: Int, sample: Int) -> ViewshedClearance {
    cells[radial * sampleCount + sample]
  }

  /// The clearance at the nearest grid cell to `coordinate`, or nil beyond the radius.
  public func clearance(at coordinate: CLLocationCoordinate2D) -> ViewshedClearance? {
    let distance = RFCalculator.distance(from: parameters.origin, to: coordinate)
    guard distance.isFinite, sampleCount > 0 else { return nil }
    guard distance <= parameters.radiusMeters else { return nil }
    let sample = min(sampleCount - 1, max(0, Int((distance / parameters.sampleSpacingMeters).rounded()) - 1))
    let bearing = Viewshed.initialBearing(from: parameters.origin, to: coordinate)
    let radial = Int((bearing / parameters.bearingStepDegrees).rounded()) % parameters.radialCount
    return clearance(radial: radial, sample: sample)
  }

  /// Share of the swept disc, by area, that has a clear or partial line of sight.
  /// Cells without terrain data are left out of both sides of the fraction.
  public var visibleAreaFraction: Double {
    var visible = 0.0
    var total = 0.0
    for radial in 0..<parameters.radialCount {
      for sample in 0..<sampleCount {
        // A ring cell's area grows with its distance.
        let weight = Double(sample + 1)
        switch clearance(radial: radial, sample: sample) {
        case .clear, .partial: visible += weight; total += weight
        case .blocked: total += weight
        case .unknown: break
        }
      }
    }
    return total > 0 ? visible / total : 0
  }
}

/// Radial line-of-sight sweep ("viewshed") over a terrain model.
///
/// Along each bearing the sweep walks outward, keeping the steepest upward slope from the
/// transmitter to any terrain seen so far. A receiver `receiverHeightAboveGround` above a
/// sample sees the transmitter when its own slope beats that horizon. Earth curvature is
/// applied by lowering each sample by `d² / 2kR`; in that frame the line between the two
/// antennas is straight, and the drop reproduces the usual `d₁·d₂ / 2kR` bulge.
///
/// For a receiver that can see the transmitter, the Fresnel check measures the line's
/// clearance against the first Fresnel radius at up to ``fresnelCheckpoints`` evenly spread
/// points along the path, plus the horizon obstacle, and keeps the worst. That bounds the
/// work to a fixed cost per cell while still finding mid-path obstructions, which is where
/// the Fresnel zone is widest.
public enum Viewshed {
  /// Points tested along each path for Fresnel clearance, beyond the horizon obstacle.
  public static let fresnelCheckpoints = 48

  public static func compute(
    _ parameters: ViewshedParameters,
    elevation: (CLLocationCoordinate2D) -> Double?
  ) -> ViewshedResult? {
    let sampleCount = parameters.sampleCount
    guard sampleCount > 0, parameters.radialCount > 0,
          let originGround = elevation(parameters.origin) else {
      return nil
    }

    let transmitterHeight = originGround + parameters.originHeightAboveGround
    let effectiveRadius = max(parameters.refractionK, 0.01) * RFCalculator.earthRadiusKm * 1000
    let wavelength = RFCalculator.wavelength(frequencyMHz: parameters.frequencyMHz)
    let marginalFraction = RFCalculator.marginalClearanceThreshold / 100
    let spacing = parameters.sampleSpacingMeters

    var cells = [ViewshedClearance](repeating: .unknown, count: parameters.radialCount * sampleCount)
    // Curvature-adjusted ground along the current bearing; NaN where there is no data.
    var effectiveGround = [Double](repeating: .nan, count: sampleCount)

    for radial in 0..<parameters.radialCount {
      let bearing = Double(radial) * parameters.bearingStepDegrees
      for sample in 0..<sampleCount {
        let distance = Double(sample + 1) * spacing
        let point = destination(from: parameters.origin, bearingDegrees: bearing, distanceMeters: distance)
        if let ground = elevation(point) {
          effectiveGround[sample] = ground - distance * distance / (2 * effectiveRadius)
        } else {
          effectiveGround[sample] = .nan
        }
      }

      var horizonSlope = -Double.infinity
      var horizonIndex = -1

      for sample in 0..<sampleCount {
        let ground = effectiveGround[sample]
        guard !ground.isNaN else { continue }
        let distance = Double(sample + 1) * spacing
        let receiverHeight = ground + parameters.receiverHeightAboveGround
        let receiverSlope = (receiverHeight - transmitterHeight) / distance

        let clearance: ViewshedClearance
        if receiverSlope < horizonSlope {
          clearance = .blocked
        } else if wavelength <= 0 || sample == 0 {
          clearance = .clear
        } else {
          let worst = worstFresnelRatio(
            ground: effectiveGround,
            upTo: sample,
            horizonIndex: horizonIndex,
            spacing: spacing,
            transmitterHeight: transmitterHeight,
            receiverHeight: receiverHeight,
            wavelength: wavelength
          )
          clearance = worst >= marginalFraction ? .clear : .partial
        }
        cells[radial * sampleCount + sample] = clearance

        // The ground here now shadows everything farther out.
        let groundSlope = (ground - transmitterHeight) / distance
        if groundSlope > horizonSlope {
          horizonSlope = groundSlope
          horizonIndex = sample
        }
      }
    }

    return ViewshedResult(parameters: parameters, originGroundElevation: originGround, cells: cells)
  }

  /// The smallest clearance / first-Fresnel-radius ratio along the path from the
  /// transmitter to sample `target`, over evenly spread checkpoints and the horizon obstacle.
  private static func worstFresnelRatio(
    ground: [Double],
    upTo target: Int,
    horizonIndex: Int,
    spacing: Double,
    transmitterHeight: Double,
    receiverHeight: Double,
    wavelength: Double
  ) -> Double {
    let totalDistance = Double(target + 1) * spacing
    let stride = max(1, target / fresnelCheckpoints)
    var worst = Double.infinity

    func check(_ index: Int) {
      let groundHere = ground[index]
      guard !groundHere.isNaN else { return }
      let distance = Double(index + 1) * spacing
      let lineHeight = transmitterHeight + (receiverHeight - transmitterHeight) * distance / totalDistance
      let fresnel = sqrt(wavelength * distance * (totalDistance - distance) / totalDistance)
      guard fresnel > 0 else { return }
      worst = min(worst, (lineHeight - groundHere) / fresnel)
    }

    var index = stride - 1
    while index < target {
      check(index)
      index += stride
    }
    if horizonIndex >= 0, horizonIndex < target {
      check(horizonIndex)
    }
    return worst
  }

  // MARK: - Spherical helpers

  /// The point `distanceMeters` from `start` along the great circle at `bearingDegrees`.
  public static func destination(
    from start: CLLocationCoordinate2D,
    bearingDegrees: Double,
    distanceMeters: Double
  ) -> CLLocationCoordinate2D {
    let angular = distanceMeters / (RFCalculator.earthRadiusKm * 1000)
    let bearing = bearingDegrees * .pi / 180
    let lat1 = start.latitude * .pi / 180
    let lon1 = start.longitude * .pi / 180
    let lat2 = asin(sin(lat1) * cos(angular) + cos(lat1) * sin(angular) * cos(bearing))
    let lon2 = lon1 + atan2(sin(bearing) * sin(angular) * cos(lat1), cos(angular) - sin(lat1) * sin(lat2))
    var longitude = lon2 * 180 / .pi
    longitude = (longitude + 540).truncatingRemainder(dividingBy: 360) - 180
    return CLLocationCoordinate2D(latitude: lat2 * 180 / .pi, longitude: longitude)
  }

  /// Initial great-circle bearing from `start` to `end`, in degrees `0..<360`.
  public static func initialBearing(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) -> Double {
    let lat1 = start.latitude * .pi / 180
    let lat2 = end.latitude * .pi / 180
    let deltaLon = (end.longitude - start.longitude) * .pi / 180
    let y = sin(deltaLon) * cos(lat2)
    let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(deltaLon)
    let degrees = atan2(y, x) * 180 / .pi
    return (degrees + 360).truncatingRemainder(dividingBy: 360)
  }
}
