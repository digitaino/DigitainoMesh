import Foundation
import MeshWX

/// The ground on screen, by the name of the place or of a town in it (docs/MESHWX_UI.md §18.2).
///
/// From the phone's own list of US places: a coordinate the person only looked at is never sent to a
/// geocoder.
public struct WeatherRadarSpot: Sendable, Hashable {
  /// "Houston", without its state.
  public var name: String
  public var coordinate: MeshWXCoordinate
  /// Named after the selected place, and not after a town of the list.
  public var isPlace: Bool

  public init(name: String, coordinate: MeshWXCoordinate, isPlace: Bool = false) {
    self.name = name
    self.coordinate = coordinate
    self.isPlace = isPlace
  }

  /// The least population a town needs to name the view.
  static let leastPopulation = 1000
  /// The strip along each edge of the view whose towns do not name it, as a part of the view.
  public static let edge = 0.05
  /// The strip outside which the place has to be to name the view, whatever else is in it: it is in the middle
  /// half both ways.
  static let middleEdge = 0.25
  /// How far the scale may go from the one a name was chosen at, either way, before another is looked for.
  public static let nameScale = 2.0
  /// Degrees a view is searched over at least: at street level the town is seldom on screen.
  static let leastSearched = 1.0
  /// Kilometres within which a town can stand in for a larger one that has its name in its own.
  static let standInReach = 20.0
  /// Towns of the list that carry another place's population.
  private static let leftOut: [(name: String, state: String)] = [
    ("MEADS", "KY"), ("TRI-CITIES", "WA"), ("ENCHANTED HILLS", "NM")
  ]

  /// What is known of a view's name without looking through the towns.
  public enum Kept: Sendable, Hashable {
    /// The view is too wide to be near anything: "Radar" alone.
    case tooWide
    /// The selected place is in the middle half of the view.
    case place(WeatherRadarSpot)
    /// The name shown is still right, and stays with the scale it was chosen at.
    case shown(WeatherRadarSpot)
    /// ``search(_:places:)`` has to say. The name shown stays until it has.
    case search
  }

  /// - Parameters:
  ///   - spot: what the title names; nil for a trip and another place, which start afresh.
  ///   - scale: the points per degree of the view it was chosen for.
  ///   - place: the selected place.
  public static func keep(
    _ spot: WeatherRadarSpot?, in ground: WeatherRadarGround, scale: Double?, place: WeatherPlace?
  ) -> Kept {
    guard WeatherRadarAim.size(for: ground) != nil else { return .tooWide }
    let own = place.flatMap(WeatherRadarSpot.init)
    if let own, ground.contains(own.coordinate, edge: middleEdge) { return .place(own) }
    // The place's name goes with where the place is, and not with where it was when the name was chosen.
    guard let spot = spot?.isPlace == true ? own.flatMap({ $0.name == spot?.name ? $0 : nil }) : spot,
          let scale, scale > 0, ground.pointsPerDegree > 0 else { return .search }
    let ratio = max(scale / ground.pointsPerDegree, ground.pointsPerDegree / scale)
    return ratio <= nameScale && ground.contains(spot.coordinate, edge: edge) ? .shown(spot) : .search
  }

  /// The one pass through the list for a view that nothing else names. It is slow: for a background task.
  ///
  /// - Returns: the town that names it, if any, and whether any US place of any size is in it. With none the
  ///   radar may not reach it.
  public static func search(
    _ box: WeatherRadarRectangle, places: [MeshWXPlace]
  ) -> (spot: WeatherRadarSpot?, hasUSPlace: Bool) {
    let (up, across) = (max(leastSearched - (box.north - box.south), 0) / 2, max(leastSearched - (box.east - box.west), 0) / 2)
    let searched = WeatherRadarRectangle(
      level: .none, south: box.south - up, west: box.west - across, north: box.north + up, east: box.east + across)
    let found = places.filter { searched.holds(coordinate($0)) }
    return (naming(searched, places: found), !found.isEmpty)
  }

  /// The town with the most people in a box, away from its edges, or nil when no town is.
  static func naming(_ box: WeatherRadarRectangle, places: [MeshWXPlace]) -> WeatherRadarSpot? {
    let towns = places.filter { town in
      town.population >= leastPopulation && box.holds(coordinate(town), edge: edge)
        && !leftOut.contains { $0.name == town.name && $0.state == town.state }
    }
    guard let largest = largest(towns, in: box) else { return nil }
    let town = Self.largest(standIns(for: largest, among: towns), in: box) ?? largest
    return WeatherRadarSpot(name: MeshWXPlaceNames.placeName(town.name), coordinate: coordinate(town))
  }

  /// The most people, then the nearest to the middle, then the first.
  private static func largest(_ towns: [MeshWXPlace], in box: WeatherRadarRectangle) -> MeshWXPlace? {
    guard let most = towns.map(\.population).max() else { return nil }
    let middle = MeshWXCoordinate(latitude: (box.south + box.north) / 2, longitude: (box.west + box.east) / 2)
    return towns.filter { $0.population == most }
      .min { WeatherGeo.kilometres(middle, coordinate($0)) < WeatherGeo.kilometres(middle, coordinate($1)) }
  }

  /// The towns a part of a city is better known by: "Memphis" for New South Memphis.
  private static func standIns(for largest: MeshWXPlace, among towns: [MeshWXPlace]) -> [MeshWXPlace] {
    let whole = words(largest)
    return towns.filter { town in
      guard town.population * 2 >= largest.population,
            WeatherGeo.kilometres(coordinate(town), coordinate(largest)) <= standInReach else { return false }
      let part = words(town)
      guard !part.isEmpty, part.count < whole.count else { return false }
      return (0...whole.count - part.count).contains { whole[$0...].starts(with: part) }
    }
  }

  private static func words(_ town: MeshWXPlace) -> [Substring] {
    MeshWXPlaceNames.placeName(town.name).split(separator: " ")
  }

  private static func coordinate(_ town: MeshWXPlace) -> MeshWXCoordinate {
    MeshWXCoordinate(latitude: town.lat, longitude: town.lon)
  }
}

extension WeatherRadarSpot {
  /// The selected place by its own name, or nil for one without a label.
  init?(_ place: WeatherPlace) {
    let name = place.label.prefix { $0 != "," }.trimmingCharacters(in: .whitespaces)
    guard !name.isEmpty else { return nil }
    self.init(name: name, coordinate: place.coordinate, isPlace: true)
  }
}
