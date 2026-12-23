import Foundation
import MeshWX

/// The one warning the app shows on every screen (docs/MESHWX_UI.md §20).
///
/// A place page names whatever covers it, down to an advisory. This is the strip that follows the
/// user into Chats and the Map, so it is narrower: a **warning** (ranks 0–6), in force, covering
/// where the phone is or a place whose bell is on. Watches, advisories and statements stay in
/// Weather. It never sends anything; it reads what the channel already delivered.
public struct WeatherAppWarning: Sendable, Hashable {
  /// What a dismissal covers: this warning **as it stood**. One that comes back worse — a
  /// thunderstorm warning gaining a tornado tag — has another rank and is shown again.
  public struct Key: Sendable, Hashable {
    public var identity: MeshWXWarningIdentity
    public var rank: Int

    public init(identity: MeshWXWarningIdentity, rank: Int) {
      self.identity = identity
      self.rank = rank
    }
  }

  public var item: WeatherAlertItem
  /// How many other warnings also cover a watched place.
  public var more: Int
  /// The place it covers, by ``WeatherWatchedPlace/id``.
  public var placeID: String
  public var placeLabel: String

  public var isMyLocation: Bool { placeID == WeatherWatchedPlace.myLocationID }
  public var key: Key { Key(identity: item.identity, rank: item.rank) }

  /// Every warning, down to a freeze or a flood; nothing that is only a watch or an advisory.
  public static let lowestRank = WeatherAlertGate.otherWarningRank
  /// A position older than this says where the phone was yesterday, not where it is.
  public static let positionFreshFor: TimeInterval = 12 * 60 * 60

  /// - Parameters:
  ///   - places: the phone's own position first, then the watched places in their order. A warning
  ///     covering two of them is shown once, for the first.
  ///   - dismissed: what the user has closed.
  /// - Returns: every shown warning, the most dangerous first; empty when nothing covers a place.
  public static func all(
    states: [UInt16: WeatherBotState],
    places: [WeatherWatchedPlace],
    dismissed: Set<Key> = [],
    geometry: any WeatherAreaGeometry,
    tables: MeshWXTables,
    now: Date
  ) -> [WeatherAppWarning] {
    var found: [MeshWXWarningIdentity: WeatherAppWarning] = [:]
    for place in places {
      if let positionAt = place.positionAt, now.timeIntervalSince(positionAt) > positionFreshFor { continue }
      for item in WeatherAlertItems.make(
        states: states, place: place.place, geometry: geometry, tables: tables, now: now
      )
        where item.placement == .here && !item.isEnded && item.rank <= lowestRank {
        let warning = WeatherAppWarning(item: item, more: 0, placeID: place.id, placeLabel: place.place.label)
        guard found[item.identity] == nil, !dismissed.contains(warning.key) else { continue }
        found[item.identity] = warning
      }
    }
    let sorted = found.values.sorted { WeatherWarningBanner.isBefore($0.item, $1.item) }
    return sorted.map { warning in
      var warning = warning
      warning.more = sorted.count - 1
      return warning
    }
  }

  /// Whether any warning is in force that could be worth a banner somewhere, which is the only
  /// reason to look up where the phone is.
  public static func isAnyInForce(states: [UInt16: WeatherBotState], tables: MeshWXTables, now: Date) -> Bool {
    states.values.contains { state in
      state.warnings.values.contains {
        !$0.isExpired(at: now) && WeatherAlertPriority.rank($0.warning, tables: tables) <= lowestRank
      }
    }
  }

  /// Whether a warning in force can only be placed by county and zone outlines.
  public static func needsOutlines(states: [UInt16: WeatherBotState], now: Date) -> Bool {
    states.values.contains { state in
      state.warnings.values.contains {
        !$0.isExpired(at: now) && ($0.warning.polygon?.count ?? 0) < 3
      }
    }
  }
}
