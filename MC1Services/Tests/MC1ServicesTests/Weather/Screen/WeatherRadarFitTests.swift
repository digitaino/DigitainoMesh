import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The same random numbers on every run, so that a failing case can be found again.
struct WeatherRadarSeededRandom: RandomNumberGenerator {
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

/// Which size of the radar's square fits the map, and how large it is drawn (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar fit")
struct WeatherRadarFitTests {
  typealias F = WeatherRadarScreenTests

  /// Three phones upright, a phone on its side, and an iPad.
  static let sizes: [(width: Double, height: Double)] = [(357, 455), (357, 405), (339, 274), (388, 209), (938, 820)]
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

  /// The room in which the square of one size round a point takes this much.
  static func room(
    filled fill: Double, zoom: Int, at place: MeshWXCoordinate, _ size: (width: Double, height: Double)
  ) throws -> WeatherRadarRoom {
    let one = try #require(WeatherRadarFit.fill(zoom: zoom, room: room(size, 1, at: place)))
    return room(size, fill / one, at: place)
  }

  /// The room once the map has gone to a look's square: its middle on the middle, at the scale it is drawn at.
  static func settled(_ look: WeatherRadarLook, in room: WeatherRadarRoom) throws -> WeatherRadarRoom {
    let fit = try #require(WeatherRadarFit.scale(of: look.square, in: room))
    var settled = room
    settled.middle = WeatherRadarFit.middle(of: look.square)
    settled.pointsPerDegree = min(fit, look.farScale ?? fit)
    return settled
  }

  /// Every place in every room.
  private static let everywhere = places.flatMap { place in sizes.map { (place: place, size: $0) } }

  /// A look, and the room it was made in, after a gesture that left the map anywhere at any scale.
  private static func anywhere(_ random: inout WeatherRadarSeededRandom) -> (WeatherRadarLook, WeatherRadarRoom) {
    let middle = MeshWXCoordinate(
      latitude: Double.random(in: -70...72, using: &random), longitude: Double.random(in: -180..<180, using: &random))
    let room = WeatherRadarRoom(
      width: Double.random(in: 300...1000, using: &random), height: Double.random(in: 160...800, using: &random),
      // From a map of half the world to one of a few streets.
      pointsPerDegree: exp(Double.random(in: log(2.0)...log(5000), using: &random)), middle: middle)
    let start = WeatherRadarLook(
      square: .containing(latitude: 30, longitude: -98, zoom: Int.random(in: 0...2, using: &random)),
      point: F.austin, isHome: false)
    let held = (0...2).map {
      WeatherRadarPageTests.held(.containing(
        latitude: middle.latitude + 0.6, longitude: middle.longitude - 0.6, zoom: $0))
    }
    let look = start.following(
      room, from: nil, isZoom: Int.random(in: 0..<4, using: &random) > 0, place: F.place(),
      tiles: Bool.random(using: &random) ? held : [], now: WeatherRadarPageTests.now, places: [])
    return (look, room)
  }

  // MARK: - The frame

