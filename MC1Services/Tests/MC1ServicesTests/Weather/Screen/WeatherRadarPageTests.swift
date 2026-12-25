import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The square the Map's radar page is about, and what the page says and asks for it
/// (docs/MESHWX_UI.md §18).
@Suite("Weather radar page")
struct WeatherRadarPageTests {
  typealias F = WeatherRadarScreenTests

  static let now = F.taken.addingTimeInterval(120)
  static let closest = MeshWXRadarTile(south: 29, west: -99, zoom: 0)
  static let middle = MeshWXRadarTile(south: 28, west: -100, zoom: 1)
  static let widest = MeshWXRadarTile(south: 28, west: -100, zoom: 2)
  /// The square north of Austin's own, which also contains Austin.
  static let neighbour = MeshWXRadarTile(south: 30, west: -99, zoom: 0)

  static func held(
    _ square: MeshWXRadarTile, minutesOld: UInt32 = 0, bounds: MeshWXRadarBounds? = nil
  ) -> WeatherStoredRadarTile {
    F.tile(
      south: square.south, west: square.west, zoom: square.zoom, takenMinutes: F.takenMinutes - minutesOld,
      bounds: bounds
    )
  }

  static func page(_ square: MeshWXRadarTile, _ tiles: [WeatherStoredRadarTile]) -> WeatherRadarPage {
    .make(square: square, place: F.place(), tiles: tiles, now: now)
  }

  // MARK: - The square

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

  @Test
  func `the page opens on the square of the picture that answers for the place`() {
    func opening(_ tiles: [WeatherStoredRadarTile]) -> MeshWXRadarTile {
      WeatherRadarSquare.opening(place: F.place(), tiles: tiles, now: Self.now)
    }
    #expect(opening([]) == Self.closest)
    #expect(opening([Self.held(Self.middle)]) == Self.middle)
    #expect(opening([Self.held(Self.middle), Self.held(Self.closest)]) == Self.closest)
    #expect(opening([Self.held(Self.neighbour)]) == Self.neighbour)
    // An old picture is still drawn, so it is still the one to open on; past two hours it is nothing.
    #expect(opening([Self.held(Self.widest, minutesOld: 90)]) == Self.widest)
    #expect(opening([Self.held(Self.widest, minutesOld: 119)]) == Self.closest)
  }

  @Test
  func `a square stays while it contains the place, and then keeps its size`() {
    let dallas = F.place(MeshWXCoordinate(latitude: 32.78, longitude: -96.80), label: "Dallas, TX")
    #expect(WeatherRadarSquare.kept(Self.neighbour, place: F.place()) == Self.neighbour)
    #expect(WeatherRadarSquare.kept(Self.middle, place: F.place()) == Self.middle)
    #expect(WeatherRadarSquare.kept(Self.middle, place: dallas) == WeatherRadarSquare.own(dallas, zoom: 1))
    #expect(WeatherRadarSquare.kept(Self.middle, place: dallas) != Self.middle)
  }

  @Test
  func `the steps go out to the widest and back, always to the place's own square`() {
    func further(_ square: MeshWXRadarTile) -> MeshWXRadarTile? {
      WeatherRadarSquare.further(from: square, place: F.place())
    }
    func closer(_ square: MeshWXRadarTile) -> MeshWXRadarTile? {
      WeatherRadarSquare.closer(from: square, place: F.place())
    }
    #expect(further(Self.closest) == Self.middle)
    #expect(further(Self.middle) == Self.widest)
    #expect(further(Self.widest) == nil)
    #expect(closer(Self.widest) == Self.middle)
    #expect(closer(Self.middle) == Self.closest)
    #expect(closer(Self.closest) == nil)
    #expect(further(Self.neighbour) == Self.middle)
    // A held square of zoom 3 can be the one the page opens on.
    let eight = MeshWXRadarTile(south: 24, west: -104, zoom: 3)
    #expect(further(eight) == nil)
    #expect(closer(eight) == Self.widest)
  }

