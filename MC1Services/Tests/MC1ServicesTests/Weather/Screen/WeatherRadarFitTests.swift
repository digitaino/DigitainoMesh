import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// Which size of the radar's square fits the map after the person zoomed it (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar fit")
struct WeatherRadarFitTests {
  typealias F = WeatherRadarScreenTests

  /// A phone with the panel at half and folded, a phone on its side, and an iPad.
  static let sizes: [(width: Double, height: Double)] = [(357, 243), (357, 487), (388, 209), (938, 820)]
  /// Austin, Anchorage and Utqiagvik.
  static let places = [
    F.austin, MeshWXCoordinate(latitude: 61.22, longitude: -149.90),
    MeshWXCoordinate(latitude: 71.29, longitude: -156.79)
  ]

  static func room(
    _ size: (width: Double, height: Double), _ pointsPerDegree: Double, at middle: MeshWXCoordinate
  ) -> WeatherRadarRoom {
    WeatherRadarRoom(width: size.width, height: size.height, pointsPerDegree: pointsPerDegree, middle: middle)
  }

  /// The scale at which the square of one size takes this much of the room.
  static func scale(
    _ fill: Double, zoom: Int, place: MeshWXCoordinate, size: (width: Double, height: Double)
  ) throws -> Double {
    let one = try #require(WeatherRadarFit.fill(zoom: zoom, room: room(size, 1, at: place)))
    return fill / one
  }

  /// The size after a zoom that ended with the square of `current` taking `fill` of the room, centered on
  /// a point.
  static func size(
    from current: Int, fill: Double, isZoomIn: Bool, place: MeshWXCoordinate, size: (width: Double, height: Double)
  ) throws -> Int {
    let scale = try scale(fill, zoom: current, place: place, size: size)
    return WeatherRadarFit.size(
      current: current, room: room(size, scale, at: place), isZoomIn: isZoomIn
    )
  }

  /// Every place in every room.
  private static let everywhere = places.flatMap { place in sizes.map { (place: place, size: $0) } }

  @Test
  func `a framed square keeps its size, zooming in or out`() throws {
    for (place, size) in Self.everywhere {
      for zoom in 0...3 {
        for isZoomIn in [false, true] {
          #expect(try Self.size(from: zoom, fill: 1, isZoomIn: isZoomIn, place: place, size: size) == zoom)
        }
      }
    }
  }

  @Test
  func `it steps out under 0,6 of the room and in over 1,6`() throws {
    for (place, size) in Self.everywhere {
      for zoom in 0...1 {
        #expect(try Self.size(from: zoom, fill: 0.601, isZoomIn: false, place: place, size: size) == zoom)
        #expect(try Self.size(from: zoom, fill: 0.599, isZoomIn: false, place: place, size: size) == zoom + 1)
      }
      for zoom in 1...2 {
        #expect(try Self.size(from: zoom, fill: 1.599, isZoomIn: true, place: place, size: size) == zoom)
        #expect(try Self.size(from: zoom, fill: 1.601, isZoomIn: true, place: place, size: size) == zoom - 1)
      }
    }
  }

  @Test
  func `just past a step the new size stays, whichever way the next zoom goes`() throws {
    for (place, size) in Self.everywhere {
      let steps: [(from: Int, to: Int, fill: Double)] = [(0, 1, 0.599), (1, 2, 0.599), (2, 1, 1.601), (1, 0, 1.601)]
      for step in steps {
        let room = Self.room(
          size, try Self.scale(step.fill, zoom: step.from, place: place, size: size), at: place
        )
        for isZoomIn in [false, true] {
          #expect(WeatherRadarFit.size(current: step.to, room: room, isZoomIn: isZoomIn) == step.to)
        }
      }
    }
  }

