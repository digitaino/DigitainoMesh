import CoreGraphics
import Foundation
import MeshWX

/// How the map lays latitudes out, and longitudes the short way round.
public enum WeatherRadarMercator {
  /// The latitude the map ends at, north and south.
  public static let end = 85.0511
  /// The latitude past which no radar is asked for and no trip goes.
  public static let limit = 85.0

  /// A latitude as far up the map as that many degrees of longitude are across it. Past the end of the map
  /// it is the end.
  public static func up(_ latitude: Double) -> Double {
    180 / .pi * log(tan(.pi / 4 + min(max(latitude, -end), end) * .pi / 360))
  }

  /// The latitude that far up the map.
  public static func latitude(_ up: Double) -> Double {
    360 / .pi * atan(exp(up * .pi / 180)) - 90
  }

  /// A longitude from -180 up to, not including, 180.
  public static func longitude(_ longitude: Double) -> Double {
    let wrapped = longitude - ((longitude + 180) / 360).rounded(.down) * 360
    return wrapped < 180 ? wrapped : -180
  }

  /// How far east one longitude is from another, the short way round.
  static func turn(from: Double, to: Double) -> Double {
    let across = to - from
    return across - (across / 360).rounded() * 360
  }
}

/// The ground on screen: the part of the map the person sees above the resting panel
/// (docs/MESHWX_UI.md §18.2).
///
/// A value, read from the map when it is needed or worked out for a trip. Everything the radar page says is
/// about it, and nothing in it knows the radio's grid.
public struct WeatherRadarGround: Sendable, Hashable {
  public enum Direction: Sendable, CaseIterable { case north, south, east, west }

  /// Where the map stands: what is in the middle of the view, and how far in it is.
  public struct Spot: Sendable, Hashable {
    /// Its longitude is always within -180 to 180.
    public var middle: MeshWXCoordinate
    /// Screen points to one degree of longitude.
    public var pointsPerDegree: Double

    public init(middle: MeshWXCoordinate, pointsPerDegree: Double) {
      self.middle = MeshWXCoordinate(
        latitude: middle.latitude, longitude: WeatherRadarMercator.longitude(middle.longitude))
      self.pointsPerDegree = pointsPerDegree
    }

    /// The home view: the place exactly in the middle, close enough that the whole view lies in the place's
    /// own patch of the smallest size and asks for that size, so that one tap clears it.
    ///
    /// - Parameter size: the view's, in points.
    public static func home(for place: MeshWXCoordinate, size: CGSize) -> Spot {
      let (across, tall) = (max(Double(size.width), 1), max(Double(size.height), 1))
      var widest = WeatherRadarGround.widest
      if let patch = WeatherRadarSquare.round(place, zoom: WeatherRadarSquare.closest) {
        let up = WeatherRadarMercator.up(place.latitude)
        let longitude = WeatherRadarMercator.longitude(place.longitude)
        let aside = min(longitude - patch.west, patch.east - longitude)
        let above = min(
          WeatherRadarMercator.up(patch.north) - up, up - WeatherRadarMercator.up(patch.south))
        widest = min(2 * aside, 2 * above * across / tall)
      }
      // The view grows with its width, so halving finds the widest that asks for the smallest size.
      func asksForSmallest(_ width: Double) -> Bool {
        let view = WeatherRadarGround.extent(Spot(middle: place, pointsPerDegree: across / width), size: size)
        return WeatherRadarAim.size(side: (view.width * view.height).squareRoot()) == WeatherRadarSquare.closest
      }
      if !asksForSmallest(widest) {
        var (fits, over) = (0.0, widest)
        for _ in 0..<40 {
          let width = (fits + over) / 2
          if asksForSmallest(width) { fits = width } else { over = width }
        }
        widest = fits
      }
      return Spot(middle: place, pointsPerDegree: across / max(widest * homeShare, WeatherRadarGround.closest))
    }
  }

