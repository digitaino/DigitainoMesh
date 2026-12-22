import MC1Services
import SwiftUI

/// The full-screen maps a message's actions can open. Covers, not sheets: each is a full-bleed
/// map, and a sheet's swipe-down would fight every downward pan on it. They close with Done.
enum MessageRouteScreen: Identifiable {
  /// One incoming message: map, hop list and Reply with Route. Opened from the map preview in
  /// Path & Details; it has no row of its own.
  case path
  /// Where a sent message was heard repeated.
  case repeats
  /// The observer network's view of this packet, the opt-in CoreScope lookup. The fetch happens
  /// on the presented screen, never from rendering its row: opening it is the user-initiated
  /// moment the privacy contract keys on.
  case networkView

  var id: Self {
    self
  }
}

/// The fork's rows in the message actions sheet: the repeats map, the Network View and what the
/// observer count knows. The path is in Path & Details, not here.
struct ActionsRouteSection: View {
  private enum Metrics {
    static let horizontalPadding: CGFloat = 16
    static let verticalPadding: CGFloat = 12
    static let leadingSpacing: CGFloat = 12
    static let iconWidth: CGFloat = 20
    static let captionSpacing: CGFloat = 6
  }

  let message: MessageDTO
  let availability: MessageActionAvailability
  let onOpen: (MessageRouteScreen) -> Void

  private enum Row: Identifiable {
    case repeats
    case networkView

    var id: Self {
      self
    }

    var screen: MessageRouteScreen {
      switch self {
      case .repeats: .repeats
      case .networkView: .networkView
      }
    }

    var title: String {
      switch self {
      case .repeats: L10n.Chats.Chats.Repeats.viewOnMap
      case .networkView: L10n.Chats.Chats.Message.Action.networkView
      }
    }

    var systemImage: String {
      switch self {
      case .repeats: "map"
      case .networkView: "dot.radiowaves.up.forward"
      }
    }
  }

  private var rows: [Row] {
    var rows: [Row] = []
    if availability.canShowRepeatDetails { rows.append(.repeats) }
    if availability.canViewPacketScope { rows.append(.networkView) }
    return rows
  }

  /// Deliberately not gated on `canViewPacketScope`: that needs a packet hash, and "no packet
  /// hash yet" is one of the three things this line has to be able to say.
  private var showsObserverDiagnostic: Bool {
    message.isOutgoing && ChatViewModel.observerCountsEnabled()
  }

  var body: some View {
    if !rows.isEmpty || showsObserverDiagnostic {
      VStack(alignment: .leading, spacing: Metrics.captionSpacing) {
        if !rows.isEmpty {
          ActionsGroupedCard {
            VStack(spacing: 0) {
              ForEach(rows) { row in
                if row != rows.first {
                  Divider().padding(.leading, Metrics.horizontalPadding)
                }
                button(for: row)
              }
            }
          }
        }
        if showsObserverDiagnostic {
          Text(MessageObserverDiagnostic.text(for: message))
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.horizontal, Metrics.horizontalPadding)
            .accessibilityElement(children: .combine)
        }
      }
    }
  }

  private func button(for row: Row) -> some View {
    Button {
      onOpen(row.screen)
    } label: {
      HStack(spacing: Metrics.leadingSpacing) {
        Image(systemName: row.systemImage)
          .font(.body.weight(.medium))
          .frame(width: Metrics.iconWidth)
          .accessibilityHidden(true)
        Text(row.title)
        Spacer(minLength: Metrics.leadingSpacing)
        Image(systemName: "chevron.right")
          .font(.caption.weight(.semibold))
          .foregroundStyle(.tertiary)
          .accessibilityHidden(true)
      }
      .foregroundStyle(.primary)
      .padding(.horizontal, Metrics.horizontalPadding)
      .padding(.vertical, Metrics.verticalPadding)
      .contentShape(.rect)
    }
    .buttonStyle(ActionsPressHighlightButtonStyle())
  }
}

/// The one line in the actions sheet that says what the eye badge actually knows:
/// the cached observer count and how long ago it was confirmed.
///
/// Exists to be screenshotted. Rafael has reported three times that the badge sits
/// on one number and then jumps, and a bare glyph cannot distinguish "the loop has
/// not run", "the loop ran and the server said this", and "there is nothing to ask
/// about yet". Those are three different defects with three different fixes, and
/// this line names which one is on screen.
enum MessageObserverDiagnostic {
  static func text(for message: MessageDTO, now: Date = Date()) -> String {
    guard message.packetContentHash != nil else {
      return L10n.Chats.Chats.Message.Observers.diagnosticNoHash
    }
    guard let checkedAt = message.packetObserversCheckedAt else {
      return L10n.Chats.Chats.Message.Observers.diagnosticNotChecked
    }
    // A checked message with no count is the hot-window zero the pass declines to
    // believe: the check happened, the number is still unknown, and the badge shows
    // the same ellipsis it does here.
    let count = message.packetObserverCount.map(String.init) ?? "…"
    // Clamped at zero because a device whose clock moved backwards should read
    // "checked 0s ago", not a negative age.
    let elapsed = Swift.max(0, now.timeIntervalSince(checkedAt))
    let age = Duration.seconds(elapsed).formatted(
      .units(allowed: [.hours, .minutes, .seconds], width: .narrow, maximumUnitCount: 1)
    )
    return L10n.Chats.Chats.Message.Observers.diagnostic(count, age)
  }
}
