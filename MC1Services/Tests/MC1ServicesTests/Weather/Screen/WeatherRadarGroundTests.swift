import CoreGraphics
import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The ground on screen, the home view and the moves (docs/MESHWX_UI.md §18.2).
// One at a time: the long ones would keep the cores from the tests that wait on short timers.
@Suite("Weather radar ground", .serialized)
struct WeatherRadarGroundTests {
  typealias F = WeatherRadarScreenTests

  /// The view on his phone, above the resting panel.
  static let size = CGSize(width: 430, height: 563)
  static let austin = F.austin

  /// A view this many degrees of longitude wide.
  static func view(
    _ latitude: Double, _ longitude: Double, width: Double, size: CGSize = size
  ) -> WeatherRadarGround {
    .flat(
      middle: MeshWXCoordinate(latitude: latitude, longitude: longitude),
      pointsPerDegree: Double(size.width) / width, size: size)
  }

  static func home(_ place: MeshWXCoordinate = austin, size: CGSize = size) -> WeatherRadarGround {
    .flat(.home(for: place, size: size), size: size)
  }

  /// The view moved by points of the screen, `down` and `right` as the ground comes into view there.
  static func panned(_ ground: WeatherRadarGround, right: Double = 0, down: Double = 0) -> WeatherRadarGround {
    let up = WeatherRadarMercator.up(ground.middle.latitude) - down / ground.pointsPerDegree
    return .flat(
      middle: MeshWXCoordinate(
        latitude: WeatherRadarMercator.latitude(up), longitude: ground.middle.longitude + right / ground.pointsPerDegree),
      pointsPerDegree: ground.pointsPerDegree, size: ground.size)
  }

  static func isHome(_ ground: WeatherRadarGround) -> Bool {
    !ground.isFar(from: .home(for: austin, size: ground.size), place: austin)
  }

  /// Places from 25 to 49 north, the same on every run.
  static func places(_ count: Int, seed: UInt64) -> [MeshWXCoordinate] {
    var random = SeededRandom(seed: seed)
    return (0..<count).map { _ in
      MeshWXCoordinate(latitude: .random(in: 25...49, using: &random), longitude: .random(in: -125 ... -67, using: &random))
    }
  }

  // MARK: - The view

  @Test
  func `a view's points are even, inside its box, and its box is all of it`() {
    let view = Self.view(30, -98, width: 2)
    #expect(view.points.count == 24 * 24)
    #expect(view.points.allSatisfy { view.contains($0) })
    #expect(abs(view.box.west + 99) < 1e-9 && abs(view.box.east + 97) < 1e-9)
    #expect(abs(view.box.north - view.box.south - view.height) < 1e-9)
    #expect(view.width == 2)
    // The western half.
    #expect(view.share { $0.longitude < -98 } == 0.5)
  }

  @Test
  func `a view over the antimeridian is one piece of ground`() {
    let view = Self.view(10, 179.5, width: 2)
    for longitude in [178.6, 179.9, -179.9, -179.6] {
      #expect(view.contains(MeshWXCoordinate(latitude: 10, longitude: longitude)), "\(longitude)")
    }
    for longitude in [178.4, -179.4, 0] {
      #expect(!view.contains(MeshWXCoordinate(latitude: 10, longitude: longitude)), "\(longitude)")
    }
    #expect(view.points.allSatisfy { (-180..<180).contains($0.longitude) && view.contains($0) })
  }

  @Test
  func `points that are no ground are left out`() {
    let view = Self.view(84.6, 0, width: 12)
    #expect(view.points.count < 24 * 24 && !view.points.isEmpty)
    #expect(view.points.allSatisfy { $0.latitude <= 85 })
    let nowhere = WeatherRadarGround(
      spot: view.spot, size: Self.size, points: [MeshWXCoordinate(latitude: .nan, longitude: 0)], corners: [])
    #expect(nowhere.points.isEmpty && nowhere.share { _ in true } == 0)
  }