  /// The home view's width, as a part of the widest that one tap clears.
  public static let homeShare = 0.9
  /// How many times wider than the home view the view is before the way home is offered.
  public static let farFromHome = 3.0
  /// Degrees of longitude the view may be wide after a step of VoiceOver's.
  static let closest = 0.05
  static let widest = 60.0
  /// The view is judged at this many points on either axis, at most.
  static let pointsAside = 24

  /// What is in the middle of the view.
  public let middle: MeshWXCoordinate
  /// Degrees of longitude across the view, as if north were up.
  public let width: Double
  /// Degrees of latitude from the bottom of the view to its top, as if north were up.
  public let height: Double
  /// Screen points to one degree of longitude.
  public let pointsPerDegree: Double
  /// Ground spread evenly over the view, each point standing for the same part of the screen.
  public let points: [MeshWXCoordinate]
  /// The upright box round the view. Its longitudes go on past 180 where the view does.
  public let box: WeatherRadarRectangle
  /// The view's size in screen points.
  public let size: CGSize

  /// - Parameters:
  ///   - points: the map's own conversion of ``spread(over:)``. Points that are no ground are left out.
  ///   - corners: of the view, converted the same way: the box goes round them too.
  public init(
    spot: Spot, size: CGSize, points: [MeshWXCoordinate], corners: [MeshWXCoordinate]
  ) {
    middle = spot.middle
    pointsPerDegree = spot.pointsPerDegree
    self.size = size
    (width, height) = Self.extent(spot, size: size)

    func isGround(_ point: MeshWXCoordinate) -> Bool {
      point.latitude.isFinite && point.longitude.isFinite && abs(point.latitude) <= WeatherRadarMercator.limit
    }
    self.points = points.filter(isGround).map {
      MeshWXCoordinate(latitude: $0.latitude, longitude: WeatherRadarMercator.longitude($0.longitude))
    }
    let edge = corners.filter { $0.latitude.isFinite && $0.longitude.isFinite } + self.points
    let longitude = spot.middle.longitude
    let turns = edge.map { WeatherRadarMercator.turn(from: longitude, to: $0.longitude) }
    let latitudes = edge.map { min(max($0.latitude, -WeatherRadarMercator.end), WeatherRadarMercator.end) }
    box = WeatherRadarRectangle(
      level: .none,
      south: latitudes.min() ?? spot.middle.latitude, west: longitude + (turns.min() ?? 0),
      north: latitudes.max() ?? spot.middle.latitude, east: longitude + (turns.max() ?? 0)
    )
  }

  /// How many degrees a view shows, as if north were up.
  private static func extent(_ spot: Spot, size: CGSize) -> (width: Double, height: Double) {
    let up = WeatherRadarMercator.up(spot.middle.latitude)
    let half = Double(size.height) / spot.pointsPerDegree / 2
    return (
      Double(size.width) / spot.pointsPerDegree,
      WeatherRadarMercator.latitude(up + half) - WeatherRadarMercator.latitude(up - half)
    )
  }

  /// The places in a view, in points from its top left corner, that ``init(spot:size:points:corners:)`` wants
  /// the ground of.
  public static func spread(over size: CGSize) -> (points: [CGPoint], corners: [CGPoint]) {
    let steps = (0..<pointsAside).map { (Double($0) + 0.5) / Double(pointsAside) }
    func place(_ across: Double, _ down: Double) -> CGPoint {
      CGPoint(x: across * Double(size.width), y: down * Double(size.height))
    }
    return (
      steps.flatMap { down in steps.map { place($0, down) } },
      [place(0, 0), place(1, 0), place(0, 1), place(1, 1)]
    )
  }

  /// The ground of a view that no map shows: one with north up, lying flat.
  public static func flat(_ spot: Spot, size: CGSize) -> WeatherRadarGround {
    let up = WeatherRadarMercator.up(spot.middle.latitude)
    let places = spread(over: size)
    func ground(_ place: CGPoint) -> MeshWXCoordinate {
      let down = Double(place.y - size.height / 2) / spot.pointsPerDegree
      let across = Double(place.x - size.width / 2) / spot.pointsPerDegree
      return MeshWXCoordinate(
        latitude: WeatherRadarMercator.latitude(up - down),
        // A view wider than the world ends where the world does.
        longitude: spot.middle.longitude + min(max(across, -179.999), 179.999))
    }
    return WeatherRadarGround(
      spot: spot, size: size, points: places.points.map(ground), corners: places.corners.map(ground))
  }

