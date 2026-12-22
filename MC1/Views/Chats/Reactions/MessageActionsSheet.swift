import MC1Services
import SwiftUI

struct MessageActionsSheet: View {
  private enum Metrics {
    static let horizontalPadding: CGFloat = 16
    static let topPadding: CGFloat = 20
    static let bottomPadding: CGFloat = 20
    static let sectionSpacing: CGFloat = 10
  }

  private enum RootSheet: Identifiable {
    case emojiPicker
    case quickRepliesSettings

    var id: Self {
      self
    }
  }

  @Environment(\.appState) private var appState
  @Environment(\.dismiss) private var dismiss
  @AppStorage(AppStorageKey.replyWithQuote.rawValue) private var replyWithQuote = AppStorageKey.defaultReplyWithQuote

  let message: MessageDTO
  let wireSenderName: String?
  let activeRegionName: String?
  let recentEmojis: [String]
  let onAction: (MessageAction) -> Void

  init(
    message: MessageDTO,
    wireSenderName: String? = nil,
    activeRegionName: String? = nil,
    recentEmojis: [String],
    onAction: @escaping (MessageAction) -> Void
  ) {
    self.message = message
    self.wireSenderName = wireSenderName
    self.activeRegionName = activeRegionName
    self.recentEmojis = recentEmojis
    self.onAction = onAction
  }

  @State private var destructiveHapticTrigger = 0
  @State private var isShowingDetails = false
  @State private var activeRootSheet: RootSheet?
  @State private var pendingEmojiSelection: String?
  @State private var repeats: [MessageRepeatDTO]?
  @State private var selectedArrivalID: UUID?
  @State private var errorMessage: String?
  @State private var pathViewModel = MessagePathViewModel()
  @State private var routeScreen: MessageRouteScreen?
  /// Route text picked on `MessagePathDetailView`, dispatched from the cover's `onDismiss`. The
  /// dispatch also dismisses this sheet, and dismissing the parent while the cover is still
  /// presented can strand the sheet open.
  @State private var pendingRouteInfo: String?

  private var availability: MessageActionAvailability {
    MessageActionAvailability(message: message)
  }

