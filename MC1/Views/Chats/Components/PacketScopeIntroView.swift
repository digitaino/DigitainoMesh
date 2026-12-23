import CoreLocation
import MC1Services
import SwiftUI

/// What the Network View row opens: the view itself, or what it is and the choice to turn it on.
///
/// The feature is off until chosen, because looking a message up tells a server which one it was.
/// Nothing is sent from the introduction, and `PacketScopeService` refuses while it is off.
struct PacketScopeScreen: View {
  let message: MessageDTO
  let pathViewModel: MessagePathViewModel
  let userLocation: CLLocation?

  @AppStorage(AppStorageKey.packetScopeEnabled.rawValue)
  private var isEnabled = AppStorageKey.defaultPacketScopeEnabled

  var body: some View {
    if isEnabled {
      PacketScopeDetailView(message: message, pathViewModel: pathViewModel, userLocation: userLocation)
    } else {
      PacketScopeIntroView { isEnabled = true }
    }
  }
}

/// Says where Network View's information comes from before it is turned on: the internet and other
/// people's observers, never this radio or the mesh.
struct PacketScopeIntroView: View {
  private enum Metrics {
    static let sectionSpacing: CGFloat = 28
    static let iconWidth: CGFloat = 44
    static let iconSpacing: CGFloat = 16
    static let textSpacing: CGFloat = 4
    static let footerSpacing: CGFloat = 10
  }

  let onTurnOn: () -> Void

  @Environment(\.dismiss) private var dismiss
  @AppStorage(AppStorageKey.packetScopeBaseURL.rawValue)
  private var baseURL = AppStorageKey.defaultPacketScopeBaseURL

  private var server: PacketScopeServer {
    PacketScopeServer(baseURL: baseURL)
  }

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: Metrics.sectionSpacing) {
          Text(L10n.Localizable.PacketScope.Intro.headline)
            .font(.title.bold())
            .accessibilityAddTraits(.isHeader)
          row("globe", L10n.Localizable.PacketScope.Intro.internetTitle, L10n.Localizable.PacketScope.Intro.internetBody)
          row(
            "antenna.radiowaves.left.and.right",
            L10n.Localizable.PacketScope.Intro.observersTitle,
            L10n.Localizable.PacketScope.Intro.observersBody
          )
          row(
            "server.rack",
            server.host,
            server.isDefault
              ? L10n.Localizable.PacketScope.defaultServerArea
              : L10n.Localizable.PacketScope.Intro.customServer
          )
          row("lock", L10n.Localizable.PacketScope.Intro.privacyTitle, L10n.Localizable.PacketScope.Intro.privacyBody)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .safeAreaInset(edge: .bottom) { footer }
      .navigationTitle(L10n.Localizable.PacketScope.title)
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button(L10n.Localizable.Common.cancel) { dismiss() }
        }
      }
    }
  }

  private var footer: some View {
    VStack(spacing: Metrics.footerSpacing) {
      Button(action: onTurnOn) {
        Text(L10n.Localizable.PacketScope.Intro.turnOn)
          .font(.headline)
          .frame(maxWidth: .infinity)
          .padding()
      }
      .liquidGlassProminentButtonStyle()
      Text(L10n.Localizable.PacketScope.Intro.turnOffNote)
        .font(.caption)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
    }
    .padding()
    .background(.bar)
  }

  private func row(_ symbol: String, _ title: String, _ text: String) -> some View {
    HStack(alignment: .top, spacing: Metrics.iconSpacing) {
      Image(systemName: symbol)
        .font(.title2)
        .foregroundStyle(.tint)
        .frame(width: Metrics.iconWidth)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: Metrics.textSpacing) {
        Text(title).font(.headline)
        Text(text).font(.subheadline).foregroundStyle(.secondary)
      }
      .fixedSize(horizontal: false, vertical: true)
    }
    .accessibilityElement(children: .combine)
  }
}

/// The observer server as the screens name it.
struct PacketScopeServer: Equatable {
  let host: String
  let isDefault: Bool

  /// An empty address means the default, as it does in `PacketScopeService`.
  init(baseURL: String) {
    let stored = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
    let address = stored.isEmpty ? AppStorageKey.defaultPacketScopeBaseURL : stored
    host = URLComponents(string: address)?.host ?? address
    isDefault = host == URLComponents(string: AppStorageKey.defaultPacketScopeBaseURL)?.host
  }
}

#Preview {
  PacketScopeIntroView {}
}
