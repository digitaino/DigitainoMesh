@testable import MC1
import MC1Services
import MeshWX
import Testing

/// What the alert map frames: what was chosen, and never what happens to be shaded.
@Suite("Weather map bounds")
struct WeatherMapBoundsTests {
  private func bounds(_ states: [String], isWholeCountry: Bool = false) async -> WeatherMapBounds {
    await MeshWXGeometry.shared.preload()
    return .make(
      selection: WeatherAreaSelection(isWholeCountry: isWholeCountry, states: states), tables: .shared, geometry: .shared
    )
  }

  @Test func `one state fills the map`() async {
    let texas = await bounds(["TX"])
    #expect((25...25.9).contains(texas.minLatitude))
    #expect((36.5...37.3).contains(texas.maxLatitude))
    #expect((-107.6 ... -106.6).contains(texas.minLongitude))
    #expect((-93.6 ... -92.6).contains(texas.maxLongitude))
  }

  @Test func `several states are framed together`() async {
    let one = await bounds(["TX"])
    let two = await bounds(["OK", "TX"])
    #expect(two.minLatitude <= one.minLatitude + 0.1)
    #expect(two.maxLatitude > one.maxLatitude)
  }

  @Test func `the whole country is the lower 48, and so is a choice of nothing`() async {
    #expect(await bounds(["TX"], isWholeCountry: true) == .lower48)
    #expect(await bounds([]) == .lower48)
  }

  @Test func `Alaska is not a map of the world`() async {
    let alaska = await bounds(["AK"])
    #expect(alaska.maxLongitude < -125)
    #expect(alaska.minLongitude >= -180)
  }

  @Test func `the map frames the choice, and the alert while one is open`() async {
    let texas = await bounds(["TX"])
    let identity = MeshWXWarningIdentity(event: 22, office: 35, etn: 1)
    var key = WeatherMapSceneKey(
      alerts: [], mapOnly: [WeatherMapList.MapOnly(event: 22, codes: ["TXC453"], builtAt: .distantPast)], isMapOld: false,
      selection: WeatherAreaSelection(isWholeCountry: false, states: ["TX"]), showsAlerts: true,
      subject: WeatherMapSubject(pageID: "here", focus: .list)
    )
    #expect(WeatherMapScene.make(key, tables: .shared, geometry: .shared).bounds == texas)
    // An alert that is no longer held leaves the map on the choice, not on nothing.
    key.subject = WeatherMapSubject(pageID: "here", focus: .alert(identity))
    #expect(WeatherMapScene.make(key, tables: .shared, geometry: .shared).bounds == texas)
    key.subject = WeatherMapSubject(pageID: "here", focus: .mapOnly(event: 22, area: "TXC453"))
    let county = WeatherMapScene.make(key, tables: .shared, geometry: .shared).bounds
    #expect(county.map { $0.maxLatitude - $0.minLatitude < 1.5 } == true)
    #expect(county.map { ($0.minLatitude...$0.maxLatitude).contains(30.27) } == true)
  }

  @Test func `a tap finds what is under it, and bare ground finds nothing`() async {
    await MeshWXGeometry.shared.preload()
    let shaded = [WeatherMapList.MapOnly(event: 22, codes: ["TXC453"], builtAt: .distantPast)]
    func hit(_ latitude: Double, _ longitude: Double) -> WeatherMapFocus? {
      WeatherMapScene.hit(
        MeshWXCoordinate(latitude: latitude, longitude: longitude), alerts: [], mapOnly: shaded, tables: .shared, geometry: .shared
      )
    }
    #expect(hit(30.27, -97.74) == .mapOnly(event: 22, area: "TXC453"))
    #expect(hit(33.5, -101.8) == nil)
  }
}