  private var arrivals: [MessagePathArrival] {
    MessagePathArrivals.assemble(message: message, repeats: repeats ?? [])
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

  private var arrivalCount: Int {
    repeats != nil ? arrivals.count : MessagePathArrivals.arrivalCount(for: message)
  }

  private var detailsSummary: MessageDetailsSummary {
    MessageDetailsSummary.make(
      message: message,
      availability: availability,
      activeArrival: activeArrival,
      selectedArrivalIndex: selectedNonFirstArrivalIndex,
      arrivalCount: arrivalCount
    )
  }

  private var showsQuickReplyContainer: Bool {
    !message.isOutgoing && !appState.quickRepliesStore.messageReplyTemplates.isEmpty
  }

  private var needsHopNames: Bool {
    let tokens = appState.quickRepliesStore.messageReplyTokens
    return tokens.contains(.firstHopName) || tokens.contains(.lastHopName)
  }

  /// The route screens name hops for any message, a Network View of a direct one included.
  private var shouldLoadPathContacts: Bool {
    routeScreen != nil || availability.showsPathDetail && ((!message.isOutgoing && needsHopNames) || isShowingDetails)
  }

  private var shouldRequestLocation: Bool {
    !message.isOutgoing
      && appState.quickRepliesStore.messageReplyTokens.contains(where: \.requiresLocation)
      && appState.locationService.isAuthorized
      && appState.locationService.currentLocation == nil
  }

  private var primaryTiles: [ActionsPrimaryTilesRow.Tile] {
    var tiles: [ActionsPrimaryTilesRow.Tile] = []
    if availability.canReply {
      tiles.append(ActionsPrimaryTilesRow.Tile(
        id: "reply",
        title: replyWithQuote ? L10n.Chats.Chats.Message.Action.reply : L10n.Chats.Chats.Message.Action.mention,
        systemImage: "arrowshape.turn.up.left",
        action: { performAction(.reply) }
      ))
    }
    if availability.canSendDM {
      tiles.append(ActionsPrimaryTilesRow.Tile(
        id: "sendDM",
        title: L10n.Chats.Chats.Message.Action.sendDM,
        systemImage: "bubble.left.and.bubble.right",
        action: { performAction(.sendDM) }
      ))
    }
    if availability.canSendAgain {
      tiles.append(ActionsPrimaryTilesRow.Tile(
        id: "sendAgain",
        title: L10n.Chats.Chats.Message.Action.sendAgain,
        systemImage: "arrow.uturn.forward",
        action: { performAction(.sendAgain) }
      ))
    }
    if !(MeshSeqCodec.parsedSequenceMessage(from: message.text)?.isPureSequenceMessage ?? false) {
      tiles.append(ActionsPrimaryTilesRow.Tile(
        id: "translate",
        title: L10n.Chats.Chats.Message.Action.translate,
        systemImage: "translate",
        action: { performAction(.translate) }
      ))
    }
    return tiles
  }

  var body: some View {
    ActionsSheetContainer(isShowingDetails: $isShowingDetails) {
      rootContent
    } detail: {
      MessageDetailsInspectorView(
        message: message,
        availability: availability,
        summary: detailsSummary,
        arrivals: arrivals,
        repeats: repeats,
        pathViewModel: pathViewModel,
        selectedArrivalID: $selectedArrivalID,
        onShowFullMap: { routeScreen = message.isOutgoing ? .repeats : .path },
        onReplyWithRoute: { performAction(.replyWithRoute($0)) }
      )
    }
    .fullScreenCover(item: $routeScreen, onDismiss: {
      if let routeInfo = pendingRouteInfo {
        pendingRouteInfo = nil
        performAction(.replyWithRoute(routeInfo))
      }
    }, content: routeScreenContent)
    .sensoryFeedback(.warning, trigger: destructiveHapticTrigger)
    .errorAlert($errorMessage, retryAction: { Task { await loadRepeats() } })
    .sheet(item: $activeRootSheet, onDismiss: {
      if let emoji = pendingEmojiSelection {
        pendingEmojiSelection = nil
        performAction(.react(emoji))
      }
    }) { sheet in
      switch sheet {
      case .emojiPicker:
        EmojiPickerSheet(onSelect: { pendingEmojiSelection = $0 })
      case .quickRepliesSettings:
        QuickRepliesSettingsSheet()
      }
    }
    .task { await loadRepeats() }
    .task(id: shouldLoadPathContacts) {
      guard shouldLoadPathContacts else { return }
      await pathViewModel.loadContactsIfNeeded(
        dataStore: appState.offlineDataStore,
        radioID: message.radioID
      )
    }
    .task(id: shouldRequestLocation) {
      if shouldRequestLocation {
        appState.locationService.requestLocation()
      }
    }
  }

  private var rootContent: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Metrics.sectionSpacing) {
        if availability.canReact {
          EmojiPickerRow(
            emojis: recentEmojis,
            onSelect: { performAction(.react($0)) },
            onOpenKeyboard: { activeRootSheet = .emojiPicker }
          )
        }

        if showsQuickReplyContainer {
          MessageActionsQuickReplyStrip(
            message: message,
            wireSenderName: wireSenderName,
            activeRegionName: activeRegionName,
            activeArrival: activeArrival,
            selectedArrivalIndex: selectedNonFirstArrivalIndex,
            arrivalCount: arrivalCount,
            pathViewModel: pathViewModel,
            onSelect: { performAction(.quickReply($0)) },
            onCustomize: { activeRootSheet = .quickRepliesSettings }
          )
        }

        ActionsPrimaryTilesRow(tiles: primaryTiles)
          .padding(.horizontal, Metrics.horizontalPadding)

        ActionsCopySection(onCopy: { performAction(.copy) })
          .padding(.horizontal, Metrics.horizontalPadding)

        ActionsDetailsSummaryCard(
          summary: detailsSummary,
          onTap: { isShowingDetails = true }
        )
        .padding(.horizontal, Metrics.horizontalPadding)

        ActionsRouteSection(
          message: message,
          availability: availability,
          onOpen: { routeScreen = $0 }
        )
        .padding(.horizontal, Metrics.horizontalPadding)

        ActionsDestructiveSection(
          availability: availability,
          onSelectAction: performAction
        )
        .padding(.horizontal, Metrics.horizontalPadding)
      }
      .padding(.top, Metrics.topPadding)
      .padding(.bottom, Metrics.bottomPadding)
    }
  }

  @ViewBuilder
  private func routeScreenContent(_ screen: MessageRouteScreen) -> some View {
    switch screen {
    case .path:
      MessagePathDetailView(
        message: message,
        pathViewModel: pathViewModel,
        repeats: repeats ?? [],
        selectedArrivalID: $selectedArrivalID,
        onReplyWithRoute: { routeInfo in
          pendingRouteInfo = routeInfo
          routeScreen = nil
        }
      )
    case .repeats:
      HeardRepeatsMapView(message: message, repeats: repeats ?? [], pathViewModel: pathViewModel)
    case .networkView:
      PacketScopeDetailView(
        message: message,
        pathViewModel: pathViewModel,
        // The stamp-first reference the repeats map resolves against, so a repeater is not
        // named one thing there and another here.
        userLocation: SharedRouteMapView.receiverReference(
          for: .message(message),
          userLocation: appState.bestAvailableLocation
        )
      )
    }
  }

  private func performAction(_ action: MessageAction) {
    if action == .delete || action == .blockSender {
      destructiveHapticTrigger += 1
    }
    onAction(action)
    dismiss()
  }

  /// Process-lifetime store so extras survive disconnect; ServiceContainer
  /// is torn down on disconnect and must not be the read path.
  private func loadRepeats() async {
    guard availability.showsPathDetail else { return }
    do {
      guard let store = appState.offlineDataStore else {
        repeats = []
        errorMessage = L10n.Chats.Chats.Path.extrasLoadFailed
        return
      }
      repeats = try await store.fetchMessageRepeats(messageID: message.id)
    } catch is CancellationError {
      return
    } catch {
      repeats = []
      errorMessage = L10n.Chats.Chats.Path.extrasLoadFailed
    }
  }
}

#Preview("Outgoing Message") {
  let message = Message(
    radioID: UUID(),
    contactID: UUID(),
    text: "Hello world!",
    directionRawValue: MessageDirection.outgoing.rawValue,
    statusRawValue: MessageStatus.delivered.rawValue
  )
  message.roundTripTime = 234
  message.heardRepeats = 2
  return MessageActionsSheet(
    message: MessageDTO(from: message),
    recentEmojis: RecentEmojisStore.defaultEmojis,
    onAction: { _ in }
  )
}

#Preview("Incoming Message") {
  let message = Message(
    radioID: UUID(),
    contactID: UUID(),
    text: "Hey, can you meet me at the coffee shop downtown later today? I have something important to discuss.",
    directionRawValue: MessageDirection.incoming.rawValue,
    statusRawValue: MessageStatus.delivered.rawValue,
    pathLength: 2
  )
  message.pathNodes = Data([0xA3, 0x7F])
  message.snr = 8.5
  return MessageActionsSheet(
    message: MessageDTO(from: message),
    recentEmojis: RecentEmojisStore.defaultEmojis,
    onAction: { _ in }
  )
}
