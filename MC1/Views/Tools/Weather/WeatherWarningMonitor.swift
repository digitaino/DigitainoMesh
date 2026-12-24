import MC1Services
import MeshWX
import SwiftUI

/// Finds the warning the app shows on every screen (docs/MESHWX_UI.md §20).
///
/// The Weather tool's model lives for one visit; a warning does not wait for a visit. This reads
/// the same stored state the notifier does, for the phone's position and the places whose bell is
/// on, and **sends nothing**: every answer comes from what the channel already delivered.
@Observable
@MainActor
final class WeatherWarningMonitor {
  private(set) var warning: WeatherAppWarning?

  /// Closed by hand, for this run of the app: a relaunch shows a warning still in force again.
  @ObservationIgnored private var dismissed: Set<WeatherAppWarning.Key> = []
  @ObservationIgnored private var refreshTask: Task<Void, Never>?

  /// Follows one connection's weather events until the task is cancelled.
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

  /// Settles a burst of messages into one look at the state.
  func refresh(_ appState: AppState) {
    refreshTask?.cancel()
    refreshTask = Task { [weak self] in
      try? await Task.sleep(for: .milliseconds(300))
      guard !Task.isCancelled else { return }
      await self?.look(appState)
    }
  }

  func dismiss(_ warning: WeatherAppWarning, appState: AppState) {
    dismissed.insert(warning.key)
    self.warning = nil
    refresh(appState)
  }

  private func look(_ appState: AppState) async {
    let states = await Self.states(appState)
    guard !Task.isCancelled else { return }
    guard WeatherAppWarning.isAnyInForce(states: states, tables: .shared, now: Date()) else {
      warning = nil
      return
    }
    // Only a warning in force is a reason to know where the phone is. Never prompts; the fix comes
    // back through the location the view watches.
    appState.requestPhoneFixIfStale()
    if !MeshWXGeometry.shared.isLoaded, WeatherAppWarning.needsOutlines(states: states, now: Date()) {
      await MeshWXGeometry.shared.preload()
    }
    let places = Self.places(appState)
    let dismissed = dismissed
    let found = await Task.detached(priority: .userInitiated) {
      WeatherAppWarning.all(
        states: states, places: places, dismissed: dismissed, geometry: MeshWXGeometry.shared,
        tables: .shared, now: Date()
      ).first
    }.value
    guard !Task.isCancelled else { return }
    warning = found
  }

  // MARK: - Inputs

  /// Every bot's state, without the ids two radios answer to: those notify nothing until the user
  /// picks one, and they put no banner on the screen either.
  static func states(_ appState: AppState) async -> [UInt16: WeatherBotState] {
    let states = if let service = appState.services?.weatherService {
      await service.allStates()
    } else {
      await (try? FileWeatherStateStore.default().load()) ?? [:]
    }
    guard let radioID = appState.connectedDevice?.radioID ?? appState.currentRadioID,
          let store = appState.services?.dataStore ?? appState.offlineDataStore
    else { return states }
    let suspended = await WeatherBot.suspendedIDs(dataStore: store, radioID: radioID)
    return states.filter { !suspended.contains($0.key) }
  }

  /// The phone first, whether or not its bell is on — this is the app in the user's hand, not a
  /// notification — then the watched places.
  private static func places(_ appState: AppState) -> [WeatherWatchedPlace] {
    let watch = DefaultsWeatherAlertWatchStore().watch()
    var places: [WeatherWatchedPlace] = []
    let position = WeatherToolModel.sample(appState.locationService.currentLocation).map {
      WeatherLastPosition(
        latitude: $0.latitude, longitude: $0.longitude, horizontalAccuracy: $0.horizontalAccuracy,
        timestamp: $0.timestamp
      )
    } ?? watch.myLocation
    if let position {
      let label = WeatherNames.placeLabel(near: position.sample.coordinate, tables: .shared)
        ?? L10n.Weather.Weather.Place.thisLocation
      places.append(.myLocation(position, label: label, now: Date()))
    }
    return places + watch.places.map(WeatherWatchedPlace.init(saved:))
  }

  /// The alert covering each place, for the Places list: every kind, as the place's page shows it.
  static func alerts(
    at places: [WeatherWatchedPlace], appState: AppState
  ) async -> [String: WeatherWarningBanner] {
    let states = await states(appState)
    return await Task.detached(priority: .userInitiated) {
      var found: [String: WeatherWarningBanner] = [:]
      for place in places {
        found[place.id] = WeatherWarningBanner.make(WeatherAlertItems.make(
          states: states, place: place.place, geometry: MeshWXGeometry.shared, tables: .shared, now: Date()
        ))
      }
      return found
    }.value
  }
}

// MARK: - The strip

extension View {
  /// Puts a warning covering the user above the whole app (docs/MESHWX_UI.md §20). Apply once, to
  /// the tab shell.
  func weatherWarningStrip() -> some View {
    modifier(WeatherWarningStripModifier())
  }
}

struct WeatherWarningStripModifier: ViewModifier {
  @Environment(\.appState) private var appState
  @Environment(\.appTheme) private var theme
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  @State private var monitor = WeatherWarningMonitor()

