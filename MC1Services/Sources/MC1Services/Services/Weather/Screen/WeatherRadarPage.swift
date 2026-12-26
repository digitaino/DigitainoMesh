import CoreGraphics
import Foundation
import MeshWX

/// The lattice's squares, and what a request says of one (docs/MESHWX_UI.md §18).
public enum WeatherRadarSquare {
  /// The smallest square, 1 degree a side. Asked for only on the Map, close in, of a weather radio that has said
  /// it can send one (``WeatherRadarAim/isFineOpen(for:offersFine:)``).
  public static let finest = MeshWXRadarTile.finestZoom
  /// The closest square every weather radio can send: the size of the home view and of Now.
  public static let closest = 0
  /// The widest square asked for. Zoom 3 is on the wire and never asked for: older builds put a newer picture
  /// of that size in place of a sharp one.
  public static let widest = 2
  /// The mosaics too coarse for the finest square, by their place in `protocol.json` `v5.radar.products`: the
  /// United States and Alaska.
  public static let nationalProduct: UInt8 = 0
  public static let alaskaProduct: UInt8 = 11
  public static let coarseProducts: Set<UInt8> = [nationalProduct, alaskaProduct]

  /// The place's own square at one zoom.
  public static func own(_ place: WeatherPlace, zoom: Int) -> MeshWXRadarTile {
    WeatherRadarCard.tile(for: place, zoom: zoom)
  }

  /// The place's own square for the still on Now: of the three sizes the one with the best picture held, else
  /// the closest. A picture made for other ground never counts, even one that contains the place.
  public static func opening(
    place: WeatherPlace, tiles: [WeatherStoredRadarTile], now: Date
  ) -> MeshWXRadarTile {
    let squares = (closest...widest).map { own(place, zoom: $0) }
    let own = tiles.filter { squares.contains($0.tile) }
    return WeatherRadarPick.best(for: place.coordinate, tiles: own, now: now)?.tile ?? squares[0]
  }

  /// The middle, which is whole degrees on every square of the lattice, and half degrees on the finest. A request carries this and
  /// not the place: the same square comes back, and the channel does not hear where the phone is.
  public static func middle(_ square: MeshWXRadarTile) -> MeshWXCoordinate {
    MeshWXCoordinate(
      latitude: square.south + square.spanDegrees / 2, longitude: square.west + square.spanDegrees / 2
    )
  }

  /// What a weather radio sends in place of the finest square when it has no picture fine enough: the closest one
  /// round its middle (spec §13.6). Nil for any other size.
  public static func fallback(of square: MeshWXRadarTile) -> MeshWXRadarTile? {
    guard square.zoom == finest else { return nil }
    let middle = middle(square)
    return .containing(latitude: middle.latitude, longitude: middle.longitude, zoom: closest)
  }

  /// The lattice's own square round a point, the nearest one wholly inside the range that can be asked for.
  /// Nil for a point that is not finite or is past 85 degrees, where the map ends, and for a size that is not
  /// asked for.
  public static func round(_ point: MeshWXCoordinate, zoom: Int) -> MeshWXRadarTile? {
    guard point.latitude.isFinite, point.longitude.isFinite, abs(point.latitude) <= WeatherRadarMercator.limit,
          (finest...widest).contains(zoom) else { return nil }
    var square = MeshWXRadarTile.containing(
      latitude: point.latitude, longitude: WeatherRadarMercator.longitude(point.longitude), zoom: zoom)
    // All four limits are on the lattice, or beyond what a point can reach, at every size asked for.
    square.west = min(max(square.west, -180), 180 - square.spanDegrees)
    square.south = min(max(square.south, -90), 90 - square.spanDegrees)
    return square
  }

  /// The lattice's squares over a point that can be asked for: four, and fewer at the ends of the range.
  static func all(over point: MeshWXCoordinate, zoom: Int) -> [MeshWXRadarTile] {
    let step = MeshWXRadarTile.step(zoom: zoom)
    func origins(_ value: Double) -> [Double] {
      let line = (value / step).rounded(.down) * step
      return [line - step, line]
    }
    return origins(point.latitude).flatMap { south in
      origins(point.longitude).compactMap { west in
        let square = MeshWXRadarTile(south: south, west: west, zoom: zoom)
        return square.south >= -90 && square.north <= 90 && square.west >= -180 && square.east <= 180 ? square : nil
      }
    }
  }
}

