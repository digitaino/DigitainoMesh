import Foundation
import MeshWX

/// What the Map's radar page is about: the square in the frame, and what it is called
/// (docs/MESHWX_UI.md §18.2).
///
/// Once the person's gesture has come to rest it is judged here which square that is, and the map then goes
/// there. It is home while the square is the place's own.
public struct WeatherRadarLook: Sendable, Hashable {
  public enum Direction: Sendable, CaseIterable { case north, south, east, west }

  public var square: MeshWXRadarTile
  /// The ground looked at: the place at home, else where the person left the middle of the map.
  public var point: MeshWXCoordinate
  /// The square is the place's own and follows it.
  public var isHome: Bool
  /// What the square is called by; nil when nothing names it.
  public var spot: WeatherRadarSpot?
  /// No US place of any size is in the square.
  public var isFarOut: Bool
  /// The scale the map keeps when it is zoomed far out, in points to one degree of longitude. Nil when the
  /// square fills the frame.
  public var farScale: Double?

  public init(
    square: MeshWXRadarTile, point: MeshWXCoordinate, isHome: Bool, spot: WeatherRadarSpot? = nil,
    isFarOut: Bool = false, farScale: Double? = nil
  ) {
    self.square = square
    self.point = point
    self.isHome = isHome
    self.spot = spot
    self.isFarOut = isFarOut
    self.farScale = farScale
  }

  /// The map is zoomed far out, and the frame is smaller than the room.
  public var isFar: Bool { farScale != nil }

  /// How far the place may be from the middle of its own square, in spans on either axis, before the square
  /// follows it. Over half a step, so that a place moving back and forth over a line of the lattice changes
  /// nothing.
  public static let homeSlack = 0.35
  /// How far from the middle of the map, in spans on either axis, the middle of a square with a recent
  /// picture may be to be taken in place of one without.
  public static let heldReach = 0.35
  /// How far a gesture has to move the map on an axis, in spans, to leave the square on that axis.
  public static let leastPan = 0.12
  /// A square's middle this close to where a gesture began, in spans, is where it began: a framed square is
  /// placed to within a point or two.
  private static let samePlace = 0.04
  /// With the widest square under this much of the room, a map with the place on it is one of the country
  /// and not of any part of it.
  private static let countryFill = 1.0 / 3

  // MARK: - Making a look

  /// Whether a square is the place's own.
  ///
  /// - Parameter stayed: the look was home and its square is the same: the place may have moved away from
  ///   the middle since.
  private static func isHome(_ square: MeshWXRadarTile, place: WeatherPlace, stayed: Bool) -> Bool {
    stayed || square == WeatherRadarSquare.own(place, zoom: square.zoom)
  }

  /// A look with its names, which reads the whole list of places.
  private static func make(
    _ square: MeshWXRadarTile, point: MeshWXCoordinate, stayed: Bool = false, farScale: Double? = nil,
    place: WeatherPlace, places: [MeshWXPlace]
  ) -> WeatherRadarLook {
    let isHome = isHome(square, place: place, stayed: stayed)
    return WeatherRadarLook(
      square: square, point: isHome ? place.coordinate : point, isHome: isHome,
      spot: .naming(square, place: isHome ? place : nil, places: places),
      isFarOut: WeatherRadarSpot.isFarOut(square, places: places), farScale: farScale
    )
  }

  // MARK: - Home

  /// The place's own square of the size with the best picture held, else the closest.
  public static func home(
    place: WeatherPlace, tiles: [WeatherStoredRadarTile], now: Date, places: [MeshWXPlace]
  ) -> WeatherRadarLook {
    let square = WeatherRadarSquare.opening(place: place, tiles: tiles, now: now)
    return make(square, point: place.coordinate, place: place, places: places)
  }

  /// The look after the place moved: unchanged away from home. At home the square stays while the place
  /// is near enough to its middle, and then takes the ground the place is on, at the same size.
  ///
  /// Reads the places only when the square changes.
  public func kept(place: WeatherPlace, places: [MeshWXPlace]) -> WeatherRadarLook {
    guard isHome else { return self }
    if !holds(place) {
      let own = WeatherRadarSquare.own(place, zoom: square.zoom)
      if own != square {
        return Self.make(own, point: place.coordinate, farScale: farScale, place: place, places: places)
      }
    }
    var look = self
    look.point = place.coordinate
    look.spot = WeatherRadarSpot(place) ?? spot
    return look
  }

  /// The look for the place of the page in front, which may not be the one it was made on: whether it is
  /// home there, and what it is called.
  public func named(for place: WeatherPlace, places: [MeshWXPlace]) -> WeatherRadarLook {
    Self.make(
      square, point: point, stayed: isHome && holds(place), farScale: farScale, place: place, places: places
    )
  }

  /// The place is near enough to the middle for its own square to stay.
  private func holds(_ place: WeatherPlace) -> Bool {
    Self.isWithin(Self.homeSlack, of: square, from: WeatherRadarSquare.middle(square), to: place.coordinate)
  }

