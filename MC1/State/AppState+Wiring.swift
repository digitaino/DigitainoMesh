import Foundation
import MC1Services

private let discoverTraceLogger = PersistentLogger(subsystem: "com.mc1", category: "discover-trace")

// MARK: - Service Wiring Helpers

extension AppState {
  /// Consume the sync coordinator's data event stream for SwiftUI observation
  /// (actors don't participate in SwiftUI's observation system).
  /// Message events are ignored here; `MessageEventDispatcher` owns them.
  /// Re-subscribes per connection because `ServiceContainer` is rebuilt.
  func wireSyncDataEvents(snapshot: ConnectionSnapshot) {
    let store = connectionManager.persistenceStore
    wireSyncDataEvents(snapshot: snapshot, nodesContactExists: { id in
      try await store.fetchContact(id: id) != nil
    })
  }

  func wireSyncDataEvents(
    snapshot: ConnectionSnapshot,
    nodesContactExists: @escaping @MainActor (UUID) async throws -> Bool
  ) {
    let context = ConnectionCallbackContext(snapshot)
    let services = snapshot.services
    guard context.isCurrent(connectionManager) else { return }
    syncDataEventsTask?.cancel()
    let events = services.syncCoordinator.dataEvents()
    let serviceID = ObjectIdentifier(services)
    syncDataEventsTask = Task { [weak self] in
      for await event in events {
        guard let self, !Task.isCancelled, context.isCurrent(connectionManager) else { return }
        switch event {
        case .contactsChanged:
          noteContactsChanged()
          // Outside the deferral above, which only spares hidden lists: signal bars and the
          // mapper keep running in the background.
          // A newly added repeater contact should name its signal-bars row now, not
          // whenever the directory's cache window happens to lapse.
          await services.signalBarsNodeDirectory.invalidate()
          // And already-named rows must re-resolve too — a rename or deletion
          // otherwise leaves the old name beside the hex for the whole session.
          await services.signalBarsEngine.nodePoolDidChange()
          await invalidateMissingNodesContact(from: serviceID, contactExists: nodesContactExists)
        case .conversationsChanged:
          refreshConversations()
        case .directMessageReceived, .channelMessageReceived, .roomMessageReceived, .reactionReceived:
          break
        }
      }
    }
  }

  /// Seed the adaptive power service from this device's stored preferences and reconcile
  /// the radio with it.
  ///
  /// The service lives on `ServiceContainer` and is rebuilt per connection, so it starts
  /// unconfigured (disabled, default base step) and only becomes live once the device
  /// record — which carries `maxTxPower` — and its `DevicePreferenceStore` entries are
  /// available. Re-running this for the same container is harmless: `configure` resets
  /// to base, which is the correct state on any reconnect.
  ///
  /// The apply is what makes that true of the firmware as well — a previous session may
  /// have escalated it and nothing on the radio remembers the base — and is a no-op while
  /// the feature is off, so a manually chosen TX power is never overwritten.
  func configureAdaptivePower(snapshot: ConnectionSnapshot) {
    guard connectionManager.isCurrent(snapshot) else { return }
    let device = snapshot.device
    let services = snapshot.services
    let preferences = DevicePreferenceStore()
    services.adaptivePowerService.configure(
      paGainDb: preferences.paGainDb(deviceID: device.id),
      radioMaxDbm: device.maxTxPower,
      baseStepIndex: preferences.adaptivePowerBaseStep(deviceID: device.id),
      enabled: preferences.isAdaptivePowerEnabled(deviceID: device.id)
    )
    Task { await services.adaptivePowerService.applyCurrentPower() }
  }

  /// Pull the firmware's stored notification rules and push ours if they differ.
  ///
  /// Runs once per post-sync `.ready` transition. Inert on firmware without the sync
  /// registry, and never throws: the rules are an optimisation of on-device alerting,
  /// not something a connection can fail on.
  func reconcileNotifSync(snapshot: ConnectionSnapshot) async {
    guard !Task.isCancelled, connectionManager.isCurrent(snapshot) else { return }
    await snapshot.services.notifSyncService.reconcileOnConnect(radioID: snapshot.device.radioID)
  }