  @Test
  func `the ground without a picture is the square less the picture`() {
    func area(_ boxes: [WeatherRadarRectangle]) -> Double {
      boxes.map { ($0.north - $0.south) * ($0.east - $0.west) }.reduce(0, +)
    }
    let whole = WeatherRadarSquare.uncovered(Self.closest, by: nil)
    #expect(whole == [WeatherRadarRectangle(level: .none, south: 29, west: -99, north: 31, east: -97)])
    #expect(WeatherRadarSquare.uncovered(Self.closest, by: Self.closest).isEmpty)
    // A wider picture lies over all of it.
    #expect(WeatherRadarSquare.uncovered(Self.closest, by: Self.middle).isEmpty)
    // The closest picture inside the next square: 16 square degrees less 4, on all four sides.
    let ring = WeatherRadarSquare.uncovered(Self.middle, by: Self.closest)
    #expect(ring.count == 4)
    #expect(area(ring) == 12)
    // Half covered by the square to the north.
    #expect(WeatherRadarSquare.uncovered(Self.closest, by: Self.neighbour)
      == [WeatherRadarRectangle(level: .none, south: 29, west: -99, north: 30, east: -97)])
    // A picture of somewhere else covers none of it.
    #expect(WeatherRadarSquare.uncovered(
      Self.closest, by: MeshWXRadarTile(south: 40, west: -80, zoom: 0)) == whole)
  }

  // MARK: - The page

  @Test
  func `the square's own picture is shown first, then the best other, then none`() {
    let own = Self.page(Self.middle, [Self.held(Self.closest), Self.held(Self.middle, minutesOld: 30)])
    #expect(own.isOfSquare)
    #expect(own.picture?.stored.tile == Self.middle)
    #expect(own.picture?.age.minutes == 32)

    // One that stops short of the place is still the square's own.
    let short = Self.page(
      Self.closest, [Self.held(Self.closest, bounds: MeshWXRadarBounds(row0: 0, row1: 5, col0: 0, col1: 31))])
    #expect(short.isOfSquare)
    #expect(short.picture?.isPartial == true)
    #expect(short.picture?.summary.here == nil)

    let other = Self.page(Self.middle, [Self.held(Self.closest)])
    #expect(!other.isOfSquare)
    #expect(other.picture?.stored.tile == Self.closest)
    #expect(other.square == Self.middle, "a newer picture of another square changes no size")

    // Zoomed out to a square with no picture, the biggest one held is drawn, not the closest.
    let wide = Self.page(Self.widest, [Self.held(Self.closest), Self.held(Self.middle)])
    #expect(!wide.isOfSquare)
    #expect(wide.picture?.stored.tile == Self.middle)
    // Zoomed in, the next one out.
    let near = Self.page(Self.closest, [Self.held(Self.widest), Self.held(Self.middle)])
    #expect(near.picture?.stored.tile == Self.middle)
    // A size never outranks a newer picture.
    let stale = Self.page(Self.widest, [Self.held(Self.closest), Self.held(Self.middle, minutesOld: 30)])
    #expect(stale.picture?.stored.tile == Self.closest)

    let none = Self.page(Self.closest, [])
    #expect(none.picture == nil)
    #expect(!none.isOfSquare)
    #expect(none.loop == .empty)
    // Past two hours nothing is drawn, and the square keeps its size.
    let gone = Self.page(Self.middle, [Self.held(Self.middle, minutesOld: 119)])
    #expect(gone.picture == nil)
    #expect(gone.square == Self.middle)
  }

  @Test
  func `the loop is the square's own, whatever picture is shown`() {
    let tiles = [Self.held(Self.closest, minutesOld: 15), Self.held(Self.closest)]
    #expect(Self.page(Self.closest, tiles).loop.frames.count == 2)
    #expect(Self.page(Self.middle, tiles).loop == .empty)
  }

  @Test
  func `the page offers the next size out and in`() {
    for tiles in [[], [Self.held(Self.closest, minutesOld: 40), Self.held(Self.widest)]] {
      let middle = Self.page(Self.middle, tiles)
      #expect(middle.further == Self.widest)
      #expect(middle.closer == Self.closest)
      let closest = Self.page(Self.closest, tiles)
      #expect(closest.closer == nil)
      #expect(closest.further == Self.middle)
      let widest = Self.page(Self.widest, tiles)
      #expect(widest.further == nil)
      #expect(widest.closer == Self.middle)
    }
    // A picture of the square next to the place's own one does not change where a step goes.
    let page = Self.page(Self.middle, [Self.held(Self.neighbour)])
    #expect(page.closer == Self.closest)
    #expect(Self.page(Self.neighbour, [Self.held(Self.neighbour)]).further == Self.middle)
  }

  @Test
  func `the ask is always for the square, and renews only the square's own picture`() {
    let request = WeatherRequest.radar(latitude: 30, longitude: -98, zoom: 1)
    #expect(Self.page(Self.middle, []).ask == WeatherRadarAsk(isNewer: false, request: request))
    #expect(Self.page(Self.middle, [Self.held(Self.closest)]).ask
      == WeatherRadarAsk(isNewer: false, request: request))
    #expect(Self.page(Self.middle, [Self.held(Self.middle)]).ask
      == WeatherRadarAsk(isNewer: true, request: request))
  }

  @Test
  func `a picture's own ask names the square of that picture`() {
    for square in [Self.closest, Self.neighbour, Self.widest] {
      let picture = WeatherRadarCard.make(
        place: F.place(), tiles: [Self.held(square)], now: Self.now).picture
      #expect(picture?.ask.isNewer == true)
      #expect(picture?.ask.request.expectedReply == .radar(tile: square))
    }
  }
}
