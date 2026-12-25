import Foundation
import MeshWX

/// What a tap on Get brings, and what the button says (docs/MESHWX_UI.md §18.2).
///
/// Worked out from the ground on screen and what is drawn on it: for the words at rest, and once more at the
/// tap from the map as it then is.
public struct WeatherRadarAim: Sendable, Hashable {
  public enum Button: Sendable, Hashable {
    /// The view is too wide for the largest patch: off, without a cost.
    case zoomIn
    /// Radar for ground without a picture.
    case here
    /// A picture with smaller cells than the one in the middle.
    case sharper
    /// A newer copy.
    case newer
    /// There is nothing to get: off, without a cost.
    case upToDate
  }

  /// What the weather radio said to an ask of this phone for one picture: an answer or a refusal, never a
  /// silence. Asks for a last hour are not among them.
  public struct Answer: Sendable, Hashable {
    public var tile: MeshWXRadarTile
    public var at: Date
    /// It refused because it has no picture there (reason 0).
    public var isNoPicture: Bool

    public init(tile: MeshWXRadarTile, at: Date, isNoPicture: Bool) {
      self.tile = tile
      self.at = at
      self.isNoPicture = isNoPicture
    }
  }

  /// The part of a patch's span the side of the view may take before the next size is asked for, and past the
  /// largest size none.
  public static let reach = 0.8
  /// The part of the view a smaller patch has to cover to be asked for again as it is.
  public static let keepsDetail = 0.75
  /// The part of the view that has to be gray before the tap goes there.
  public static let leastGray = 0.02
  /// From this part the gray is the reason to tap, and no smaller patch may leave more.
  public static let muchGray = 0.25
  /// From this part of the view, old ground is a reason to tap.
  public static let muchOld = 0.25
  /// Minutes from which there is likely a newer picture than the one held.
  public static let renewFromMinutes = 15
  /// Minutes for which a patch the radio has no picture of is not asked for by itself.
  public static let refusedForMinutes = 15
  /// Minutes for which another tap for the very patch would bring the same again.
  public static let plainForMinutes = 5

  /// The patch asked for; nil when the button is off.
  public var tile: MeshWXRadarTile?
  public var button: Button
  /// Whether the button invites the tap. A plain one works too.
  public var isFilled: Bool
  /// The part of the view without a picture that a tap could bring one for.
  public var grayShare: Double
  /// The part of the view drawn from old pictures.
  public var oldShare: Double
  /// The middle has no picture, and a recent one of its patch says the radar does not reach it.
  public var isOutOfReach: Bool
  /// The middle's picture is of a larger patch than this scale asks for, whether or not a smaller one is
  /// offered.
  public var isMiddleCoarse: Bool

  /// The ask, by the middle of the patch and never the phone's position. Nil when the button is off.
  public var request: WeatherRequest? { tile.map(WeatherRadarCard.ask) }

  /// The patch size for a view, from its scale and latitude alone, so that one scale has one sharpness
  /// wherever the grid falls. Nil when the view is too wide.
  public static func size(for ground: WeatherRadarGround) -> Int? { size(side: ground.side) }

  static func size(side: Double) -> Int? {
    (WeatherRadarSquare.closest...WeatherRadarSquare.widest).first { zoom in
      side <= reach * MeshWXRadarTile(south: 0, west: 0, zoom: zoom).spanDegrees
    }
  }

