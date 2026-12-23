import CoreLocation
import MC1Services
import SwiftUI

struct MessageDetailsInspectorView: View {
  private enum Metrics {
    static let horizontalPadding: CGFloat = 16
    static let verticalPadding: CGFloat = 12
    static let sectionSpacing: CGFloat = 14
    static let metadataHeaderSpacing: CGFloat = 6
    static let metadataHeaderLeading: CGFloat = 4
    static let cardPadding: CGFloat = 14
  }

  @Environment(\.appState) private var appState
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let message: MessageDTO
  let availability: MessageActionAvailability
  let summary: MessageDetailsSummary
  let arrivals: [MessagePathArrival]
  let repeats: [MessageRepeatDTO]?
  let pathViewModel: MessagePathViewModel
  @Binding var selectedArrivalID: UUID?
  /// Opens the fork's own path or repeats screen in place of upstream's full map.
  let onShowFullMap: () -> Void
  /// Sends the "RX via ..." line of the selected arrival as a reply. Nil hides the row.
  var onReplyWithRoute: ((String) -> Void)?

  @State private var containerWidth: CGFloat = 0

  private var selectedBinding: Binding<UUID?> {
    Binding(
      get: { MessagePathArrivals.resolvedSelection(preferred: selectedArrivalID, arrivals: arrivals) },
      set: { selectedArrivalID = $0 }
    )
  }

  private var activeArrival: MessagePathArrival? {
    MessagePathArrivals.selectedArrival(preferred: selectedArrivalID, in: arrivals)
  }

  private var selectedNonFirstArrivalIndex: Int? {
    guard arrivals.count > 1,
          let activeArrival,
          let index = arrivals.firstIndex(where: { $0.id == activeArrival.id }),
          index > 0 else {
      return nil
    }
    return index
  }

  private var incomingArrivalCount: Int {
    if repeats == nil {
      max(arrivals.count, MessagePathArrivals.arrivalCount(for: message))
    } else {
      arrivals.count
    }
  }

  private var previewWidth: CGFloat {
    max(0, containerWidth - 2 * Metrics.horizontalPadding)
  }

  private var sender: MessagePathSender {
    MessagePathSender(message: message)
  }

