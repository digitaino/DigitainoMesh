import Foundation

/// The week as one band of temperature (docs/MESHWX_UI.md §21): each day's low and high, joined to
/// the next.
///
/// Only a forecast made of whole days can be drawn as one. A first row that is only tonight is left
/// out of the shape — the page's headline carries tonight's low — and anything else with half a day
/// missing gets the rows instead, because a gap in a band reads as a temperature.
public struct WeatherWeekBand: Sendable, Hashable {
  public struct Day: Sendable, Hashable, Identifiable {
    public var row: WeatherForecastRow
    public var high: Int
    public var low: Int
    public var id: Int { row.id }
  }

  public var days: [Day]
  public var warmest: Int
  public var coldest: Int

  public static let fewestDays = 3
  /// A week of flat weather is still drawn against this many degrees, so two degrees of change do
  /// not look like a heat wave.
  static let leastSpan = 20

  public static func make(_ rows: [WeatherForecastRow]) -> WeatherWeekBand? {
    var rows = rows[...]
    if rows.first?.label == .tonight, rows.first?.highF == nil { rows = rows.dropFirst() }
    let days = rows.compactMap { row -> Day? in
      switch row.label {
      case .today, .tomorrow, .day: break
      case .tonight, .tomorrowNight, .night: return nil
      }
      guard let high = row.highF, let low = row.lowF else { return nil }
      return Day(row: row, high: max(Int(high), Int(low)), low: min(Int(high), Int(low)))
    }
    guard days.count == rows.count, days.count >= fewestDays,
          let warmest = days.map(\.high).max(), let coldest = days.map(\.low).min()
    else { return nil }
    return WeatherWeekBand(days: days, warmest: warmest, coldest: coldest)
  }

  /// Where a temperature sits, 0 at the top of the band's space and 1 at its bottom.
  public func position(of temperature: Int) -> Double {
    let span = Double(max(warmest - coldest, Self.leastSpan))
    let middle = Double(warmest + coldest) / 2
    return min(max((middle + span / 2 - Double(temperature)) / span, 0), 1)
  }

  /// The temperature drawn at a position: what colors the band.
  public func temperature(at position: Double) -> Double {
    let span = Double(max(warmest - coldest, Self.leastSpan))
    return Double(warmest + coldest) / 2 + span / 2 - position * span
  }
}
