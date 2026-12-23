import Foundation
@testable import MC1Services
import MeshWX
import Testing

@Suite("The week as a band")
struct WeatherWeekBandTests {
  private static let day = Date(timeIntervalSince1970: 1_798_005_600)

  private func row(_ id: Int, _ label: WeatherForecastRow.Label, _ high: Int8?, _ low: Int8?) -> WeatherForecastRow {
    WeatherForecastRow(
      id: id, label: label, highF: high, lowF: low, popPercent: nil, popIsNight: false, sky: .clear,
      isNightIcon: false, thunder: false, wintry: false, windy: false, fog: false, windDirection: .north, windMph: 0
    )
  }

  /// Austin, 23 December 2026.
  private var austin: [WeatherForecastRow] {
    [
      row(0, .today, 56, 31), row(1, .tomorrow, 56, 32), row(2, .day(Self.day), 63, 45),
      row(3, .day(Self.day), 72, 42), row(4, .day(Self.day), 63, 36)
    ]
  }

  @Test func `whole days make a band from the coldest low to the warmest high`() throws {
    let band = try #require(WeatherWeekBand.make(austin))
    #expect(band.days.count == 5)
    #expect(band.warmest == 72)
    #expect(band.coldest == 31)
    #expect(band.position(of: 72) == 0)
    #expect(band.position(of: 31) == 1)
    #expect(band.temperature(at: 0) == 72)
    #expect(band.temperature(at: 1) == 31)
  }

  @Test func `tonight on its own leads the page, not the band`() throws {
    let evening = [row(0, .tonight, nil, 31)] + austin.dropFirst()
    let band = try #require(WeatherWeekBand.make(evening))
    #expect(band.days.map(\.low) == [32, 45, 42, 36])
  }

  @Test func `half a day anywhere else, a night row or too few days fall back to rows`() {
    var holed = austin
    holed[2].lowF = nil
    #expect(WeatherWeekBand.make(holed) == nil)
    #expect(WeatherWeekBand.make(austin + [row(5, .night(Self.day), nil, 40)]) == nil)
    #expect(WeatherWeekBand.make(Array(austin.prefix(2))) == nil)
    #expect(WeatherWeekBand.make([]) == nil)
  }

  @Test func `a flat week is not stretched into a dramatic one`() throws {
    let flat = (0..<4).map { row($0, .day(Self.day), 72, 68) }
    let band = try #require(WeatherWeekBand.make(flat))
    #expect(band.position(of: 72) == 0.4)
    #expect(band.position(of: 68) == 0.6)
  }
}
