import Foundation
import MeshWX

/// Which square of the lattice the Map's radar page is about, and the steps from it to the next size
/// (docs/MESHWX_UI.md §18).
///
/// A square and not a zoom: a picture held for the square next to the place's own one is still a
/// picture of the place, and the ask has to renew that very square.
public enum WeatherRadarSquare {
  /// The closest square offered.
  public static let closest = 0
  /// The widest square offered. Zoom 3 is on the wire and never offered.
  public static let widest = 2

  /// The place's own square at one zoom.
  public static func own(_ place: WeatherPlace, zoom: Int) -> MeshWXRadarTile {
    WeatherRadarCard.tile(for: place, zoom: zoom)
  }

  /// The square to open on: the one of the picture that answers for the place, else the closest.
  public static func opening(
    place: WeatherPlace, tiles: [WeatherStoredRadarTile], now: Date
  ) -> MeshWXRadarTile {
    WeatherRadarPick.best(for: place.coordinate, tiles: tiles, now: now)?.tile ?? own(place, zoom: closest)
  }

  /// `square` while it contains the place; else the place's own square of the same size.
  public static func kept(_ square: MeshWXRadarTile, place: WeatherPlace) -> MeshWXRadarTile {
    square.contains(latitude: place.coordinate.latitude, longitude: place.coordinate.longitude)
      ? square : own(place, zoom: square.zoom)
  }

  /// One step out, or nil at the widest.
  public static func further(from square: MeshWXRadarTile, place: WeatherPlace) -> MeshWXRadarTile? {
    square.zoom < widest ? own(place, zoom: square.zoom + 1) : nil
  }

  /// One step in, or nil at the closest.
  public static func closer(from square: MeshWXRadarTile, place: WeatherPlace) -> MeshWXRadarTile? {
    square.zoom > closest ? own(place, zoom: square.zoom - 1) : nil
  }

  /// The middle, which is whole degrees on every square of the lattice. A request carries this and
  /// not the place: the same square comes back, and the channel does not hear where the phone is.
  public static func middle(_ square: MeshWXRadarTile) -> MeshWXCoordinate {
    MeshWXCoordinate(
      latitude: square.south + square.spanDegrees / 2, longitude: square.west + square.spanDegrees / 2
    )
  }

  /// The part of `square` that `picture` does not cover, as at most four boxes; the whole square
  /// when there is no picture.
  public static func uncovered(
    _ square: MeshWXRadarTile, by picture: MeshWXRadarTile?
  ) -> [WeatherRadarRectangle] {
    func box(_ south: Double, _ west: Double, _ north: Double, _ east: Double) -> WeatherRadarRectangle? {
      guard north > south, east > west else { return nil }
      return WeatherRadarRectangle(level: .none, south: south, west: west, north: north, east: east)
    }
    let whole = [box(square.south, square.west, square.north, square.east)].compactMap(\.self)
    guard let picture else { return whole }
    let south = max(square.south, picture.south)
    let north = min(square.north, picture.north)
    let west = max(square.west, picture.west)
    let east = min(square.east, picture.east)
    guard north > south, east > west else { return whole }
    return [
      box(square.south, square.west, south, square.east),
      box(north, square.west, square.north, square.east),
      box(south, square.west, north, west),
      box(south, east, north, square.east)
    ].compactMap(\.self)
  }
}

/// A request for one picture, and whether it renews a picture on screen or asks for the first one.
public struct WeatherRadarAsk: Sendable, Hashable {
  public var isNewer: Bool
  public var request: WeatherRequest

  public init(isNewer: Bool, request: WeatherRequest) {
    self.isNewer = isNewer
    self.request = request
  }
}

/// Everything the Map's radar page says and draws while nothing plays (docs/MESHWX_UI.md §18).
public struct WeatherRadarPage: Sendable, Hashable {
  /// The next size out or in, and what is held of it.
  public struct Step: Sendable, Hashable {
    public var square: MeshWXRadarTile
    /// When the picture held of `square` was taken; nil when none is held.
    public var takenAt: Date?
    public var isOld: Bool

    public init(square: MeshWXRadarTile, takenAt: Date?, isOld: Bool) {
      self.square = square
      self.takenAt = takenAt
      self.isOld = isOld
    }
  }

  /// What the page is about, what the map frames and what the ask asks for.
  public var square: MeshWXRadarTile
  /// The picture drawn; nil when nothing is.
  public var picture: WeatherRadarPicture?
  /// `picture` is of `square` itself, not another square's shown until this one is asked for.
  public var isOfSquare: Bool
  /// The last hour held of `square`.
  public var loop: WeatherRadarLoop
  public var further: Step?
  public var closer: Step?

  /// The square's own newest picture first, even one that stops short of the place; else the best
  /// picture of another square that reaches the place; else none.
  public static func make(
    square: MeshWXRadarTile, place: WeatherPlace, tiles: [WeatherStoredRadarTile], now: Date
  ) -> WeatherRadarPage {
    func step(_ square: MeshWXRadarTile) -> Step {
      let held = WeatherRadarPick.held(square, tiles: tiles, now: now)
      return Step(
        square: square, takenAt: held?.takenAt,
        isOld: held.map { WeatherRadarAge.make(takenMinutes: $0.takenMinutes, now: now).isOld } ?? false
      )
    }
    let own = WeatherRadarPick.held(square, tiles: tiles, now: now)
    let shown = own ?? WeatherRadarPick.best(for: place.coordinate, tiles: tiles, now: now)
    return WeatherRadarPage(
      square: square,
      picture: shown.map { WeatherRadarPicture.make($0, place: place, now: now) },
      isOfSquare: own != nil,
      loop: WeatherRadarLoop.make(tile: square, tiles: tiles, now: now),
      further: WeatherRadarSquare.further(from: square, place: place).map(step),
      closer: WeatherRadarSquare.closer(from: square, place: place).map(step)
    )
  }

  /// The one ask of the page, always for `square`. The button and the refresh button share it.
  public var ask: WeatherRadarAsk {
    WeatherRadarAsk(isNewer: isOfSquare, request: WeatherRadarCard.ask(square: square))
  }
}

extension WeatherRadarPicture {
  /// The ask that renews this very picture.
  public var ask: WeatherRadarAsk {
    WeatherRadarAsk(isNewer: true, request: WeatherRadarCard.ask(square: stored.tile))
  }
}
