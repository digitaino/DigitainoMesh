import Foundation
@testable import MC1Services
import MeshWX
import Testing

@Suite("The warning shown on every screen")
struct WeatherAppWarningTests {
  private typealias P = WeatherPhoneFixture
  private let now = P.now

  private static let tornado: UInt8 = 1
  private static let thunderstorm: UInt8 = 3
  private static let windAdvisory: UInt8 = 18
  private static let tornadoWatch: UInt8 = 2

  /// A square of about 20 km around a point.
  private func square(_ centre: MeshWXCoordinate) -> [MeshWXCoordinate] {
    [(0.1, -0.1), (0.1, 0.1), (-0.1, 0.1), (-0.1, -0.1)].map {
      MeshWXCoordinate(latitude: centre.latitude + $0.0, longitude: centre.longitude + $0.1)
    }
  }

  private func state(
    _ warnings: [(event: UInt8, etn: UInt16, at: MeshWXCoordinate, minutes: Int, tornado: MeshWXTornadoTag)]
  ) -> [UInt16: WeatherBotState] {
    var state = WeatherBotState(botID: P.botID)
    for entry in warnings {
      let warning = MeshWXWarning(
        identity: MeshWXWarningIdentity(event: entry.event, office: 35, etn: entry.etn),
        expiresMinutes: UInt32((now.timeIntervalSince1970 + Double(entry.minutes) * 60) / 60),
        tornado: entry.tornado, polygon: square(entry.at)
      )
      state.warnings[warning.identity] = WeatherStoredWarning(warning: warning, receivedAt: now)
    }
    return [P.botID: state]
  }

  private var here: WeatherWatchedPlace {
    WeatherWatchedPlace(
      id: WeatherWatchedPlace.myLocationID, place: P.place(P.austin), positionAt: now.addingTimeInterval(-60)
    )
  }

  private var dallas: WeatherWatchedPlace {
    WeatherWatchedPlace(id: "dallas", place: P.place(P.dallas, kind: .searched, label: "Dallas, TX"))
  }

  private func all(
    _ states: [UInt16: WeatherBotState], at places: [WeatherWatchedPlace],
    dismissed: Set<WeatherAppWarning.Key> = []
  ) -> [WeatherAppWarning] {
    WeatherAppWarning.all(
      states: states, places: places, dismissed: dismissed, geometry: MeshWXGeometry.shared,
      tables: .shared, now: now
    )
  }

  @Test func `a warning covering the phone is shown and says where`() throws {
    let found = all(state([(Self.tornado, 1, P.austin, 40, .radarIndicated)]), at: [here, dallas])
    let warning = try #require(found.first)
    #expect(found.count == 1)
    #expect(warning.isMyLocation)
    #expect(warning.placeLabel == "Austin, TX")
    #expect(warning.more == 0)
  }

  @Test func `a watched place far away counts too, and the worst warning leads`() {
    let states = state([
      (Self.thunderstorm, 1, P.austin, 20, .none), (Self.tornado, 2, P.dallas, 40, .observed)
    ])
    let found = all(states, at: [here, dallas])
    #expect(found.map(\.placeID) == ["dallas", WeatherWatchedPlace.myLocationID])
    #expect(found.map(\.more) == [1, 1])
    #expect(all(states, at: [here]).map(\.item.identity.etn) == [1])
  }

  @Test func `advisories, watches and warnings elsewhere never follow the user around`() {
    let states = state([
      (Self.windAdvisory, 1, P.austin, 200, .none), (Self.tornadoWatch, 2, P.austin, 200, .none),
      (Self.tornado, 3, P.dallas, 40, .observed)
    ])
    #expect(all(states, at: [here]).isEmpty)
    #expect(all(states, at: []).isEmpty)
  }

  @Test func `an expired warning is not shown, even in the quarter hour its row is kept`() {
    #expect(all(state([(Self.tornado, 1, P.austin, -3, .observed)]), at: [here]).isEmpty)
  }

  @Test func `one warning over two watched places is one banner, for the first`() {
    let home = WeatherWatchedPlace(id: "home", place: P.place(P.austin, kind: .searched, label: "Home"))
    let found = all(state([(Self.tornado, 1, P.austin, 40, .observed)]), at: [here, home])
    #expect(found.map(\.placeID) == [WeatherWatchedPlace.myLocationID])
  }

  @Test func `a dismissed warning stays away until it gets worse`() throws {
    let before = state([(Self.thunderstorm, 1, P.austin, 40, .none)])
    let key = try #require(all(before, at: [here]).first).key
    #expect(all(before, at: [here], dismissed: [key]).isEmpty)
    // The same warning, now with a tornado tag.
    let after = state([(Self.thunderstorm, 1, P.austin, 40, .possible)])
    #expect(all(after, at: [here], dismissed: [key]).count == 1)
  }

  @Test func `yesterday's position is not where the phone is`() {
    var old = here
    old.positionAt = now.addingTimeInterval(-13 * 3600)
    #expect(all(state([(Self.tornado, 1, P.austin, 40, .observed)]), at: [old]).isEmpty)
  }

  @Test func `the phone's position is only worth looking up while a warning is in force`() {
    func any(_ states: [UInt16: WeatherBotState]) -> Bool {
      WeatherAppWarning.isAnyInForce(states: states, tables: .shared, now: now)
    }
    #expect(any(state([(Self.tornado, 1, P.dallas, 40, .observed)])))
    #expect(!any(state([(Self.windAdvisory, 1, P.austin, 40, .none)])))
    #expect(!any(state([(Self.tornado, 1, P.austin, -1, .observed)])))
    #expect(!any([:]))
  }
}
