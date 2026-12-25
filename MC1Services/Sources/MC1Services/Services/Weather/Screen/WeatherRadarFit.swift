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
  /// The map lies flat with north up, or near enough to put words over its ground by the scale alone.
  public var isNorthUp: Bool

  public init(
    width: Double, height: Double, pointsPerDegree: Double, middle: MeshWXCoordinate, isNorthUp: Bool = true
  ) {
    self.width = width
    self.height = height
    self.pointsPerDegree = pointsPerDegree
    self.middle = middle
    self.isNorthUp = isNorthUp
  }
}

/// Which size of the radar's square fits the map after the person zoomed it (docs/MESHWX_UI.md §18.2).
///
/// The map is judged as if north were up and it lay flat. The two limits are apart, so that a size
/// just taken is never given up again without zooming back.
public enum WeatherRadarFit {
  /// Zooming out goes to the next size while the square takes less of the room than this.
  public static let stepOut = 0.6
  /// Zooming in goes to the next size while the square takes more of the room than this.
  public static let stepIn = 1.6

  /// How much of the room the lattice's square of this size round the middle takes, on the side where it
  /// is tightest. 1 is a square framed exactly. Nil when it cannot be worked out.
  public static func fill(zoom: Int, room: WeatherRadarRoom) -> Double? {
    guard isUsable(room), let square = WeatherRadarLook.square(round: room.middle, zoom: zoom) else { return nil }
    let width = square.spanDegrees * room.pointsPerDegree
    let height = (mercator(square.north) - mercator(square.south)) * room.pointsPerDegree
    guard width.isFinite, height.isFinite else { return nil }
    return max(width / room.width, height / room.height)
  }

  /// The size after the person zoomed in, or out. One gesture can cross two sizes.
  public static func size(current: Int, room: WeatherRadarRoom, isZoomIn: Bool) -> Int {
    var size = current
    if isZoomIn {
      while size > WeatherRadarSquare.closest {
        guard let fill = fill(zoom: size, room: room) else { return current }
        guard fill > stepIn else { break }
        size -= 1
      }
    } else {
      while size < WeatherRadarSquare.widest {
        guard let fill = fill(zoom: size, room: room) else { return current }
        guard fill < stepOut else { break }
        size += 1
      }
    }
    return size
  }

  private static func isUsable(_ room: WeatherRadarRoom) -> Bool {
    [room.width, room.height, room.pointsPerDegree].allSatisfy { $0.isFinite && $0 > 0 }
  }

  /// A latitude as far up the map as that many degrees of longitude are across it.
  private static func mercator(_ latitude: Double) -> Double {
    180 / .pi * log(tan(.pi / 4 + latitude * .pi / 360))
  }
}
