import MC1Services
import MeshWX
import SwiftUI

/// "From the forecaster" (docs/MESHWX_UI.md §19, §22): the forecaster's own key points, taken out of
/// the forecast discussion and set as a list. Each opens what more the phone can say about it. With
/// none held, the one line that asks for them.
struct WeatherKeyPointsSection: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen

  var body: some View {
    let request = WeatherReportProduct.discussion.request(screen: screen)
    if let points = screen.keyPoints, let office = screen.context.placeOffice {
      Section {
        VStack(alignment: .leading, spacing: 4) {
          WeatherCardHeading(title: L10n.Weather.Weather.KeyPoints.title)
          Text(WeatherCopy.keyPointsSource(points, office: office, now: screen.now))
            .font(.footnote)
            .foregroundStyle(points.isOlder(now: screen.now) ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("weather.keyPoints")
        ForEach(Array(points.points.enumerated()), id: \.offset) { index, point in
          NavigationLink {
            WeatherKeyPointView(screen: screen, points: points, index: index, office: office)
          } label: {
            Text(point)
              .fixedSize(horizontal: false, vertical: true)
          }
          .accessibilityIdentifier("weather.keyPoint.\(index + 1)")
        }
        // Under the points: they are still the news, and how old they are is in orange above them.
        if points.isOlder(now: screen.now) {
          older(points, request: request)
        }
        NavigationLink(L10n.Weather.Weather.KeyPoints.readMore) {
          WeatherReportProductView(screen: screen, product: .discussion)
        }
        .foregroundStyle(.tint)
        .accessibilityIdentifier("weather.keyPoints.readMore")
      }
      .themedRowBackground(theme)
    } else if let request, screen.snapshot.requestBlock == nil,
              // Already asked for and in hand: the office writes no key points, and asking again
              // would bring the same text. It is under the reports row.
              screen.model.freshOwnedReply(for: request) == nil {
      Section {
        VStack(alignment: .leading, spacing: 6) {
          WeatherCardHeading(title: L10n.Weather.Weather.KeyPoints.title)
          ask(L10n.Weather.Weather.KeyPoints.ask, request)
        }
        .accessibilityIdentifier("weather.keyPoints.ask")
      }
      .themedRowBackground(theme)
    }
  }

  /// How old they are, and the way to newer ones. Nothing asks by itself.
  private func older(_ points: WeatherKeyPoints, request: WeatherRequest?) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(L10n.Weather.Weather.KeyPoints.older(WeatherFormatting.ago(points.writtenAt, now: screen.now)))
        .font(.subheadline)
        .foregroundStyle(Color.weatherCaution)
        .fixedSize(horizontal: false, vertical: true)
      if let request, screen.snapshot.requestBlock == nil {
        ask(L10n.Weather.Weather.KeyPoints.latest, request)
      }
    }
    .accessibilityIdentifier("weather.keyPoints.older")
  }

  @ViewBuilder
  private func ask(_ title: String, _ request: WeatherRequest) -> some View {
    WeatherAskButton(screen: screen, title: title, request: request)
    if screen.model.status(for: request).isAskable, screen.model.freshOwnedReply(for: request) == nil {
      Text(L10n.Weather.Weather.KeyPoints.cost(MeshWXWire.maxTextChunks))
        .font(.footnote)
        .foregroundStyle(.secondary)
    }
  }
}

/// A card's name, in the app's own type.
struct WeatherCardHeading: View {
  let title: String

  var body: some View {
    Text(title)
      .font(.headline)
      .listRowSeparator(.hidden)
      .accessibilityAddTraits(.isHeader)
  }
}

struct WeatherBulletList: View {
  let bullets: [String]

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      ForEach(Array(bullets.enumerated()), id: \.offset) { _, bullet in
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Text(verbatim: "•")
            .accessibilityHidden(true)
          Text(bullet)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
    }
  }
}

/// A report set to be read: the office's headings as headings, its bullets as bullets and its
/// prose in the app's own type, instead of one block of typewriter text.
struct WeatherReportBody: View {
  let text: String

  var body: some View {
    let sections = WeatherReportReading(text).sections
    VStack(alignment: .leading, spacing: 18) {
      ForEach(Array(sections.enumerated()), id: \.offset) { _, section in
        VStack(alignment: .leading, spacing: 8) {
          if let heading = section.heading {
            VStack(alignment: .leading, spacing: 2) {
              Text(Self.title(heading))
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
              if let detail = detail(section) {
                Text(detail)
                  .font(.footnote)
                  .foregroundStyle(.secondary)
              }
            }
          }
          ForEach(Array(section.paragraphs.enumerated()), id: \.offset) { _, paragraph in
            Text(paragraph)
              .fixedSize(horizontal: false, vertical: true)
          }
          if !section.bullets.isEmpty {
            WeatherBulletList(bullets: section.bullets)
          }
        }
      }
    }
    .font(.body)
    .textSelection(.enabled)
    .padding(.vertical, 4)
  }

  /// "SHORT TERM" as a heading rather than a shout. The words stay the office's.
  static func title(_ heading: String) -> String {
    let lowered = heading.lowercased()
    return lowered.prefix(1).uppercased() + lowered.dropFirst()
  }

  private func detail(_ section: WeatherReportReading.Section) -> String? {
    let written = section.writtenAt.map {
      WeatherFormatting.clockTime($0, now: Date(), calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
    }
    let parts = [section.period, written].compactMap(\.self)
    return parts.isEmpty ? nil : parts.joined(separator: " · ")
  }
}
