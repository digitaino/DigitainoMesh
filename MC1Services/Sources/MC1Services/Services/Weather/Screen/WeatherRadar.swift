import Foundation
import MeshWX

// MARK: - Picking a tile

/// Which held tile answers for a coordinate (spec revision 11, §13; docs/MESHWX_UI.md §18).
///
/// Every bot's tiles together, because the lattice is shared: a tile of this square from the bot
/// next door is a picture of the same storm, taken from the same mosaic, and refusing it would
/// have the phone ask for a packet it already holds.
///
/// The order is the order of the three questions a person actually asks. **Newest**, rounded down
/// to the quarter hour the mosaics are made on, so two tiles of one picture that the bot stamped a
/// minute apart do not swap places; then the **lowest zoom**, because a 2° tile of the place is a
/// better picture of the place than a 16° tile it is a dot in; then **fine before coarse**.
public enum WeatherRadarPick {
  /// Past this, a tile is not drawn at all (docs/MESHWX_UI.md §3.1 U-45): two hours of weather is
  /// not this weather, and a radar picture with an old time on it is read as current far more often
  /// than it is read as old.
  public static let maximumAgeMinutes = 120
  /// How coarsely the picture's own time is compared. The mosaics are made about every fifteen
  /// minutes, and the time printed on two tiles of the same sweep can differ by a few: without
  /// this, "newest" would sometimes prefer a wide tile stamped 23:39 over the local one stamped
  /// 23:38 that is the better picture.
  public static let takenBucketMinutes: UInt32 = 15

  /// The best tile held for a coordinate at any width, or nil when nothing reaches it.
  public static func best(
    for coordinate: MeshWXCoordinate,
    tiles: [WeatherStoredRadarTile],
    now: Date
  ) -> WeatherStoredRadarTile? {
    best(for: coordinate, zoom: nil, tiles: tiles, now: now)
  }

  /// The best tile held for a coordinate at one zoom, or at any with nil.
  public static func best(
    for coordinate: MeshWXCoordinate,
    zoom: Int?,
    tiles: [WeatherStoredRadarTile],
    now: Date
  ) -> WeatherStoredRadarTile? {
    let nowMinutes = MeshWXPresentation.unixMinutes(for: now)
    let usable = tiles.filter { stored in
      if let zoom, stored.tile.zoom != zoom { return false }
      guard reaches(stored, coordinate: coordinate) else { return false }
      return age(ofTakenMinutes: stored.takenMinutes, nowMinutes: nowMinutes) <= maximumAgeMinutes
    }
    return usable.max { lhs, rhs in isBetter(rhs, than: lhs) }
  }

  /// The picture the radar page draws for a square, and how much of the square it speaks for
  /// (docs/MESHWX_UI.md §18.2). At most one: pictures have different times, and the page gives one.
  ///
  /// The square's own newest first, unless it is old and a picture at least a quarter of an hour newer
  /// covers the whole square. Else one that covers the whole square: the newest quarter hour, then the
  /// nearest in size. Else one that covers part of it and has precipitation there: the newest quarter
  /// hour, then the most of the square, then the nearest in size. A dry picture of part of the square is
  /// not drawn, since all it could show is an empty square with a line through it.
  public static func shown(
    in square: MeshWXRadarTile, tiles: [WeatherStoredRadarTile], now: Date
  ) -> (tile: WeatherStoredRadarTile, reach: WeatherRadarPage.Reach)? {
    let own = held(square, tiles: tiles, now: now)
    if let own, !WeatherRadarAge.make(takenMinutes: own.takenMinutes, now: now).isOld { return (own, .own) }

    let nowMinutes = MeshWXPresentation.unixMinutes(for: now)
    let ground = WeatherRadarRectangle(square)
    let others = tiles.filter {
      $0.tile != square && age(ofTakenMinutes: $0.takenMinutes, nowMinutes: nowMinutes) <= maximumAgeMinutes
    }
    func sizeSteps(_ stored: WeatherStoredRadarTile) -> Int { abs(stored.tile.zoom - square.zoom) }
    func covered(_ stored: WeatherStoredRadarTile) -> Double { stored.knownGround.overlap(ground)?.area ?? 0 }
    /// The best by newest quarter hour, then most ground, then nearest in size, then by ``isBetter(_:than:)``.
    func best(_ usable: [WeatherStoredRadarTile]) -> WeatherStoredRadarTile? {
      usable.max { lhs, rhs in
        let (left, right) = (lhs.takenMinutes / takenBucketMinutes, rhs.takenMinutes / takenBucketMinutes)
        if left != right { return left < right }
        if covered(lhs) != covered(rhs) { return covered(lhs) < covered(rhs) }
        if sizeSteps(lhs) != sizeSteps(rhs) { return sizeSteps(lhs) > sizeSteps(rhs) }
        return isBetter(rhs, than: lhs)
      }
    }
    // All of these cover the same ground, the whole square.
    let whole = best(others.filter { $0.knownGround.contains(ground) })
    if let own {
      if let whole, whole.takenMinutes >= own.takenMinutes + takenBucketMinutes { return (whole, .whole) }
      return (own, .own)
    }
    if let whole { return (whole, .whole) }
    return best(others.filter { $0.isWet(inside: square) }).map { ($0, .part) }
  }

