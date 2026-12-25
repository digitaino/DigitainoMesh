import Foundation
import MeshWX

/// The part of the map the person can see between the buttons and the panel, how far in it is, and
/// what is in the middle of it.
public struct WeatherRadarRoom: Sendable, Hashable {
  /// Points.
  public var width: Double
  /// Points.
  public var height: Double
  /// Screen points to one degree of longitude.
  public var pointsPerDegree: Double
  public var middle: MeshWXCoordinate

  public init(width: Double, height: Double, pointsPerDegree: Double, middle: MeshWXCoordinate) {
    self.width = width
    self.height = height
    self.pointsPerDegree = pointsPerDegree
    self.middle = middle
  }
}

/// How the radar's square fits the map: which size, at what scale, and how large it is drawn
/// (docs/MESHWX_UI.md §18.2).
///
/// The map is judged as if north were up and it lay flat.
public enum WeatherRadarFit {
  /// Zoomed out until the widest square takes less of the room than this, the map keeps its scale and the
  /// frame shrinks: a person must be able to see the country to travel across it.
  public static let farOut = 2.0 / 3
  /// Zoomed in until the closest square takes more of the room than this, the person wanted a smaller area
  /// than there is.
  public static let pastSmallest = 1.2
  /// Points of room, either way, under which no frame is drawn.
  public static let leastRoom = 60.0
  /// The latitude the map ends at, north and south.
  private static let mapEnd = 85.0511

  /// How much of the room the lattice's square of this size round the middle takes, on the side where it
  /// is tightest. 1 is a square framed exactly. Nil when it cannot be worked out.
  public static func fill(zoom: Int, room: WeatherRadarRoom) -> Double? {
    WeatherRadarLook.square(round: room.middle, zoom: zoom).flatMap { fill(of: $0, in: room) }
  }

  /// The same for one square, wherever the middle is.
  static func fill(of square: MeshWXRadarTile, in room: WeatherRadarRoom) -> Double? {
    guard room.pointsPerDegree.isFinite, room.pointsPerDegree > 0 else { return nil }
    return scale(of: square, in: room).map { room.pointsPerDegree / $0 }
  }

  /// The size whose square is nearest to an exact fit, as a ratio. Nil when it cannot be worked out.
  public static func size(in room: WeatherRadarRoom) -> Int? {
    var best: (size: Int, off: Double)?
    for size in WeatherRadarSquare.closest...WeatherRadarSquare.widest {
      guard let fill = fill(zoom: size, room: room) else { return nil }
      let off = abs(log(fill))
      if best.map({ off < $0.off }) ?? true { best = (size, off) }
    }
    return best?.size
  }

  /// The map is closer in than the closest square fits.
  public static func isPastSmallest(_ room: WeatherRadarRoom) -> Bool {
    fill(zoom: WeatherRadarSquare.closest, room: room).map { $0 > pastSmallest } ?? false
  }

  /// The scale, in points to one degree of longitude, at which the square just fits the room. The room's own
  /// scale and middle do not count.
  public static func scale(of square: MeshWXRadarTile, in room: WeatherRadarRoom) -> Double? {
    scale(of: square, width: room.width, height: room.height)
  }

  /// How large the square is drawn in the middle of a room, in points: filling it, or smaller at the scale
  /// of a map that is far out. Nil when the room is too small for a frame.
  public static func frame(
    of square: MeshWXRadarTile, width: Double, height: Double, farScale: Double?
  ) -> (width: Double, height: Double)? {
    guard width >= leastRoom, height >= leastRoom,
          let fit = scale(of: square, width: width, height: height) else { return nil }
    let scale = min(fit, farScale ?? fit)
    guard scale > 0 else { return nil }
    return (square.spanDegrees * scale, heightDegrees(square) * scale)
  }

  /// The ground in the middle of the square as the map lays it out, a little toward the pole from the middle
  /// of its latitudes. It is in the middle of the room when the square is framed.
  public static func middle(of square: MeshWXRadarTile) -> MeshWXCoordinate {
    let up = (mercator(square.north) + mercator(square.south)) / 2
    return MeshWXCoordinate(
      latitude: 360 / .pi * atan(exp(up * .pi / 180)) - 90, longitude: square.west + square.spanDegrees / 2
    )
  }

  /// A latitude as far up the map as that many degrees of longitude are across it. Past the end of the map it
  /// is the end.
  public static func mercator(_ latitude: Double) -> Double {
    180 / .pi * log(tan(.pi / 4 + min(max(latitude, -mapEnd), mapEnd) * .pi / 360))
  }

  private static func scale(of square: MeshWXRadarTile, width: Double, height: Double) -> Double? {
    guard [width, height].allSatisfy({ $0.isFinite && $0 > 0 }) else { return nil }
    let tall = heightDegrees(square)
    guard square.spanDegrees > 0, tall.isFinite, tall > 0 else { return nil }
    return min(width / square.spanDegrees, height / tall)
  }

  /// The square's height on the map, in degrees of longitude.
  private static func heightDegrees(_ square: MeshWXRadarTile) -> Double {
    mercator(square.north) - mercator(square.south)
  }
}
