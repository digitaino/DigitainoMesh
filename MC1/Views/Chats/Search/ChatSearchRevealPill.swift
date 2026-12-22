import SwiftUI

/// The entry to find-in-conversation, shown by the scroll-up reveal (`ChatSearchRevealPolicy`).
/// Tapping it opens the find bar in place of the composer.
struct ChatSearchRevealPill: View {
  private enum Metrics {
    static let horizontalPadding: CGFloat = 14
    static let verticalPadding: CGFloat = 8
    static let outerPadding: CGFloat = 6
    static let minimumTouchTarget: CGFloat = 44
  }

  let onTap: () -> Void

  var body: some View {
    Button(action: onTap) {
      Label(L10n.Chats.Chats.Search.action, systemImage: "magnifyingglass")
        .font(.subheadline.weight(.medium))
        .padding(.horizontal, Metrics.horizontalPadding)
        .padding(.vertical, Metrics.verticalPadding)
        .background(.regularMaterial, in: .capsule)
        .frame(minHeight: Metrics.minimumTouchTarget)
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .padding(.vertical, Metrics.outerPadding)
  }
}