  /// The picture held for one **exact** square, whether or not it reaches the place: the newest
  /// of its frames (spec revision 13).
  ///
  /// The Map's radar page is about a square (docs/MESHWX_UI.md §18.2), and a partial tile whose bounds
  /// stop short of the place is still a picture of it: the page draws the rest of the square gray.
  /// ``best(for:zoom:tiles:now:)`` is for the other question, "which picture answers for this
  /// place", and there a tile that does not reach it is no answer at all.
  public static func held(
    _ tile: MeshWXRadarTile, tiles: [WeatherStoredRadarTile], now: Date
  ) -> WeatherStoredRadarTile? {
    let nowMinutes = MeshWXPresentation.unixMinutes(for: now)
    return tiles
      .filter {
        $0.tile == tile
          && age(ofTakenMinutes: $0.takenMinutes, nowMinutes: nowMinutes) <= maximumAgeMinutes
      }
      .max { lhs, rhs in isBetter(rhs, than: lhs) }
  }

  /// Whether a tile has anything to say about a coordinate: the square contains it, and — for a
  /// partial tile — the picture reaches the cell it falls in.
  ///
  /// The bounds check is the difference between "dry here" and "this picture does not reach here",
  /// and only one of those two is an answer.
  public static func reaches(
    _ stored: WeatherStoredRadarTile, coordinate: MeshWXCoordinate
  ) -> Bool {
    guard let cell = stored.tile.cell(
      latitude: coordinate.latitude, longitude: coordinate.longitude, size: stored.radar.size)
    else { return false }
    return !stored.radar.isUnknown(row: cell.row, col: cell.col)
  }

  /// Newest quarter hour, then the narrowest tile, then the finer grid.
  static func isBetter(_ lhs: WeatherStoredRadarTile, than rhs: WeatherStoredRadarTile) -> Bool {
    let lhsBucket = lhs.takenMinutes / takenBucketMinutes
    let rhsBucket = rhs.takenMinutes / takenBucketMinutes
    if lhsBucket != rhsBucket { return lhsBucket > rhsBucket }
    if lhs.tile.zoom != rhs.tile.zoom { return lhs.tile.zoom < rhs.tile.zoom }
    if lhs.radar.isCoarse != rhs.radar.isCoarse { return !lhs.radar.isCoarse }
    // Nothing left to choose by that is about the picture, so the exact stamp and then arrival
    // break the tie: the order has to be the same on two runs over the same state.
    if lhs.takenMinutes != rhs.takenMinutes { return lhs.takenMinutes > rhs.takenMinutes }
    return lhs.receivedAt > rhs.receivedAt
  }

  static func age(ofTakenMinutes taken: UInt32, nowMinutes: UInt32) -> Int {
    Int(nowMinutes) - Int(taken)
  }
}

// MARK: - How old the picture is

