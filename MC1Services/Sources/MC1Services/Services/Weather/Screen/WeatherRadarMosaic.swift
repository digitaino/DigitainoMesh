import Foundation
import MeshWX

/// Every held picture merged into one: for each piece of ground the one picture that is drawn there
/// (docs/MESHWX_UI.md §18.2).
///
/// The map, the time in the panel, the button and the reading all ask this value, so they cannot name
/// different pictures. It is merged before drawing because a dry cell has nothing to draw: pictures laid over
/// each other would show old rain through a newer dry one.
///
/// Making one is work for a background task, and only when its ``Key`` changes.
public struct WeatherRadarMosaic: Sendable, Equatable {
  /// Pictures printed at most this many minutes before the newest count as of the same time. They are made
  /// about 15 minutes apart, but two of one sweep can print different minutes.
  public static let sameTimeMinutes: UInt32 = 10

  /// What a mosaic is made of. It holds no clock: two with the same key look the same.
  public struct Key: Sendable, Hashable {
    struct Picture: Sendable, Hashable {
      var tile: MeshWXRadarTile
      var takenMinutes: UInt32
      var isCoarse: Bool
      var receivedAt: Date
      /// Always false in a run, where the age against the clock on the wall plays no part.
      var isOld: Bool

      init(_ stored: WeatherStoredRadarTile, isOld: Bool) {
        tile = stored.tile
        takenMinutes = stored.takenMinutes
        isCoarse = stored.radar.isCoarse
        receivedAt = stored.receivedAt
        self.isOld = isOld
      }
    }

    var pictures: [Picture]
    /// The marks of a run, and the one shown.
    var marks: [UInt32] = []
    var mark: UInt32?
  }

  public enum Kind: Sendable, Hashable, CaseIterable {
    /// Ground without a picture.
    case veil
    case light, moderate, heavy

    var level: MeshWXRadarLevel {
      switch self {
      case .veil: .none
      case .light: .light
      case .moderate: .moderate
      case .heavy: .heavy
      }
    }
  }

  /// One box of the map in one color. Dry ground has none.
  public struct Block: Sendable, Hashable {
    public var box: WeatherRadarRectangle
    public var kind: Kind
    /// The picture is old; in a run, it is not from the time shown.
    public var isFaint: Bool
  }

  /// A picture's own cell, or the part of it inside a box.
  public struct Cell: Sendable, Hashable {
    public var level: MeshWXRadarLevel
    /// The part of the cell inside the box asked about.
    public var box: WeatherRadarRectangle
    /// The middle of the whole cell.
    public var middle: MeshWXCoordinate
    /// Which cell of which picture it is.
    var place: Place

    /// Its ground, in a unit of its own: only the ratio of two means anything.
    var ground: Double { (sin(box.north * .pi / 180) - sin(box.south * .pi / 180)) * (box.east - box.west) }
  }

  /// A cell of one of ``pictures``.
  struct Place: Sendable, Hashable {
    var picture: Int
    var row: Int
    var column: Int
  }

  public let key: Key
  /// What to draw: the veil over the rest of the world, and the wet ground. No two overlap, and together with
  /// the dry ground they leave no gap.
  public let blocks: [Block]
  private let pictures: [Picture]
  private let squares: [Int: Square]

  public static func == (lhs: WeatherRadarMosaic, rhs: WeatherRadarMosaic) -> Bool { lhs.key == rhs.key }

  // MARK: - Making one

  /// The key of ``make(tiles:now:)``, without the work of making it.
  public static func key(tiles: [WeatherStoredRadarTile], now: Date) -> Key {
    Key(pictures: inUse(tiles, now: now).map { Key.Picture($0, isOld: isOld($0, now: now)) })
  }

  public static func make(tiles: [WeatherStoredRadarTile], now: Date) -> WeatherRadarMosaic {
    let used = inUse(tiles, now: now)
    let pictures = used.map { Picture($0, isOld: isOld($0, now: now)) }
    let key = Key(pictures: used.map { Key.Picture($0, isOld: isOld($0, now: now)) })
    return WeatherRadarMosaic(key: key, pictures: pictures) { candidates in
      drawn(of: candidates, in: pictures).map { Choice(picture: $0, isFaint: pictures[$0].isOld) }
    }
  }

  /// - Parameter choose: which of the pictures that know a piece of ground is drawn there, and whether faint.
  init(key: Key, pictures: [Picture], choose: ([Int]) -> Choice?) {
    self.key = key
    self.pictures = pictures
    squares = Self.squares(of: pictures, choose: choose)
    blocks = Self.blocks(of: squares, pictures: pictures)
  }

