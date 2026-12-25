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

/// Which size of the place's square fits the map after the person zoomed it (docs/MESHWX_UI.md §18.2).
///
/// The map is judged as if north were up and it lay flat. The two limits are apart, so that a size
/// just taken is never given up again without zooming back.
public enum WeatherRadarFit {
  /// Zooming out goes to the next size while the square takes less of the room than this.
  public static let stepOut = 0.6
  /// Zooming in goes to the next size while the square takes more of the room than this.
  public static let stepIn = 1.6
  /// The least of a smaller square that has to be in view to take it. It is always round the place, and
  /// the person may be zooming in on rain far from there.
  public static let leastInView = 1.0 / 3

  /// How much of the room the place's square of this size takes, on the side where it is tightest.
  /// 1 is a square framed exactly. Nil when it cannot be worked out.
  public static func fill(zoom: Int, place: WeatherPlace, room: WeatherRadarRoom) -> Double? {
    guard isUsable(room) else { return nil }
    let square = WeatherRadarSquare.own(place, zoom: zoom)
    let width = square.spanDegrees * room.pointsPerDegree
    let height = (mercator(square.north) - mercator(square.south)) * room.pointsPerDegree
    guard width.isFinite, height.isFinite else { return nil }
    return max(width / room.width, height / room.height)
  }

  /// How much of the place's square of this size is in view where the map stands, on the worse side:
  /// 1 when all of it is, or when it covers the room; 0 when none is.
  public static func inView(zoom: Int, place: WeatherPlace, room: WeatherRadarRoom) -> Double {
    guard isUsable(room), room.middle.longitude.isFinite, abs(room.middle.latitude) <= 85 else { return 0 }
    let square = WeatherRadarSquare.own(place, zoom: zoom)
    // The map counts on past the date line; the square does not.
    let turns = ((room.middle.longitude - (square.west + square.east) / 2) / 360).rounded()
    let eastWest = overlap(
      square.west, square.east, middle: room.middle.longitude - turns * 360, length: room.width / room.pointsPerDegree
    )
    let northSouth = overlap(
      mercator(square.south), mercator(square.north), middle: mercator(room.middle.latitude),
      length: room.height / room.pointsPerDegree
    )
    let least = min(eastWest, northSouth)
    return least.isFinite ? least : 0
  }

  /// The size after the person zoomed in, or out. One gesture can cross two sizes.
  public static func size(
    current: Int, place: WeatherPlace, room: WeatherRadarRoom, isZoomIn: Bool
  ) -> Int {
    var size = current
    guard isZoomIn else {
      while size < WeatherRadarSquare.widest {
        guard let fill = fill(zoom: size, place: place, room: room) else { return current }
        guard fill < stepOut else { break }
        size += 1
      }
      return size
    }
    var taken = current
    while size > WeatherRadarSquare.closest {
      guard let fill = fill(zoom: size, place: place, room: room) else { return current }
      guard fill > stepIn else { break }
      size -= 1
      if inView(zoom: size, place: place, room: room) >= leastInView { taken = size }
    }
    return taken
  }

  private static func isUsable(_ room: WeatherRadarRoom) -> Bool {
    [room.width, room.height, room.pointsPerDegree].allSatisfy { $0.isFinite && $0 > 0 }
  }

  /// A latitude as far up the map as that many degrees of longitude are across it.
  private static func mercator(_ latitude: Double) -> Double {
    180 / .pi * log(tan(.pi / 4 + latitude * .pi / 360))
  }

  /// The overlap of a side of the square and of the room, as a part of the shorter one.
  private static func overlap(_ low: Double, _ high: Double, middle: Double, length: Double) -> Double {
    let shared = min(high, middle + length / 2) - max(low, middle - length / 2)
    return max(0, shared) / min(high - low, length)
  }
}
