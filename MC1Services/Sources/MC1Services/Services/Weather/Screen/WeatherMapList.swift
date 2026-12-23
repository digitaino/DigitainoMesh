import Foundation
import MeshWX

/// The one list beside the one map (docs/MESHWX_UI.md §23): every alert in the chosen states,
/// whichever way this phone came to know of it.
///
/// Two things know about alerts and never met. The bot **pushes** alerts for its own area, with their
/// times and their outlines. A map of any state arrives **on request** and says only which counties are
/// under which kind of alert. They were two screens that could disagree; here a county the map shades
/// for an alert this phone holds is that alert, and only what is left over is a row of its own.
public struct WeatherMapList: Sendable, Hashable {
  /// A kind of alert the map shades and this phone has no details of.
  public struct MapOnly: Sendable, Hashable, Identifiable {
    public var event: UInt8
    /// The areas under it, in the order the bot sent them.
    public var codes: [String]
    /// When the bot made the oldest map that shades one of them.
    public var builtAt: Date

    public var id: UInt8 { event }

    public init(event: UInt8, codes: [String], builtAt: Date) {
      self.event = event
      self.codes = codes
      self.builtAt = builtAt
    }
  }

  /// In the order the snapshot has them: over the place, near it, then farther off.
  public var alerts: [WeatherAlertItem]
  /// Most severe first, as the bot sends them.
  public var mapOnly: [MapOnly]
  /// When the oldest map that speaks for a chosen state was made; nil when none does.
  public var mapBuiltAt: Date?
  /// Chosen states no map this phone holds speaks for. Empty for the whole country with a national
  /// map in hand.
  public var statesWithoutMap: [String]
  /// The bot left areas out to fit, or part of the map never arrived: unshaded is not calm.
  public var hasHoles: Bool

  /// From here a map is a record of what was, and is drawn as one.
  public static let mapOldFrom: TimeInterval = 3 * 60 * 60

  /// How long the storm warnings can run. The Weather Service writes them for an hour or so, and flash
  /// floods for up to six. A map from yesterday still names them, and past this one of them is over
  /// whatever the map says.
  static let longestHours: [String: Double] = [
    "TO.W": 3, "SV.W": 3, "EW.W": 3, "SQ.W": 3, "DS.W": 3, "MA.W": 3, "FF.W": 6
  ]

  public func isMapOld(now: Date) -> Bool {
    mapBuiltAt.map { now.timeIntervalSince($0) >= Self.mapOldFrom } ?? false
  }

  /// Alerts in force, however they are known.
  public var count: Int { alerts.count { !$0.isEnded } + mapOnly.count }

  public static func make(
    alerts: [WeatherAlertItem],
    picture: WeatherAlertMapPicture,
    selection: WeatherAreaSelection,
    now: Date,
    tables: MeshWXTables,
    geometry: MeshWXGeometry
  ) -> WeatherMapList {
    let isWhole = selection.isWholeCountry || selection.states.isEmpty
    let chosen = Set(selection.states)
    let shown = alerts.filter { isWhole || isShown($0, in: chosen, tables: tables, geometry: geometry) }

    // What this phone holds in full, ended ones included: a map made before a cancel still shades it.
    var held: [UInt8: Set<String>] = [:]
    for item in alerts {
      held[item.warning.event, default: []].formUnion(tables.namedAreas(for: item.warning).map(\.ugc))
    }

    var order: [UInt8] = []
    var groups: [UInt8: MapOnly] = [:]
    var taken: Set<String> = []
    var parts: Set<Int> = []
    for entry in picture.entries where isWhole || entry.stateCode.map(chosen.contains) == true {
      parts.insert(entry.part)
      guard let part = picture.parts.first(where: { $0.id == entry.part }) else { continue }
      let event = entry.entry.event
      if let hours = tables.vtec(for: event).flatMap({ longestHours[$0] }),
         now.timeIntervalSince(part.builtAt) > hours * 3600 { continue }
      // An area under two alerts belongs to the more severe, which is the one the map shades it for.
      let codes = entry.entry.ugcCodes(states: tables.states).filter { taken.insert($0).inserted }
      let left = codes.filter { held[event]?.contains($0) != true }
      guard !left.isEmpty else { continue }
      if var group = groups[event] {
        group.codes += left
        group.builtAt = min(group.builtAt, part.builtAt)
        groups[event] = group
      } else {
        order.append(event)
        groups[event] = MapOnly(event: event, codes: left, builtAt: part.builtAt)
      }
    }

    let national = picture.parts.first { !$0.isScoped }
    var statesWithoutMap: [String] = []
    if isWhole {
      parts.formUnion(picture.parts.map(\.id))
    } else {
      for state in selection.states {
        if let part = picture.parts.first(where: { $0.stateCodes.contains(state) }) ?? national {
          parts.insert(part.id)
        } else {
          statesWithoutMap.append(state)
        }
      }
    }
    let speaking = picture.parts.filter { parts.contains($0.id) }
    return WeatherMapList(
      alerts: shown,
      mapOnly: order.compactMap { groups[$0] },
      mapBuiltAt: speaking.map(\.builtAt).min(),
      statesWithoutMap: statesWithoutMap,
      hasHoles: speaking.contains { $0.wasCut || !$0.missingIndexes.isEmpty }
    )
  }

  /// In a chosen state, or anywhere near the place: no choice of states hides what covers you, or
  /// what this phone cannot place yet.
  static func isShown(
    _ item: WeatherAlertItem, in chosen: Set<String>, tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> Bool {
    switch item.placement {
    case .here, .near, .checking, .unplaced: return true
    case .elsewhere: break
    }
    let known = Set(tables.states)
    var states = Set(tables.namedAreas(for: item.warning).map { String($0.ugc.prefix(2)) }).intersection(known)
    if states.isEmpty, let polygon = item.warning.polygon {
      guard geometry.isLoaded else { return true }
      for corner in polygon {
        states.formUnion(geometry.areaCodes(containing: corner).map { String($0.prefix(2)) })
      }
      states.formIntersection(known)
    }
    // Nothing to go on, such as a stretch of open water: shown rather than dropped in silence.
    return states.isEmpty || !states.isDisjoint(with: chosen)
  }
}