  @Test
  func `a turned view has the same width, height and size`() {
    let flat = Self.view(35, -97, width: 1.45)
    for degrees in [30.0, 45, 90, 200] {
      let turn = degrees * .pi / 180
      func ground(_ place: CGPoint) -> MeshWXCoordinate {
        let (x, y) = (Double(place.x) - 215, Double(place.y) - 281.5)
        let (across, down) = (x * cos(turn) - y * sin(turn), x * sin(turn) + y * cos(turn))
        return MeshWXCoordinate(
          latitude: WeatherRadarMercator.latitude(WeatherRadarMercator.up(35) - down / flat.pointsPerDegree),
          longitude: -97 + across / flat.pointsPerDegree)
      }
      let places = WeatherRadarGround.spread(over: Self.size)
      let turned = WeatherRadarGround(
        spot: flat.spot, size: Self.size, points: places.points.map(ground), corners: places.corners.map(ground))
      #expect(turned.width == flat.width && turned.height == flat.height)
      #expect(WeatherRadarAim.size(for: turned) == WeatherRadarAim.size(for: flat))
      #expect(turned.points != flat.points)
    }
  }

  @Test
  func `Mercator goes up and back, and stops where the map ends`() {
    for latitude in [-85.0, -30, 0, 0.001, 49, 85] {
      #expect(abs(WeatherRadarMercator.latitude(WeatherRadarMercator.up(latitude)) - latitude) < 1e-9)
    }
    #expect(abs(WeatherRadarMercator.up(WeatherRadarMercator.end) - 180) < 1e-3)
    #expect(WeatherRadarMercator.up(89) == WeatherRadarMercator.up(WeatherRadarMercator.end))
  }

  // MARK: - Home

  /// The figures of the contract, in degrees of longitude across his phone.
  @Test
  func `the home views of four cities`() {
    let cities: [(Double, Double, Double)] = [
      (30.267, -97.743, 1.17), (29.76, -95.37, 1.13), (47.606, -122.332, 1.20), (40.713, -74.006, 1.28)
    ]
    for (latitude, longitude, width) in cities {
      let home = Self.home(MeshWXCoordinate(latitude: latitude, longitude: longitude))
      #expect(abs(home.width - width) < 0.01, "\(latitude): \(home.width)")
    }
  }