/// Everything the Map's radar page says, for the ground on screen (docs/MESHWX_UI.md §18).
///
/// All pictures are read through the mosaic that is on the map. Making it searches no places: the names come
/// from ``WeatherRadarSpot``.
public struct WeatherRadarPage: Sendable, Hashable {
  /// What is in the middle of the view.
  public enum Middle: Sendable, Hashable {
    case picture(WeatherRadarPicture)
    /// No picture, and a recent one says the radar does not reach it.
    case outOfReach
    /// No picture.
    case gray
  }

  /// What the pictures say about the view, as a value without its words. Ground without a picture is left out.
  public enum Reading: Sendable, Hashable {
    /// Measured from the selected place. Without a nearest where too much of the view is gray to know it;
    /// `isAreaDry` when there is no precipitation in the view, and next to no gray.
    case place(WeatherRadarSummary, name: String, isAreaDry: Bool)
    case area(Area)
    /// No precipitation on what is known of the view, which is not all of it.
    case noneKnown
    /// No precipitation, and no US place in the view, so the radar may not reach it.
    case farOut
  }

  /// How much precipitation is in the view, where there is no place to measure from.
  public enum Area: Sendable, Hashable {
    case none, little, light, moderate, heavy
    /// Heavy, on a small part of the view.
    case heavySpot
  }

  public var ground: WeatherRadarGround
  public var middle: Middle
  /// The Get button.
  public var aim: WeatherRadarAim
  /// What the view is called by; nil when nothing names it.
  public var spot: WeatherRadarSpot?
  /// The view is too wide for the largest patch, and the title is "Radar" alone.
  public var isTooWide: Bool
  public var isPlaceInView: Bool
  public var offersWayHome: Bool
  /// The part of the view without a picture, whether or not a tap could bring one.
  public var grayShare: Double
  /// Old pictures are a quarter or more of the ground with a picture in the view.
  public var hasSomeOld: Bool
  /// The middle's picture is not old, and a quarter or more of the view is drawn from old ones.
  public var isPartlyOld: Bool
  /// Nil when nothing can be said.
  public var reading: Reading?
  /// What Play would show, whose marks the strip draws. Nil when Play is not offered.
  public var run: WeatherRadarRun?
  /// The patch whose last hour can be asked for; nil when none is offered.
  public var hourTile: MeshWXRadarTile?
  /// What is held of that hour.
  public var hour: WeatherRadarLoop

  public var offersPlay: Bool { run != nil }
  /// The picture in the middle.
  public var picture: WeatherRadarPicture? {
    if case let .picture(picture) = middle { picture } else { nil }
  }
  /// Some of the view has no picture, enough of it to say so.
  public var hasGray: Bool { grayShare >= Self.leastGrayShare }

  /// The part of the known ground heavy precipitation covers before it is said of the whole view, and the part
  /// any precipitation covers before it is more than a little.
  static let smallShare = 0.05
  /// The part of the wet ground that is moderate before the view is.
  static let moderateShare = 0.1
  /// The part of the view that is gray before the reading speaks only of the rest.
  static let leastGrayShare = 0.01
  /// The part of the view that is gray before the nearest precipitation is not known any more.
  static let mostGrayForNearest = 0.25
  /// The part of the known ground that is old before it is said.
  static let someOldShare = 0.25
  /// The part of the view a patch covers before its last hour is offered.
  public static let hourShare = 0.5

