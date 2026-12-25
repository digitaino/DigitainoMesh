import Foundation
import MeshWX

/// The square the Map's radar page is about, by the name of a town in it (docs/MESHWX_UI.md §18.2).
///
/// From the phone's own list of US places: a coordinate the person only looked at is never sent to a
/// geocoder. The name belongs to the square and not to where in it the map is.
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

  /// The least population a town needs to name a square.
  static let leastPopulation = 1000
  /// The part of the span along each edge whose towns name the square only when nothing else does.
  static let edge = 0.05
  /// Kilometres within which a town can stand in for a larger one that has its name in its own.
  static let standInReach = 20.0
  /// Towns of the list that carry another place's population.
  private static let leftOut: [(name: String, state: String)] = [
    ("MEADS", "KY"), ("TRI-CITIES", "WA"), ("ENCHANTED HILLS", "NM")
  ]

  /// What a square is called, or nil when nothing names it: the place, else the town with the most people in
  /// it, away from its edges if there is one.
  ///
  /// Reads the whole list, so it is for making a ``WeatherRadarLook`` and never for reading one.
  ///
  /// - Parameter place: the selected place when the square is its own, else nil.
  public static func naming(
    _ square: MeshWXRadarTile, place: WeatherPlace?, places: [MeshWXPlace]
  ) -> WeatherRadarSpot? {
    if let own = place.flatMap(WeatherRadarSpot.init) { return own }
    let towns = places.filter { town in
      square.contains(latitude: town.lat, longitude: town.lon) && town.population >= leastPopulation
        && !leftOut.contains { $0.name == town.name && $0.state == town.state }
    }
    let strip = edge * square.spanDegrees
    let inside = towns.filter {
      $0.lat >= square.south + strip && $0.lat <= square.north - strip
        && $0.lon >= square.west + strip && $0.lon <= square.east - strip
    }
    guard let largest = largest(inside, in: square) ?? largest(towns, in: square) else { return nil }
    let town = Self.largest(standIns(for: largest, among: towns), in: square) ?? largest
    return WeatherRadarSpot(name: MeshWXPlaceNames.placeName(town.name), coordinate: coordinate(town))
  }

  /// The most people, then the nearest to the middle, then the first.
  private static func largest(_ towns: [MeshWXPlace], in square: MeshWXRadarTile) -> MeshWXPlace? {
    guard let most = towns.map(\.population).max() else { return nil }
    let middle = WeatherRadarSquare.middle(square)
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
    self.init(name: name, coordinate: place.coordinate, isPlace: true)
  }
}