  @Test
  func `the home view of 500 places lies in the place's own patch with the place in the middle`() throws {
    var least = Double.infinity
    for place in Self.places(500, seed: 1) {
      let home = Self.home(place)
      let patch = WeatherRadarRectangle(try #require(WeatherRadarSquare.round(place, zoom: 0)))
      #expect(home.middle == place)
      #expect(patch.contains(home.box), "\(place)")
      #expect(WeatherRadarAim.size(for: home) == 0)
      least = min(least, home.width)
    }
    #expect(least > 0.74, "\(least)")
  }

  @Test
  func `a first tap at home leaves nothing gray, nor does a nudge of 15 points after it`() throws {
    let now = F.taken
    for place in Self.places(100, seed: 2) {
      let home = Self.home(place)
      let aim = WeatherRadarAim.make(ground: home, mosaic: .make(tiles: [], now: now), tiles: [], now: now)
      let patch = try #require(aim.tile)
      let mosaic = WeatherRadarMosaic.make(tiles: [WeatherRadarPageTests.held(patch)], now: now)
      for (right, down) in [(0.0, 0.0), (15, 0), (-15, 0), (0, 15), (0, -15), (15, 15), (-15, -15)] {
        let view = Self.panned(home, right: right, down: down)
        #expect(view.share { mosaic.picture(at: $0) == nil } == 0)
        #expect(patch.spanDegrees == 2 && WeatherRadarRectangle(patch).contains(view.box))
      }
    }
  }

  @Test
  func `the way home is there off the view and past three times the width, and not after a small pan`() {
    let home = Self.home()
    #expect(Self.isHome(home))
    #expect(Self.isHome(Self.panned(home, right: 60, down: -40)))
    #expect(Self.isHome(Self.panned(home, right: 210)))
    #expect(!Self.isHome(Self.panned(home, right: 220)))
    #expect(!Self.isHome(Self.panned(home, down: 300)))
    #expect(Self.isHome(Self.view(Self.austin.latitude, Self.austin.longitude, width: home.width * 2.99)))
    #expect(!Self.isHome(Self.view(Self.austin.latitude, Self.austin.longitude, width: home.width * 3.01)))
    // Closer in, with the place still on screen.
    #expect(Self.isHome(Self.view(Self.austin.latitude, Self.austin.longitude, width: 0.05)))
  }

  @Test
  func `home is a view also where no patch is, and at the antimeridian`() {
    for (latitude, longitude) in [(88.0, 0.0), (10, 180), (10, -180), (52.9, 179.99)] {
      let spot = WeatherRadarGround.Spot.home(
        for: MeshWXCoordinate(latitude: latitude, longitude: longitude), size: Self.size)
      #expect(spot.pointsPerDegree.isFinite && spot.pointsPerDegree > 0 && abs(spot.middle.longitude) <= 180)
    }
    #expect(WeatherRadarGround.Spot.home(for: Self.austin, size: .zero).pointsPerDegree.isFinite)
  }

  // MARK: - VoiceOver's moves

  @Test
  func `moves are half a view and stop at 85 degrees`() throws {
    let view = Self.view(30, -98, width: 2)
    let half = Double(Self.size.height) / view.pointsPerDegree / 2
    let north = try #require(view.moved(.north)), south = try #require(view.moved(.south))
    #expect(abs(WeatherRadarMercator.up(north.middle.latitude) - WeatherRadarMercator.up(30) - half) < 1e-9)
    #expect(abs(WeatherRadarMercator.up(30) - WeatherRadarMercator.up(south.middle.latitude) - half) < 1e-9)
    #expect(view.moved(.east)?.middle == MeshWXCoordinate(latitude: 30, longitude: -97))
    #expect(view.moved(.west)?.middle == MeshWXCoordinate(latitude: 30, longitude: -99))
    #expect(north.pointsPerDegree == view.pointsPerDegree && north.middle.longitude == -98)
    #expect(Self.view(84.9, 0, width: 4).moved(.north) == nil && Self.view(84.9, 0, width: 4).moved(.south) != nil)
    #expect(Self.view(-84.9, 0, width: 4).moved(.south) == nil)
    // Across 180.
    #expect(Self.view(10, 179.5, width: 2).moved(.east)?.middle.longitude == -179.5)
  }

  @Test
  func `sizes stop at 60 and 0,05 degrees`() throws {
    let view = Self.view(30, -98, width: 2)
    #expect(try abs(#require(view.zoomed(by: 2)).pointsPerDegree - 430) < 1e-9)
    #expect(view.zoomed(by: 0.5)?.middle == view.middle)
    #expect(Self.view(30, -98, width: 30).zoomed(by: 0.5) != nil && Self.view(30, -98, width: 31).zoomed(by: 0.5) == nil)
    #expect(Self.view(30, -98, width: 0.11).zoomed(by: 2) != nil && Self.view(30, -98, width: 0.09).zoomed(by: 2) == nil)
    // Beyond a limit the way back is open.
    #expect(Self.view(30, -98, width: 90).zoomed(by: 2) != nil && Self.view(30, -98, width: 0.01).zoomed(by: 0.5) != nil)
  }
}

/// The same numbers on every run (SplitMix64).
struct SeededRandom: RandomNumberGenerator {
  private var state: UInt64

  init(seed: UInt64) { state = seed }

  mutating func next() -> UInt64 {
    state &+= 0x9E37_79B9_7F4A_7C15
    var mixed = state
    mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
    mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
    return mixed ^ (mixed >> 31)
  }
}
