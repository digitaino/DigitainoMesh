import MC1Services
import MeshWX
import SwiftUI

/// What the weather card in Tools says (docs/MESHWX_UI.md §21). It exists only for a reading good
/// enough to stand alone: fresh, and from here.
struct WeatherToolsCardContent: Equatable {
  var town: String
  var fahrenheit: Int
  var sky: String?
  var today: WeatherForecastRow?
  var wind: WeatherHeroWind?
  /// The alert covering the place; nil with ``isClear`` when nothing does, and nil without it when
  /// this phone cannot know.
  var alert: String?
  var isClear: Bool

  init?(_ build: WeatherPageBuild) {
    guard case let .reading(reading) = build.context.conditions, !reading.isStale,
          let tempF = reading.stored.observation.tempF, let place = build.snapshot.place
    else { return nil }
    let observation = reading.stored.observation
    // "Austin", not "Austin, TX": the state is on the page.
    town = WeatherFormatting.placeName(String(place.label.prefix { $0 != "," }))
    fahrenheit = Int(tempF)
    sky = WeatherFormatting.condition(observation.sky)
    if case let .forecast(summary) = build.snapshot.forecast {
      today = summary.rows.first { $0.label == .today || $0.label == .tonight }
    }
    wind = WeatherHeroWind(observation)
    let banner = build.context.banner.flatMap { $0.item.isEnded ? nil : $0 }
    alert = banner.map { WeatherFormatting.eventName($0.item.warning.event, tables: .shared) }
    isClear = banner == nil && Self.isKnownClear(build.snapshot)
  }

  private static func isKnownClear(_ snapshot: WeatherScreenSnapshot) -> Bool {
    switch snapshot.alertStatus {
    case .noneHere, .clear: true
    case .rowsSpeak:
      snapshot.alerts.allSatisfy { $0.isEnded || ($0.placement != .here && $0.placement != .checking && $0.placement != .unplaced) }
    default: false
    }
  }
}

/// Reads what the phone already holds for the place the tool opens on. It asks the radio for
/// nothing and never asks for location.
@Observable
@MainActor
final class WeatherToolsCardModel {
  private(set) var content: WeatherToolsCardContent?

  @ObservationIgnored private var refreshTask: Task<Void, Never>?

  func follow(_ appState: AppState) async {
    refresh(appState)
    guard let service = appState.services?.weatherService else { return }
    for await event in service.events() {
      switch event {
      case .stateLoaded, .received: refresh(appState)
      default: break
      }
    }
  }

  func refresh(_ appState: AppState) {
    refreshTask?.cancel()
    refreshTask = Task { [weak self] in
      try? await Task.sleep(for: .milliseconds(150))
      guard !Task.isCancelled else { return }
      await self?.look(appState)
    }
  }

  private func look(_ appState: AppState) async {
    appState.requestPhoneFixIfStale()
    guard let sample = WeatherToolModel.sample(appState.locationService.currentLocation)
      ?? WeatherLastPositionStore().position?.sample
    else {
      content = nil
      WeatherModelStore.shared.openingBuild = nil
      return
    }
    let services = appState.services
    let device = appState.connectedDevice
    let transportLink = await services?.weatherService.transportLink()
    let now = Date()
    let result = await WeatherScreenBuilder.build(WeatherBuildRequest(
      weatherService: services?.weatherService,
      contactService: services?.contactService,
      dataStore: services?.dataStore ?? appState.offlineDataStore,
      radioID: device?.radioID ?? appState.currentRadioID,
      pick: WeatherPreferenceStore().botPick,
      pageID: WeatherPage.myLocationID,
      place: .location(sample),
      isRadioConnected: services != nil,
      transportLink: transportLink,
      isChannelSyncDone: appState.canRunSettingsStartupReads,
      firmwareSupportsWeather: device?.supportsChannelDatagrams,
      firmwareVersion: device?.firmwareVersionString ?? "",
      now: now,
      calendar: .autoupdatingCurrent,
      stationTowns: [:]
    ))
    guard !Task.isCancelled else { return }
    content = WeatherToolsCardContent(result.page)
    WeatherModelStore.shared.openingBuild = result.page
    // An alert is out and the outlines that place it are not loaded: until they are, the card cannot
    // say that nothing covers this place.
    if result.page.context.needsGeometry, !MeshWXGeometry.shared.isLoaded {
      await Task.detached(priority: .utility) { await MeshWXGeometry.shared.preload() }.value
      guard !Task.isCancelled else { return }
      await look(appState)
    }
  }
}

