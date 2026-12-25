import Foundation
import MeshWX

/// The place's own squares, and what a request says of one (docs/MESHWX_UI.md §18).
///
/// Which square the Map's radar page is about is ``WeatherRadarLook``'s to say.
public enum WeatherRadarSquare {
  /// The closest square offered.
  public static let closest = 0
  /// The widest square offered. Zoom 3 is on the wire and never offered.
  public static let widest = 2

  /// The place's own square at one zoom.
  public static func own(_ place: WeatherPlace, zoom: Int) -> MeshWXRadarTile {
    WeatherRadarCard.tile(for: place, zoom: zoom)
  }

  /// The place's own square to open on: of the three sizes the one with the best picture held, else the
  /// closest. A picture made for other ground never counts, even one that contains the place.
  public static func opening(
    place: WeatherPlace, tiles: [WeatherStoredRadarTile], now: Date
  ) -> MeshWXRadarTile {
    let squares = (closest...widest).map { own(place, zoom: $0) }
    let own = tiles.filter { squares.contains($0.tile) }
    return WeatherRadarPick.best(for: place.coordinate, tiles: own, now: now)?.tile ?? squares[0]
  }

  /// The middle, which is whole degrees on every square of the lattice. A request carries this and
  /// not the place: the same square comes back, and the channel does not hear where the phone is.
  public static func middle(_ square: MeshWXRadarTile) -> MeshWXCoordinate {
    MeshWXCoordinate(
      latitude: square.south + square.spanDegrees / 2, longitude: square.west + square.spanDegrees / 2
    )
  }

  /// The part of `square` outside a picture's known ground, as at most four boxes; the whole square
  /// when there is no picture. The label "No radar picture here" stands on one of them.
  public static func uncovered(
    _ square: MeshWXRadarTile, by ground: WeatherRadarRectangle?
  ) -> [WeatherRadarRectangle] {
    let whole = WeatherRadarRectangle(square)
    guard let shared = ground?.overlap(whole) else { return [whole] }
    func box(_ south: Double, _ west: Double, _ north: Double, _ east: Double) -> WeatherRadarRectangle? {
      guard north > south, east > west else { return nil }
      return WeatherRadarRectangle(level: .none, south: south, west: west, north: north, east: east)
    }
    return [
      box(whole.south, whole.west, shared.south, whole.east),
      box(shared.north, whole.west, whole.north, whole.east),
      box(shared.south, whole.west, shared.north, shared.west),
      box(shared.south, shared.east, shared.north, whole.east)
    ].compactMap(\.self)
  }
}

/// A request for one picture.
public struct WeatherRadarAsk: Sendable, Hashable {
  public var request: WeatherRequest

  public init(request: WeatherRequest) {
    self.request = request
  }
}

/// Everything the Map's radar page says and draws while nothing plays (docs/MESHWX_UI.md §18).
///
/// All of it is about the square of its look. Making it searches no places: the look carries the names.
public struct WeatherRadarPage: Sendable, Hashable {
  /// How much of the square the picture drawn speaks for (``WeatherRadarPick/shown(in:tiles:now:)``).
  public enum Reach: Sendable, Hashable {
    /// It is of exactly this square.
    case own
    /// It is of other ground, and covers all of this square.
    case whole
    /// It is of other ground, covers part of this square and has precipitation there.
    case part
  }

  /// What the Get button brings.
  public enum Button: Sendable, Hashable {
    /// Radar for ground without a picture, or with one of only part of it.
    case here
    /// The square's own picture in place of a wider one.
    case sharper
    /// A newer copy of the square's own picture.
    case newer
  }

  /// What clear ground in the square means.
  public enum EmptyLabel: Sendable, Hashable {
    /// No radar picture is held for it.
    case noPicture
    /// The picture is dry, at the time printed on it.
    case clear(Date)
    /// The picture is dry, but no US place is in the square, so the radar may not reach it.
    case farOut
  }

