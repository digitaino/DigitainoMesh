import Foundation

/// Settings that belong to one physical radio, keyed by `Device.id`. Upstream keys the GPS pair
/// by `radioID`, which every radio carrying the same identity shares (docs/RADIO_SWAP.md); each
/// radio's GPS hardware is its own, so the fork keeps them apart (docs/UPSTREAM_SYNC_1.9.md §6).
public struct DevicePreferenceStore {
  private let userDefaults: UserDefaults

  public init(userDefaults: UserDefaults = .standard) {
    self.userDefaults = userDefaults
  }

  // MARK: - Auto-Update Location

  public func isAutoUpdateLocationEnabled(deviceID: UUID) -> Bool {
    userDefaults.bool(forKey: Self.autoUpdateLocationKey(deviceID: deviceID))
  }

  public func setAutoUpdateLocationEnabled(_ enabled: Bool, deviceID: UUID) {
    userDefaults.set(enabled, forKey: Self.autoUpdateLocationKey(deviceID: deviceID))
  }

  // MARK: - GPS Source

  public func gpsSource(deviceID: UUID) -> GPSSource {
    guard let raw = userDefaults.string(forKey: Self.gpsSourceKey(deviceID: deviceID)),
          let source = GPSSource(rawValue: raw) else {
      return .phone
    }
    return source
  }

  public func hasSetGPSSource(deviceID: UUID) -> Bool {
    userDefaults.string(forKey: Self.gpsSourceKey(deviceID: deviceID)) != nil
  }

  public func setGPSSource(_ source: GPSSource, deviceID: UUID) {
    userDefaults.set(source.rawValue, forKey: Self.gpsSourceKey(deviceID: deviceID))
  }

  // MARK: - Signal Bars

  /// Whether repeater signal tracking runs for this radio. Defaults to on: on custom
  /// firmware the app only mirrors a table the radio is building anyway, and on stock
  /// firmware the engine's probe cadence is the same one the firmware would use.
  /// Turning it off is how a user on a busy or duty-cycle-limited band opts out of the
  /// engine's discover broadcasts and trace probes.
  public func isSignalBarsEnabled(deviceID: UUID) -> Bool {
    userDefaults.object(forKey: Self.signalBarsEnabledKey(deviceID: deviceID)) as? Bool ?? true
  }

  public func setSignalBarsEnabled(_ enabled: Bool, deviceID: UUID) {
    userDefaults.set(enabled, forKey: Self.signalBarsEnabledKey(deviceID: deviceID))
  }

  // MARK: - Stale Node Location Prompt

  /// When the user last chose "Not Now" on the stale-node-location prompt for this radio,
  /// or `nil` if never. See ``NodeLocationStalenessPolicy/snoozeInterval``.
  public func nodeLocationPromptSnoozedAt(deviceID: UUID) -> Date? {
    let stored = userDefaults.double(forKey: Self.nodeLocationPromptSnoozedAtKey(deviceID: deviceID))
    guard stored > 0 else { return nil }
    return Date(timeIntervalSinceReferenceDate: stored)
  }

  public func setNodeLocationPromptSnoozedAt(_ date: Date, deviceID: UUID) {
    userDefaults.set(
      date.timeIntervalSinceReferenceDate,
      forKey: Self.nodeLocationPromptSnoozedAtKey(deviceID: deviceID)
    )
  }

  // MARK: - Radio Swap Offer

  /// The capture date of the identity profile the "Copy to This Radio" offer was last made
  /// for. The offer is made once per arming of a radio's swap guard, and each arming stores a
  /// fresh profile, so a matching date means this arming was already offered.
  public func radioSwapOfferedProfileDate(deviceID: UUID) -> Date? {
    let stored = userDefaults.double(forKey: Self.radioSwapOfferedProfileDateKey(deviceID: deviceID))
    guard stored != 0 else { return nil }
    return Date(timeIntervalSinceReferenceDate: stored)
  }