/// How old a radar picture is, and whether that is old enough to say so
/// (docs/MESHWX_UI.md §18).
public struct WeatherRadarAge: Sendable, Hashable {
  /// Minutes from the time printed on the picture to now, on the phone's clock. Negative is
  /// clamped to 0: a bot a minute ahead must not produce "−1 min old".
  public var minutes: Int
  /// The picture is old enough that what it shows has moved. The line takes the caution tone and
  /// adds a sentence saying so; the picture is still drawn, because a picture of where the storm
  /// was half an hour ago is worth more than no picture at all.
  public var isOld: Bool

  /// From here the picture is stale (docs/MESHWX_UI.md §3.1 U-45). Two mosaics have been made
  /// since, so either the bot missed them or the phone did.
  public static let oldFromMinutes = 30

  public init(minutes: Int, isOld: Bool) {
    self.minutes = minutes
    self.isOld = isOld
  }

  public static func make(takenMinutes: UInt32, now: Date) -> WeatherRadarAge {
    let minutes = max(
      0, WeatherRadarPick.age(
        ofTakenMinutes: takenMinutes, nowMinutes: MeshWXPresentation.unixMinutes(for: now)))
    return WeatherRadarAge(minutes: minutes, isOld: minutes >= oldFromMinutes)
  }

  /// Past ``WeatherRadarPick/maximumAgeMinutes`` nothing is drawn at all.
  public var isTooOldToDraw: Bool { minutes > WeatherRadarPick.maximumAgeMinutes }
}

// MARK: - What the picture says

/// What a radar tile says about one place, in the three sentences the card is built from
/// (docs/MESHWX_UI.md §18.3).
public struct WeatherRadarSummary: Sendable, Hashable {
  /// Precipitation somewhere other than the place, and where it is.
  public struct Reach: Sendable, Hashable {
    public var level: MeshWXRadarLevel
    /// Great circle from the place to the centre of the cell.
    public var kilometres: Double
    /// Eight points, not sixteen: the cell is seven kilometres across at zoom 0 and fifty at zoom
    /// 3, so "north-north-west" would be a precision the picture does not have.
    public var bearing: MeshWXCompass

    public init(level: MeshWXRadarLevel, kilometres: Double, bearing: MeshWXCompass) {
      self.level = level
      self.kilometres = kilometres
      self.bearing = bearing
    }
  }

  /// What is falling on the place itself, or **nil** when the coordinate is outside the picture —
  /// inside the tile but outside a partial tile's bounds. Nil is "this picture does not reach
  /// here", which is a different sentence from "dry here" and must never be shown as one.
  public var here: MeshWXRadarLevel?
  /// The nearest wet cell other than the place's own.
  public var nearest: Reach?
  /// The nearest heavy cell. Omitted when it is the cell ``nearest`` already named, and when the
  /// place itself is under heavy precipitation: the card would otherwise say the same thing twice,
  /// or point at a storm the reader is standing in.
  public var nearestHeavy: Reach?

  public init(here: MeshWXRadarLevel?, nearest: Reach?, nearestHeavy: Reach?) {
    self.here = here
    self.nearest = nearest
    self.nearestHeavy = nearestHeavy
  }

  /// Nothing at all on this picture: dry at the place and no wet cell anywhere in the tile.
  public var isAllDry: Bool { here == MeshWXRadarLevel.none && nearest == nil }

  /// A wet cell anywhere on the picture, whether or not it reaches the place.
  public var hasPrecipitation: Bool { nearest != nil || here?.isWet == true }