  @Test
  func `the framed square is whole in every room`() throws {
    var random = WeatherRadarSeededRandom(seed: 20_261_225)
    var sizes: [Int: Int] = [:]
    var far = 0
    for _ in 0..<5000 {
      let (look, room) = Self.anywhere(&random)
      let frame = try #require(WeatherRadarFit.frame(
        of: look.square, width: room.width, height: room.height, farScale: look.farScale))
      #expect(frame.width > 0 && frame.width <= room.width + 1e-6)
      #expect(frame.height > 0 && frame.height <= room.height + 1e-6)
      if !look.isFar {
        #expect(abs(frame.width - room.width) < 1e-6 || abs(frame.height - room.height) < 1e-6)
      }
      // The ground under the frame's edges is the square's, to within 2 points.
      let settled = try Self.settled(look, in: room)
      func up(_ latitude: Double) -> Double {
        (WeatherRadarFit.mercator(latitude) - WeatherRadarFit.mercator(settled.middle.latitude))
          * settled.pointsPerDegree
      }
      #expect(abs(up(look.square.north) - frame.height / 2) < 2 && abs(up(look.square.south) + frame.height / 2) < 2)
      let east = (look.square.east - settled.middle.longitude) * settled.pointsPerDegree
      #expect(abs(east - frame.width / 2) < 2)
      sizes[look.square.zoom, default: 0] += 1
      far += look.isFar ? 1 : 0
    }
    #expect((0...2).allSatisfy { sizes[$0, default: 0] > 300 } && far > 300)
  }

  @Test
  func `a second rest on the framed square changes nothing`() throws {
    var random = WeatherRadarSeededRandom(seed: 74)
    for index in 0..<5000 {
      let (look, room) = Self.anywhere(&random)
      let settled = try Self.settled(look, in: room)
      for isZoom in [false, true] {
        for start in [nil, settled.middle] {
          let again = look.following(
            settled, from: start, isZoom: isZoom, place: F.place(), tiles: [], now: WeatherRadarPageTests.now,
            places: [])
          #expect(again.square == look.square, "\(index)")
          // A pan on a map kept far out, up where the square fills the room, still keeps its scale.
          if !isZoom { #expect(again.farScale == look.farScale, "\(index)") }
          let (one, two) = (try Self.settled(again, in: settled), settled)
          #expect(abs(one.pointsPerDegree / two.pointsPerDegree - 1) < 1e-9, "\(index)")
        }
      }
    }
  }

  @Test
  func `under 60 points there is no frame`() {
    let square = WeatherRadarPageTests.closest
    func frame(_ width: Double, _ height: Double) -> (width: Double, height: Double)? {
      WeatherRadarFit.frame(of: square, width: width, height: height, farScale: nil)
    }
    #expect(frame(59, 400) == nil && frame(400, 59) == nil && frame(.nan, 400) == nil)
    #expect(frame(60, 400) != nil && frame(400, 60) != nil)
  }

  // MARK: - The size

  @Test
  func `zoomed in past the smallest square the scale goes back to its fit`() throws {
    for (place, size) in Self.everywhere {
      for fill in [2.0, 5, 50] {
        let room = try Self.room(filled: fill, zoom: 0, at: place, size)
        #expect(WeatherRadarFit.size(in: room) == 0)
        let look = WeatherRadarLook(square: .containing(
          latitude: place.latitude, longitude: place.longitude, zoom: 0), point: place, isHome: false)
          .following(room, from: place, isZoom: true, place: F.place(), tiles: [], now: F.taken, places: [])
        #expect(look.square.zoom == 0 && !look.isFar)
        let settled = try Self.settled(look, in: room)
        #expect(abs(try #require(WeatherRadarFit.fill(zoom: 0, room: settled)) - 1) < 1e-9)
      }
      #expect(try !WeatherRadarFit.isPastSmallest(Self.room(filled: 1.1, zoom: 0, at: place, size)))
      #expect(try WeatherRadarFit.isPastSmallest(Self.room(filled: 1.3, zoom: 0, at: place, size)))
    }
  }

  @Test
  func `the size changes at a ratio of about 1,41, both ways`() throws {
    for (place, size) in Self.everywhere {
      func fitting(_ fill: Double, _ zoom: Int) throws -> Int? {
        WeatherRadarFit.size(in: try Self.room(filled: fill, zoom: zoom, at: place, size))
      }
      // Far north the squares of two sizes do not stand on quite the same ground, so the ratio varies a little.
      for zoom in 0...1 {
        #expect(try fitting(1 / 1.3, zoom) == zoom)
        #expect(try fitting(1 / 1.55, zoom) == zoom + 1)
      }
      for zoom in 1...2 {
        #expect(try fitting(1.3, zoom) == zoom)
        #expect(try fitting(1.55, zoom) == zoom - 1)
      }
      for zoom in 0...2 { #expect(try fitting(1, zoom) == zoom) }
    }
  }

  @Test
  func `one zoom can cross two sizes`() throws {
    for (place, size) in Self.everywhere {
      #expect(WeatherRadarFit.size(in: try Self.room(filled: 0.2, zoom: 0, at: place, size)) == 2)
      #expect(WeatherRadarFit.size(in: try Self.room(filled: 5, zoom: 2, at: place, size)) == 0)
    }
  }

  @Test
  func `far out the scale is kept under two thirds`() throws {
    for size in Self.sizes {
      // The middle of a square, so that the square chosen is the one measured.
      let square = WeatherRadarPageTests.widest
      let middle = WeatherRadarFit.middle(of: square)
      func look(_ fill: Double) throws -> (WeatherRadarLook, WeatherRadarRoom) {
        let room = try Self.room(filled: fill, zoom: 2, at: middle, size)
        let look = WeatherRadarLook(square: square, point: middle, isHome: false)
        return (look.following(
          room, from: middle, isZoom: true, place: F.place(), tiles: [], now: F.taken, places: []), room)
      }
      let (far, room) = try look(0.66)
      #expect(far.square == square && far.farScale == room.pointsPerDegree)
      let frame = try #require(WeatherRadarFit.frame(
        of: square, width: size.width, height: size.height, farScale: far.farScale))
      #expect(abs(max(frame.width / size.width, frame.height / size.height) - 0.66) < 1e-9)
      let (near, _) = try look(0.68)
      #expect(near.square == square && !near.isFar)
    }
  }

  // MARK: - Where the map stands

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
        #expect(WeatherRadarFit.size(in: here) == WeatherRadarFit.size(in: away))
      }
    }
  }

  @Test
  func `a room that cannot be measured gives no size`() {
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
      #expect(WeatherRadarFit.size(in: room) == nil)
      #expect(!WeatherRadarFit.isPastSmallest(room))
    }
  }
}