  /// Where the message was received, when it recorded that. The map preview, the hop names and
  /// the full map all resolve against it, so an ambiguous hop has one name everywhere.
  private var receiverFix: CLLocation? {
    message.userFixCoordinate.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude) }
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Metrics.sectionSpacing) {
        if availability.showsPathDetail {
          pathSection
        }

        VStack(alignment: .leading, spacing: Metrics.metadataHeaderSpacing) {
          Text(L10n.Chats.Chats.Message.Action.details)
            .font(.caption.weight(.semibold))
            .textCase(.uppercase)
            .foregroundStyle(.secondary)
            .padding(.leading, Metrics.metadataHeaderLeading)

          ActionsMetadataCard(
            items: MessageMetadataItem.items(
              for: message,
              activeArrival: activeArrival,
              selectedArrivalIndex: selectedNonFirstArrivalIndex,
              arrivalCount: message.isOutgoing ? 1 : incomingArrivalCount
            )
          )

          // Under the path when there is one, where the reading is first shown.
          if !availability.showsPathDetail {
            signalFootnote
          }
        }
      }
      .padding(.horizontal, Metrics.horizontalPadding)
      .padding(.vertical, Metrics.verticalPadding)
    }
    .onAppear {
      // An unstamped message is placed by the phone's fix, and the cached one can predate a suspend.
      if availability.showsPathDetail, receiverFix == nil {
        appState.requestPhoneFixIfStale()
      }
    }
    .navigationTitle(summary.title)
    .navigationBarTitleDisplayMode(.inline)
    .onGeometryChange(for: CGFloat.self) { proxy in
      proxy.size.width
    } action: { containerWidth = $0 }
    .conditionalMessagePathMapPreviews(
      isEnabled: availability.showsPathDetail,
      sender: sender,
      arrivals: arrivals,
      selectedID: selectedBinding,
      showFullMap: .constant(false),
      pathViewModel: pathViewModel,
      previewWidth: previewWidth,
      receiverFix: receiverFix
    )
  }

  @ViewBuilder
  private var pathSection: some View {
    if message.isOutgoing, repeats == nil {
      ActionsGroupedCard {
        ProgressView()
          .frame(maxWidth: .infinity, alignment: .center)
          .padding(Metrics.cardPadding)
      }
    } else if message.isOutgoing, arrivals.isEmpty {
      ActionsGroupedCard {
        ContentUnavailableView(
          L10n.Chats.Chats.Repeats.EmptyState.title,
          systemImage: "arrow.triangle.branch",
          description: Text(L10n.Chats.Chats.Repeats.EmptyState.description)
        )
        .padding(Metrics.cardPadding)
      }
    } else {
      if arrivals.count > 1 {
        MessagePathArrivalCapsules(
          arrivals: arrivals,
          selectedID: selectedBinding,
          reduceMotion: reduceMotion
        )
      }

      MessagePathPreviewRow(
        sender: sender,
        arrival: activeArrival,
        pathViewModel: pathViewModel,
        previewWidth: previewWidth,
        receiverFix: receiverFix,
        onShowFullMap: onShowFullMap
      )

      if let activeArrival {
        ActionsGroupedCard {
          VStack(alignment: .leading, spacing: 0) {
            MessagePathContent(
              sender: sender,
              arrival: activeArrival,
              viewModel: pathViewModel,
              receiverName: appState.connectedDevice?.nodeName ?? L10n.Chats.Chats.Path.Receiver.you,
              userLocation: receiverFix ?? appState.bestAvailableLocation
            )
          }
          .padding(Metrics.cardPadding)
        }

        signalFootnote

        // The preview draws one echo and is missing when that one cannot be placed. This is every
        // echo at once, so it is always here.
        if message.isOutgoing {
          ActionsGroupedCard {
            cardButton(L10n.Chats.Chats.Repeats.viewOnMap, systemImage: "map", action: onShowFullMap)
          }
        }

        if !message.isOutgoing, let onReplyWithRoute {
          let received = MessageRouteInfo.message(message, by: activeArrival)
          if MessageRouteInfo.isShareable(received) {
            ActionsGroupedCard {
              replyWithRouteButton(for: received, onReply: onReplyWithRoute)
            }
          }
        }
      }
    }
  }

  /// Says which hop the reading is for. A radio measures only what it hears itself, so for a
  /// received message that is the last hop, and for a sent one a repeater's echo.
  @ViewBuilder
  private var signalFootnote: some View {
    if !pathViewModel.isLoading, let signalNote {
      Text(signalNote)
        .font(.caption)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Metrics.metadataHeaderLeading)
    }
  }

  private var signalNote: String? {
    guard (activeArrival?.snr ?? message.snr) != nil else { return nil }
    let source = MessageSignalSource(message: message, arrival: activeArrival)
    let name = pathViewModel.signalSourceName(
      source, userLocation: receiverFix ?? appState.bestAvailableLocation
    )
    if message.isOutgoing {
      return name.map(L10n.Chats.Chats.Message.Detail.SignalNote.echo)
    }
    switch source {
    case .sender: return nil
    case .repeater: return name.map(L10n.Chats.Chats.Message.Detail.SignalNote.lastHop)
    case .unknown: return L10n.Chats.Chats.Message.Detail.SignalNote.lastHopUnknown
    }
  }

  private func replyWithRouteButton(
    for received: MessageDTO, onReply: @escaping (String) -> Void
  ) -> some View {
    cardButton(L10n.Chats.Chats.Path.replyWithRoute, systemImage: "arrowshape.turn.up.left") {
      let nodes = SharedRouteMapView.locatedNodes(
        for: .message(received),
        contacts: pathViewModel.contacts,
        repeaters: pathViewModel.repeaters,
        discoveredRepeaters: pathViewModel.discoveredRepeaters,
        userLocation: appState.bestAvailableLocation,
        receiverName: appState.connectedDevice?.nodeName
      )
      if let text = MessageRouteInfo.text(for: received, locatedNodes: nodes) {
        onReply(text)
      }
    }
    // The distance in the reply comes from the loaded nodes.
    .disabled(pathViewModel.isLoading)
  }

  private func cardButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Label(title, systemImage: systemImage)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Metrics.cardPadding)
        .contentShape(.rect)
    }
    .buttonStyle(ActionsPressHighlightButtonStyle())
  }
}

private extension View {
  @ViewBuilder
  func conditionalMessagePathMapPreviews(
    isEnabled: Bool,
    sender: MessagePathSender,
    arrivals: [MessagePathArrival],
    selectedID: Binding<UUID?>,
    showFullMap: Binding<Bool>,
    pathViewModel: MessagePathViewModel,
    previewWidth: CGFloat,
    receiverFix: CLLocation?
  ) -> some View {
    if isEnabled {
      messagePathMapPreviews(
        sender: sender,
        arrivals: arrivals,
        selectedID: selectedID,
        showFullMap: showFullMap,
        pathViewModel: pathViewModel,
        previewWidth: previewWidth,
        receiverFix: receiverFix
      )
    } else {
      self
    }
  }
}
