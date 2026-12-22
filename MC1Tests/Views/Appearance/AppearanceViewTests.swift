@testable import MC1
@testable import MC1Services
import SwiftUI
import Testing
import UIKit

@Suite("Appearance view", .serialized, .timeLimit(.minutes(1)))
@MainActor
struct AppearanceViewTests {
  private static let viewport = CGRect(x: 0, y: 0, width: 393, height: 852)
  private let preferences = IsolatedUserDefaults()

  private var defaults: UserDefaults {
    preferences.defaults
  }

  private struct HostView: View {
    let appState: AppState

    var body: some View {
      NavigationStack {
        AppearanceView()
      }
      .environment(\.appState, appState)
      .environment(\.appTheme, appState.themeService.current)
      .environment(\.locale, Locale(identifier: "en_US"))
      .environment(\.accessibilityEnabled, true)
    }
  }

  /// Fork: nothing is sold here, so a theme the user does not own has no card and no way to a shop.
  @Test
  func `only owned themes are listed, with no locked card`() throws {
    let appState = AppState(defaults: defaults)
    defer { appState.shutdown() }
    let host = try HostedWindow(frame: Self.viewport, root: HostView(appState: appState))
    defer { host.close() }
    host.layout()

    let labels = accessibilityNodes(in: host.window).compactMap(\.accessibilityLabel)

    #expect(labels.contains(L10n.Settings.Appearance.Accessibility.ThemeCard.selectedLabel(Theme.default.localizedName)))
    let paid = ThemeRegistry.allThemes.filter { !appState.themeService.isAccessible($0) }
    #expect(!paid.isEmpty)
    for theme in paid {
      #expect(!labels.contains { $0.contains(theme.localizedName) }, "\(theme.localizedName) is listed")
    }
  }

  @Test
  func `selecting a dark-only theme disables the color scheme picker and displays dark-only metadata`() async throws {
    let appState = AppState(defaults: defaults)
    defer { appState.shutdown() }
    appState.storeState.service.applyEntitlement(productID: StoreCatalog.Theme.bundleAll, isRevoked: false)

    let host = try HostedWindow(frame: Self.viewport, root: HostView(appState: appState))
    defer { host.close() }
    host.layout()

    let emberLabel = L10n.Settings.Appearance.Accessibility.ThemeCard.ownedLabel(Theme.ember.localizedName)
    let emberButton = try #require(accessibilityNodes(in: host.window).first {
      $0.accessibilityTraits.contains(.button) && $0.accessibilityLabel == emberLabel
    })
    #expect(emberButton.accessibilityActivate())

    try await waitUntil("dark-only metadata appears and scheme picker is disabled") {
      host.layout()
      let nodes = accessibilityNodes(in: host.window)
      let hasDarkOnlyHeader = nodes.contains {
        ($0.accessibilityLabel ?? "").contains(L10n.Settings.Appearance.Preview.darkOnly)
      }
      let systemSegment = nodes.first {
        $0.accessibilityTraits.contains(.button) && $0.accessibilityLabel == L10n.Settings.Appearance.Scheme.system
      }
      let lightSegment = nodes.first {
        $0.accessibilityTraits.contains(.button) && $0.accessibilityLabel == L10n.Settings.Appearance.Scheme.light
      }
      return hasDarkOnlyHeader
        && (systemSegment?.accessibilityTraits.contains(.notEnabled) ?? false)
        && (lightSegment?.accessibilityTraits.contains(.notEnabled) ?? false)
    }
  }
}