  /// - Parameter inside: the square the nearest precipitation is looked for in: a cell counts when its middle
  ///   is in it. Nil looks on the whole picture.
  public static func make(
    tile stored: WeatherStoredRadarTile, coordinate: MeshWXCoordinate, inside: MeshWXRadarTile? = nil
  ) -> WeatherRadarSummary {
    let radar = stored.radar
    let square = stored.tile
    let size = radar.size
    let own = square.cell(
      latitude: coordinate.latitude, longitude: coordinate.longitude, size: size)
    let here: MeshWXRadarLevel? = own.flatMap { cell in
      radar.isUnknown(row: cell.row, col: cell.col) ? nil : radar.level(row: cell.row, col: cell.col)
    }

    var nearest: Reach?
    var heavy: Reach?
    var heavyCell: (row: Int, col: Int)?
    var nearestCell: (row: Int, col: Int)?
    for row in 0..<size {
      for col in 0..<size {
        // Outside the bounds a level 0 is unknown, not dry, and every cell out there is 0 — so
        // there is nothing to measure and nothing to report.
        guard !radar.isUnknown(row: row, col: col) else { continue }
        let level = radar.level(row: row, col: col)
        guard level.isWet else { continue }
        // The place's own cell is what `here` answers for; counting it as "nearest" would put
        // "nearest precipitation 2 km" under "light precipitation at Austin".
        if let own, own.row == row, own.col == col { continue }
        let box = square.cellBox(row: row, col: col, size: size)
        let centre = MeshWXCoordinate(
          latitude: (box.south + box.north) / 2, longitude: (box.west + box.east) / 2)
        if let inside, !inside.contains(latitude: centre.latitude, longitude: centre.longitude) { continue }
        let distance = WeatherGeo.kilometres(coordinate, centre)
        if nearest == nil || distance < nearest!.kilometres {
          nearest = Reach(
            level: level, kilometres: distance,
            bearing: eightPointBearing(from: coordinate, to: centre))
          nearestCell = (row, col)
        }
        if level == .heavy, heavy == nil || distance < heavy!.kilometres {
          heavy = Reach(
            level: .heavy, kilometres: distance,
            bearing: eightPointBearing(from: coordinate, to: centre))
          heavyCell = (row, col)
        }
      }
    }

    if here == .heavy { heavy = nil }
    if let heavyCell, let nearestCell, heavyCell == nearestCell { heavy = nil }
    return WeatherRadarSummary(here: here, nearest: nearest, nearestHeavy: heavy)
  }

  /// The compass rounded to eight points. ``MeshWXCompass`` carries sixteen because a wind nibble
  /// does; a radar cell does not.
  ///
  /// Rounded from the bearing itself, 45° sectors centred on the points, and not by folding the
  /// sixteen-point sector: folding shifts every sector by 11.25°, so a core 15° east of north read
  /// "NE" here while the bot's `radar` reply and the web client, which round the bearing, both said
  /// "N" about the same picture.
  static func eightPointBearing(
    from origin: MeshWXCoordinate, to target: MeshWXCoordinate
  ) -> MeshWXCompass {
    let degrees = WeatherGeo.bearingDegrees(from: origin, to: target)
    let eighth = Int(((degrees + 22.5) / 45).rounded(.down)) % 8
    return MeshWXCompass(nibble: UInt8(eighth * 2))
  }
}

// MARK: - The card

/// One held radar picture, ready to draw (docs/MESHWX_UI.md §18).
public struct WeatherRadarPicture: Sendable, Hashable {
  public var stored: WeatherStoredRadarTile
  public var age: WeatherRadarAge
  public var summary: WeatherRadarSummary

  public init(
    stored: WeatherStoredRadarTile,
    age: WeatherRadarAge,
    summary: WeatherRadarSummary
  ) {
    self.stored = stored
    self.age = age
    self.summary = summary
  }

  /// A held tile as one place reads it.
  static func make(_ stored: WeatherStoredRadarTile, place: WeatherPlace, now: Date) -> WeatherRadarPicture {
    make(stored, coordinate: place.coordinate, now: now)
  }

  /// A held tile as one point reads it, on all of it or inside one square.
  static func make(
    _ stored: WeatherStoredRadarTile, coordinate: MeshWXCoordinate, inside: MeshWXRadarTile? = nil, now: Date
  ) -> WeatherRadarPicture {
    WeatherRadarPicture(
      stored: stored,
      age: WeatherRadarAge.make(takenMinutes: stored.takenMinutes, now: now),
      summary: WeatherRadarSummary.make(tile: stored, coordinate: coordinate, inside: inside))
  }

