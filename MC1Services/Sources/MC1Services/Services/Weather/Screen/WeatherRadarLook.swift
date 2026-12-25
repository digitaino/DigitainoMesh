import Foundation
import MeshWX

/// Which way the person zoomed the map.
public enum WeatherRadarZoom: Sendable, Hashable { case zoomIn, zoomOut }

/// What the Map's radar page is about: the square, and the point it was chosen for
/// (docs/MESHWX_UI.md §18.2).
///
/// The square follows the middle of the map once the person has moved it. Until then it is one of the
/// place's own.
public struct WeatherRadarLook: Sendable, Hashable {
  public enum Direction: Sendable, CaseIterable { case north, south, east, west }

  public var square: MeshWXRadarTile
  /// The ground looked at: the place at home, else the middle of the map.
  public var point: MeshWXCoordinate
  /// Where the middle of the map was when `spot` was worked out: the square's own middle after the app
  /// framed it.
  public var seenFrom: MeshWXCoordinate
  /// The square is the place's own and follows it.
  public var isHome: Bool
  /// The town the ground is called by; nil when none names it.
  public var spot: WeatherRadarSpot?
  /// No US place of any size is in the square.
  public var isFarOut: Bool
  /// The widest square, small in the room.
  public var isSmall: Bool

  public init(
    square: MeshWXRadarTile, point: MeshWXCoordinate, seenFrom: MeshWXCoordinate, isHome: Bool,
    spot: WeatherRadarSpot? = nil, isFarOut: Bool = false, isSmall: Bool = false
  ) {
    self.square = square
    self.point = point
    self.seenFrom = seenFrom
    self.isHome = isHome
    self.spot = spot
    self.isFarOut = isFarOut
    self.isSmall = isSmall
  }

  /// How far the middle of the map may be from the square's, in spans on either axis, before another
  /// square is chosen. Over half a step, so that a pan back and forth over a line of the lattice changes
  /// nothing.
  public static let slack = 0.35
  /// How far the middle may move, in spans on either axis, before the ground is named again.
  public static let nameSlack = 0.1

  // MARK: - Home

  /// The place's own square of the size with the best picture held, else the closest.
  public static func home(
    place: WeatherPlace, tiles: [WeatherStoredRadarTile], now: Date, places: [MeshWXPlace]
  ) -> WeatherRadarLook {
    let square = WeatherRadarSquare.opening(place: place, tiles: tiles, now: now)
    return home(square, place: place, places: places)
  }

  private static func home(
    _ square: MeshWXRadarTile, place: WeatherPlace, places: [MeshWXPlace]
  ) -> WeatherRadarLook {
    WeatherRadarLook(
      square: square, point: place.coordinate, seenFrom: WeatherRadarSquare.middle(square), isHome: true,
      spot: .at(place.coordinate, zoom: square.zoom, place: place, places: places),
      isFarOut: WeatherRadarSpot.isFarOut(square, places: places)
    )
  }

  /// The look after the place moved: unchanged away from home. At home the square stays while the place
  /// is near enough to its middle, and then takes the ground the place is on, at the same size.
  ///
  /// Reads the places only when the square changes.
  public func kept(place: WeatherPlace, places: [MeshWXPlace]) -> WeatherRadarLook {
    guard isHome else { return self }
    if !Self.isWithin(Self.slack, of: square, from: WeatherRadarSquare.middle(square), to: place.coordinate) {
      let own = WeatherRadarSquare.own(place, zoom: square.zoom)
      if own != square { return Self.home(own, place: place, places: places) }
    }
    var look = self
    look.point = place.coordinate
    look.spot = WeatherRadarSpot(place) ?? spot
    return look
  }

  // MARK: - The person's map

