import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// One list from two sources: what the bot pushed and what a map shades (docs/MESHWX_UI.md §23).
@Suite("The list beside the map")
struct WeatherMapListTests {
  private typealias F = WeatherFixture
  private let tables = MeshWXTables.shared
  private let texas = WeatherAreaSelection(isWholeCountry: false, states: ["TX"])

  private func picture(_ packets: [MeshWXMessage]) -> WeatherAlertMapPicture {
    var state = WeatherBotState(botID: F.botID)
    for (step, packet) in packets.enumerated() {
      var heardAt = F.t0
      if case let .areaSweep(sweep) = packet.payload { heardAt = max(heardAt, Date(unixMinutes: sweep.builtMinutes)) }
      _ = WeatherStateReducer.apply(packet, to: &state, receivedAt: heardAt.addingTimeInterval(Double(step)))
    }
    return .make(sweeps: state.areaSweeps, states: tables.states, now: F.t0)
  }

  private func alert(
    event: UInt8, areas: [MeshWXAreaRun], placement: WeatherAlertPlacement = .elsewhere, kind: WeatherAlertItem.Kind = .active
  ) -> WeatherAlertItem {
    let warning = MeshWXWarning(
      identity: MeshWXWarningIdentity(event: event, office: 35, etn: 1), expiresMinutes: F.t0Minutes + 60, areas: areas
    )
    return WeatherAlertItem(
      identity: warning.identity, warning: warning, kind: kind, placement: placement, rank: 5, botIDs: [F.botID], receivedAt: F.t0
    )
  }

  private func list(
    _ alerts: [WeatherAlertItem] = [], _ picture: WeatherAlertMapPicture, _ selection: WeatherAreaSelection,
    now: Date = WeatherFixture.t0
  ) -> WeatherMapList {
    .make(alerts: alerts, picture: picture, selection: selection, now: now, tables: tables, geometry: .shared)
  }

  private func run(_ entry: MeshWXAreaSweep.Entry) -> MeshWXAreaRun {
    MeshWXAreaRun(stateIndex: entry.stateIndex, isCounty: entry.isCounty, start: entry.start, run: entry.run)
  }

  private var national: WeatherAlertMapPicture {
    picture([F.areaSweep(seq: 1, group: 1, index: 0, total: 1, entries: [F.texasSweepEntry, F.montanaSweepEntry])])
  }

  @Test func `only the chosen states are listed and counted`() {
    let found = list([], national, texas)
    #expect(found.mapOnly.map(\.event) == [F.texasSweepEntry.event])
    #expect(found.mapOnly.first?.codes == F.texasSweepEntry.ugcCodes(states: tables.states))
    #expect(found.count == 1)
    #expect(found.statesWithoutMap.isEmpty)
    #expect(list([], national, .wholeCountry).count == 2)
  }

  @Test func `an alert this phone holds is not listed again off the map`() {
    let held = alert(event: F.texasSweepEntry.event, areas: [run(F.texasSweepEntry)])
    let found = list([held], national, texas)
    #expect(found.alerts == [held])
    #expect(found.mapOnly.isEmpty)
    #expect(found.count == 1)
  }

  @Test func `one that has ended takes its shading with it`() {
    let ended = alert(
      event: F.texasSweepEntry.event, areas: [run(F.texasSweepEntry)], kind: .ended(endedAt: F.t0, botID: F.botID)
    )
    let found = list([ended], national, texas)
    #expect(found.mapOnly.isEmpty)
    #expect(found.count == 0)
  }

  @Test func `the same areas under another kind of alert stay on the list`() {
    let other = alert(event: F.texasSweepEntry.event &+ 1, areas: [run(F.texasSweepEntry)])
    #expect(list([other], national, texas).count == 2)
  }

  @Test func `no choice of states hides what covers the place`() {
    let texan = [run(F.texasSweepEntry)]
    let montana = WeatherAreaSelection(isWholeCountry: false, states: ["MT"])
    #expect(list([alert(event: 1, areas: texan)], national, montana).alerts.isEmpty)
    for placement in [WeatherAlertPlacement.here, .near(kilometres: 9, direction: .north), .checking, .unplaced] {
      #expect(list([alert(event: 1, areas: texan, placement: placement)], national, montana).alerts.count == 1)
    }
  }

  @Test func `a chosen state nothing speaks for is named, not called calm`() {
    let scoped = picture([
      F.areaSweep(seq: 1, group: 1, index: 0, total: 1, entries: [F.texasSweepEntry], scope: [F.texasState])
    ])
    let both = WeatherAreaSelection(isWholeCountry: false, states: ["MT", "TX"])
    #expect(list([], scoped, both).statesWithoutMap == ["MT"])
    let nothing = list([], .empty, texas)
    #expect(nothing.statesWithoutMap == ["TX"])
    #expect(nothing.mapBuiltAt == nil)
    #expect(!nothing.isMapOld(now: F.t0))
  }

  @Test func `a storm warning is not believed off a map older than any storm warning lasts`() throws {
    func entry(_ code: String) throws -> MeshWXAreaSweep.Entry {
      let event = try #require((0...255).map(UInt8.init).first { tables.vtec(for: $0) == code })
      return MeshWXAreaSweep.Entry(event: event, stateIndex: F.texasState, isCounty: true, start: 453, run: 1)
    }
    let tornado = try entry("TO.W")
    let freeze = try MeshWXAreaSweep.Entry(
      event: entry("FZ.W").event, stateIndex: F.texasState, isCounty: false, start: 192, run: 1
    )
    let map = picture([F.areaSweep(seq: 1, group: 1, index: 0, total: 1, entries: [tornado, freeze])])
    let built = try #require(map.parts.first?.builtAt)
    #expect(list([], map, texas, now: built.addingTimeInterval(3600)).mapOnly.map(\.event) == [tornado.event, freeze.event])
    #expect(list([], map, texas, now: built.addingTimeInterval(4 * 3600)).mapOnly.map(\.event) == [freeze.event])
  }

  @Test func `a map is old from three hours`() throws {
    let found = list([], national, texas)
    let built = try #require(found.mapBuiltAt)
    #expect(!found.isMapOld(now: built.addingTimeInterval(2 * 3600)))
    #expect(found.isMapOld(now: built.addingTimeInterval(3 * 3600)))
  }
}
