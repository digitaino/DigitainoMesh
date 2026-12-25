import CoreGraphics
import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// What the ground on screen is called (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar spot")
struct WeatherRadarSpotTests {
  typealias F = WeatherRadarScreenTests
  typealias G = WeatherRadarGroundTests

  static let towns = MeshWXTables.shared.places

  static func box(_ zoom: Int, _ south: Double, _ west: Double) -> WeatherRadarRectangle {
    WeatherRadarRectangle(MeshWXRadarTile(south: south, west: west, zoom: zoom))
  }

  static let austins = WeatherRadarRectangle(WeatherRadarPageTests.closest)

  static func town(
    _ name: String, _ population: Int, _ latitude: Double, _ longitude: Double, state: String = "TX"
  ) -> MeshWXPlace {
    MeshWXPlace(name: name, state: state, lat: latitude, lon: longitude, population: population)
  }

  /// The real list of places.
  @Test
  func `a box is named after its largest town`() {
    let named: [(box: WeatherRadarRectangle, name: String?)] = [
      (Self.box(0, 29, -85), "Tallahassee"), (Self.box(0, 30, -88), "Pensacola"),
      (Self.box(0, 29, -96), "Houston"), (Self.box(0, 29, -95), "Beaumont"),
      (Self.box(0, 30, -96), "The Woodlands"), (Self.box(0, 29, -99), "San Antonio"),
      (Self.box(0, 28, -99), "San Antonio"), (Self.box(1, 28, -100), "San Antonio"),
      (Self.box(1, 28, -98), "Houston"), (Self.box(1, 28, -96), "Houston"),
      (Self.box(2, 24, -100), "Houston"), (Self.box(2, 28, -100), "Houston"),
      (Self.box(2, 32, -100), "Dallas"), (Self.box(0, 32, -98), "Dallas"),
      (Self.box(0, 30, -104), "Odessa"), (Self.box(0, 39, -118), "Battle Mountain"),
      (Self.box(0, 46, -70), "Madawaska"), (Self.box(0, 25, -82), "Miami"),
      (Self.box(0, 34, -91), "Memphis"), (Self.box(0, 37, -83), "Huntington"),
      (Self.box(0, 45, -120), "Kennewick"), (Self.box(0, 40, -75), "New York City"),
      (Self.box(0, 38, -117), nil), (Self.box(0, 26, -92), nil),
      (Self.box(0, 35, -108), "Rio Rancho"), (Self.box(0, 35, -107), "Rio Rancho")
    ]
    for (box, name) in named {
      let spot = WeatherRadarSpot.search(box, places: Self.towns).spot
      #expect(spot?.name == name, "\(box)")
      #expect(spot?.isPlace != true)
    }
  }

  @Test
  func `equal populations go to the one nearer the middle`() {
    let (far, near) = (Self.town("FAR", 5000, 30.6, -98), Self.town("NEAR", 5000, 30.2, -98))
    let twin = Self.town("TWIN", 5000, 30.2, -98)
    #expect(WeatherRadarSpot.naming(Self.austins, places: [far, near])?.name == "Near")
    #expect(WeatherRadarSpot.naming(Self.austins, places: [near, far])?.name == "Near")
    // Then the first in the list.
    #expect(WeatherRadarSpot.naming(Self.austins, places: [far, twin, near])?.name == "Twin")
  }

  @Test
  func `a town in the strip along the edge does not name the view, nor does a hamlet`() {
    let edge = Self.town("EDGE", 90_000, 29.05, -98)
    let inside = Self.town("INSIDE", 1000, 30, -98)
    let hamlet = Self.town("HAMLET", 999, 30, -98)
    #expect(WeatherRadarSpot.naming(Self.austins, places: [edge, inside])?.name == "Inside")
    let none = WeatherRadarSpot.search(Self.austins, places: [edge, hamlet])
    #expect(none.spot == nil && none.hasUSPlace)
  }

  @Test
  func `from Brownsville out over the Gulf there is no US place`() {
    func search(_ longitude: Double) -> (spot: WeatherRadarSpot?, hasUSPlace: Bool) {
      WeatherRadarSpot.search(G.view(25.95, longitude, width: 1.2).box, places: Self.towns)
    }
    #expect(search(-97.4).spot?.name == "Brownsville" && search(-97.4).hasUSPlace)
    #expect(search(-96).spot == nil && !search(-96).hasUSPlace)
    #expect(!search(-92).hasUSPlace)
    // Empty land is no sea.
    #expect(WeatherRadarSpot.search(Self.box(0, 38, -117), places: Self.towns).hasUSPlace)
  }