  /// - Parameters:
  ///   - mosaic: of the same `tiles`.
  ///   - place: the selected one.
  ///   - spot: what the title names.
  ///   - hasUSPlace: what the search said of this view; nil while it has not answered, or was not needed.
  ///   - pending, answers, offersFine: see
  ///     ``WeatherRadarAim/make(ground:mosaic:tiles:pending:answers:offersFine:now:)``.
  public static func make(
    ground: WeatherRadarGround, mosaic: WeatherRadarMosaic, tiles: [WeatherStoredRadarTile], place: WeatherPlace?,
    spot: WeatherRadarSpot?, hasUSPlace: Bool?, pending: [MeshWXRadarTile] = [],
    answers: [WeatherRadarAim.Answer] = [], offersFine: Bool = false, now: Date
  ) -> WeatherRadarPage {
    let aim = WeatherRadarAim.make(
      ground: ground, mosaic: mosaic, tiles: tiles, pending: pending, answers: answers,
      offersFine: offersFine, now: now)
    let picture = mosaic.picture(at: ground.middle).map {
      WeatherRadarPicture.make($0, coordinate: ground.middle, now: now)
    }
    let gray = ground.share { mosaic.picture(at: $0) == nil }
    let isTooWide = WeatherRadarAim.size(for: ground) == nil
    let hour = hour(on: ground, mosaic: mosaic, tiles: tiles, answers: answers, offersFine: offersFine, now: now)
    let home = place.map { WeatherRadarGround.Spot.home(for: $0.coordinate, size: ground.size) }
    var page = WeatherRadarPage(
      ground: ground,
      middle: picture.map(Middle.picture) ?? (aim.isOutOfReach ? .outOfReach : .gray),
      aim: aim, spot: isTooWide ? nil : spot, isTooWide: isTooWide,
      isPlaceInView: place.map { ground.contains($0.coordinate) } ?? false,
      offersWayHome: false, grayShare: gray,
      hasSomeOld: aim.oldShare > 0 && aim.oldShare >= someOldShare * (1 - gray),
      isPartlyOld: picture?.age.isOld == false && aim.oldShare >= WeatherRadarAim.muchOld,
      reading: nil, run: .make(ground: ground, tiles: tiles, now: now), hourTile: hour?.tile, hour: hour?.loop ?? .empty)
    if let place, let home { page.offersWayHome = ground.isFar(from: home, place: place.coordinate) }
    page.reading = page.reading(of: mosaic, hasUSPlace: hasUSPlace)
    return page
  }

  /// The patch whose last hour a tap on this ground would ask for, that of the picture in the middle, with what is
  /// held of the hour. Nil when none is offered.
  ///
  /// Where the finest patch is in the middle and cannot be asked for, or the weather radio has just had no
  /// picture of it, it is the hour of the closest patch round the middle, held or not.
  public static func hour(
    on ground: WeatherRadarGround, mosaic: WeatherRadarMosaic, tiles: [WeatherStoredRadarTile],
    answers: [WeatherRadarAim.Answer] = [], offersFine: Bool = false, now: Date
  ) -> (tile: MeshWXRadarTile, loop: WeatherRadarLoop)? {
    guard var tile = mosaic.picture(at: ground.middle)?.tile, tile.zoom <= WeatherRadarSquare.widest
    else { return nil }
    if tile.zoom < WeatherRadarSquare.closest,
       !WeatherRadarAim.isFineOpen(for: ground, offersFine: offersFine)
       || WeatherRadarAim.hasNoPicture(of: tile, answers: answers, now: now) {
      guard let closest = WeatherRadarSquare.round(ground.middle, zoom: WeatherRadarSquare.closest) else { return nil }
      tile = closest
    }
    guard ground.share(of: tile) >= hourShare else { return nil }
    let loop = WeatherRadarLoop.make(tile: tile, tiles: tiles, now: now)
    return loop.isFull ? nil : (tile, loop)
  }

  private func reading(of mosaic: WeatherRadarMosaic, hasUSPlace: Bool?) -> Reading? {
    var share: [MeshWXRadarLevel: Double] = [:]
    for cell in mosaic.cells(in: ground.box) { share[cell.level, default: 0] += cell.ground }
    let known = share.values.reduce(0, +)
    guard known > 0 else { return nil }
    let (light, moderate, heavy) = (share[.light] ?? 0, share[.moderate] ?? 0, share[.heavy] ?? 0)
    let wet = light + moderate + heavy

    if let spot, spot.isPlace, mosaic.picture(at: spot.coordinate) != nil {
      var summary = WeatherRadarSummary.make(mosaic: mosaic, coordinate: spot.coordinate, in: ground.box)
      if grayShare > Self.mostGrayForNearest {
        // Heavy precipitation is there whatever else is nearer.
        if let nearest = summary.nearest, nearest.level == .heavy, summary.here != .heavy {
          summary.nearestHeavy = nearest
        }
        summary.nearest = nil
      }
      return .place(summary, name: spot.name, isAreaDry: wet == 0 && !hasGray)
    }
    guard wet > 0 else {
      // A view too wide to be near anything is not searched, and a name in the view says there is a place.
      let isPlaceKnown = isTooWide || spot.map { ground.contains($0.coordinate) } == true
      if !isPlaceKnown {
        guard let hasUSPlace else { return nil }
        if !hasUSPlace { return .farOut }
      }
      return hasGray ? .noneKnown : .area(.none)
    }
    if heavy > 0 { return .area(heavy >= Self.smallShare * known ? .heavy : .heavySpot) }
    if wet < Self.smallShare * known { return .area(.little) }
    return .area(moderate >= Self.moderateShare * wet ? .moderate : .light)
  }
}
