import Foundation
import MeshWX

/// The ground the Map's radar page is about, by the name of a town near it (docs/MESHWX_UI.md §18.2).
///
/// From the phone's own list of US places: a coordinate the person only looked at is never sent to a
/// geocoder.
public struct WeatherRadarSpot: Sendable, Hashable {
  /// "Houston", without its state.
  public var name: String
  public var coordinate: MeshWXCoordinate

  public init(name: String, coordinate: MeshWXCoordinate) {
    self.name = name
    self.coordinate = coordinate
  }

  /// The least population a town needs to name the ground.
  static let leastPopulation = 1000

  /// The town a point is called by, or nil when nothing names it.
  ///
  /// The selected place, when it is close by. Else the town that stands out most from there: the more
  /// people and the nearer, the higher, so that a suburb between the point and a city does not take its
  /// name.
  ///
  /// Reads the whole list, so it is for making a ``WeatherRadarLook`` and never for reading one.
  public static func at(
    _ point: MeshWXCoordinate, zoom: Int, place: WeatherPlace?, places: [MeshWXPlace]
  ) -> WeatherRadarSpot? {
    let size = min(max(zoom, WeatherRadarSquare.closest), WeatherRadarSquare.widest)
    /// Kilometres within which the place names the ground, and what keeps a town the point is in from
    /// outweighing everything.
    let near = [10.0, 15, 20][size]
    let reach = [40.0, 80, 160][size]
    if let place, let own = WeatherRadarSpot(place), WeatherGeo.kilometres(point, own.coordinate) <= near {
      return own
    }
    /// A degree of latitude is over 110 km everywhere, so this leaves out no town in reach.
    let band = reach / 110
    var best: MeshWXPlace?
    var bestScore = 0.0
    for town in places {
      guard town.population >= leastPopulation, abs(town.lat - point.latitude) <= band else { continue }
      let distance = WeatherGeo.kilometres(point, MeshWXCoordinate(latitude: town.lat, longitude: town.lon))
      guard distance <= reach else { continue }
      let weight = near + distance
      let score = Double(town.population) / (weight * weight)
      if score > bestScore { (best, bestScore) = (town, score) }
    }
    return best.map { town in
      WeatherRadarSpot(
        name: MeshWXPlaceNames.placeName(town.name),
        coordinate: MeshWXCoordinate(latitude: town.lat, longitude: town.lon)
      )
    }
  }

  /// No US place of any size in the square, so the radar may not reach it. Reads the whole list.
  public static func isFarOut(_ square: MeshWXRadarTile, places: [MeshWXPlace]) -> Bool {
    !places.contains { square.contains(latitude: $0.lat, longitude: $0.lon) }
  }
}

extension WeatherRadarSpot {
  /// The selected place by its own name, or nil for one without a label.
  init?(_ place: WeatherPlace) {
    let name = place.label.prefix { $0 != "," }.trimmingCharacters(in: .whitespaces)
    guard !name.isEmpty else { return nil }
    self.init(name: name, coordinate: place.coordinate)
  }
}
