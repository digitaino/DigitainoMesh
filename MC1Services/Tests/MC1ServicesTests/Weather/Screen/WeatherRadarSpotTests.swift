import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// What the ground in the middle of the radar map is called (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar spot")
struct WeatherRadarSpotTests {
  typealias F = WeatherRadarScreenTests

  static let towns = MeshWXTables.shared.places
  static let sanAntonio = MeshWXCoordinate(latitude: 29.42, longitude: -98.49)
  static let sanMarcos = MeshWXCoordinate(latitude: 29.88, longitude: -97.94)

  static func name(_ point: MeshWXCoordinate, _ zoom: Int, place: WeatherPlace? = F.place()) -> String? {
    WeatherRadarSpot.at(point, zoom: zoom, place: place, places: towns)?.name
  }

  @Test
  func `each of the checked towns is named`() {
    let checked: [(String, Double, Double)] = [
      ("San Antonio", 29.42, -98.49), ("Killeen", 31.12, -97.73), ("Waco", 31.55, -97.15),
      ("College Station", 30.63, -96.33), ("Houston", 29.76, -95.37), ("Beaumont", 30.08, -94.13),
      ("Lake Charles", 30.23, -93.22), ("Lafayette", 30.22, -92.02), ("Baton Rouge", 30.45, -91.15),
      ("New Orleans", 29.95, -90.07), ("Denver", 39.74, -104.99), ("San Juan", 18.47, -66.11),
      ("Anchorage", 61.22, -149.90)
    ]
    for (town, latitude, longitude) in checked {
      for zoom in 0...2 {
        #expect(Self.name(MeshWXCoordinate(latitude: latitude, longitude: longitude), zoom) == town, "\(zoom)")
      }
    }
  }

  @Test
  func `San Antonio in the middle is never called Austin`() {
    #expect(Self.name(Self.sanAntonio, 1) == "San Antonio")
    #expect(Self.name(Self.sanAntonio, 2) == "San Antonio")
  }

  @Test
  func `San Marcos keeps its name at the closest size`() {
    #expect(Self.name(Self.sanMarcos, 0) == "San Marcos")
    #expect(Self.name(Self.sanMarcos, 1) == "San Marcos")
    #expect(Self.name(Self.sanMarcos, 2) == "Austin")
  }

  @Test
  func `the place wins within ten, fifteen and twenty kilometres, and not beyond`() {
    let place = F.place(MeshWXCoordinate(latitude: 30, longitude: -98), label: "Smallville, TX")
    for (zoom, limit) in [(0, 10.0), (1, 15), (2, 20)] {
      func name(_ kilometres: Double) -> String? {
        let point = MeshWXCoordinate(latitude: 30 + kilometres / 111.19, longitude: -98)
        let city = MeshWXPlace(name: "BIG CITY", state: "TX", lat: point.latitude, lon: -98, population: 900_000)
        return WeatherRadarSpot.at(point, zoom: zoom, place: place, places: [city])?.name
      }
      #expect(name(0) == "Smallville")
      #expect(name(limit - 0.2) == "Smallville")
      #expect(name(limit + 0.2) == "Big City")
    }
  }

  @Test
  func `a place without a label names nothing`() {
    let nameless = F.place(label: "")
    #expect(WeatherRadarSpot.at(F.austin, zoom: 0, place: nameless, places: []) == nil)
    #expect(Self.name(F.austin, 0, place: nameless) == "Austin")
  }

  @Test
  func `open water, and a point far from every town, have no name`() {
    for zoom in 0...2 {
      #expect(Self.name(MeshWXCoordinate(latitude: 26, longitude: -90), zoom) == nil)
      // The interior of northern Mexico.
      #expect(Self.name(MeshWXCoordinate(latitude: 26, longitude: -106), zoom) == nil)
    }
  }

  @Test
  func `a square with any US place in it is not far out`() {
    let nevada = MeshWXRadarTile.containing(latitude: 38, longitude: -117, zoom: 0)
    let gulf = MeshWXRadarTile.containing(latitude: 27, longitude: -92, zoom: 0)
    #expect(!WeatherRadarSpot.isFarOut(nevada, places: Self.towns))
    #expect(WeatherRadarSpot.isFarOut(gulf, places: Self.towns))
  }
}
