@testable import MC1
@testable import MC1Services
import SwiftUI
import Testing
import UIKit

@Suite("Support accessibility", .serialized, .timeLimit(.minutes(1)))
@MainActor
struct SupportAccessibilityTests {
  private static let viewport = CGRect(x: 0, y: 0, width: 390, height: 844)

  @Test
  func `locked ThemeSelectionCard exposes locked label, preview hint, and triggers selection`() async throws {
    var tapped = false
    let host = try HostedWindow(
      frame: Self.viewport,
      root: ThemeSelectionCard(
        theme: .fern,
        isSelected: false,
        isOwned: false,
        onSelect: { tapped = true }
      )
      .environment(\.locale, Locale(identifier: "en_US"))
      .environment(\.accessibilityEnabled, true)
    )
    defer { host.close() }
    host.layout()

    let expectedLabel = L10n.Settings.Support.Accessibility.ThemeCard.lockedLabel(Theme.fern.localizedName)
    let cardButton = try #require(accessibilityNodes(in: host.window).first { node in
      node.accessibilityTraits.contains(.button) && node.accessibilityLabel == expectedLabel
    })
    #expect(cardButton.accessibilityHint == L10n.Settings.Appearance.Accessibility.ThemeCard.lockedHint)
    #expect(!cardButton.accessibilityTraits.contains(.notEnabled))
    #expect(cardButton.accessibilityActivate())
    try await waitUntil("locked ThemeSelectionCard accessibilityActivate triggers onSelect") { tapped }
  }

  @Test
  func `ThemePreviewCard exposes locked label, preview hint, and triggers selection`() async throws {
    var tapped = false
    let host = try HostedWindow(
      frame: Self.viewport,
      root: ThemePreviewCard(
        theme: .fern,
        isOwned: false,
        onSelect: { tapped = true }
      )
      .environment(\.locale, Locale(identifier: "en_US"))
      .environment(\.accessibilityEnabled, true)
    )
    defer { host.close() }
    host.layout()

    let expectedLabel = L10n.Settings.Support.Accessibility.ThemeCard.lockedLabel(Theme.fern.localizedName)
    let cardButton = try #require(accessibilityNodes(in: host.window).first { node in
      node.accessibilityTraits.contains(.button) && node.accessibilityLabel == expectedLabel
    })
    #expect(cardButton.accessibilityHint == L10n.Settings.Appearance.Accessibility.ThemeCard.lockedHint)
    #expect(!cardButton.accessibilityTraits.contains(.notEnabled))
    #expect(cardButton.accessibilityActivate())
    try await waitUntil("ThemePreviewCard accessibilityActivate triggers onSelect") { tapped }
  }
}
