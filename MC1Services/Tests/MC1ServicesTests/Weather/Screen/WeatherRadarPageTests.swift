import CoreGraphics
import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// What the Map's radar page says of the ground on screen (docs/MESHWX_UI.md §18).
// One at a time: the long ones would keep the cores from the tests that wait on short timers.
@Suite("Weather radar page", .serialized)
struct WeatherRadarPageTests {
  typealias F = WeatherRadarScreenTests
  typealias G = WeatherRadarGroundTests

  static let now = F.taken.addingTimeInterval(120)
  static let closest = MeshWXRadarTile(south: 29, west: -99, zoom: 0)
  static let middle = MeshWXRadarTile(south: 28, west: -100, zoom: 1)
  static let widest = MeshWXRadarTile(south: 28, west: -100, zoom: 2)
  /// The square north of Austin's own, which also contains Austin.
  static let neighbour = MeshWXRadarTile(south: 30, west: -99, zoom: 0)

  static func held(
    _ square: MeshWXRadarTile, minutesOld: UInt32 = 0, bounds: MeshWXRadarBounds? = nil,
    wet: [(Int, Int, UInt8)] = [], receivedAt: Date = F.taken
  ) -> WeatherStoredRadarTile {
    F.tile(
      south: square.south, west: square.west, zoom: square.zoom, takenMinutes: F.takenMinutes - minutesOld,
      bounds: bounds, wet: wet, receivedAt: receivedAt
    )
  }

  static let austin = WeatherRadarSpot(name: "Austin", coordinate: F.austin, isPlace: true)
  static let houston = WeatherRadarSpot(
    name: "Houston", coordinate: MeshWXCoordinate(latitude: 29.76, longitude: -95.37))
  /// Houston's square of each size.
  static let houstons = [
    MeshWXRadarTile(south: 29, west: -96, zoom: 0), MeshWXRadarTile(south: 28, west: -98, zoom: 1),
    MeshWXRadarTile(south: 24, west: -100, zoom: 2)
  ]
  static let everyCell = (0..<32).flatMap { row in (0..<32).map { (row, $0, UInt8(1)) } }

  /// The page for a view, by default the one at home.
  static func page(
    _ ground: WeatherRadarGround = G.home(), _ tiles: [WeatherStoredRadarTile] = [], spot: WeatherRadarSpot? = austin,
    hasUSPlace: Bool? = nil, now: Date = now
  ) -> WeatherRadarPage {
    .make(
      ground: ground, mosaic: .make(tiles: tiles, now: now), tiles: tiles, place: F.place(), spot: spot,
      hasUSPlace: hasUSPlace, now: now)
  }

  // MARK: - The squares