  /// The grid this picture was sent at: 16 when the bot had to halve the detail to fit a packet.
  public var isCoarse: Bool { stored.radar.isCoarse }
  /// Part of the tile is outside the radar picture, so some cells are unknown rather than dry.
  public var isPartial: Bool { stored.radar.bounds != nil }
}

/// The Radar section of a place page (docs/MESHWX_UI.md §18.1).
///
/// Three states and no fourth. A place with no coordinate has no section at all — the tile is
/// decided by a coordinate and nothing else — which is why ``noCoordinate`` is a case rather than
/// an empty card.
///
/// The picture is the one the Map draws at home, for the place's own square. A picture of other ground
/// with the place at its edge does not take the still over, however new it is.
public enum WeatherRadarCard: Sendable, Hashable {
  /// The place has no coordinate yet: no section.
  case noCoordinate
  /// Nothing held for the place: "No radar picture yet" and the ask.
  case missing
  /// A picture to draw.
  case held(picture: WeatherRadarPicture)

  public static func make(
    place: WeatherPlace?,
    tiles: [WeatherStoredRadarTile],
    now: Date
  ) -> WeatherRadarCard {
    guard let place else { return .noCoordinate }
    let home = WeatherRadarSquare.opening(place: place, tiles: tiles, now: now)
    guard let shown = WeatherRadarPick.shown(in: home, tiles: tiles, now: now), shown.reach != .part,
          WeatherRadarPick.reaches(shown.tile, coordinate: place.coordinate) else { return .missing }
    return .held(picture: .make(shown.tile, place: place, now: now))
  }

  /// Every bot's tiles in one list, which is what ``make(place:tiles:now:)`` wants: a tile is a
  /// square of earth and not a bot's property, and the picker orders them by what the picture is
  /// rather than by who sent it.
  public static func tiles(in states: [UInt16: WeatherBotState]) -> [WeatherStoredRadarTile] {
    states.keys.sorted().flatMap { states[$0]?.radarTiles ?? [] }
  }

  /// The ask for one square, by its middle.
  ///
  /// Never the place's name or its coordinate: the lattice turns the middle back into the same
  /// square (spec §13), and the request says nothing about where in it the place is.
  public static func ask(square: MeshWXRadarTile) -> WeatherRequest {
    let middle = WeatherRadarSquare.middle(square)
    return .radar(latitude: middle.latitude, longitude: middle.longitude, zoom: square.zoom)
  }

  /// The place's own square at one zoom, the closest by default.
  public static func tile(for place: WeatherPlace, zoom: Int = WeatherRadarSquare.closest) -> MeshWXRadarTile {
    WeatherRadarLook.square(round: place.coordinate, zoom: zoom) ?? MeshWXRadarTile.containing(
      latitude: place.coordinate.latitude, longitude: place.coordinate.longitude, zoom: zoom)
  }

  public var picture: WeatherRadarPicture? {
    guard case let .held(picture) = self else { return nil }
    return picture
  }
}

// MARK: - The loop

/// The last hour of one square, as the Map's radar page plays it (spec §13.5; docs/MESHWX_UI.md §18.5).
///
/// Built from the frames held of that **exact** tile, from every bot: a frame is a picture of a
/// square at a minute, and two bots' copies of the same minute are one frame — the finer copy, by
/// ``WeatherRadarPick``'s own order. The newest frame anchors the hour; nothing past the two hours
/// a tile is drawn for at all is in it.
public struct WeatherRadarLoop: Sendable, Hashable {
  /// The frames, **oldest first**: the order they play in.
  public var frames: [WeatherStoredRadarTile]
  /// The frames' `taken` minutes, **newest first** — the order a loop request lists them in
  /// (``WeatherRequest/radarLoop(latitude:longitude:zoom:held:)``).
  public var held: [UInt32]

  public init(frames: [WeatherStoredRadarTile], held: [UInt32]) {
    self.frames = frames
    self.held = held
  }

  /// No frames: nothing to play and nothing held.
  public static let empty = WeatherRadarLoop(frames: [], held: [])