  /// Else a size could be too small and the next too big at one scale.
  @Test
  func `neighboring sizes are closer than the two limits, wherever the map is`() throws {
    for size in Self.sizes {
      for latitude in stride(from: -15.0, through: 76, by: 0.25) {
        let place = MeshWXCoordinate(latitude: latitude, longitude: -97.7)
        let room = Self.room(size, 100, at: place)
        let fills = try (0...2).map { try #require(WeatherRadarFit.fill(zoom: $0, room: room)) }
        #expect(fills[1] / fills[0] < WeatherRadarFit.stepIn / WeatherRadarFit.stepOut, "\(latitude)")
        #expect(fills[2] / fills[1] < WeatherRadarFit.stepIn / WeatherRadarFit.stepOut, "\(latitude)")
      }
    }
  }

  @Test
  func `one zoom can cross two sizes`() throws {
    for (place, size) in Self.everywhere {
      let out = Self.room(size, try Self.scale(0.5, zoom: 1, place: place, size: size), at: place)
      #expect(WeatherRadarFit.size(current: 0, room: out, isZoomIn: false) == 2)
      let inwards = Self.room(size, try Self.scale(1.7, zoom: 1, place: place, size: size), at: place)
      #expect(WeatherRadarFit.size(current: 2, room: inwards, isZoomIn: true) == 0)
    }
  }

  @Test
  func `there is nothing beyond the widest or inside the closest, and zoom 3 only steps in`() throws {
    for (place, size) in Self.everywhere {
      #expect(try Self.size(from: 2, fill: 0.01, isZoomIn: false, place: place, size: size) == 2)
      #expect(try Self.size(from: 0, fill: 100, isZoomIn: true, place: place, size: size) == 0)
      #expect(try Self.size(from: 3, fill: 0.01, isZoomIn: false, place: place, size: size) == 3)
      #expect(try Self.size(from: 3, fill: 1.599, isZoomIn: true, place: place, size: size) == 3)
      #expect(try Self.size(from: 3, fill: 1.601, isZoomIn: true, place: place, size: size) == 2)
    }
  }

  @Test
  func `zooming in never steps out and zooming out never steps in`() throws {
    for (place, size) in Self.everywhere {
      for zoom in 0...3 {
        for fill in [0.01, 0.3, 0.59, 1, 1.61, 4, 100] {
          #expect(try Self.size(from: zoom, fill: fill, isZoomIn: true, place: place, size: size) <= zoom)
          #expect(try Self.size(from: zoom, fill: fill, isZoomIn: false, place: place, size: size) >= zoom)
        }
      }
    }
  }

  // MARK: - Where the map stands

  @Test
  func `a zoom in steps in wherever the map is`() {
    for middle in [F.austin, MeshWXCoordinate(latitude: 34.5, longitude: -95), MeshWXCoordinate(latitude: 45, longitude: 7)] {
      let room = Self.room(Self.sizes[0], 200, at: middle)
      #expect(WeatherRadarFit.size(current: 2, room: room, isZoomIn: true) == 0)
      #expect(WeatherRadarFit.size(current: 0, room: Self.room(Self.sizes[0], 5, at: middle), isZoomIn: false) == 2)
    }
  }

  @Test
  func `a map a whole turn away is the same map`() throws {
    for place in Self.places {
      for turn in [-360.0, 360, 720] {
        let here = Self.room(Self.sizes[0], 60, at: place)
        var away = here
        away.middle.longitude += turn
        for zoom in 0...2 {
          let near = try #require(WeatherRadarFit.fill(zoom: zoom, room: here))
          let far = try #require(WeatherRadarFit.fill(zoom: zoom, room: away))
          #expect(abs(near - far) < 1e-9)
        }
        #expect(WeatherRadarFit.size(current: 2, room: here, isZoomIn: true)
          == WeatherRadarFit.size(current: 2, room: away, isZoomIn: true))
      }
    }
  }

  @Test
  func `a room that cannot be measured keeps the size`() {
    var rooms = [0, -1, Double.nan, .infinity].flatMap { bad in
      [
        WeatherRadarRoom(width: bad, height: 243, pointsPerDegree: 90, middle: F.austin),
        WeatherRadarRoom(width: 357, height: bad, pointsPerDegree: 90, middle: F.austin),
        WeatherRadarRoom(width: 357, height: 243, pointsPerDegree: bad, middle: F.austin)
      ]
    }
    rooms += [
      MeshWXCoordinate(latitude: .nan, longitude: -97), MeshWXCoordinate(latitude: 30, longitude: .infinity),
      MeshWXCoordinate(latitude: 86, longitude: -97)
    ].map { Self.room(Self.sizes[0], 90, at: $0) }
    for room in rooms {
      #expect(WeatherRadarFit.fill(zoom: 1, room: room) == nil)
      for isZoomIn in [false, true] {
        #expect(WeatherRadarFit.size(current: 1, room: room, isZoomIn: isZoomIn) == 1)
      }
    }
  }
}