  // MARK: - The person's map

  /// The look once the person's gesture has come to rest. The map then goes to its square.
  ///
  /// The names are worked out only when the square changes, or whether it is home.
  ///
  /// - Parameters:
  ///   - start: the middle of the map where the gesture began, its drift included. Nil is a gesture from the
  ///     square framed.
  ///   - isZoom: false for a pan, which never changes the size, and neither enters nor leaves a map that is
  ///     far out.
  public func following(
    _ room: WeatherRadarRoom, from start: MeshWXCoordinate?, isZoom: Bool, place: WeatherPlace,
    tiles: [WeatherStoredRadarTile], now: Date, places: [MeshWXPlace]
  ) -> WeatherRadarLook {
    guard let middle = Self.ground(room.middle) else { return self }
    let size = isZoom ? WeatherRadarFit.size(in: room) ?? square.zoom : square.zoom
    let pan = size == square.zoom
      ? Pan(square: square, from: start.flatMap(Self.ground) ?? WeatherRadarFit.middle(of: square), to: middle)
      : nil
    let next = Self.chosen(round: middle, zoom: size, tiles: tiles, now: now, after: pan) ?? square
    let farScale = isZoom ? Self.farScale(of: next, in: room) : farScale
    let stayed = isHome && next == square
    guard next == square, Self.isHome(next, place: place, stayed: stayed) == isHome else {
      return Self.make(next, point: middle, stayed: stayed, farScale: farScale, place: place, places: places)
    }
    var look = self
    look.point = isHome ? place.coordinate : middle
    look.farScale = farScale
    return look
  }

  /// The look for a map that was moved by hand while the page was closed. Nil means home: for a map of the
  /// whole country with the place on it, and for ground no square can be asked for.
  ///
  /// - Parameters:
  ///   - room: the radar page's own resting room on that map, whatever the panel shows.
  ///   - seen: the middle of the part of the map the person sees.
  ///   - last: the look the page was left with on this visit. It stays when the map was only nudged.
  public static func looking(
    at room: WeatherRadarRoom, seen: MeshWXCoordinate, last: WeatherRadarLook?, place: WeatherPlace,
    tiles: [WeatherStoredRadarTile], now: Date, places: [MeshWXPlace]
  ) -> WeatherRadarLook? {
    if let last, let left = last.left(in: room) { return left }
    guard let seen = ground(seen) else { return nil }
    if let widest = WeatherRadarFit.fill(zoom: WeatherRadarSquare.widest, room: room), widest < countryFill,
       isOnMap(place.coordinate, in: room) {
      return nil
    }
    var ground = room
    ground.middle = seen
    guard let size = WeatherRadarFit.size(in: ground),
          let square = chosen(round: seen, zoom: size, tiles: tiles, now: now) else { return nil }
    return make(
      square, point: seen, stayed: last?.isHome == true && last?.square == square,
      farScale: farScale(of: square, in: ground), place: place, places: places
    )
  }

  /// The look as it was left, when the map in `room` still shows it: the same size, the middle hardly moved,
  /// and not zoomed out from the framed square to a map that is far out.
  private func left(in room: WeatherRadarRoom) -> WeatherRadarLook? {
    guard let middle = Self.ground(room.middle), WeatherRadarFit.size(in: room) == square.zoom else { return nil }
    let pan = Pan(square: square, from: WeatherRadarFit.middle(of: square), to: middle)
    let far = Self.farScale(of: square, in: room)
    guard pan.keepsRow, pan.keepsColumn, isFar || far == nil else { return nil }
    var look = self
    look.farScale = far
    return look
  }

  /// The same look framed: the square fills the room, however far out the map was.
  public var framed: WeatherRadarLook {
    var look = self
    look.farScale = nil
    return look
  }

  /// The room's own scale when the square is the widest and small in it, else nil.
  private static func farScale(of square: MeshWXRadarTile, in room: WeatherRadarRoom) -> Double? {
    guard square.zoom >= WeatherRadarSquare.widest, let fill = WeatherRadarFit.fill(of: square, in: room),
          fill < WeatherRadarFit.farOut else { return nil }
    return room.pointsPerDegree
  }

  private static func isOnMap(_ point: MeshWXCoordinate, in room: WeatherRadarRoom) -> Bool {
    let up = WeatherRadarFit.mercator(point.latitude) - WeatherRadarFit.mercator(room.middle.latitude)
    return abs(turn(from: room.middle.longitude, to: point.longitude)) * room.pointsPerDegree <= room.width / 2
      && abs(up) * room.pointsPerDegree <= room.height / 2
  }

  // MARK: - VoiceOver

  /// The look one step, half the square, away at the same size. Nil when there is no square there.
  public func moved(
    _ direction: Direction, place: WeatherPlace, places: [MeshWXPlace]
  ) -> WeatherRadarLook? {
    moved(direction).map { Self.make($0.square, point: $0.point, place: place, places: places) }
  }