  /// Consume settings service event stream.
  /// Updates connectedDevice when settings are changed via SettingsService.
  func wireSettingsEventStream(snapshot: ConnectionSnapshot) async {
    let context = ConnectionCallbackContext(snapshot)
    let services = snapshot.services
    guard context.isCurrent(connectionManager) else { return }
    let events = await services.settingsService.events()
    guard !Task.isCancelled, context.isCurrent(connectionManager) else { return }
    settingsEventsTask?.cancel()
    settingsEventsTask = Task { [weak self] in
      for await event in events {
        guard let self, !Task.isCancelled, context.isCurrent(connectionManager) else { return }
        switch event {
        case let .nameUpdated(name):
          await self.connectionManager.applyNodeName(name)
        case let .coordinatesUpdated(latitude, longitude):
          await self.connectionManager.applyCoordinates(latitude: latitude, longitude: longitude)
        case let .deviceObserved(info):
          await self.connectionManager.applyDeviceObservation(info, from: services)
        case let .radioUpdated(change):
          await self.connectionManager.applyRadio(change)
        case let .txPowerUpdated(power):
          await self.connectionManager.applyTxPower(power)
        case let .otherParamsUpdated(intent):
          await self.connectionManager.applyOtherParams(intent)
        case let .autoAddConfigUpdated(config):
          self.connectionManager.updateAutoAddConfig(config)
          // Clear storage full flag when overwrite oldest is enabled.
          if config.bitmask & AutoAddConfig.overwriteOldestBit != 0 {
            self.connectionUI.isNodeStorageFull = false
          }
        case let .clientRepeatUpdated(enabled):
          self.connectionManager.updateClientRepeat(enabled)
        case let .pathHashModeUpdated(mode):
          self.connectionManager.updatePathHashMode(mode)
          // Probes are addressed with `mode + 1` key bytes and the table tracks hashes
          // of that width, so the engine has to hear about a runtime change.
          self.applyPathHashModeToSignalBars(mode)
        case let .allowedRepeatFreqUpdated(ranges):
          self.connectionManager.allowedRepeatFreqRanges = ranges
        case let .defaultFloodScopeUpdated(name):
          self.connectionManager.updateDefaultFloodScopeName(name)
        case .radioWiFiChanged:
          radioWiFiSettingsRevision &+= 1
        }
      }
    }
  }

  /// Wire device update and contact change callbacks.
  /// Updates connectedDevice when local device settings (like OCV) are changed via DeviceService,
  /// and handles contact updates/deletions for real-time Discover page updates.
  func wireDeviceUpdateCallbacks(snapshot: ConnectionSnapshot) async {
    let context = ConnectionCallbackContext(snapshot)
    let services = snapshot.services
    guard context.isCurrent(connectionManager) else { return }
    await services.deviceService.setDeviceUpdateCallback { [weak self] deviceDTO in
      await MainActor.run {
        guard let self, context.isCurrent(self.connectionManager) else { return }
        self.connectionManager.updateDevice(with: deviceDTO)
      }
    }

    guard !Task.isCancelled, context.isCurrent(connectionManager) else { return }

    // Re-subscribe per connection to refresh Discover and apply committed deletions
    // to the current selection and badge after captured notification cleanup.
    advertisementEventsTask?.cancel()
    let advertisementEvents = services.advertisementService.events()
    let notificationService = services.notificationService
    advertisementEventsTask = Task { [weak self] in
      for await event in advertisementEvents {
        guard let self, !Task.isCancelled, context.isCurrent(connectionManager) else { return }
        switch event {
        case let .contactUpdated(contact, scope):
          if let contact, let scope {
            let store = connectionManager.persistenceStore
            guard await (try? store.currentDirectMessageContact(contact, scope: scope)) != nil,
                  scope.isCurrent else { continue }
            guard !Task.isCancelled, context.isCurrent(connectionManager) else { return }
          }
          noteContactsChanged()
          discoverTraceLogger.debug("B4 contactUpdated bump contactsVersion=\(contactsVersion)")
        case .conversationsChanged:
          refreshConversations()
        case let .contactDeletedCleanup(contactIDs):
          if let selected = navigation.nodesSelection?.contact, contactIDs.contains(selected.id) {
            navigation.clearSelectedContact(matching: selected.id)
          }
          if !contactIDs.isEmpty {
            notificationService.scheduleBadgeUpdate { [weak self] in
              guard let self else { return false }
              return context.isCurrent(connectionManager)
            }
          }
        case .newContactDiscovered, .nodeStorageFullChanged,
             .traceResponse, .traceSnrObserved, .orphanDirectMessagesAdopted:
          // The paired .conversationsChanged already refreshes the list; the
          // banner and badge are handled by the SyncCoordinator consumer.
          break
        }
      }
    }
  }

  /// Wire the message event streams. Delegates to `MessageEventDispatcher`,
  /// which subscribes to the service event streams and fans them out to
  /// `messageEventStream` and `sessionStateChangeCount`.
  func wireMessageEvents(snapshot: ConnectionSnapshot) {
    guard connectionManager.isCurrent(snapshot) else { return }
    messageEventDispatcher.wire(snapshot: snapshot)
  }