  @Test
  func `at street level the name is found within one degree`() {
    let street = G.view(29.9, -97.0, width: 0.05)
    #expect(WeatherRadarSpot.naming(street.box, places: Self.towns) == nil)
    let found = WeatherRadarSpot.search(street.box, places: Self.towns)
    let one = WeatherRadarRectangle(level: .none, south: 29.4, west: -97.5, north: 30.4, east: -96.5)
    #expect(found.spot != nil && found.spot == WeatherRadarSpot.naming(one, places: Self.towns))
    #expect(found.hasUSPlace)
  }

  @Test
  func `a view over 180 degrees finds the towns on both sides`() {
    let box = G.view(52, 180, width: 6).box
    let (west, east) = (Self.town("WEST", 2000, 52, 178), Self.town("EAST", 3000, 52, -178))
    #expect(WeatherRadarSpot.naming(box, places: [west])?.name == "West")
    #expect(WeatherRadarSpot.naming(box, places: [west, east])?.name == "East")
  }

  // MARK: - What is kept

  static func keep(
    _ spot: WeatherRadarSpot?, _ ground: WeatherRadarGround, scale: Double? = nil, place: WeatherPlace? = F.place()
  ) -> WeatherRadarSpot.Kept {
    WeatherRadarSpot.keep(spot, in: ground, scale: scale ?? ground.pointsPerDegree, place: place)
  }

  private static let houston = WeatherRadarPageTests.houston
  private static let austin = WeatherRadarPageTests.austin

  @Test
  func `the place names the view from its middle half`() {
    let home = G.home()
    #expect(Self.keep(nil, home) == .place(Self.austin))
    #expect(Self.keep(Self.houston, G.panned(home, right: 100)) == .place(Self.austin))
    // Past the middle half it is no longer first, but stays while it was the name.
    #expect(Self.keep(nil, G.panned(home, right: 115)) == .search)
    #expect(Self.keep(Self.austin, G.panned(home, right: 115)) == .shown(Self.austin))
    #expect(Self.keep(Self.austin, G.panned(home, right: 200)) == .search)
    // A place without a label names nothing, and too wide a view is near nothing.
    #expect(Self.keep(nil, home, place: F.place(label: "")) == .search)
    #expect(Self.keep(Self.austin, G.view(30.27, -97.74, width: 10)) == .tooWide)
  }

  @Test
  func `the name stays while its town is on screen and the scale within a factor 2`() {
    let view = G.view(29.76, -95.37, width: 1.2)
    for (right, stays) in [(0.0, true), (150, true), (-190, true), (200, false), (-300, false)] {
      #expect((Self.keep(Self.houston, G.panned(view, right: right)) == .shown(Self.houston)) == stays, "\(right)")
    }
    for (factor, stays) in [(0.51, true), (1.99, true), (0.49, false), (2.01, false)] {
      let zoomed = G.view(29.76, -95.37, width: 1.2 * factor)
      #expect((Self.keep(Self.houston, zoomed, scale: view.pointsPerDegree) == .shown(Self.houston)) == stays)
    }
    // Another place is selected: the name of the one before goes.
    let other = F.place(Self.houston.coordinate, label: "Houston, TX")
    #expect(Self.keep(Self.austin, G.panned(G.home(), right: 115), place: other) == .search)
  }

  @Test
  func `Austin to Houston in 20 steps changes the name once`() {
    let (from, to) = (F.austin, Self.houston.coordinate)
    var spot: WeatherRadarSpot?
    var scale: Double?
    var names: [String] = []
    for step in 0...20 {
      let part = Double(step) / 20
      let view = G.view(
        from.latitude + part * (to.latitude - from.latitude), from.longitude + part * (to.longitude - from.longitude),
        width: 3)
      switch Self.keep(spot, view, scale: scale) {
      case let .place(place): (spot, scale) = (place, view.pointsPerDegree)
      case .shown: break
      case .search: (spot, scale) = (WeatherRadarSpot.search(view.box, places: Self.towns).spot, view.pointsPerDegree)
      case .tooWide: spot = nil
      }
      names.append(spot?.name ?? "none")
    }
    let changes = zip(names, names.dropFirst()).filter { $0 != $1 }
    #expect(changes.count == 1 && names.first == "Austin" && names.last == "Houston", "\(names)")
  }
}