  /// - Parameters:
  ///   - tiles: all held pictures. The mosaic is made of the same ones.
  ///   - pending: the patches being asked for.
  ///   - answers: what became of this phone's asks in the last quarter of an hour.
  public static func make(
    ground: WeatherRadarGround, mosaic: WeatherRadarMosaic, tiles: [WeatherStoredRadarTile],
    pending: [MeshWXRadarTile] = [], answers: [Answer] = [], now: Date
  ) -> WeatherRadarAim {
    let size = size(for: ground)
    let view = View(ground: ground, mosaic: mosaic, tiles: tiles, size: size, now: now)
    var aim = WeatherRadarAim(
      tile: nil, button: .zoomIn, isFilled: false, grayShare: view.share(.gray), oldShare: view.share(.old),
      isOutOfReach: view.middleBeyond != nil, isMiddleCoarse: false)
    guard let size, let own = WeatherRadarSquare.round(ground.middle, zoom: size) else { return aim }

    func isLeftOut(_ patch: MeshWXRadarTile) -> Bool {
      if pending.contains(patch) { return true }
      if answers.contains(where: { $0.tile == patch && $0.isNoPicture && isRecent($0, refusedForMinutes, now) }) {
        return true
      }
      return WeatherRadarPick.held(patch, tiles: tiles, now: now).map { age($0, now) < renewFromMinutes } ?? false
    }
    func take(_ patch: MeshWXRadarTile, _ button: Button, isFilled: Bool) -> WeatherRadarAim {
      aim.tile = patch
      aim.button = button
      aim.isFilled = isFilled && !answers.contains { $0.tile == patch && isRecent($0, plainForMinutes, now) }
      return aim
    }
    /// The first size, from the smallest that has a recent picture on screen, whose patch leaves little of
    /// the view gray, or `old`; else the scale's own size.
    func filling(old: Bool = false, patch: (Int) -> MeshWXRadarTile?) -> MeshWXRadarTile? {
      for smaller in (view.sharpest ?? size)..<max(size, view.sharpest ?? size) {
        if let patch = patch(smaller), !isLeftOut(patch), view.share(old: old, outside: patch) <= muchGray {
          return patch
        }
      }
      return patch(size)
    }
    /// The lattice's patch of a size with the most such ground, then the nearest to the middle, then the
    /// southern, then the western.
    func most(_ wanted: Ground, _ zoom: Int) -> MeshWXRadarTile? {
      var counts: [MeshWXRadarTile: Int] = [:]
      for (corner, count) in view.corners(of: wanted, zoom: zoom) {
        for patch in WeatherRadarSquare.all(over: corner, zoom: zoom) { counts[patch, default: 0] += count }
      }
      return counts.filter { !isLeftOut($0.key) }.min { lhs, rhs in
        if lhs.value != rhs.value { return lhs.value > rhs.value }
        let (left, right) = (away(lhs.key), away(rhs.key))
        if left != right { return left < right }
        return (lhs.key.south, lhs.key.west) < (rhs.key.south, rhs.key.west)
      }?.key
    }
    func away(_ patch: MeshWXRadarTile) -> Double {
      WeatherGeo.kilometres(ground.middle, WeatherRadarSquare.middle(patch))
    }
    /// The picture that has the middle, as it is: a smaller patch that covers most of the view stays.
    func again(_ picture: WeatherStoredRadarTile) -> MeshWXRadarTile {
      picture.tile.zoom < size && ground.share(of: picture.tile) >= keepsDetail ? picture.tile : own
    }
    func hasArrived(_ picture: WeatherStoredRadarTile) -> Bool {
      now.timeIntervalSince(picture.receivedAt) >= Double(renewFromMinutes) * 60
    }

    guard let middle = view.middle ?? view.middleBeyond else {
      let patch = filling { WeatherRadarSquare.round(ground.middle, zoom: $0) } ?? own
      return take(patch, .here, isFilled: true)
    }
    aim.isMiddleCoarse = view.middle.map { $0.tile.zoom > size } ?? false
    if aim.isMiddleCoarse, !isLeftOut(own) { return take(own, .sharper, isFilled: true) }
    let minutes = age(middle, now)
    if minutes >= WeatherRadarAge.oldFromMinutes {
      return take(again(middle), .newer, isFilled: hasArrived(middle))
    }
    if aim.grayShare >= leastGray, let patch = filling(patch: { most(.gray, $0) }) {
      return take(patch, .here, isFilled: aim.grayShare >= muchGray)
    }
    if aim.oldShare >= muchOld, let patch = filling(old: true, patch: { most(.old, $0) }) {
      return take(patch, .newer, isFilled: true)
    }
    if minutes >= renewFromMinutes {
      return take(again(middle), .newer, isFilled: hasArrived(middle))
    }
    aim.button = .upToDate
    return aim
  }

