import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// What the square of the radar map is called (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar spot")
struct WeatherRadarSpotTests {
  typealias F = WeatherRadarScreenTests

  static let towns = MeshWXTables.shared.places

  static func tile(_ zoom: Int, _ south: Double, _ west: Double) -> MeshWXRadarTile {
    MeshWXRadarTile(south: south, west: west, zoom: zoom)
  }

  static func town(
    _ name: String, _ population: Int, _ latitude: Double, _ longitude: Double, state: String = "TX"
  ) -> MeshWXPlace {
    MeshWXPlace(name: name, state: state, lat: latitude, lon: longitude, population: population)
  }

  /// The real list of places.
  @Test
  func `the square is named after its largest town`() {
    let named: [(square: MeshWXRadarTile, name: String?)] = [
      (Self.tile(0, 29, -85), "Tallahassee"), (Self.tile(0, 30, -88), "Pensacola"),
      (Self.tile(0, 29, -96), "Houston"), (Self.tile(0, 29, -95), "Beaumont"),
      (Self.tile(0, 30, -96), "The Woodlands"), (Self.tile(0, 29, -99), "San Antonio"),
      (Self.tile(0, 28, -99), "San Antonio"), (Self.tile(1, 28, -100), "San Antonio"),
      (Self.tile(1, 28, -98), "Houston"), (Self.tile(1, 28, -96), "Houston"),
      (Self.tile(2, 24, -100), "Houston"), (Self.tile(2, 28, -100), "Houston"),
      (Self.tile(2, 32, -100), "Dallas"), (Self.tile(0, 32, -98), "Dallas"),
      (Self.tile(0, 30, -104), "Odessa"), (Self.tile(0, 39, -118), "Battle Mountain"),
      (Self.tile(0, 46, -70), "Madawaska"), (Self.tile(0, 25, -82), "Miami"),
      (Self.tile(0, 34, -91), "Memphis"), (Self.tile(0, 37, -83), "Huntington"),
      (Self.tile(0, 45, -120), "Kennewick"), (Self.tile(0, 40, -75), "New York City"),
      (Self.tile(0, 38, -117), nil), (Self.tile(0, 26, -92), nil),
      (Self.tile(0, 35, -108), "Rio Rancho"), (Self.tile(0, 35, -107), "Rio Rancho")
    ]
    let austins = [Self.tile(0, 29, -99), Self.tile(1, 28, -100), Self.tile(2, 28, -100)]
    let austin = F.place()
    for (square, name) in named {
      #expect(WeatherRadarSpot.naming(square, place: nil, places: Self.towns)?.name == name, "\(square)")
      // With Austin selected, only its own square of each size goes by its name.
      let isOwn = WeatherRadarSquare.own(austin, zoom: square.zoom) == square
      #expect(isOwn == austins.contains(square))
      let spot = WeatherRadarSpot.naming(square, place: isOwn ? austin : nil, places: Self.towns)
      #expect(spot?.name == (isOwn ? "Austin" : name), "\(square)")
      #expect(spot?.isPlace ?? false == isOwn)
    }
  }

  @Test
  func `the name does not depend on where in the square the map was`() {
    typealias L = WeatherRadarLookTests
    let start = L.look(on: Self.tile(0, 29, -99))
    for (latitude, longitude) in [(30.0, -95.0), (29.8, -95.3), (30.2, -94.8), (30.1, -95.24)] {
      let look = L.rest(start, latitude, longitude, places: L.towns)
      #expect(look.square == Self.tile(0, 29, -96) && look.spot?.name == "Houston")
    }
  }

  @Test
  func `a place without a label names nothing`() {
    let nameless = F.place(label: "")
    #expect(WeatherRadarSpot.naming(WeatherRadarPageTests.closest, place: nameless, places: []) == nil)
    let town = WeatherRadarSpot.naming(WeatherRadarPageTests.closest, place: nameless, places: Self.towns)
    #expect(town?.name == "San Antonio" && town?.isPlace == false)
  }

  @Test
  func `equal populations go to the one nearer the middle`() {
    let square = WeatherRadarPageTests.closest
    let (far, near) = (Self.town("FAR", 5000, 30.6, -98), Self.town("NEAR", 5000, 30.2, -98))
    let twin = Self.town("TWIN", 5000, 30.2, -98)
    #expect(WeatherRadarSpot.naming(square, place: nil, places: [far, near])?.name == "Near")
    #expect(WeatherRadarSpot.naming(square, place: nil, places: [near, far])?.name == "Near")
    // Then the first in the list.
    #expect(WeatherRadarSpot.naming(square, place: nil, places: [far, twin, near])?.name == "Twin")
  }

  @Test
  func `a town at the edge names the square only when no other does`() {
    let square = WeatherRadarPageTests.closest
    let edge = Self.town("EDGE", 90_000, 29.05, -98)
    let inside = Self.town("INSIDE", 1000, 30, -98)
    let hamlet = Self.town("HAMLET", 999, 30, -98)
    #expect(WeatherRadarSpot.naming(square, place: nil, places: [edge, inside])?.name == "Inside")
    #expect(WeatherRadarSpot.naming(square, place: nil, places: [edge, hamlet])?.name == "Edge")
    #expect(WeatherRadarSpot.naming(square, place: nil, places: [hamlet]) == nil)
  }

  @Test
  func `a square with any US place in it is not far out`() {
    let nevada = MeshWXRadarTile.containing(latitude: 38, longitude: -117, zoom: 0)
    let gulf = MeshWXRadarTile.containing(latitude: 27, longitude: -92, zoom: 0)
    #expect(!WeatherRadarSpot.isFarOut(nevada, places: Self.towns))
    #expect(WeatherRadarSpot.isFarOut(gulf, places: Self.towns))
  }
}