  private static func isOld(_ stored: WeatherStoredRadarTile, now: Date) -> Bool {
    WeatherRadarAge.make(takenMinutes: stored.takenMinutes, now: now).isOld
  }

  /// The pictures that can be drawn at all, in one order whatever the order they come in: under two hours old,
  /// on the lattice and whole.
  static func usable(_ tiles: [WeatherStoredRadarTile], now: Date) -> [WeatherStoredRadarTile] {
    let nowMinutes = MeshWXPresentation.unixMinutes(for: now)
    return tiles.filter { stored in
      let size = stored.radar.size
      return stored.isOnWireLattice && stored.radar.cells.count == size * size
        && stored.radar.bounds?.isInside(size: size) != false
        && WeatherRadarPick.age(ofTakenMinutes: stored.takenMinutes, nowMinutes: nowMinutes)
        <= WeatherRadarPick.maximumAgeMinutes
    }.sorted { lhs, rhs in
      if lhs.tile != rhs.tile {
        return (lhs.tile.zoom, lhs.tile.south, lhs.tile.west) < (rhs.tile.zoom, rhs.tile.south, rhs.tile.west)
      }
      return isNewer(lhs, than: rhs)
    }
  }

  /// The usable pictures less those that a newer one of the same patch hides wherever they reach.
  private static func inUse(_ tiles: [WeatherStoredRadarTile], now: Date) -> [WeatherStoredRadarTile] {
    var kept: [WeatherStoredRadarTile] = []
    for stored in usable(tiles, now: now) {
      let ground = stored.knownGround
      // The pictures of one patch stand together, the newest first.
      let isHidden = kept.reversed().prefix { $0.tile == stored.tile }.contains { $0.knownGround.contains(ground) }
      if !isHidden { kept.append(stored) }
    }
    return kept
  }

  /// Of two pictures of one patch: the newer, then the finer grid, then the last to arrive.
  static func isNewer(_ lhs: WeatherStoredRadarTile, than rhs: WeatherStoredRadarTile) -> Bool {
    if lhs.takenMinutes != rhs.takenMinutes { return lhs.takenMinutes > rhs.takenMinutes }
    if lhs.radar.isCoarse != rhs.radar.isCoarse { return !lhs.radar.isCoarse }
    return lhs.receivedAt > rhs.receivedAt
  }

  /// The picture drawn where all of these are known: of each patch its newest; of those the ones of the newest
  /// time; of those the smallest patch, then the finer grid, then the newest, then the last to arrive.
  private static func drawn(of candidates: [Int], in pictures: [Picture]) -> Int? {
    // Of one patch the first is the newest (``usable(_:now:)``).
    var newest: [Int] = []
    for index in candidates where newest.last.map({ pictures[$0].stored.tile != pictures[index].stored.tile }) ?? true {
      newest.append(index)
    }
    guard let time = newest.map({ pictures[$0].stored.takenMinutes }).max() else { return nil }
    return newest.filter { pictures[$0].stored.takenMinutes + sameTimeMinutes >= time }.min { lhs, rhs in
      let (left, right) = (pictures[lhs].stored, pictures[rhs].stored)
      return left.tile.zoom != right.tile.zoom ? left.tile.zoom < right.tile.zoom : isSharper(left, than: right)
    }
  }

  /// Of two pictures of one size and time.
  private static func isSharper(_ lhs: WeatherStoredRadarTile, than rhs: WeatherStoredRadarTile) -> Bool {
    if lhs.radar.isCoarse != rhs.radar.isCoarse { return !lhs.radar.isCoarse }
    return isNewer(lhs, than: rhs)
  }

  // MARK: - Asking it

  /// The picture drawn at a point; nil where there is none.
  public func picture(at point: MeshWXCoordinate) -> WeatherStoredRadarTile? {
    choice(at: point).map { pictures[$0.picture].stored }
  }

  /// The same by its place in ``drawable``, for asking about many points at once.
  func index(at point: MeshWXCoordinate) -> Int? { choice(at: point)?.picture }

  var drawable: [WeatherStoredRadarTile] { pictures.map(\.stored) }

  /// Whether what is drawn at a point is drawn faint, or nil where nothing is known.
  public func isFaint(at point: MeshWXCoordinate) -> Bool? { choice(at: point)?.isFaint }

  /// What is falling at a point; nil where no picture knows.
  public func level(at point: MeshWXCoordinate) -> MeshWXRadarLevel? {
    place(at: point).map { pictures[$0.picture].level(row: $0.row, column: $0.column) }
  }