  /// The look once the person's gesture has come to rest.
  ///
  /// - Parameter zoom: nil for a pan, which never changes the size.
  public func following(
    _ room: WeatherRadarRoom, zoom: WeatherRadarZoom?, place: WeatherPlace, tiles: [WeatherStoredRadarTile],
    now: Date, places: [MeshWXPlace]
  ) -> WeatherRadarLook {
    var look = self
    look.isHome = false
    guard let middle = Self.ground(room.middle) else { return look }
    let size = zoom.map {
      WeatherRadarFit.size(current: square.zoom, room: room, isZoomIn: $0 == .zoomIn)
    } ?? square.zoom
    let stays = size == square.zoom
      && Self.isWithin(Self.slack, of: square, from: WeatherRadarSquare.middle(square), to: middle)
    if !stays { look.square = Self.chosen(round: middle, zoom: size, tiles: tiles, now: now) ?? square }
    look.isSmall = Self.isSmall(look.square, in: room)
    if look.square == square, Self.isWithin(Self.nameSlack, of: square, from: seenFrom, to: middle) { return look }
    look.point = middle
    look.seenFrom = middle
    look.spot = .at(middle, zoom: look.square.zoom, place: place, places: places)
    if look.square != square { look.isFarOut = WeatherRadarSpot.isFarOut(look.square, places: places) }
    return look
  }

  /// The look for a map that is already on some ground: the closest square, stepped out until it is not
  /// too small in the room. Nil when the map is on ground no square can be asked for.
  public static func looking(
    at room: WeatherRadarRoom, place: WeatherPlace, tiles: [WeatherStoredRadarTile], now: Date,
    places: [MeshWXPlace]
  ) -> WeatherRadarLook? {
    guard let middle = ground(room.middle),
          WeatherRadarFit.fill(zoom: WeatherRadarSquare.closest, room: room) != nil else { return nil }
    let size = WeatherRadarFit.size(current: WeatherRadarSquare.closest, room: room, isZoomIn: false)
    guard let square = chosen(round: middle, zoom: size, tiles: tiles, now: now) else { return nil }
    return WeatherRadarLook(
      square: square, point: middle, seenFrom: middle, isHome: false,
      spot: .at(middle, zoom: size, place: place, places: places),
      isFarOut: WeatherRadarSpot.isFarOut(square, places: places), isSmall: isSmall(square, in: room)
    )
  }

  /// The same look once the app has framed its square: the names it has stay until the map moves away
  /// from the square's middle, and the square is not small in the room.
  public var framed: WeatherRadarLook {
    var look = self
    look.seenFrom = WeatherRadarSquare.middle(square)
    look.isSmall = false
    return look
  }

  // MARK: - VoiceOver

  /// The look one step, half the square, away at the same size. Nil when there is no square there.
  public func moved(
    _ direction: Direction, place: WeatherPlace, places: [MeshWXPlace]
  ) -> WeatherRadarLook? {
    moved(direction).map { framed(on: $0.square, point: $0.point, place: place, places: places) }
  }

  /// The look at the next size, `step` 1 out or -1 in, on the same ground. Nil past the widest and the
  /// closest.
  public func resized(by step: Int, place: WeatherPlace, places: [MeshWXPlace]) -> WeatherRadarLook? {
    resized(by: step).map { framed(on: $0, point: point, place: place, places: places) }
  }

  /// Whether ``moved(_:place:places:)`` has a square. Reads no places.
  public func canMove(_ direction: Direction) -> Bool { moved(direction) != nil }

  /// Whether ``resized(by:place:places:)`` has a square. Reads no places.
  public func canResize(by step: Int) -> Bool { resized(by: step) != nil }

  private func moved(_ direction: Direction) -> (square: MeshWXRadarTile, point: MeshWXCoordinate)? {
    let step = square.spanDegrees / 2
    let (north, east): (Double, Double) = switch direction {
    case .north: (step, 0)
    case .south: (-step, 0)
    case .east: (0, step)
    case .west: (0, -step)
    }
    let next = MeshWXRadarTile(south: square.south + north, west: square.west + east, zoom: square.zoom)
    let ground = Self.ground(MeshWXCoordinate(latitude: point.latitude + north, longitude: point.longitude + east))
    guard let ground, Self.isInRange(next) else { return nil }
    return (next, ground)
  }

  private func resized(by step: Int) -> MeshWXRadarTile? {
    let size = square.zoom + step
    guard (WeatherRadarSquare.closest...WeatherRadarSquare.widest).contains(size) else { return nil }
    return Self.square(round: point, zoom: size)
  }

