import MC1Services
import MeshWX

extension WeatherRequestStatus {
  /// Whether a tap on this request would put something on the air. Blocked, pending and
  /// waiting-for-another all mean no.
  var isAskable: Bool {
    switch self {
    case .idle, .settled: true
    case .pending, .waitingForOther, .blocked: false
    }
  }
}

extension WeatherAreaSelection {
  /// The selection names more states than a forty-byte request can carry, so the tap will ask for
  /// the country. The screen says so before it is tapped, never after.
  var isAskingWholeCountryByOverflow: Bool {
    !isWholeCountry && states.count > MeshWXWire.maxSweepScopeStates
  }
}

// MARK: - Copy

/// The sentences the alert map is built from, as pure functions of the picture and the selection.
enum WeatherAreaMapCopy {
  /// How many states a line names before it gives up and counts them. Three is what fits on one
  /// line of a status card at the largest text size the tool is read at; past that the names are
  /// a wall and the number is the fact.
  static let maxNamedStates = 3

  /// "Texas", "Texas and Oklahoma", "Texas, Oklahoma and New Mexico", "6 states".
  ///
  /// The design writes both joins out ("Texas, Oklahoma · as of 13:40" and "Ask for Texas and
  /// Oklahoma"), so the comma folds every pair but the last and the last takes the word. Past
  /// ``maxNamedStates`` the count is the fact and the names are a wall.
  static func stateList(_ codes: [String]) -> String {
    let names = codes.map(WeatherReferenceNames.stateName)
    guard names.count <= maxNamedStates else {
      return L10n.Weather.Weather.AreaMap.stateCount(names.count)
    }
    guard let last = names.last else { return "" }
    guard names.count > 1 else { return last }
    let head = names.dropLast().reduce(into: "") { joined, name in
      joined = joined.isEmpty ? name : L10n.Weather.Weather.AreaMap.listJoin(joined, name)
    }
    return L10n.Weather.Weather.AreaMap.listJoinAnd(head, last)
  }

  /// What the "Areas to ask for" row shows beside itself: the choice, never what the request will
  /// be turned into. Somebody who picked twenty states sees twenty states, and the orange line
  /// under the picker says what that will actually send.
  static func selectionName(_ selection: WeatherAreaSelection) -> String {
    selection.isWholeCountry || selection.states.isEmpty
      ? L10n.Weather.Weather.AreaMap.wholeCountry
      : stateList(selection.states)
  }

  /// "Ask for the 3 missing parts" (docs/MESHWX_UI.md §3.1 U-35).
  static func askPartsTitle(_ request: WeatherRequest, isReport: Bool = false) -> String {
    let count = packetCount(request)
    if isReport {
      return count == 1
        ? L10n.Weather.Weather.Reports.askPartsOne
        : L10n.Weather.Weather.Reports.askParts(count)
    }
    return count == 1
      ? L10n.Weather.Weather.AreaMap.askPartsOne
      : L10n.Weather.Weather.AreaMap.askParts(count)
  }

  /// How many packets a parts request asks for — which is exactly what it costs, because the bot
  /// resends the bytes it transmitted rather than rebuilding the answer.
  static func packetCount(_ request: WeatherRequest) -> Int {
    guard case let .parts(_, indexes, _) = request else { return 0 }
    return indexes.count
  }

  static func packets(_ count: Int) -> String {
    count == 1
      ? L10n.Weather.Weather.AreaMap.packetsOne
      : L10n.Weather.Weather.AreaMap.packets(count)
  }

  /// "About 4 packets on the shared channel." — what one tap on the sweep will spend, before it
  /// is spent. One state is often one packet, which is the whole point of the owner's third ask,
  /// so the sentence has a singular.
  static func cost(_ packets: Int) -> String {
    packets == 1
      ? L10n.Weather.Weather.AreaMap.costOne
      : L10n.Weather.Weather.AreaMap.cost(packets)
  }
}

enum WeatherAreaMapList {
  /// "Travis County, TX" for a county, the zone's own name for a zone, and the bare code for an
  /// area this phone's tables do not carry — which is never nothing, because the code is what the
  /// radio would be asked about.
  static func areaName(_ ugc: String, tables: MeshWXTables) -> String {
    if let county = tables.county(ugc) {
      return L10n.Weather.Weather.AreaMap.areaIn(
        L10n.Weather.Weather.Area.county(county.name), county.state)
    }
    if let zone = tables.zone(ugc) {
      return L10n.Weather.Weather.AreaMap.areaIn(zone.name, zone.state)
    }
    return ugc
  }
}