  /// The most frames a loop holds: an hour at 15-minute steps, the newest included.
  public static let maxFrames = MeshWXWire.radarLoopMaxFrames
  /// How far back from the newest frame the loop reaches.
  public static let windowMinutes = MeshWXWire.radarLoopWindowMinutes
  /// Held pictures closer together than this are not a quarter-hour series (`packetCost`).
  static let seriesMinutes: UInt32 = 14

  /// Play and Pause are offered from two frames: one frame is a picture, not a loop.
  public var canPlay: Bool { frames.count >= 2 }
  /// The hour is all here: the ask for it is not offered.
  public var isFull: Bool { frames.count >= Self.maxFrames }
  /// The frame the screen shows when nothing is playing.
  public var newest: WeatherStoredRadarTile? { frames.last }

  /// The frames of `tile` whose `taken` is within ``windowMinutes`` before the newest held for it
  /// and at most ``WeatherRadarPick/maximumAgeMinutes`` old, at most ``maxFrames``, the newest
  /// kept when there are more.
  public static func make(
    tile: MeshWXRadarTile, tiles: [WeatherStoredRadarTile], now: Date
  ) -> WeatherRadarLoop {
    let nowMinutes = MeshWXPresentation.unixMinutes(for: now)
    var byTaken: [UInt32: WeatherStoredRadarTile] = [:]
    for stored in tiles where stored.tile == tile {
      guard WeatherRadarPick.age(ofTakenMinutes: stored.takenMinutes, nowMinutes: nowMinutes)
        <= WeatherRadarPick.maximumAgeMinutes
      else { continue }
      if let other = byTaken[stored.takenMinutes], !WeatherRadarPick.isBetter(stored, than: other) {
        continue
      }
      byTaken[stored.takenMinutes] = stored
    }
    guard let newest = byTaken.keys.max() else { return .empty }
    let floor = newest >= UInt32(windowMinutes) ? newest - UInt32(windowMinutes) : 0
    let frames = Array(
      byTaken.values.filter { $0.takenMinutes >= floor }
        .sorted { $0.takenMinutes < $1.takenMinutes }
        .suffix(maxFrames))
    return WeatherRadarLoop(frames: frames, held: frames.map(\.takenMinutes).reversed())
  }

  /// The ask for the rest of the hour of one square, by its middle, listing what this loop already
  /// holds so the bot leaves those pictures out (spec revision 13, §13.5).
  public func ask(square: MeshWXRadarTile) -> WeatherRequest {
    let middle = WeatherRadarSquare.middle(square)
    return .radarLoop(
      latitude: middle.latitude, longitude: middle.longitude, zoom: square.zoom, held: held)
  }

  /// How many packets the ask for the rest of the hour is likely to bring: five, less each held picture
  /// the bot will leave out, and never under one.
  ///
  /// The bot leaves out a picture it would have sent and the request lists. So a held one counts only
  /// when it is under an hour old, came from that bot and was cut from the mosaic that bot uses now. The
  /// bot takes pictures at least ten minutes apart, counted back from its newest; when the held ones are
  /// closer than a quarter of an hour it may choose others, and none is counted. An estimate from what
  /// the phone knows: more can come.
  ///
  /// - Parameter sourceTiles: the frames held from the bot this ask goes to.
  public func packetCost(square: MeshWXRadarTile, sourceTiles: [WeatherStoredRadarTile], now: Date) -> Int {
    let middle = WeatherRadarSquare.middle(square)
    let listed = WeatherRequest.radarLoopListed(
      latitude: middle.latitude, longitude: middle.longitude, zoom: square.zoom, held: held)
    let nowMinutes = MeshWXPresentation.unixMinutes(for: now)
    let own = sourceTiles.filter { $0.tile == square }.sorted { $0.takenMinutes < $1.takenMinutes }
    let recent = own.filter {
      WeatherRadarPick.age(ofTakenMinutes: $0.takenMinutes, nowMinutes: nowMinutes) < Self.windowMinutes
    }
    let isSeries = zip(recent, recent.dropFirst()).allSatisfy {
      $1.takenMinutes - $0.takenMinutes >= Self.seriesMinutes
    }
    guard isSeries, let product = own.last?.radar.product else { return Self.maxFrames }
    let counted = recent.filter { listed.contains($0.takenMinutes) && $0.radar.product == product }
    return max(1, Self.maxFrames - counted.count)
  }
}

