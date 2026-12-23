import MC1Services
import MeshWX
import SwiftUI

/// "This week" (docs/MESHWX_UI.md §21): highs and lows as one band that rises and falls, colored by
/// temperature, with each day's sky under it. The rows, the point the forecast is for and where it
/// came from are one tap away (`WeatherForecastDetailView`).
struct WeatherWeekBandView: View {
  let band: WeatherWeekBand

  @ScaledMetric(relativeTo: .subheadline) private var labelHeight: CGFloat = 22
  private let shapeHeight: CGFloat = 104

  var body: some View {
    VStack(spacing: 6) {
      GeometryReader { proxy in
        let step = proxy.size.width / CGFloat(band.days.count)
        ZStack(alignment: .topLeading) {
          shape(step: step)
          ForEach(Array(band.days.enumerated()), id: \.element.id) { index, day in
            let x = (CGFloat(index) + 0.5) * step
            Text(degrees(day.high))
              .font(.subheadline.weight(.bold))
              .position(x: x, y: top(day.high) - labelHeight / 2)
            Text(degrees(day.low))
              .font(.subheadline)
              .foregroundStyle(.secondary)
              .position(x: x, y: top(day.low) + labelHeight / 2)
          }
          .monospacedDigit()
        }
      }
      .frame(height: shapeHeight + labelHeight * 2)
      HStack(alignment: .top, spacing: 0) {
        ForEach(band.days) { day in
          column(day)
            .frame(maxWidth: .infinity)
        }
      }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(spoken)
  }

  private func top(_ temperature: Int) -> CGFloat {
    labelHeight + CGFloat(band.position(of: temperature)) * shapeHeight
  }

  private func degrees(_ fahrenheit: Int) -> String {
    WeatherFormatting.temperature(fahrenheit: fahrenheit)
  }

  private func shape(step: CGFloat) -> some View {
    Path { path in
      let points = band.days.enumerated().map { index, day in
        (x: (CGFloat(index) + 0.5) * step, high: top(day.high), low: top(day.low))
      }
      guard let first = points.first else { return }
      path.move(to: CGPoint(x: first.x, y: first.high))
      for (from, to) in zip(points, points.dropFirst()) {
        path.addCurve(to: CGPoint(x: to.x, y: to.high), from: CGPoint(x: from.x, y: from.high))
      }
      let back = points.reversed().map(\.self)
      path.addLine(to: CGPoint(x: back[0].x, y: back[0].low))
      for (from, to) in zip(back, back.dropFirst()) {
        path.addCurve(to: CGPoint(x: to.x, y: to.low), from: CGPoint(x: from.x, y: from.low))
      }
      path.closeSubpath()
    }
    .fill(LinearGradient(
      stops: stride(from: 0.0, through: 1.0, by: 0.1).map {
        .init(color: WeatherTemperatureScale.color(band.temperature(at: $0)), location: $0)
      },
      startPoint: UnitPoint(x: 0.5, y: labelHeight / (shapeHeight + labelHeight * 2)),
      endPoint: UnitPoint(x: 0.5, y: (labelHeight + shapeHeight) / (shapeHeight + labelHeight * 2))
    ))
  }

  private func column(_ day: WeatherWeekBand.Day) -> some View {
    VStack(spacing: 4) {
      WeatherSkyIcon(symbolName: icon(day.row))
        .font(.body)
        .frame(height: 22)
      Text(shortName(day.row.label))
        .font(.footnote.weight(.semibold))
        .foregroundStyle(day.row.label == .today ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      if let rain = day.row.popPercent, rain > 0 {
        Label("\(rain)%", systemImage: "drop.fill")
          .labelStyle(WeatherTightLabelStyle())
          .font(.caption2.weight(.semibold))
          .foregroundStyle(.blue)
      }
    }
  }

  private func icon(_ row: WeatherForecastRow) -> String {
    MeshWXPresentation.icon(
      for: MeshWXForecastPeriod(
        highF: row.highF, lowF: row.lowF, popPercent: row.popPercent, sky: row.sky, thunder: row.thunder,
        wintry: row.wintry, windy: row.windy, fog: row.fog, windDirection: row.windDirection, windMph: row.windMph
      ),
      isNight: false
    ).symbolName
  }

  /// "Today", then "Thu", "Fri": a column is a seventh of a phone wide.
  private func shortName(_ label: WeatherForecastRow.Label) -> String {
    switch label {
    case let .day(date), let .night(date): return date.formatted(.dateTime.weekday(.abbreviated))
    case .tomorrow, .tomorrowNight:
      let tomorrow = Calendar.autoupdatingCurrent.date(byAdding: .day, value: 1, to: Date()) ?? Date()
      return tomorrow.formatted(.dateTime.weekday(.abbreviated))
    case .today, .tonight: return L10n.Weather.Weather.Forecast.Label.today
    }
  }

  private var spoken: String {
    band.days.map { day in
      [
        WeatherCopy.rowLabel(day.row.label, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent),
        WeatherFormatting.condition(day.row.sky),
        WeatherCopy.hazards(day.row),
        WeatherCopy.temperatures(highF: day.row.highF, lowF: day.row.lowF),
        WeatherCopy.rainChance(day.row)
      ].compactMap(\.self).joined(separator: ", ")
    }.joined(separator: ". ")
  }
}

/// A filled sky symbol with a cloud that can be seen on a white card: the system's own colors draw
/// it white, and in light mode a partly cloudy day was a sliver of sun.
struct WeatherSkyIcon: View {
  @Environment(\.colorScheme) private var colorScheme

  let symbolName: String

  var body: some View {
    let image = Image(systemName: symbolName).symbolVariant(.fill)
    if colorScheme == .light, symbolName.contains("cloud") {
      image
        .symbolRenderingMode(.palette)
        .foregroundStyle(Color(white: 0.62), accent)
    } else {
      image.symbolRenderingMode(.multicolor)
    }
  }

  private var accent: Color {
    if symbolName.contains("sun") || symbolName.contains("bolt") { return .yellow }
    if symbolName.contains("moon") { return .indigo }
    return .blue
  }
}

/// An icon hard up against its number, for a column too narrow for a list's label.
private struct WeatherTightLabelStyle: LabelStyle {
  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: 2) {
      configuration.icon
        .imageScale(.small)
      configuration.title
    }
  }
}

