import Foundation
import MeshWX

/// What the last row on every place page says (docs/MESHWX_UI.md §24): whether the weather radio is
/// working, and when it was last heard. The way to the Weather radio page.
public struct WeatherRadioRow: Sendable, Hashable {
  public var status: WeatherRadioStatus
  /// Live traffic only: a backlog drained from your radio's queue at connect is not the radio
  /// being in range now. Nil when it was never heard live.
  public var heardAt: Date?
  /// When the alert list was built, on the bot's clock. Nil when none has arrived.
  public var listBuiltAt: Date?

  public init(status: WeatherRadioStatus = .noRadio, heardAt: Date? = nil, listBuiltAt: Date? = nil) {
    self.status = status
    self.heardAt = heardAt
    self.listBuiltAt = listBuiltAt
  }

  public static func make(
    banner: WeatherScreenSnapshot.Banner?, source: WeatherScreenSnapshot.Source?, state: WeatherBotState?,
    held: Set<MeshWXWarningIdentity> = [], isRadioConnected: Bool, now: Date
  ) -> WeatherRadioRow {
    WeatherRadioRow(
      status: .make(
        banner: banner, source: source, state: state, held: held, isRadioConnected: isRadioConnected, now: now),
      heardAt: source?.lastLiveHeardAt,
      listBuiltAt: state?.digest?.builtAt
    )
  }
}
