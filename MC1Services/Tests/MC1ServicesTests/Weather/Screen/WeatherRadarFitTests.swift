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
  static let half = sizes[0]
  static let austin = F.place()
  static let places = [
    austin,
    F.place(MeshWXCoordinate(latitude: 61.22, longitude: -149.90), label: "Anchorage, AK"),
    F.place(MeshWXCoordinate(latitude: 71.29, longitude: -156.79), label: "Utqiagvik, AK")
  ]

  static func room(
    _ size: (width: Double, height: Double), _ pointsPerDegree: Double, at middle: MeshWXCoordinate
  ) -> WeatherRadarRoom {
    WeatherRadarRoom(width: size.width, height: size.height, pointsPerDegree: pointsPerDegree, middle: middle)
  }

  /// The scale at which the place's square of one size takes this much of the room.
  static func scale(
    _ fill: Double, zoom: Int, place: WeatherPlace, size: (width: Double, height: Double)
  ) throws -> Double {
    let one = try #require(WeatherRadarFit.fill(zoom: zoom, place: place, room: room(size, 1, at: place.coordinate)))
    return fill / one
  }

  /// The size after a zoom that ended with the square of `current` taking `fill` of the room, centered on
  /// the place.
  static func size(
    from current: Int, fill: Double, isZoomIn: Bool, place: WeatherPlace, size: (width: Double, height: Double)
  ) throws -> Int {
    let scale = try scale(fill, zoom: current, place: place, size: size)
    return WeatherRadarFit.size(
      current: current, place: place, room: room(size, scale, at: place.coordinate), isZoomIn: isZoomIn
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
          size, try Self.scale(step.fill, zoom: step.from, place: place, size: size), at: place.coordinate
        )
        for isZoomIn in [false, true] {
          #expect(WeatherRadarFit.size(current: step.to, place: place, room: room, isZoomIn: isZoomIn) == step.to)
        }
      }
    }
  }

  /// Else a size could be too small and the next too big at one scale.
  @Test
  func `neighboring sizes are closer than the two limits, wherever the place is`() throws {
    for size in Self.sizes {
      for latitude in stride(from: -15.0, through: 76, by: 0.25) {
        let place = F.place(MeshWXCoordinate(latitude: latitude, longitude: -97.7), label: "")
        let room = Self.room(size, 100, at: place.coordinate)
        let fills = try (0...2).map { try #require(WeatherRadarFit.fill(zoom: $0, place: place, room: room)) }
        #expect(fills[1] / fills[0] < WeatherRadarFit.stepIn / WeatherRadarFit.stepOut, "\(latitude)")
        #expect(fills[2] / fills[1] < WeatherRadarFit.stepIn / WeatherRadarFit.stepOut, "\(latitude)")
      }
    }
  }

  @Test
  func `one zoom can cross two sizes`() throws {
    for (place, size) in Self.everywhere {
      let out = Self.room(size, try Self.scale(0.5, zoom: 1, place: place, size: size), at: place.coordinate)
      #expect(WeatherRadarFit.size(current: 0, place: place, room: out, isZoomIn: false) == 2)
      let inwards = Self.room(size, try Self.scale(1.7, zoom: 1, place: place, size: size), at: place.coordinate)
      #expect(WeatherRadarFit.size(current: 2, place: place, room: inwards, isZoomIn: true) == 0)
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

  // MARK: - Away from the place

  /// The size after a zoom in from the widest square at Austin, in the half room.
  private func fromWidest(_ pointsPerDegree: Double, _ latitude: Double, _ longitude: Double) -> Int {
    WeatherRadarFit.size(
      current: 2, place: Self.austin,
      room: Self.room(
        Self.half, pointsPerDegree, at: MeshWXCoordinate(latitude: latitude, longitude: longitude)
      ),
      isZoomIn: true
    )
  }

  @Test
  func `zooming in away from the place keeps the wide square until a third of a smaller one is in view`() {
    #expect(fromWidest(60, 34.5, -95) == 2)
    #expect(fromWidest(90, 34.5, -95) == 2)
    let austin = Self.austin.coordinate
    #expect(fromWidest(60, austin.latitude, austin.longitude) == 1)
    #expect(fromWidest(90, austin.latitude, austin.longitude) == 0)
    // The middle of the framed widest square, which is the corner of the middle one.
    #expect(fromWidest(60, 32, -96) == 1)
    #expect(fromWidest(105, 32, -96) == 1)
  }

  @Test
  func `zooming out does not ask where the map stands`() {
    let far = Self.room(Self.half, 50, at: MeshWXCoordinate(latitude: 45, longitude: -70))
    #expect(WeatherRadarFit.size(current: 0, place: Self.austin, room: far, isZoomIn: false) == 1)
  }

  @Test
  func `a map a whole turn away is the same map`() {
    for place in Self.places {
      for turn in [-360.0, 360, 720] {
        for offset in [0.0, 1.3] {
          var here = Self.room(Self.half, 60, at: place.coordinate)
          here.middle.longitude += offset
          var away = here
          away.middle.longitude += turn
          for zoom in 0...2 {
            let near = WeatherRadarFit.inView(zoom: zoom, place: place, room: here)
            #expect(abs(near - WeatherRadarFit.inView(zoom: zoom, place: place, room: away)) < 1e-9)
          }
          #expect(WeatherRadarFit.size(current: 2, place: place, room: here, isZoomIn: true)
            == WeatherRadarFit.size(current: 2, place: place, room: away, isZoomIn: true))
        }
      }
    }
  }

  @Test
  func `a room that cannot be measured keeps the size`() {
    let middle = Self.austin.coordinate
    for bad in [0, -1, Double.nan, .infinity] {
      let rooms = [
        WeatherRadarRoom(width: bad, height: 243, pointsPerDegree: 90, middle: middle),
        WeatherRadarRoom(width: 357, height: bad, pointsPerDegree: 90, middle: middle),
        WeatherRadarRoom(width: 357, height: 243, pointsPerDegree: bad, middle: middle)
      ]
      for room in rooms {
        #expect(WeatherRadarFit.fill(zoom: 1, place: Self.austin, room: room) == nil)
        #expect(WeatherRadarFit.inView(zoom: 1, place: Self.austin, room: room) == 0)
        for isZoomIn in [false, true] {
          #expect(WeatherRadarFit.size(current: 1, place: Self.austin, room: room, isZoomIn: isZoomIn) == 1)
        }
      }
    }
    for nowhere in [
      MeshWXCoordinate(latitude: .nan, longitude: -97), MeshWXCoordinate(latitude: 30, longitude: .infinity),
      MeshWXCoordinate(latitude: 86, longitude: -97)
    ] {
      #expect(fromWidest(90, nowhere.latitude, nowhere.longitude) == 2)
    }
  }
}
