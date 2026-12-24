import MC1Services
import MeshWX
import SwiftUI

/// The top of a place's page (docs/MESHWX_UI.md §8, §21): the weather here, large and to the left,
/// on the wind-lined ground (`WeatherHeroBackdrop`).
///
///     86°
///     Cloudy, high 92°, low 71°
///     ↖ SSE 12 mph, gusts 21. Feels like 91°.
///
/// The whole block opens the station behind it. A temperature here is a claim about the weather
/// *here*, so it stands alone only for a reading good enough to make it (`WeatherConditions`). One
/// over two hours old (up to twelve) is shown with the station and its age under it, in orange. A
/// fresh one from 25 to 40 km off is shown under the station it came from, named above the number —
/// "Nearest report: San Marcos, 26 km away" (§3.1 U-2a). Otherwise the block is the sentence that
/// says what to do about it, set as the page's statement rather than as a footnote.
struct WeatherConditionsSection: View {
  @Environment(\.appTheme) private var theme
  @ScaledMetric(relativeTo: .largeTitle) private var temperatureSize: CGFloat = 104

  /// The page this block answers for: its snapshot, its place, and the bot it would ask.
  let screen: WeatherPageScreen
  let onOpenSettings: () -> Void
  let onUseMyLocation: () -> Void
  /// The status line is drawn here unless a banner above already says the one thing it would
  /// say (docs/MESHWX_UI.md §3.1 U-24).
  var showsStatus = true

  private var snapshot: WeatherScreenSnapshot { screen.snapshot }