  public func setRadioSwapOfferedProfileDate(_ date: Date, deviceID: UUID) {
    userDefaults.set(
      date.timeIntervalSinceReferenceDate,
      forKey: Self.radioSwapOfferedProfileDateKey(deviceID: deviceID)
    )
  }

  /// Whether this phone's records have been copied onto this radio at least once. From then on
  /// a switch back to it is topped up quietly instead of offered (owner decision 2).
  public func hasCopiedRecordsToRadio(deviceID: UUID) -> Bool {
    userDefaults.bool(forKey: Self.radioSwapCopiedKey(deviceID: deviceID))
  }

  public func setCopiedRecordsToRadio(deviceID: UUID) {
    userDefaults.set(true, forKey: Self.radioSwapCopiedKey(deviceID: deviceID))
  }

  /// The key a radio carried when the user chose "Use as a New Node" over setting it up as a
  /// saved node. That radio is not asked again while it keeps that key.
  public func radioSetUpDeclinedKey(deviceID: UUID) -> Data? {
    userDefaults.data(forKey: Self.radioSetUpDeclinedKeyKey(deviceID: deviceID))
  }

  public func setRadioSetUpDeclined(publicKey: Data, deviceID: UUID) {
    userDefaults.set(publicKey, forKey: Self.radioSetUpDeclinedKeyKey(deviceID: deviceID))
  }

  // MARK: - Adaptive Power

  public func isAdaptivePowerEnabled(deviceID: UUID) -> Bool {
    userDefaults.bool(forKey: Self.adaptivePowerEnabledKey(deviceID: deviceID))
  }

  public func setAdaptivePowerEnabled(_ enabled: Bool, deviceID: UUID) {
    userDefaults.set(enabled, forKey: Self.adaptivePowerEnabledKey(deviceID: deviceID))
  }

  /// External PA gain in dB (0 = no amplifier, 8 = WisMesh Pocket 1W, 11 = Heltec V4).
  public func paGainDb(deviceID: UUID) -> Double {
    userDefaults.object(forKey: Self.paGainDbKey(deviceID: deviceID)) as? Double ?? 0
  }

  public func setPAGainDb(_ gain: Double, deviceID: UUID) {
    userDefaults.set(gain, forKey: Self.paGainDbKey(deviceID: deviceID))
  }

  /// Base power step index into `AdaptivePowerPolicy.allSteps`.
  public func adaptivePowerBaseStep(deviceID: UUID) -> Int {
    userDefaults.object(forKey: Self.adaptivePowerBaseStepKey(deviceID: deviceID)) as? Int
      ?? AdaptivePowerPolicy.defaultBaseStepIndex
  }

  public func setAdaptivePowerBaseStep(_ step: Int, deviceID: UUID) {
    userDefaults.set(step, forKey: Self.adaptivePowerBaseStepKey(deviceID: deviceID))
  }

  // MARK: - Keys

  private static func autoUpdateLocationKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).autoUpdateLocation"
  }

  private static func gpsSourceKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).gpsSource"
  }

  /// Same key legacy used, so an existing install keeps whatever the user chose.
  private static func signalBarsEnabledKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).signalBarsEnabled"
  }

  /// Device-local by design, like every other `device.*` key here: none of them are
  /// registered in `BackupUserDefaults`, and a snooze is a fact about *this* install's
  /// nagging history, not a preference worth carrying to restored hardware. A restore
  /// re-asks once, which is the correct behavior for a radio whose location may well
  /// have changed in the meantime.
  private static func nodeLocationPromptSnoozedAtKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).nodeLocationPromptSnoozedAt"
  }

  private static func radioSwapOfferedProfileDateKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).radioSwapOfferedProfileDate"
  }

  private static func radioSwapCopiedKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).radioSwapCopied"
  }

  private static func radioSetUpDeclinedKeyKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).radioSetUpDeclinedKey"
  }

  private static func adaptivePowerEnabledKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).adaptivePower.enabled"
  }

  private static func paGainDbKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).adaptivePower.paGainDb"
  }

  private static func adaptivePowerBaseStepKey(deviceID: UUID) -> String {
    "device.\(deviceID.uuidString).adaptivePower.baseStep"
  }
}