  /// The square, and the ground it was chosen for.
  public var look: WeatherRadarLook
  /// The picture drawn; nil when nothing is. Its summary is measured from the town in the title, else
  /// from the point looked at.
  public var picture: WeatherRadarPicture?
  /// Nil when nothing is drawn.
  public var reach: Reach?
  /// The last hour held of the square. Empty unless its own picture is drawn.
  public var loop: WeatherRadarLoop
  public var emptyLabel: EmptyLabel?
  /// The ground ``emptyLabel`` may stand on, the largest piece first; empty without a label.
  public var emptyLabelGround: [WeatherRadarRectangle]
  /// A picture of the whole square shows no precipitation in it, and no US place is in it either.
  public var isFarOut: Bool

  /// What the page is about, what the map outlines and what the ask asks for.
  public var square: MeshWXRadarTile { look.square }
  /// The town the ground is called by; nil when none names it.
  public var title: WeatherRadarSpot? { look.spot }
  /// The ways VoiceOver can move the square, in the order they are offered.
  public var moves: [WeatherRadarLook.Direction] { WeatherRadarLook.Direction.allCases.filter(look.canMove) }
  /// There is a next size out.
  public var canSeeFurther: Bool { look.canResize(by: 1) }
  /// There is a next size in.
  public var canSeeCloser: Bool { look.canResize(by: -1) }

  public static func make(
    look: WeatherRadarLook, tiles: [WeatherStoredRadarTile], now: Date
  ) -> WeatherRadarPage {
    let shown = WeatherRadarPick.shown(in: look.square, tiles: tiles, now: now)
    let square = WeatherRadarRectangle(look.square)
    var page = WeatherRadarPage(
      look: look,
      picture: shown.map { .make($0.tile, coordinate: look.spot?.coordinate ?? look.point, now: now) },
      reach: shown?.reach,
      loop: shown?.reach == .own ? .make(tile: look.square, tiles: tiles, now: now) : .empty,
      emptyLabel: nil, emptyLabelGround: [], isFarOut: false
    )
    guard let shown, shown.reach != .part else {
      page.emptyLabel = .noPicture
      page.emptyLabelGround = WeatherRadarSquare.uncovered(look.square, by: shown?.tile.knownGround)
        .sorted { $0.area > $1.area }
      return page
    }
    guard !shown.tile.isWet(inside: look.square) else { return page }
    page.isFarOut = look.isFarOut
    // Ground the radar did not cover is gray on the map, and no words over it can be true of all of it.
    guard shown.tile.knownGround.contains(square) else { return page }
    if look.isFarOut {
      page.emptyLabel = .farOut
    } else if page.picture?.age.isOld == false {
      page.emptyLabel = .clear(shown.tile.takenAt)
    }
    page.emptyLabelGround = page.emptyLabel == nil ? [] : [square]
    return page
  }

  /// The one ask of the page, always for its square. The button and the refresh button share it.
  public var ask: WeatherRadarAsk {
    WeatherRadarAsk(request: WeatherRadarCard.ask(square: square))
  }

  public var button: Button {
    switch reach {
    case nil, .part: .here
    case .whole: .sharper
    case .own: .newer
    }
  }

  /// How old the square's own picture has to be, and how long ago it has to have come, before a tap is
  /// likely to bring a newer one.
  static let renewFromMinutes = 15

  /// Whether the button invites a tap. It works either way.
  ///
  /// - Parameter answeredAt: when the weather radio last answered an ask for this square, a refusal included.
  ///   A tap soon after would bring the same again.
  public func isProminent(answeredAt: Date?, now: Date) -> Bool {
    if let answeredAt, now.timeIntervalSince(answeredAt) < WeatherRequestStatus.outcomeLifetime { return false }
    guard reach == .own, let picture else { return true }
    return WeatherRadarAge.make(takenMinutes: picture.stored.takenMinutes, now: now).minutes >= Self.renewFromMinutes
      && now.timeIntervalSince(picture.stored.receivedAt) >= Double(Self.renewFromMinutes) * 60
  }
}