  func body(content: Content) -> some View {
    // A stack, not an overlay or an inset: the strip must never cover a title or a message, and
    // every tab below it, UIKit ones included, is simply given less room.
    VStack(spacing: 0) {
      if let warning = shown {
        WeatherWarningStrip(
          warning: warning,
          onOpen: { open(warning) },
          onHide: { monitor.dismiss(warning, appState: appState) }
        )
        .transition(.move(edge: .top).combined(with: .opacity))
      }
      content
    }
    .themedCanvas(theme)
    .animation(reduceMotion ? nil : .default, value: shown?.key)
    .task(id: appState.servicesVersion) {
      await monitor.follow(appState)
    }
    // A warning ends by the clock with no message to say so.
    .task(id: scenePhase) {
      guard scenePhase == .active else { return }
      while !Task.isCancelled {
        monitor.refresh(appState)
        try? await Task.sleep(for: .seconds(60))
      }
    }
    .onChange(of: WeatherToolModel.sample(appState.locationService.currentLocation)) { old, new in
      guard let new, old.map({ WeatherToolModel.isMeaningfulChange(from: $0, to: new) }) ?? true else { return }
      monitor.refresh(appState)
    }
    // A bell turned on or off in Places.
    .onChange(of: WeatherModelStore.shared.model?.watchedPlaces.map(\.id)) {
      monitor.refresh(appState)
    }
  }

  /// Not over the Weather page that already names this warning.
  private var shown: WeatherAppWarning? {
    guard let warning = monitor.warning else { return nil }
    guard appState.isShowingWeatherTool, let model = WeatherModelStore.shared.model,
          model.selectedPageID == WeatherPages.pageID(forWatchedPlaceID: warning.placeID)
    else { return warning }
    let isSaid = Self.isSaid(
      warning.item.identity, section: model.section, focus: model.mapFocus, isMapOnScreen: model.isMapOnScreen,
      isPanelFolded: model.isMapPanelFolded, radarWarning: model.screen?.radarWarning?.identity
    )
    return isSaid ? nil : warning
  }

  /// Whether the page on screen already names the warning. Now leads with it, and so does the map's
  /// panel on its list and on the warning itself. The radar page names one warning, in its first row,
  /// which a folded panel or a screen over the map hides.
  static func isSaid(
    _ warning: MeshWXWarningIdentity, section: WeatherToolSection, focus: WeatherMapFocus, isMapOnScreen: Bool,
    isPanelFolded: Bool, radarWarning: MeshWXWarningIdentity?
  ) -> Bool {
    switch focus {
    case _ where section == .now: true
    case .list: true
    case let .alert(identity): identity == warning
    case .radar: isMapOnScreen && !isPanelFolded && radarWarning == warning
    case .states, .mapOnly: false
    }
  }

  /// The same road a tapped notification takes, so there is one way a warning opens.
  private func open(_ warning: WeatherAppWarning) {
    WeatherAlertNotificationTap.shared.open(
      identity: warning.item.identity, botID: warning.item.botID ?? 0, placeID: warning.placeID
    )
  }
}

private struct WeatherWarningStrip: View {
  let warning: WeatherAppWarning
  let onOpen: () -> Void
  let onHide: () -> Void

  var body: some View {
    let tables = MeshWXTables.shared
    HStack(spacing: 4) {
      Button(action: onOpen) {
        HStack(spacing: 12) {
          Image(systemName: WeatherFormatting.symbol(for: warning.item.warning.event, tables: tables))
            .font(.title2)
            .accessibilityHidden(true)
          VStack(alignment: .leading, spacing: 1) {
            Text(WeatherFormatting.eventName(warning.item.warning.event, tables: tables))
              .font(.headline)
            Text(detail)
              .font(.subheadline)
          }
          Spacer(minLength: 4)
          if warning.more > 0 {
            Text(L10n.Weather.Weather.Alerts.more(warning.more))
              .font(.subheadline.weight(.semibold))
          }
        }
        .contentShape(.rect)
      }
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(.isButton)
      .accessibilityIdentifier("weather.appWarning.open")
      Button(action: onHide) {
        Image(systemName: "xmark")
          .font(.footnote.weight(.bold))
          .frame(minWidth: 44, minHeight: 44)
          .contentShape(.rect)
      }
      .accessibilityLabel(L10n.Weather.Weather.AppWarning.hide)
      .accessibilityIdentifier("weather.appWarning.hide")
    }
    .buttonStyle(.plain)
    .foregroundStyle(.white)
    .padding(.leading, 14)
    .padding(.vertical, 6)
    .background(WeatherFormatting.warningFill(rank: warning.item.rank), in: .rect(cornerRadius: 16))
    .padding(.horizontal, 10)
    .padding(.vertical, 4)
  }

  private var detail: String {
    let covers = warning.isMyLocation
      ? L10n.Weather.Weather.AppWarning.coversYou
      : L10n.Weather.Weather.AppWarning.covers(WeatherFormatting.placeName(warning.placeLabel))
    return covers + " · " + WeatherFormatting.alertWindow(
      beginsAt: warning.item.beginsAt, expiresAt: warning.item.expiresAt, now: Date(),
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent, countdown: false
    )
  }
}

extension AppState {
  /// The Weather tool is the screen in front of the user, not only the tool Tools was left on.
  var isShowingWeatherTool: Bool {
    navigation.selectedTab == AppTab.tools.rawValue && navigation.selectedTool == .weather
  }
}