/// Weather's place in Tools: a small piece of its page, which grows into the page when tapped. With
/// no good reading it is a row like the others.
struct WeatherToolsCardSection: View {
  @Environment(\.appState) private var appState
  @Environment(\.appTheme) private var theme
  @Environment(\.scenePhase) private var scenePhase

  let namespace: Namespace.ID
  let zoom: WeatherCardZoom

  @State private var model = WeatherToolsCardModel()

  var body: some View {
    Section {
      // One link whatever it shows. Two, one per branch, left the plain row's picture registered as
      // the thing the page grows out of, and its title ghosted through the start of the zoom.
      NavigationLink(value: ToolSelection.weather) {
        Group {
          if let content = model.content {
            WeatherToolsCard(content: content)
          } else {
            Label(ToolSelection.weather.title, systemImage: ToolSelection.weather.systemImage)
          }
        }
        .background { WeatherCardAnchor(zoom: zoom) }
      }
      .navigationLinkIndicatorVisibility(model.content == nil ? .automatic : .hidden)
      .matchedTransitionSource(id: ToolSelection.weather, in: namespace) { source in
        source.clipShape(.rect(cornerRadius: WeatherToolsCard.cornerRadius))
      }
      .listRowInsets(model.content == nil ? nil : EdgeInsets())
      .listRowBackground(model.content == nil ? theme.surfaces?.card : Color.clear)
    }
    .task(id: appState.servicesVersion) {
      await model.follow(appState)
    }
    .task(id: scenePhase) {
      guard scenePhase == .active else { return }
      while !Task.isCancelled {
        model.refresh(appState)
        try? await Task.sleep(for: .seconds(60))
      }
    }
    .onChange(of: WeatherToolModel.sample(appState.locationService.currentLocation)) {
      model.refresh(appState)
    }
  }
}

struct WeatherToolsCard: View {
  @Environment(\.appTheme) private var theme
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @ScaledMetric(relativeTo: .largeTitle) private var temperatureSize: CGFloat = 56

  static let cornerRadius: CGFloat = 26

  let content: WeatherToolsCardContent

  var body: some View {
    let style = WeatherHeroStyle.make(theme: theme, colorScheme: colorScheme)
    let layout = dynamicTypeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
      : AnyLayout(HStackLayout(spacing: 14))
    layout {
      WeatherHeroTemperature(fahrenheit: content.fahrenheit, size: temperatureSize)
        .layoutPriority(1)
      VStack(alignment: .leading, spacing: 3) {
        Text(title)
          .font(.headline)
        if let range = WeatherCopy.heroLine(sky: nil, high: content.today?.highF, low: content.today?.lowF) {
          Text(range)
            .font(.subheadline)
        }
        if let alert = content.alert {
          Text(alert)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.weatherCaution)
        } else if content.isClear {
          Text(L10n.Weather.Weather.Card.noAlerts)
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
      }
      .fixedSize(horizontal: false, vertical: true)
      Spacer(minLength: 0)
    }
    .foregroundStyle(Color.primary)
    .padding(.horizontal, 20)
    .padding(.vertical, 18)
    .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
    .background {
      ZStack {
        style.ground
        WeatherWindLines(wind: content.wind, color: style.line)
      }
    }
    .clipShape(.rect(cornerRadius: Self.cornerRadius))
    .accessibilityElement(children: .combine)
    .accessibilityLabel([
      ToolSelection.weather.title, title, WeatherFormatting.temperature(fahrenheit: content.fahrenheit),
      WeatherCopy.heroLine(sky: nil, high: content.today?.highF, low: content.today?.lowF),
      content.alert ?? (content.isClear ? L10n.Weather.Weather.Card.noAlerts : nil)
    ].compactMap(\.self).joined(separator: ". "))
    .accessibilityIdentifier("tools.weatherCard")
  }

  /// "Austin, clear". German keeps its capitals: half of its sky words are nouns.
  private var title: String {
    guard let sky = content.sky else { return content.town }
    let isGerman = Locale.autoupdatingCurrent.language.languageCode == .german
    return L10n.Weather.Weather.Card.town(content.town, isGerman ? sky : sky.lowercased())
  }
}