  /// The cells the pictures have in a box: those drawn at the middle of their part inside it, dry ones too.
  public func cells(in box: WeatherRadarRectangle) -> [Cell] {
    var drawn = Set<Int>()
    for square in squares.values {
      for choice in square.choices { if let choice { drawn.insert(choice.picture) } }
    }
    return drawn.sorted().flatMap { index -> [Cell] in
      // The box's longitudes may go on past 180, and so may a patch.
      [-360.0, 0, 360].flatMap { turn in
        cells(of: index, in: WeatherRadarRectangle(
          level: .none, south: box.south, west: box.west + turn, north: box.north, east: box.east + turn))
      }
    }
  }

  private func cells(of index: Int, in box: WeatherRadarRectangle) -> [Cell] {
    let picture = pictures[index]
    let tile = picture.stored.tile
    guard let shared = picture.stored.knownGround.overlap(box) else { return [] }
    let side = 1 / Double(picture.perDegree)
    let rows = Int(((tile.north - shared.north) / side).rounded(.down))
      ..< Int(((tile.north - shared.south) / side).rounded(.up))
    let columns = Int(((shared.west - tile.west) / side).rounded(.down))
      ..< Int(((shared.east - tile.west) / side).rounded(.up))
    return rows.flatMap { row in
      columns.compactMap { column in
        let (north, west) = (tile.north - Double(row) * side, tile.west + Double(column) * side)
        let level = picture.level(row: row, column: column)
        let cell = WeatherRadarRectangle(level: level, south: north - side, west: west, north: north, east: west + side)
        guard var part = cell.overlap(shared), choice(at: part.middle)?.picture == index else { return nil }
        part.level = level
        return Cell(level: level, box: part, middle: cell.middle, place: Place(picture: index, row: row, column: column))
      }
    }
  }

  private func choice(at point: MeshWXCoordinate) -> Choice? {
    guard point.latitude >= -90, point.latitude < 90, point.longitude.isFinite else { return nil }
    let longitude = WeatherRadarMercator.longitude(point.longitude) + 180
    let latitude = 90 - point.latitude
    // In squares from the north pole and 180 west.
    let (down, across) = (latitude * 2, longitude * 2)
    let (row, column) = (Self.row(down: down), Int(across))
    guard let square = squares[row * Self.squaresAround + column] else { return nil }
    let parts = Double(square.parts)
    let i = Self.row(down: (down - Double(row)) * parts)
    let j = min(Int((across - Double(column)) * parts), square.parts - 1)
    return square.choices[max(i, 0) * square.parts + j]
  }

  /// The cell of the picture drawn at a point.
  func place(at point: MeshWXCoordinate) -> Place? {
    guard let index = choice(at: point)?.picture else { return nil }
    let picture = pictures[index]
    let tile = picture.stored.tile
    let away = point.longitude - tile.west
    let across = away - (away / 360).rounded(.down) * 360
    let size = picture.stored.radar.size
    let row = Self.row(down: (tile.north - point.latitude) * Double(picture.perDegree))
    let column = Int(across * Double(picture.perDegree))
    return Place(picture: index, row: min(max(row, 0), size - 1), column: min(max(column, 0), size - 1))
  }

  /// Which row a distance from the top falls in. A line between two rows belongs to the upper one, since the
  /// southern edge belongs to a patch and the northern does not.
  private static func row(down: Double) -> Int { Int(down.rounded(.up)) - 1 }
}

// MARK: - The merge

extension WeatherRadarMosaic {
  /// The picture drawn somewhere, by its place in the list.
  struct Choice: Sendable, Hashable {
    var picture: Int
    var isFaint: Bool
  }

  /// The merge counts in units of 1/32 degree, the finest cell there is, from the north pole and from 180
  /// west. Every cell is a whole number of them.
  private static let units = 32
  /// The ground is decided in squares of half a degree. Every patch has its edges on them.
  private static let squareUnits = units / 2
  private static let squaresAround = 360 * units / squareUnits
  private static let squaresDown = 180 * units / squareUnits
  private static let around = squaresAround * squareUnits

  /// A picture with its geometry in units.
  struct Picture: Sendable {
    let stored: WeatherStoredRadarTile
    let isOld: Bool
    /// Cells to one degree: 32, 16, 8, 4, 2 or 1.
    let perDegree: Int
    /// The side of a cell: 1 to 32, the last of them two squares.
    fileprivate let cell: Int
    /// The north-western corner of the patch.
    fileprivate let top: Int
    fileprivate let left: Int
    fileprivate let span: Int
    /// The known ground, from that corner.
    fileprivate let rows: Range<Int>
    fileprivate let columns: Range<Int>