/// Why the bot would not send a radar tile (docs/MESHWX_UI.md §18.3).
///
/// The reasons are the wire's, split into the four the screen says different things for. Radar is
/// the one request where the refusal carries most of the information: "no recent picture for this
/// area" and "this bot has no dish at all" ask the reader to do entirely different things, and a
/// single "not available" would leave them tapping again for ever.
public enum WeatherRadarRefusal: Sendable, Hashable {
  /// Reason 0: nothing newer than an hour covers the tile, or it lies outside every mosaic, or the
  /// region is not calibrated.
  case noPicture
  /// Reason 1: the place did not resolve, or the coordinate is not one. The app sends a
  /// coordinate, so this one means the bot could not place it at all.
  case unknownPlace
  /// Reason 2: this bot has no radar source. Nothing to retry, at this bot or any time.
  case unsupported
  /// Reason 4: this tile, cut from this same picture, went out in the last five minutes. There is
  /// nothing newer yet; waiting is the answer.
  case sentRecently
  /// Anything else a bot sends back under `x`.
  case other(MeshWXNotAvailableReason)

  public init(reason: MeshWXNotAvailableReason) {
    switch reason {
    case .noData: self = .noPicture
    case .unknownLocation: self = .unknownPlace
    case .unsupported: self = .unsupported
    case .rateLimited: self = .sentRecently
    default: self = .other(reason)
    }
  }
}

// MARK: - Drawing the cells

/// One block of the radar picture as a map draws it: a level and the box it covers.
public struct WeatherRadarRectangle: Sendable, Hashable {
  public var level: MeshWXRadarLevel
  public var south: Double
  public var west: Double
  public var north: Double
  public var east: Double

  public init(level: MeshWXRadarLevel, south: Double, west: Double, north: Double, east: Double) {
    self.level = level
    self.south = south
    self.west = west
    self.north = north
    self.east = east
  }

  /// The ground of a square.
  init(_ square: MeshWXRadarTile) {
    self.init(level: .none, south: square.south, west: square.west, north: square.north, east: square.east)
  }

  /// Square degrees.
  var area: Double { (north - south) * (east - west) }

  func contains(_ other: WeatherRadarRectangle) -> Bool {
    south <= other.south && west <= other.west && north >= other.north && east >= other.east
  }

  /// The ground the two share, or nil when they share none or only an edge.
  func overlap(_ other: WeatherRadarRectangle) -> WeatherRadarRectangle? {
    let shared = WeatherRadarRectangle(
      level: .none, south: max(south, other.south), west: max(west, other.west),
      north: min(north, other.north), east: min(east, other.east)
    )
    return shared.north > shared.south && shared.east > shared.west ? shared : nil
  }
}

extension WeatherStoredRadarTile {
  /// The part of the tile the radar covered: its bounds, else all of it.
  public var knownGround: WeatherRadarRectangle {
    guard let bounds = radar.bounds else { return WeatherRadarRectangle(tile) }
    let cell = tile.cellDegrees(size: radar.size)
    return WeatherRadarRectangle(
      level: .none,
      south: tile.north - Double(Int(bounds.row1) + 1) * cell, west: tile.west + Double(bounds.col0) * cell,
      north: tile.north - Double(bounds.row0) * cell, east: tile.west + Double(Int(bounds.col1) + 1) * cell
    )
  }

  /// Whether a cell with precipitation lies inside the square, in part or whole.
  public func isWet(inside square: MeshWXRadarTile) -> Bool {
    guard let (rows, columns) = cells(inside: square) else { return false }
    return rows.contains { row in columns.contains { radar.level(row: row, col: $0).isWet } }
  }

