import MC1Services
import Observation
import SwiftUI
import UIKit

/// What a tapped alert notification does to the app (docs/MESHWX_UI.md §16).
///
/// The tap arrives through `AppState.handleNotificationAction`, which may run before the launch
/// task installs this, and the Weather tool's model lives for one visit.
/// `WeatherAlertNotificationTap` holds what was tapped; this turns it into navigation, and the
/// tool takes the alert itself when it next appears.
///
/// **What it does.** Selects the Tools tab and names Weather as the open tool; `ToolsView`
/// follows a tool named from outside, so Weather opens on top of whatever tool was showing.
@MainActor
enum WeatherAlertNotificationRouting {
  private static var isInstalled = false

  /// Installs the localized notification copy and starts watching for taps. Safe to call again:
  /// the launch task runs on every appearance of the scene's content.
  static func install(appState: AppState) {
    WeatherAlertNotificationCopyRegistry.install(WeatherAlertNotificationCopyImpl())
    guard !isInstalled else { return }
    isInstalled = true
    observe(appState)
  }

  /// Re-arms itself after every change: `withObservationTracking` fires once.
  private static func observe(_ appState: AppState) {
    withObservationTracking {
      _ = WeatherAlertNotificationTap.shared.pending
    } onChange: {
      // The change has not landed yet when this runs, so the value is read on the next turn.
      Task { @MainActor [weak appState] in
        guard let appState else { return }
        if WeatherAlertNotificationTap.shared.pending != nil { open(appState) }
        observe(appState)
      }
    }
  }

  /// Opens the Weather tool, leaving the tapped alert where the tool will find it.
  static func open(_ appState: AppState) {
    if !appState.isShowingWeatherTool { closeSheets() }
    appState.navigation.selectedTool = .weather
    appState.navigation.selectedTab = AppTab.tools.rawValue
  }

  /// Takes down whatever sheet another tab has up. Changing the tab under one opened the warning
  /// where nobody could see it. Not over Weather, whose own sheet closes itself and then opens the
  /// alert (`WeatherToolView`).
  private static func closeSheets() {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)
    guard let root = window?.rootViewController, root.presentedViewController != nil else { return }
    root.dismiss(animated: true)
  }
}