  private func framed(
    on square: MeshWXRadarTile, point: MeshWXCoordinate, place: WeatherPlace, places: [MeshWXPlace]
  ) -> WeatherRadarLook {
    WeatherRadarLook(
      square: square, point: point, seenFrom: WeatherRadarSquare.middle(square), isHome: false,
      spot: .at(point, zoom: square.zoom, place: place, places: places),
      isFarOut: WeatherRadarSpot.isFarOut(square, places: places)
    )
  }

  // MARK: - The lattice and the range

  /// The lattice's own square round a point, brought inside the range that can be asked for: longitudes
  /// from -180 to 180. Nil for a point that is no ground (``ground(_:)``) and for a square past a pole.
  static func square(round point: MeshWXCoordinate, zoom: Int) -> MeshWXRadarTile? {
    guard let point = ground(point) else { return nil }
    var square = MeshWXRadarTile.containing(latitude: point.latitude, longitude: point.longitude, zoom: zoom)
    // Both limits are on the lattice at every size.
    square.west = min(max(square.west, -180), 180 - square.spanDegrees)
    return isInRange(square) ? square : nil
  }

  /// A point with its longitude from -180 up to, not including, 180. Nil when it is not finite or is
  /// beyond 85 degrees north or south, where the map ends.
  private static func ground(_ point: MeshWXCoordinate) -> MeshWXCoordinate? {
    guard point.latitude.isFinite, point.longitude.isFinite, abs(point.latitude) <= 85 else { return nil }
    let turns = ((point.longitude + 180) / 360).rounded(.down)
    let longitude = point.longitude - turns * 360
    return MeshWXCoordinate(latitude: point.latitude, longitude: longitude < 180 ? longitude : -180)
  }

  private static func isInRange(_ square: MeshWXRadarTile) -> Bool {
    square.west >= -180 && square.east <= 180 && square.south >= -90 && square.north <= 90
  }

  /// Whether two points are within a part of the square's span of each other on both axes, longitudes
  /// the short way round.
  private static func isWithin(
    _ part: Double, of square: MeshWXRadarTile, from: MeshWXCoordinate, to: MeshWXCoordinate
  ) -> Bool {
    let limit = part * square.spanDegrees + 1e-9
    let across = to.longitude - from.longitude
    return abs(to.latitude - from.latitude) <= limit
      && abs(across - (across / 360).rounded() * 360) <= limit
  }

  /// The square for ground the look has none for yet: of those the point is near enough to the middle of,
  /// the one with the newest recent picture, so that coming back to ground with radar shows that radar
  /// from whichever side; else the lattice's own.
  private static func chosen(
    round middle: MeshWXCoordinate, zoom: Int, tiles: [WeatherStoredRadarTile], now: Date
  ) -> MeshWXRadarTile? {
    guard let own = square(round: middle, zoom: zoom) else { return nil }
    let step = own.spanDegrees / 2
    var best: (square: MeshWXRadarTile, taken: UInt32, distance: Double)?
    for north in [0, -step, step] {
      for east in [0, -step, step] {
        let square = MeshWXRadarTile(south: own.south + north, west: own.west + east, zoom: own.zoom)
        let center = WeatherRadarSquare.middle(square)
        guard square == own || isInRange(square) && isWithin(slack, of: square, from: center, to: middle),
              let held = WeatherRadarPick.held(square, tiles: tiles, now: now),
              !WeatherRadarAge.make(takenMinutes: held.takenMinutes, now: now).isOld else { continue }
        let taken = held.takenMinutes / WeatherRadarPick.takenBucketMinutes
        let distance = WeatherGeo.kilometres(middle, center)
        if let best, best.taken > taken || best.taken == taken && best.distance <= distance { continue }
        best = (square, taken, distance)
      }
    }
    return best?.square ?? own
  }

  private static func isSmall(_ square: MeshWXRadarTile, in room: WeatherRadarRoom) -> Bool {
    guard square.zoom >= WeatherRadarSquare.widest,
          let fill = WeatherRadarFit.fill(zoom: square.zoom, room: room) else { return false }
    return fill < WeatherRadarFit.stepOut
  }
}