    init(_ stored: WeatherStoredRadarTile, isOld: Bool) {
      self.stored = stored
      self.isOld = isOld
      let radar = stored.radar
      let degrees = 1 << (stored.tile.zoom + 1)
      perDegree = max(radar.size / degrees, 1)
      let cell = units / perDegree
      self.cell = cell
      span = degrees * units
      top = Int((90 - stored.tile.north) * Double(units))
      left = Int((stored.tile.west + 180) * Double(units))
      rows = radar.bounds.map { Int($0.row0) * cell..<(Int($0.row1) + 1) * cell } ?? 0..<span
      columns = radar.bounds.map { Int($0.col0) * cell..<(Int($0.col1) + 1) * cell } ?? 0..<span
    }

    /// Cells to the side of a square; 1 for one that is larger.
    fileprivate var perSquare: Int { max(squareUnits / cell, 1) }

    func level(row: Int, column: Int) -> MeshWXRadarLevel { stored.radar.level(row: row, col: column) }
  }

  /// Half a degree by half a degree: one choice for all of it, or one for each part of a finer grid.
  fileprivate struct Square: Sendable {
    /// Parts to a side.
    var parts: Int
    /// Row by row from the north-west. Nil is ground no picture knows.
    var choices: [Choice?]
  }

  /// A picture over a square.
  private struct Candidate {
    var picture: Int
    /// The square's place on the patch, in units from its north-west corner.
    var down: Int
    var across: Int
    /// The picture's known ground ends inside the square.
    var isCut: Bool
  }

  /// Every patch has its edges on the squares' own, so the picture drawn is decided once for a square. Only where
  /// a partial picture's known ground ends inside one is it decided part by part, on that picture's own grid.
  private static func squares(of pictures: [Picture], choose: ([Int]) -> Choice?) -> [Int: Square] {
    var over: [Int: [Candidate]] = [:]
    for (index, picture) in pictures.enumerated() {
      for down in stride(from: 0, to: picture.span, by: squareUnits) {
        let row = (picture.top + down) / squareUnits
        let rows = down..<down + squareUnits
        guard (0..<squaresDown).contains(row), rows.overlaps(picture.rows) else { continue }
        for across in stride(from: 0, to: picture.span, by: squareUnits) {
          let columns = across..<across + squareUnits
          guard columns.overlaps(picture.columns) else { continue }
          let isWhole = rows.clamped(to: picture.rows) == rows && columns.clamped(to: picture.columns) == columns
          let key = row * squaresAround + (picture.left + across) / squareUnits % squaresAround
          over[key, default: []].append(Candidate(picture: index, down: down, across: across, isCut: !isWhole))
        }
      }
    }
    // Neighboring ground mostly has the same pictures over it, and then the same one is drawn.
    var known: [[Int]: Choice?] = [:]
    func chosen(_ over: [Int]) -> Choice? {
      if let choice = known[over] { return choice }
      let choice = choose(over)
      known.updateValue(choice, forKey: over)
      return choice
    }
    return over.mapValues { candidates in
      let parts = candidates.lazy.filter(\.isCut).map { pictures[$0.picture].perSquare }.max() ?? 1
      guard parts > 1 || candidates.contains(where: \.isCut) else {
        return Square(parts: 1, choices: [chosen(candidates.map(\.picture))])
      }
      let choices = (0..<parts * parts).map { part in
        let (i, j) = (part / parts * squareUnits / parts, part % parts * squareUnits / parts)
        return chosen(candidates.compactMap { candidate in
          guard candidate.isCut else { return candidate.picture }
          let picture = pictures[candidate.picture]
          let isKnown = picture.rows.contains(candidate.down + i) && picture.columns.contains(candidate.across + j)
          return isKnown ? candidate.picture : nil
        })
      }
      return Square(parts: parts, choices: choices)
    }
  }

  /// A stretch of one row in one color, from where the color began in a row above. In units from the north
  /// pole and 180 west.
  private struct Run {
    var left: Int
    var right: Int
    var color: Color
    var top: Int
  }

  /// What a cell is drawn in, as one number: a merge compares hundreds of thousands. The wire's level, 0 for dry
  /// ground, or ``veiled``; with ``faint`` added for a faint one.
  private typealias Color = UInt8

  private static let veiled: Color = 4
  private static let faint: Color = 8

  private static func kind(of color: Color) -> Kind? {
    switch color & ~faint {
    case 1: .light
    case 2: .moderate
    case 3: .heavy
    case veiled: .veil
    default: nil
    }
  }