  @Test
  func `the middle is whole degrees and names the same square`() {
    let places: [(Double, Double)] = [
      (30.267, -97.743), (32.78, -96.80), (35.687, -105.938), (18.22, -66.59), (47.61, -122.33),
      (64.84, -147.72), (-0.4, 0.4)
    ]
    for (latitude, longitude) in places {
      for zoom in 0...3 {
        let square = MeshWXRadarTile.containing(latitude: latitude, longitude: longitude, zoom: zoom)
        let middle = WeatherRadarSquare.middle(square)
        #expect(middle.latitude == middle.latitude.rounded() && middle.longitude == middle.longitude.rounded())
        #expect(MeshWXRadarTile.containing(
          latitude: middle.latitude, longitude: middle.longitude, zoom: zoom) == square)
        #expect(!WeatherRadarCard.ask(square: square).wireText.contains("."))
        #expect(WeatherRadarCard.ask(square: square).expectedReply == .radar(tile: square))
      }
    }
  }

  // MARK: - The middle

  @Test
  func `line 1: a picture in the middle, out of reach, or gray`() {
    let picture = Self.page(G.home(), [Self.held(Self.closest, minutesOld: 10)])
    #expect(picture.picture?.age.minutes == 12 && picture.picture?.stored.tile == Self.closest)
    #expect(Self.page().middle == .gray)
    #expect(Self.page().picture == nil)
    let bounds = MeshWXRadarBounds(row0: 0, row1: 3, col0: 0, col1: 31)
    let short = Self.held(Self.closest, bounds: bounds)
    #expect(Self.page(G.home(), [short]).middle == .outOfReach)
    // Too wide a view has a middle too.
    let far = Self.page(G.view(30, -98, width: 20), [Self.held(Self.closest)])
    #expect(far.isTooWide && far.spot == nil && far.picture != nil && far.aim.button == .zoomIn)
  }

  @Test
  func `the place in the view, and the way home`() {
    let home = Self.page()
    #expect(home.isPlaceInView && !home.offersWayHome)
    let away = Self.page(G.view(29.76, -95.37, width: 1.2))
    #expect(!away.isPlaceInView && away.offersWayHome)
    let far = Self.page(G.view(30.27, -97.74, width: 5))
    #expect(far.isPlaceInView && far.offersWayHome)
  }

  // MARK: - The owner's second complaint

  /// 5.1 b: a wide picture and a sharp one of the same time, and small moves of the map.
  @Test
  func `a sharper picture stays drawn after a small pan`() {
    let sharp = Self.held(Self.closest, wet: [(8, 9, 1), (20, 20, 3), (31, 31, 2)])
    let tiles = [Self.held(Self.middle, wet: Self.everyCell), sharp, Self.held(Self.houstons[1], wet: Self.everyCell)]
    let mosaic = WeatherRadarMosaic.make(tiles: tiles, now: Self.now)
    let patch = WeatherRadarRectangle(Self.closest)
    let cells = mosaic.cells(in: patch)
    #expect(cells.count == 1024)
    for width in [1.0, 1.45, 2.5] {
      let start = G.view(30, -98, width: width)
      for share in [0.05, 0.12, 0.25, 0.5, 0.75, 1, 1.5] {
        for (right, down) in [(1.0, 0.0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)] {
          let view = G.panned(start, right: right * share * 430, down: down * share * 430)
          let page = WeatherRadarPage.make(
            ground: view, mosaic: mosaic, tiles: tiles, place: F.place(), spot: Self.austin, hasUSPlace: true, now: Self.now)
          if Self.closest.holds(view.middle) {
            #expect(page.picture?.stored == sharp && page.picture?.age.minutes == 2 && page.spot == Self.austin)
          }
          // What is on the map comes from the pictures alone, and every cell of the sharp one in the view is.
          #expect(WeatherRadarMosaic.make(tiles: tiles, now: Self.now).cells(in: patch) == cells)
          for point in view.points where Self.closest.holds(point) { #expect(mosaic.picture(at: point) == sharp) }
        }
      }
    }
  }

  // MARK: - The reading

  /// The first cells of a picture, row by row, at one level: 51 of the 1,024 are under a twentieth, 52 over.
  static func cells(_ count: Int, _ level: UInt8, from first: Int = 0) -> [(Int, Int, UInt8)] {
    (first..<first + count).map { ($0 / 32, $0 % 32, level) }
  }

  /// A view all over one picture, and nothing of the place in it.
  static func reading(_ wet: [(Int, Int, UInt8)], hasUSPlace: Bool? = true) -> WeatherRadarPage.Reading? {
    page(onAustins, [held(closest, wet: wet)], spot: nil, hasUSPlace: hasUSPlace).reading
  }

  /// A view of just the patch round Austin, from edge to edge.
  static let onAustins: WeatherRadarGround = {
    let up = (WeatherRadarMercator.up(31) + WeatherRadarMercator.up(29)) / 2
    let tall = WeatherRadarMercator.up(31) - WeatherRadarMercator.up(29)
    return .flat(
      middle: MeshWXCoordinate(latitude: WeatherRadarMercator.latitude(up), longitude: -98), pointsPerDegree: 200,
      size: CGSize(width: 400, height: 200 * tall - 1e-6))
  }()

  private struct Missing: Error {}

  private static func place(_ page: WeatherRadarPage) throws -> (summary: WeatherRadarSummary, isAreaDry: Bool) {
    guard case let .place(summary, name, isAreaDry)? = page.reading else { throw Missing() }
    #expect(name == "Austin")
    return (summary, isAreaDry)
  }

  @Test
  func `without a picture in the view there is no reading`() {
    #expect(Self.page().reading == nil)
    #expect(Self.page(G.home(), [Self.held(Self.houstons[0], wet: Self.everyCell)]).reading == nil)
  }

  @Test
  func `near the place it is measured from the place, and only cells in the view count`() throws {
    // Light just north of Austin, and heavy in the patch's south-western corner, off the home view.
    let tile = Self.held(Self.closest, wet: [(6, 20, 1), (31, 0, 3)])
    let home = try Self.place(Self.page(G.home(), [tile]))
    #expect(home.summary.here == MeshWXRadarLevel.none && home.summary.nearest?.level == .light)
    #expect(home.summary.nearestHeavy == nil && !home.isAreaDry)
    #expect(WeatherRadarSummary.make(tile: tile, coordinate: F.austin).nearestHeavy != nil)
    // With all of the patch on screen the heavy one counts.
    #expect(try Self.place(Self.page(Self.onAustins, [tile])).summary.nearestHeavy?.level == .heavy)
    let wet = try Self.place(Self.page(G.home(), [Self.held(Self.closest, wet: Self.everyCell)]))
    #expect(wet.summary.here == .light)
  }

  @Test
  func `a dry view at the place says so of the area only with next to no gray`() throws {
    let dry = try Self.place(Self.page(G.home(), [Self.held(Self.closest)]))
    #expect(dry.summary.isAllDry && dry.isAreaDry)
    let panned = Self.page(G.panned(G.home(), right: 80), [Self.held(Self.closest)])
    #expect(panned.hasGray)
    let part = try Self.place(panned)
    #expect(part.summary.nearest == nil && !part.isAreaDry)
  }

  @Test
  func `over a quarter gray, the nearest precipitation is not known`() throws {
    for level in [UInt8(1), 3] {
      let tile = Self.held(Self.closest, wet: [(20, 28, level)])
      let some = Self.page(G.panned(G.home(), right: 80), [tile])
      #expect(some.grayShare < 0.25)
      #expect(try Self.place(some).summary.nearest != nil)
      let much = Self.page(G.panned(G.home(), right: 180), [tile])
      #expect(much.grayShare > 0.25)
      let summary = try Self.place(much).summary
      #expect(summary.nearest == nil)
      // Heavy precipitation is still told of.
      #expect((summary.nearestHeavy != nil) == (level == 3))
    }
  }

  @Test
  func `gray never counts as dry`() {
    // An eastern neighbor of Austin's patch is missing.
    let view = G.view(30, -97.2, width: 1.2)
    let page = Self.page(view, [Self.held(Self.closest)], spot: nil, hasUSPlace: true)
    #expect(page.grayShare > 0.3 && page.reading == .noneKnown)
    #expect(Self.reading([]) == .area(.none))
    // The share of the wet ground is of the known ground alone: all of it is wet here.
    let wet = Self.page(view, [Self.held(Self.closest, wet: Self.everyCell.map { ($0.0, $0.1, 3) })], spot: nil, hasUSPlace: true)
    #expect(wet.reading == .area(.heavy))
  }

  @Test
  func `without the search's answer nothing is said of dry ground over the sea`() {
    #expect(Self.reading([], hasUSPlace: nil) == nil)
    #expect(Self.reading([], hasUSPlace: false) == .farOut)
    #expect(Self.reading([(3, 3, 1)], hasUSPlace: nil) == .area(.little), "rain is rain")
    #expect(Self.reading([(3, 3, 1)], hasUSPlace: false) == .area(.little))
    // A name in the view says there is a place.
    let tiles = [Self.held(Self.houstons[0])]
    let named = Self.page(G.view(29.9, -95.2, width: 1.2), tiles, spot: Self.houston)
    #expect(named.reading == .area(.none))
    // The old title of a view that has gone elsewhere does not.
    #expect(Self.page(Self.onAustins, [Self.held(Self.closest)], spot: Self.houston).reading == nil)
    // Too wide a view is not searched.
    #expect(Self.page(G.view(30, -98, width: 20), tiles).reading == .noneKnown)
  }

  @Test
  func `one light cell is a little precipitation`() {
    #expect(Self.reading([(3, 3, 1)]) == .area(.little))
    #expect(Self.reading(Self.cells(50, 2, from: 512)) == .area(.little))
    #expect(Self.reading(Self.cells(53, 1, from: 512)) == .area(.light))
  }

  @Test
  func `heavy precipitation is always named, on under a twentieth as a small part`() {
    #expect(Self.reading([(3, 3, 3)]) == .area(.heavySpot))
    #expect(Self.reading(Self.cells(50, 3, from: 512)) == .area(.heavySpot))
    #expect(Self.reading(Self.cells(53, 3, from: 512)) == .area(.heavy))
    #expect(Self.reading(Self.cells(40, 3) + Self.cells(984, 2, from: 40)) == .area(.heavySpot))
  }

  @Test
  func `moderate on at least a tenth of the wet ground is moderate, else light`() {
    #expect(Self.reading(Self.cells(12, 2) + Self.cells(90, 1, from: 12)) == .area(.moderate))
    #expect(Self.reading(Self.cells(9, 2) + Self.cells(100, 1, from: 9)) == .area(.light))
    #expect(Self.reading(Self.everyCell) == .area(.light))
  }

  /// A wide picture's cell is sixteen of a sharp one's.
  @Test
  func `shares count ground and not cells`() {
    // The west half of the view is wide and wet with moderate, the east sharp and wet with light.
    let west = MeshWXRadarTile(south: 28, west: -106, zoom: 2)
    let view = G.view(30, -98, width: 1)
    let moderate = Self.held(west, wet: Self.everyCell.map { ($0.0, $0.1, 2) })
    let light = Self.held(MeshWXRadarTile(south: 29, west: -98, zoom: 0), wet: Self.everyCell)
    #expect(Self.page(view, [moderate, light], spot: nil).reading == .area(.moderate))
  }

  // MARK: - Old ground

  @Test
  func `some old from a quarter`() {
    let east = MeshWXRadarTile(south: 29, west: -97, zoom: 0)
    var said: [Bool] = []
    for step in 0...20 {
      let view = G.view(30, -97.6 + Double(step) / 40, width: 1.2)
      let page = Self.page(view, [Self.held(Self.closest), Self.held(east, minutesOld: 40)])
      #expect(page.hasSomeOld == (page.aim.oldShare >= 0.25))
      #expect(page.isPartlyOld == (page.aim.oldShare >= 0.25 && page.picture?.age.isOld == false))
      said.append(page.hasSomeOld)
    }
    #expect(said.first == false && said.last == true)
    // Of the ground with a picture, and not of the view.
    let alone = Self.page(G.view(30, -96.95 + 1.9, width: 1.2), [Self.held(east, minutesOld: 40)])
    #expect(alone.hasSomeOld)
    #expect(!Self.page().hasSomeOld && !Self.page().isPartlyOld)
  }

  // MARK: - The last hour

  @Test
  func `the hour is that of the picture at the middle, if it covers half of the view`() {
    let tiles = [Self.held(Self.closest), Self.held(Self.closest, minutesOld: 15), Self.held(Self.houstons[1])]
    let home = Self.page(G.home(), tiles)
    #expect(home.hourTile == Self.closest && home.hour.frames.count == 2)
    #expect(Self.page(G.view(30, -98, width: 1.8), tiles).hourTile == Self.closest)
    // Half as wide as the view, and shorter than it.
    let far = Self.page(G.view(30, -98, width: 4), tiles)
    #expect(far.picture?.stored.tile == Self.closest && far.hourTile == nil && far.hour == .empty)
    #expect(Self.page(G.view(29.76, -95.37, width: 1.2), tiles).hourTile == Self.houstons[1])
    #expect(Self.page().hourTile == nil)
  }

  @Test
  func `the hour can be asked for beside a fresh picture, until it is all here`() {
    let hour = [0, 15, 30, 45, 60].map { Self.held(Self.closest, minutesOld: $0) }
    let one = Self.page(G.home(), [hour[0]])
    #expect(one.aim.button == .upToDate && one.hourTile == Self.closest && !one.offersPlay)
    let four = Self.page(G.home(), Array(hour.dropLast()))
    #expect(four.hourTile == Self.closest && four.offersPlay)
    let five = Self.page(G.home(), hour)
    #expect(five.hourTile == nil && five.hour == .empty && five.run?.marks.count == 5)
  }

  @Test
  func `no hour of a 16 degree picture`() {
    let page = Self.page(
      G.home(), [Self.held(MeshWXRadarTile.containing(latitude: 30, longitude: -98, zoom: 3))])
    #expect(page.picture != nil && page.hourTile == nil)
  }
}