  /// Wire Live Activity callbacks for RX freshness, battery, and connection lifecycle.
  func wireLiveActivityCallbacks(snapshot: ConnectionSnapshot) async {
    let context = ConnectionCallbackContext(snapshot)
    let services = snapshot.services
    guard context.isCurrent(connectionManager) else { return }

    batteryMonitor.onBatteryChanged = { [weak self] battery in
      Task { @MainActor [weak self] in
        guard let self, context.isCurrent(connectionManager) else { return }
        await liveActivityManager.handleBatteryChanged(battery: battery)
      }
    }

    let device = snapshot.device
    let ocvArray = batteryMonitor.activeBatteryOCVArray(for: device)

    guard !Task.isCancelled, context.isCurrent(connectionManager) else { return }
    await liveActivityManager.handleConnectionReady(
      device: device,
      ocvArray: ocvArray,
      unreadCount: { [weak self] in
        await self?.totalUnreadCount(from: services) ?? 0
      },
      isCurrent: { [weak self] in
        guard let self else { return false }
        return context.isCurrent(connectionManager)
      }
    )
    guard !Task.isCancelled, context.isCurrent(connectionManager) else { return }
  }

  func reconcileLiveActivityMonitoring() {}

  /// Consumes `RxLogService.entryStream()` off the main actor to avoid per-packet `@MainActor` hops.
  func wireRxLogMonitor(snapshot: ConnectionSnapshot) {
    let context = ConnectionCallbackContext(snapshot)
    guard context.isCurrent(connectionManager) else { return }
    if rxLogEventsTask != nil, rxLogEventsSubscriptionGeneration == snapshot.generation {
      return
    }
    cancelRxLogLiveActivitySubscription()
    let services = snapshot.services
    let device = snapshot.device
    let liveActivityManager = liveActivityManager
    let batteryMonitor = batteryMonitor
    rxLogEventsSubscriptionGeneration = snapshot.generation
    let rxLogEntries = services.rxLogService.entryStream()
    let performBatteryFetch: @MainActor @Sendable () async -> Void = {
      await batteryMonitor.fetchDeviceBattery(services: services, device: device)
    }
    rxLogEventsTask = Self.makeRxLogMonitorTask(
      rxLogEntries: rxLogEntries,
      liveActivityManager: liveActivityManager,
      batteryMonitor: batteryMonitor,
      performBatteryFetch: performBatteryFetch
    )
  }

  private nonisolated static func makeRxLogMonitorTask(
    rxLogEntries: AsyncStream<RxLogEntryDTO>,
    liveActivityManager: LiveActivityManager,
    batteryMonitor: BatteryMonitor,
    performBatteryFetch: @escaping @MainActor @Sendable () async -> Void
  ) -> Task<Void, Never> {
    Task(priority: .utility) {
      for await _ in rxLogEntries {
        guard !Task.isCancelled else { return }
        liveActivityManager.recordPacketFromRxLog()
        batteryMonitor.requestOverdueBackgroundFetch(perform: performBatteryFetch)
      }
    }
  }

  func cancelRxLogLiveActivitySubscription() {
    rxLogEventsTask?.cancel()
    rxLogEventsTask = nil
    rxLogEventsSubscriptionGeneration = nil
  }

  /// `Activity.request` only succeeds in the foreground, so a `startActivity`
  /// triggered from background (e.g. BLE auto-reconnect after the disconnect
  /// grace timer fired) throws and leaves `currentActivity` nil. iOS may also
  /// end an activity from background — 8-hour active cap, 12-hour total, or
  /// memory pressure — in which case the `.dismissed` branch in
  /// `validateActivityState` clears the reference without restarting. Both
  /// leave the radio connected with no LA on screen.
  func restartLiveActivityIfMissing() async {
    guard connectionState.isConnected,
          liveActivityManager.isEnabled,
          !liveActivityManager.hasActiveActivity,
          let snapshot = connectionManager.currentConnection,
          connectionManager.isCurrent(snapshot) else { return }
    let device = snapshot.device
    let services = snapshot.services
    let context = ConnectionCallbackContext(snapshot)

    let ocvArray = batteryMonitor.activeBatteryOCVArray(for: device)
    guard connectionManager.isCurrent(snapshot) else { return }
    await liveActivityManager.handleConnectionReady(
      device: device,
      ocvArray: ocvArray,
      unreadCount: { [weak self] in
        await self?.totalUnreadCount(from: services) ?? 0
      },
      isCurrent: { [weak self] in
        guard let self else { return false }
        return context.isCurrent(connectionManager)
      }
    )
  }

  func totalUnreadCount(from services: ServiceContainer) async -> Int {
    guard let radioID = currentRadioID else { return 0 }
    return await conversationUnreadOperations.read(services.dataStore, radioID)
  }
}