  /// The part of the square each level covers. They add up to 1 only when the picture speaks for all of it:
  /// ground it did not cover has no level.
  public func shares(inside square: MeshWXRadarTile) -> [MeshWXRadarLevel: Double] {
    guard let (rows, columns) = cells(inside: square) else { return [:] }
    var counts: [MeshWXRadarLevel: Int] = [:]
    for row in rows {
      for column in columns { counts[radar.level(row: row, col: column), default: 0] += 1 }
    }
    let side = square.spanDegrees / tile.cellDegrees(size: radar.size)
    return counts.mapValues { Double($0) / (side * side) }
  }

  /// The rows and columns of the known cells that lie inside the square, in part or whole. Nil when none does.
  private func cells(inside square: MeshWXRadarTile) -> (rows: Range<Int>, columns: Range<Int>)? {
    let cell = tile.cellDegrees(size: radar.size)
    guard cell > 0, let shared = knownGround.overlap(WeatherRadarRectangle(square)) else { return nil }
    let rows = Int(((tile.north - shared.north) / cell).rounded(.down))
      ..< Int(((tile.north - shared.south) / cell).rounded(.up))
    let columns = Int(((shared.west - tile.west) / cell).rounded(.down))
      ..< Int(((shared.east - tile.west) / cell).rounded(.up))
    return (rows, columns)
  }
}

/// A tile's cells as rectangles a map can draw (docs/MESHWX_UI.md §18).
///
/// One rectangle per **horizontal run of one level in one row**, because a 32 × 32 tile is 1,024
/// shapes and a squall line is a few hundred runs: MapKit redraws every overlay on every pan, and
/// a thousand of them on a card that is not even interactive is the difference between a map that
/// scrolls and one that does not. Runs are not merged vertically — a rectangle joining two rows
/// would have to be split again the moment either row's level changed, and the saving past the
/// horizontal pass is small.
public enum WeatherRadarCells {
  /// The wet cells, as rectangles. Dry cells and cells outside a partial tile's bounds are not in
  /// here: the first have nothing to draw and the second are ``unknownRectangles``.
  public static func rectangles(radar: MeshWXRadar) -> [WeatherRadarRectangle] {
    runs(of: radar) { row, col in
      let level = radar.level(row: row, col: col)
      guard !radar.isUnknown(row: row, col: col), level.isWet else { return nil }
      return level
    }
  }

  /// The cells outside a partial tile's bounds, as rectangles, so the map can hatch or grey them
  /// (docs/MESHWX_UI.md §3.1 U-46).
  ///
  /// Separate from ``rectangles(radar:)`` and never merged into it, because they are the one part
  /// of a radar picture that says nothing: drawn in the dry colour they would claim clear weather
  /// over ground the mosaic never covered. Empty for a whole tile.
  public static func unknownRectangles(radar: MeshWXRadar) -> [WeatherRadarRectangle] {
    guard radar.bounds != nil else { return [] }
    return runs(of: radar) { row, col in
      radar.isUnknown(row: row, col: col) ? MeshWXRadarLevel.none : nil
    }
  }

  /// Row by row, left to right, gathering neighbouring cells that `value` answers the same thing
  /// for. Cells it answers nil for break the run.
  private static func runs(
    of radar: MeshWXRadar, value: (Int, Int) -> MeshWXRadarLevel?
  ) -> [WeatherRadarRectangle] {
    let size = radar.size
    let tile = radar.tile
    var out: [WeatherRadarRectangle] = []
    for row in 0..<size {
      var start: Int?
      var level: MeshWXRadarLevel = .none

      func close(at end: Int) {
        guard let from = start else { return }
        let left = tile.cellBox(row: row, col: from, size: size)
        let right = tile.cellBox(row: row, col: end - 1, size: size)
        out.append(WeatherRadarRectangle(
          level: level, south: left.south, west: left.west, north: left.north, east: right.east))
        start = nil
      }

      for col in 0..<size {
        guard let cell = value(row, col) else {
          close(at: col)
          continue
        }
        if start != nil, cell != level { close(at: col) }
        if start == nil {
          start = col
          level = cell
        }
      }
      close(at: size)
    }
    return out
  }
}