  public static func flat(
    middle: MeshWXCoordinate, pointsPerDegree: Double, size: CGSize
  ) -> WeatherRadarGround {
    flat(Spot(middle: middle, pointsPerDegree: pointsPerDegree), size: size)
  }

  /// Where the map stands.
  public var spot: Spot { Spot(middle: middle, pointsPerDegree: pointsPerDegree) }

  /// The side of a square as large as the view, in degrees.
  public var side: Double { (width * height).squareRoot() }

  /// The part of the view for which this holds.
  public func share(where holds: (MeshWXCoordinate) -> Bool) -> Double {
    points.isEmpty ? 0 : Double(points.lazy.filter(holds).count) / Double(points.count)
  }

  /// The part of the view a patch covers.
  func share(of patch: MeshWXRadarTile) -> Double { share { patch.holds($0) } }

  /// Whether a coordinate is in the view.
  ///
  /// - Parameter edge: a strip along each edge that does not count, as a part of the view.
  public func contains(_ point: MeshWXCoordinate, edge: Double = 0) -> Bool {
    box.holds(point, edge: edge)
  }

  // MARK: - Trips

  /// The view half its size away. Nil past 85 degrees.
  public func moved(_ direction: Direction) -> Spot? {
    let (across, up): (Double, Double) = switch direction {
    case .north: (0, 1)
    case .south: (0, -1)
    case .east: (1, 0)
    case .west: (-1, 0)
    }
    let tall = Double(size.height) / pointsPerDegree
    // A move along the parallel keeps the latitude to the last digit.
    let latitude = up == 0 ? middle.latitude
      : WeatherRadarMercator.latitude(WeatherRadarMercator.up(middle.latitude) + up * tall / 2)
    guard abs(latitude) <= WeatherRadarMercator.limit else { return nil }
    return Spot(
      middle: MeshWXCoordinate(latitude: latitude, longitude: middle.longitude + across * width / 2),
      pointsPerDegree: pointsPerDegree)
  }

  /// The view this many times closer, or further out for a factor under 1. Nil past the widest and the closest.
  public func zoomed(by factor: Double) -> Spot? {
    guard factor > 0 else { return nil }
    let next = width / factor
    if factor > 1, next < Self.closest { return nil }
    if factor < 1, next > Self.widest { return nil }
    return Spot(middle: middle, pointsPerDegree: pointsPerDegree * factor)
  }

  /// The place is outside the view, or the view is much wider than the home view.
  public func isFar(from home: Spot, place: MeshWXCoordinate) -> Bool {
    !contains(place) || home.pointsPerDegree > Self.farFromHome * pointsPerDegree
  }
}

extension WeatherRadarRectangle {
  /// Whether a point is in the box, whose longitudes may go on past 180. The southern and the western edge
  /// belong to it, the northern and the eastern do not.
  ///
  /// - Parameter edge: a strip along each edge that does not count, as a part of the box.
  func holds(_ point: MeshWXCoordinate, edge: Double = 0) -> Bool {
    let (tall, wide) = (north - south, east - west)
    let up = point.latitude - south
    guard up >= edge * tall, up < tall * (1 - edge) else { return false }
    let away = point.longitude - west
    let across = away - (away / 360).rounded(.down) * 360
    return across >= edge * wide && across < wide * (1 - edge)
  }
}

extension MeshWXRadarTile {
  /// Whether a point is on the patch, also on the part of one that goes on past 180.
  func holds(_ point: MeshWXCoordinate) -> Bool {
    guard point.latitude >= south, point.latitude < north else { return false }
    let away = point.longitude - west
    return away - (away / 360).rounded(.down) * 360 < spanDegrees
  }
}