private extension Path {
  /// A level start and a level end, so a day's own temperature is a rest and not a corner.
  mutating func addCurve(to end: CGPoint, from start: CGPoint) {
    let middle = (start.x + end.x) / 2
    addCurve(to: end, control1: CGPoint(x: middle, y: start.y), control2: CGPoint(x: middle, y: end.y))
  }
}

/// The week on a place page: the band, or the rows where the forecast cannot be drawn as one or the
/// text size leaves no room for columns.
struct WeatherWeekSection: View {
  @Environment(\.appTheme) private var theme
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let screen: WeatherPageScreen

  var body: some View {
    if case let .forecast(summary) = screen.snapshot.forecast, !dynamicTypeSize.isAccessibilitySize,
       let band = WeatherWeekBand.make(summary.rows) {
      Section {
        NavigationLink {
          WeatherForecastDetailView(screen: screen)
        } label: {
          VStack(alignment: .leading, spacing: 8) {
            WeatherValueRow(alignment: .firstTextBaseline) {
              Text(L10n.Weather.Weather.Forecast.thisWeek)
                .font(.headline)
            } trailing: {
              Text(L10n.Weather.Weather.Forecast.issued(WeatherFormatting.ago(summary.stored.issuedAt, now: screen.now)))
                .font(.footnote)
                .foregroundStyle(summary.isStale ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
            }
            WeatherWeekBandView(band: band)
          }
          .padding(.vertical, 4)
        }
        .navigationLinkIndicatorVisibility(.hidden)
        .accessibilityIdentifier("weather.week")
      }
      .themedRowBackground(theme)
    } else {
      WeatherForecastSection(screen: screen)
    }
  }
}

/// The forecast in full: a row per day with its hazards and rain, the point it is for and where the
/// radio got it.
struct WeatherForecastDetailView: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen

  var body: some View {
    List {
      WeatherForecastSection(screen: screen)
    }
    .listStyle(.insetGrouped)
    .weatherReadableWidth()
    .themedCanvas(theme)
    .weatherScreenTitle(L10n.Weather.Weather.Forecast.titleGeneric)
    .weatherPendingBar(model: screen.model, requestsOnScreen: [])
    .weatherToolChrome()
  }
}