  /// The look at the next size, `step` 1 out or -1 in, on the same ground. Nil past the widest and the
  /// closest.
  public func resized(by step: Int, place: WeatherPlace, places: [MeshWXPlace]) -> WeatherRadarLook? {
    resized(by: step).map { Self.make($0, point: point, place: place, places: places) }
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

  /// How far east one longitude is from another, the short way round.
  private static func turn(from: Double, to: Double) -> Double {
    let across = to - from
    return across - (across / 360).rounded() * 360
  }

  /// Whether two points are within a part of the square's span of each other on both axes, longitudes
  /// the short way round.
  private static func isWithin(
    _ part: Double, of square: MeshWXRadarTile, from: MeshWXCoordinate, to: MeshWXCoordinate
  ) -> Bool {
    let limit = part * square.spanDegrees + 1e-9
    return abs(to.latitude - from.latitude) <= limit
      && abs(turn(from: from.longitude, to: to.longitude)) <= limit
  }

  /// What a gesture that kept the size did to the square, judged on each axis by itself.
  private struct Pan {
    /// The square before it.
    let square: MeshWXRadarTile
    /// Where it left the middle of the map.
    let end: MeshWXCoordinate
    /// Degrees the middle moved.
    let north: Double
    let east: Double

    init(square: MeshWXRadarTile, from start: MeshWXCoordinate, to end: MeshWXCoordinate) {
      self.square = square
      self.end = end
      north = end.latitude - start.latitude
      east = turn(from: start.longitude, to: end.longitude)
    }

    /// Hardly moved north or south: the square keeps its row of the lattice.
    var keepsRow: Bool { isNudge(north) }
    /// Hardly moved east or west.
    var keepsColumn: Bool { isNudge(east) }

    private func isNudge(_ moved: Double) -> Bool { abs(moved) < leastPan * square.spanDegrees - 1e-9 }

    /// Whether a square may be taken after it: on an axis that hardly moved the same one, else one whose
    /// middle lies ahead of where the gesture began.
    func allows(_ next: MeshWXRadarTile) -> Bool {
      let middle = WeatherRadarFit.middle(of: next)
      return (keepsRow ? next.south == square.south : isAhead(middle.latitude - end.latitude, moved: north))
        && (keepsColumn
          ? next.west == square.west : isAhead(turn(from: end.longitude, to: middle.longitude), moved: east))
    }

    /// - Parameter beyond: how far the next middle is past the end of the gesture; negative short of it.
    private func isAhead(_ beyond: Double, moved: Double) -> Bool {
      (moved + beyond) * (moved < 0 ? -1 : 1) > samePlace * square.spanDegrees
    }
  }

  /// The square for the ground a gesture ended on: the nearest, unless it has no recent picture of its own
  /// and a neighbor near enough has.
  ///
  /// - Parameter pan: for a gesture that kept the size: only the squares it allows count. Nil after a change
  ///   of size and on opening.
  private static func chosen(
    round middle: MeshWXCoordinate, zoom: Int, tiles: [WeatherStoredRadarTile], now: Date, after pan: Pan? = nil
  ) -> MeshWXRadarTile? {
    guard let own = square(round: middle, zoom: zoom) else { return nil }
    let near = [0.0, -1, 1, -2, 2].map { $0 * own.spanDegrees / 2 }
    // A square kept on an axis can be farther from the middle than any of the near ones.
    let souths = pan.flatMap { $0.keepsRow ? [$0.square.south] : nil } ?? near.map { own.south + $0 }
    let wests = pan.flatMap { $0.keepsColumn ? [$0.square.west] : nil } ?? near.map { turn(from: 0, to: own.west + $0) }
    let candidates = souths.flatMap { south in
      wests.map { MeshWXRadarTile(south: south, west: $0 < 180 ? $0 : -180, zoom: zoom) }
    }.filter { isInRange($0) && pan?.allows($0) != false }

    func distance(_ square: MeshWXRadarTile) -> Double {
      let center = WeatherRadarFit.middle(of: square)
      let (north, east) = (center.latitude - middle.latitude, turn(from: middle.longitude, to: center.longitude))
      return north * north + east * east
    }
    func taken(_ square: MeshWXRadarTile) -> UInt32? {
      guard let held = WeatherRadarPick.held(square, tiles: tiles, now: now),
            !WeatherRadarAge.make(takenMinutes: held.takenMinutes, now: now).isOld else { return nil }
      return held.takenMinutes / WeatherRadarPick.takenBucketMinutes
    }
    let nearest = pan == nil ? own : candidates.min { distance($0) < distance($1) }
    guard let nearest, taken(nearest) == nil else { return nearest }
    let held = candidates.compactMap { square in
      isWithin(heldReach, of: square, from: WeatherRadarFit.middle(of: square), to: middle)
        ? taken(square).map { (square: square, taken: $0) } : nil
    }
    return held.min { $0.taken != $1.taken ? $0.taken > $1.taken : distance($0.square) < distance($1.square) }?
      .square ?? nearest
  }
}