  private static func blocks(of squares: [Int: Square], pictures: [Picture]) -> [Block] {
    var out: [Block] = []
    var open: [Run] = []

    func close(_ run: Run, at bottom: Int) {
      guard let kind = kind(of: run.color) else { return }
      let scale = 1 / Double(units)
      let north = min(90 - Double(run.top) * scale, WeatherRadarMercator.end)
      let south = max(90 - Double(bottom) * scale, -WeatherRadarMercator.end)
      guard north > south else { return }
      let box = WeatherRadarRectangle(
        level: kind.level, south: south, west: Double(run.left) * scale - 180,
        north: north, east: Double(run.right) * scale - 180)
      out.append(Block(box: box, kind: kind, isFaint: run.color & faint != 0))
    }
    /// Goes on with a new row: a run like the one above it makes that one longer.
    func start(_ runs: [Run], at top: Int) {
      var runs = runs
      var next = 0
      for above in open {
        while next < runs.count, runs[next].left < above.left { next += 1 }
        if next < runs.count, runs[next].left == above.left, runs[next].right == above.right,
           runs[next].color == above.color {
          runs[next].top = above.top
        } else {
          close(above, at: top)
        }
      }
      open = runs
    }
    func veil(from top: Int) {
      start([Run(left: 0, right: around, color: veiled, top: top)], at: top)
    }

    let bands = Dictionary(grouping: squares.keys) { $0 / squaresAround }.sorted { $0.key < $1.key }
    var reached = 0
    for (band, keys) in bands {
      if band * squareUnits > reached { veil(from: reached) }
      let row = keys.sorted().compactMap { key in
        squares[key].map { (left: key % squaresAround * squareUnits, colors: colors(of: $0, key: key, pictures: pictures)) }
      }
      let lines = row.map(\.colors.side).max() ?? 1
      for line in 0..<lines {
        let top = band * squareUnits + line * squareUnits / lines
        var runs: [Run] = []
        func add(_ left: Int, _ right: Int, _ color: Color) {
          if let last = runs.last, last.right == left, last.color == color {
            runs[runs.count - 1].right = right
          } else {
            runs.append(Run(left: left, right: right, color: color, top: top))
          }
        }
        var cursor = 0
        for square in row {
          if square.left > cursor { add(cursor, square.left, veiled) }
          let side = square.colors.side
          let step = squareUnits / side
          let first = line * side / lines * side
          // Cell by cell only where the color changes.
          var column = 0
          while column < side {
            let color = square.colors.cells[first + column]
            let from = column
            repeat { column += 1 } while column < side && square.colors.cells[first + column] == color
            add(square.left + from * step, square.left + column * step, color)
          }
          cursor = square.left + squareUnits
        }
        if cursor < around { add(cursor, around, veiled) }
        start(runs, at: top)
      }
      reached = (band + 1) * squareUnits
    }
    let bottom = squaresDown * squareUnits
    if reached < bottom { veil(from: reached) }
    for run in open { close(run, at: bottom) }
    return out
  }

  /// A square's cells in color, on the finest grid it needs.
  private static func colors(of square: Square, key: Int, pictures: [Picture]) -> (side: Int, cells: [Color]) {
    var side = square.parts
    for choice in square.choices { if let choice { side = max(side, pictures[choice.picture].perSquare) } }
    var cells = [Color](repeating: veiled, count: side * side)
    let (part, size) = (side / square.parts, square.parts)
    for (index, choice) in square.choices.enumerated() {
      guard let choice else { continue }
      let picture = pictures[choice.picture]
      let (cell, grid) = (picture.cell, picture.stored.radar.size)
      // The square's place on the patch, and the side of one of its cells here.
      let down = key / squaresAround * squareUnits - picture.top
      let across = (key % squaresAround * squareUnits - picture.left + around) % around
      let step = squareUnits / side
      let (firstRow, firstColumn) = (index / size * part, index % size * part)
      for i in firstRow..<firstRow + part {
        let row = (down + i * step) / cell * grid
        for j in firstColumn..<firstColumn + part {
          let level = picture.stored.radar.cells[row + (across + j * step) / cell] & 3
          cells[i * side + j] = level != 0 && choice.isFaint ? level | faint : level
        }
      }
    }
    return (side, cells)
  }
}

extension WeatherRadarRectangle {
  fileprivate var middle: MeshWXCoordinate {
    MeshWXCoordinate(latitude: (south + north) / 2, longitude: (west + east) / 2)
  }
}