  private static func age(_ stored: WeatherStoredRadarTile, _ now: Date) -> Int {
    WeatherRadarAge.make(takenMinutes: stored.takenMinutes, now: now).minutes
  }

  private static func isRecent(_ answer: Answer, _ minutes: Int, _ now: Date) -> Bool {
    now.timeIntervalSince(answer.at) < Double(minutes) * 60
  }

  // MARK: - What is on screen

  private enum Ground {
    /// No picture, and a tap could bring one.
    case gray
    /// No picture, and a recent one of a patch over it says the radar does not reach it.
    case beyond
    case recent, old
  }

  /// What is drawn at each point of the view.
  private struct View {
    let ground: WeatherRadarGround
    /// One to each of the ground's points.
    let grounds: [Ground]
    /// The picture drawn in the middle.
    let middle: WeatherStoredRadarTile?
    /// The newest picture whose patch has the middle and that did not reach it, when none is drawn there.
    let middleBeyond: WeatherStoredRadarTile?
    /// The smallest size with a recent picture drawn anywhere in the view.
    let sharpest: Int?

    init(
      ground: WeatherRadarGround, mosaic: WeatherRadarMosaic, tiles: [WeatherStoredRadarTile], size: Int?, now: Date
    ) {
      func isOld(_ stored: WeatherStoredRadarTile) -> Bool {
        WeatherRadarAge.make(takenMinutes: stored.takenMinutes, now: now).isOld
      }
      let drawable = mosaic.drawable.map { (isOld: isOld($0), zoom: $0.tile.zoom) }
      let partial = tiles.filter { $0.radar.bounds != nil && $0.tile.zoom == size && !isOld($0) }
        .sorted { WeatherRadarMosaic.isNewer($0, than: $1) }
      func beyond(_ point: MeshWXCoordinate) -> WeatherStoredRadarTile? {
        partial.first { $0.tile.holds(point) && !$0.knownGround.holds(point) }
      }
      self.ground = ground
      middle = mosaic.picture(at: ground.middle)
      middleBeyond = middle == nil ? beyond(ground.middle) : nil
      var sharpest: Int?
      grounds = ground.points.map { point in
        guard let drawn = mosaic.index(at: point).map({ drawable[$0] }) else {
          return partial.isEmpty || beyond(point) == nil ? .gray : .beyond
        }
        if drawn.isOld { return .old }
        sharpest = min(sharpest ?? drawn.zoom, drawn.zoom)
        return .recent
      }
      self.sharpest = sharpest
    }

    func share(_ wanted: Ground) -> Double {
      grounds.isEmpty ? 0 : Double(grounds.count { $0 == wanted }) / Double(grounds.count)
    }

    /// The part of the view that would still be gray, or `old`, with a picture of this patch.
    func share(old: Bool, outside patch: MeshWXRadarTile) -> Double {
      guard !grounds.isEmpty else { return 0 }
      let left = zip(ground.points, grounds).count { point, what in
        (what == .gray || (old && what == .old)) && !patch.holds(point)
      }
      return Double(left) / Double(grounds.count)
    }

    /// How many points of such ground lie in each mesh of the lattice, by the mesh's south-western corner. Every
    /// patch is made of whole meshes.
    func corners(of wanted: Ground, zoom: Int) -> [(corner: MeshWXCoordinate, count: Int)] {
      let step = Double(1 << zoom)
      // From 92 south, a line of the lattice at every size.
      var counts: [Int: Int] = [:]
      for (point, what) in zip(ground.points, grounds) where what == wanted {
        let (row, column) = (Int((point.latitude + 92) / step), Int((point.longitude + 180) / step))
        counts[row * 360 + column, default: 0] += 1
      }
      return counts.map { key, count in
        (MeshWXCoordinate(latitude: Double(key / 360) * step - 92, longitude: Double(key % 360) * step - 180), count)
      }
    }
  }
}