  var body: some View {
    Section {
      VStack(alignment: .leading, spacing: 6) {
        block
        // The bot pushes warnings for its own area only, so outside it silence says nothing. One
        // quiet line, and never "no alerts for Dallas" — which the phone cannot know (§14).
        if isOutsideArea {
          Text(L10n.Weather.Weather.Place.outsideArea)
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        if showsStatus, let statusText {
          Text(statusText)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
            .accessibilityIdentifier("weather.page.caption")
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .multilineTextAlignment(.leading)
      .padding(.bottom, 14)
      .listRowBackground(Color.clear)
      .listRowSeparator(.hidden)
      .listRowInsets(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8))
      .accessibilityElement(children: .contain)
      .accessibilityLabel(L10n.Weather.Weather.Now.summary)
    }
  }

  private var isOutsideArea: Bool {
    guard let place = snapshot.place else { return false }
    return snapshot.coverage.verdict(for: place) == .outside
  }

  /// Why nothing can be asked, or what the Update on the air is doing and what it brought. Nothing
  /// otherwise: what an Update *would* ask for is said by the button when it has nothing to do.
  private var statusText: String? {
    if let block = snapshot.requestBlock {
      return WeatherCopy.requestBlocked(block, source: screen.sourceName)
    }
    return screen.updateStatusText
  }

  @ViewBuilder
  private var block: some View {
    if let empty = WeatherEmptyPlace.make(screen: screen) {
      emptyBlock(empty)
    } else {
      switch screen.context.conditions {
      case let .reading(reading):
        readingBlock(reading, attributed: false)
      case let .nearby(reading, _):
        readingBlock(reading, attributed: true)
      case let .ask(icao, _):
        // With every request blocked the sentence does not offer a pull that cannot send
        // anything (docs/MESHWX_UI.md §3.1 U-6).
        statement(WeatherCopy.conditionsAsk(
          placeName: screen.placeName ?? "", source: screen.sourceName, icao: icao,
          block: snapshot.requestBlock))
      case .noneYet:
        statement(L10n.Weather.Weather.Now.empty(WeatherFormatting.sentenceStart(screen.sourceName)))
      case let .noStation(nearest):
        statement(WeatherCopy.noStationNearby(
          placeName: screen.placeName ?? "",
          nearestTown: screen.context.nearestStationTown
            ?? nearest.map { WeatherNames.stationName($0.station.name) } ?? "",
          kilometres: nearest?.distanceKilometres))
      case .noPlace:
        noPlaceBlock
      }
    }
  }

  /// What the page has to say in place of a temperature, set as its statement.
  private func statement(_ text: String) -> some View {
    Text(text)
      .font(.body)
      .fixedSize(horizontal: false, vertical: true)
      .padding(.top, 8)
  }

  private func sentence(_ text: String) -> some View {
    Text(text)
      .font(.subheadline)
      .foregroundStyle(.secondary)
      .fixedSize(horizontal: false, vertical: true)
  }

  // MARK: - A good reading

  /// - Parameter attributed: the reading is not the weather here, only the nearest report: the
  ///   station and its distance lead, above the number, so nobody reads 79° as the town's.
  private func readingBlock(_ reading: WeatherStationReading, attributed: Bool) -> some View {
    let observation = reading.stored.observation
    return Button {
      // This page's, so the station screen measures and names its distance from this place.
      screen.model.stationToOpen = WeatherStationTarget(pageID: screen.pageID, index: reading.index)
    } label: {
      VStack(alignment: .leading, spacing: 4) {
        if attributed {
          Text(WeatherCopy.nearbyReadingLead(
            stationName: WeatherNames.stationName(reading.station.name),
            kilometres: reading.distanceKilometres
          ))
          .font(.subheadline.weight(.medium))
          .foregroundStyle(.secondary)
          .accessibilityIdentifier("weather.nearbyReading")
        }
        if let tempF = observation.tempF {
          WeatherHeroTemperature(fahrenheit: Int(tempF), size: temperatureSize)
            .padding(.bottom, -6)
        }
        if let line = WeatherCopy.heroLine(
          sky: WeatherFormatting.condition(observation.sky), high: today?.highF, low: today?.lowF
        ) {
          Text(line)
            .font(.title2.weight(.semibold))
        }
        if let wind = WeatherCopy.heroWind(observation) {
          HStack(alignment: .firstTextBaseline, spacing: 8) {
            if let blowing = WeatherHeroWind(observation) {
              WeatherWindArrow(wind: blowing)
            }
            Text(wind)
          }
          .font(.body)
        }
        // How old the number is, always. It was a tap away for one build, and the owner missed it on
        // the first look: a temperature with no time on it is not a reading.
        // The line ends in the arrow every row that opens something carries: it is the one sign on
        // the page that the block opens the station.
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Text(age(reading, attributed: attributed))
            .font(.footnote)
            .foregroundStyle(reading.isStale ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
          Spacer(minLength: 0)
          Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
        }
        .padding(.top, 2)
      }
      .fixedSize(horizontal: false, vertical: true)
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
    .accessibilityHint(source(reading, attributed: false))
    .accessibilityIdentifier("weather.honestyLine")
  }

  /// "16 min ago · Austin-Camp Mabry · 4 mi". With `attributed` the station already leads the block.
  private func age(_ reading: WeatherStationReading, attributed: Bool) -> String {
    var parts = [WeatherFormatting.sentenceStart(WeatherFormatting.ago(reading.stored.observedAt, now: screen.now))]
    if !attributed {
      parts.append(WeatherNames.stationName(reading.station.name))
      if let kilometres = reading.distanceKilometres { parts.append(WeatherFormatting.kilometres(kilometres)) }
    }
    return parts.joined(separator: " · ")
  }

  /// Today's row of the forecast the page holds: where the high and the low come from.
  private var today: WeatherForecastRow? {
    guard case let .forecast(summary) = snapshot.forecast else { return nil }
    return summary.rows.first { $0.label == .today || $0.label == .tonight }
  }

  /// "Camp Mabry · 6 km · as of 2:24 PM · 5 h old". With `attributed`, the station and distance
  /// already lead the block, so this says when only.
  private func source(_ reading: WeatherStationReading, attributed: Bool) -> String {
    WeatherCopy.conditionsSource(
      stationName: attributed ? nil : WeatherNames.stationName(reading.station.name),
      kilometres: attributed ? nil : reading.distanceKilometres,
      observedAt: reading.stored.observedAt,
      now: screen.now,
      calendar: .autoupdatingCurrent,
      locale: .autoupdatingCurrent,
      isStale: reading.isStale
    )
  }

  // MARK: - Nothing held at all

  /// Everything the phone holds for this place is missing: the empty slot, one sentence about
  /// what is nearest, and one about what to do — or, when nothing can be asked at all, why not
  /// (docs/MESHWX_UI.md §3.1 U-13).
  @ViewBuilder
  private func emptyBlock(_ empty: WeatherEmptyPlace) -> some View {
    Text(WeatherCopy.emptyPlaceTitle(placeName: screen.placeName ?? ""))
      .font(.title3.weight(.semibold))
      .padding(.top, 8)
    if let nearest = WeatherCopy.emptyPlaceNearest(empty) {
      sentence(nearest)
    }
    // Nil while nothing can be asked at all: the page says why once, in the status line.
    if let action = WeatherCopy.emptyPlaceAction(
      empty, placeName: screen.placeName ?? "", source: screen.sourceName,
      block: snapshot.requestBlock) {
      sentence(action)
    }
  }

  // MARK: - No place

  /// The My location page before there is a place: what the phone is waiting for, and the one tap
  /// that may ask for permission (docs/MESHWX_UI.md §5). Nothing prompts on its own.
  @ViewBuilder
  private var noPlaceBlock: some View {
    switch screen.model.placeState {
    case .locating:
      HStack(spacing: 8) {
        ProgressView()
        Text(L10n.Weather.Weather.Header.locating)
      }
      .font(.body)
      .foregroundStyle(.secondary)
      .padding(.top, 8)
    case .denied:
      statement(L10n.Weather.Weather.Header.locationOff)
      Button(L10n.Weather.Weather.Header.settings, action: onOpenSettings)
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
        .padding(.top, 4)
    case .needsPermission:
      // Places opens by itself on a first visit with no permission and no saved place (§5), so
      // this page is read *under* the sheet that is already saying "Choose a place in Places".
      // Printing the same instruction twice, once modally, is the app talking over itself
      // (docs/MESHWX_UI.md §3.1 U-19). The page offers the one thing the sheet does not: the tap
      // that asks for location.
      statement(L10n.Weather.Weather.Place.useMyLocationPrompt)
      Button(L10n.Weather.Weather.Place.useMyLocation, action: onUseMyLocation)
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
        .padding(.top, 4)
    case .unavailable, .resolved:
      // Permission is settled and there is still no fix: no sheet is up, and the instruction is
      // the right thing to say.
      statement(L10n.Weather.Weather.Place.choosePrompt)
      Button(L10n.Weather.Weather.Place.useMyLocation, action: onUseMyLocation)
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
        .padding(.top, 4)
    }
  }
}

/// The small-capitals label at the top of a card — "FORECAST", "WEATHER SERVICE TEXT REPORTS" —
/// with, at the right, the one time the card has to give (docs/MESHWX_UI.md §4).
///
/// Inside the card, the way Apple Weather labels its cards, rather than a section header over it:
/// the header the list draws is title-sized, and at that size the forecast's provenance ran to
/// three lines of grey floating between two cards. The label is a row of its own, so it is
/// tested and accessible as a header.
struct WeatherCardLabel: View {
  let title: String
  var systemImage: String?
  var trailing: String?
  var accessibilityLabel: String?

  var body: some View {
    // The time under the title at the accessibility sizes: beside it, "ISSUED 2:30 PM" squeezed
    // "FORECAST" until it broke mid-word (docs/MESHWX_UI.md §3.1 U-57).
    WeatherValueRow(alignment: .firstTextBaseline, spacing: 8) {
      if let systemImage {
        Label(title, systemImage: systemImage)
      } else {
        Text(title)
      }
    } trailing: {
      if let trailing {
        Text(trailing)
          .multilineTextAlignment(.trailing)
      }
    }
    .font(.caption.weight(.semibold))
    .textCase(.uppercase)
    .foregroundStyle(.secondary)
    .listRowSeparator(.hidden)
    .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 2, trailing: 16))
    .accessibilityElement(children: .combine)
    .accessibilityLabel(accessibilityLabel ?? [title, trailing].compactMap { $0 }.joined(separator: ", "))
    .accessibilityAddTraits(.isHeader)
  }
}

/// A row's text and its trailing value side by side — and, at the accessibility text sizes, the
/// value **under** the text, where it has the row's whole width (docs/MESHWX_UI.md §3.1 U-57).
/// At those sizes a side-by-side row gives the name a few letters a line and pushes "102° / 77°"
/// or "+2 more" off the edge or into a column one character wide.
struct WeatherValueRow<Leading: View, Trailing: View>: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  var alignment: VerticalAlignment = .center
  var spacing: CGFloat = 12
  @ViewBuilder var leading: Leading
  @ViewBuilder var trailing: Trailing

  var body: some View {
    if dynamicTypeSize.isAccessibilitySize {
      VStack(alignment: .leading, spacing: 4) {
        leading
        trailing
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    } else {
      HStack(alignment: alignment, spacing: spacing) {
        leading
        Spacer(minLength: 8)
        trailing
      }
    }
  }
}
