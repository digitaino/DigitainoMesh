import Foundation
import MeshWX

/// What more can be said about one of the forecaster's key points (docs/MESHWX_UI.md §22): the days
/// it names, the hazards it is about, the areas it names, and what else the discussion says.
///
/// It reads the forecaster's words and never adds to them. A day is resolved only where the text
/// names one, an area only where the text names one the tables carry, and a point about neither
/// says so.
public struct WeatherKeyPointDetail: Sendable, Hashable {
  /// "early Wednesday morning", and the date that was.
  public struct Day: Sendable, Hashable, Identifiable {
    public var quote: String
    /// Midnight at the start of the day, on the office's clock.
    public var date: Date
    /// When the words themselves run out: noon for a morning, the end of the day for a bare day.
    public var endsAt: Date
    public var id: String { quote }

    /// About the words, never about the weather: "from Wednesday morning" can go on past noon.
    public func isPast(now: Date) -> Bool { now >= endsAt }
  }

  /// A county or a forecast zone the point names.
  public struct Area: Sendable, Hashable {
    public var ugc: String
    public var name: String
  }

  /// Part of the discussion, under the office's own heading.
  public struct Passage: Sendable, Hashable {
    public var heading: String?
    public var period: String?
    public var text: String
  }

  public var point: String
  public var days: [Day]
  public var hazards: Set<WeatherHazard>
  public var passages: [Passage]

  /// - Parameter index: the point's place in the list, from zero.
  public static func make(points: WeatherKeyPoints, index: Int, fallbackOffset: Int) -> WeatherKeyPointDetail? {
    guard points.points.indices.contains(index) else { return nil }
    let point = points.points[index]
    let hazards = WeatherHazard.named(in: point)
    return WeatherKeyPointDetail(
      point: point,
      days: days(in: point, writtenAt: points.writtenAt, offset: points.clockOffset ?? fallbackOffset),
      hazards: hazards,
      passages: passages(about: point, number: index + 1, hazards: hazards, in: points.reading)
    )
  }

  // MARK: - When

  /// The office's calendar, for reading a day and for writing it back.
  public static func calendar(offset: Int) -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: offset) ?? .gmt
    return calendar
  }

  static func days(in text: String, writtenAt: Date, offset: Int) -> [Day] {
    let calendar = calendar(offset: offset)
    let written = calendar.startOfDay(for: writtenAt)
    var found: [Day] = []
    for match in dayWords.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
      func group(_ index: Int) -> String? {
        Range(match.range(at: index), in: text).map { String(text[$0]) }
      }
      guard let whole = Range(match.range, in: text), let word = group(1)?.lowercased(),
            let date = date(of: word, from: written, calendar: calendar)
      else { continue }
      let part = group(2)?.lowercased() ?? word
      let hours = if part.hasSuffix("night") {
        30
      } else if part.contains("morning") || part == "am" {
        12
      } else if part.contains("afternoon") {
        18
      } else {
        24
      }
      let endsAt = calendar.date(byAdding: .hour, value: hours, to: date) ?? date
      // "Thursday morning" and, a sentence on, "Thu AM": one time, said once.
      guard !found.contains(where: { $0.date == date && $0.endsAt == endsAt }) else { continue }
      found.append(Day(quote: String(text[whole]), date: date, endsAt: endsAt))
    }
    return found
  }

  /// The first such day on or after the one it was written on.
  private static func date(of word: String, from written: Date, calendar: Calendar) -> Date? {
    if word == "tomorrow" { return calendar.date(byAdding: .day, value: 1, to: written) }
    if word == "today" || word == "tonight" || word.hasPrefix("this ") { return written }
    if let weekday = weekdays.firstIndex(of: String(word.prefix(3))) {
      let ahead = (weekday + 1 - calendar.component(.weekday, from: written) + 7) % 7
      return calendar.date(byAdding: .day, value: ahead, to: written)
    }
    guard let fixed = holidays[word.replacingOccurrences(of: "’", with: "'")] else { return nil }
    let year = calendar.component(.year, from: written)
    return [year, year + 1]
      .compactMap { calendar.date(from: DateComponents(year: $0, month: fixed.month, day: fixed.day)) }
      .first { $0 >= written }
  }

  private static let weekdays = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]
  private static let holidays: [String: (month: Int, day: Int)] = [
    "christmas eve": (12, 24), "christmas day": (12, 25), "christmas": (12, 25),
    "new year's eve": (12, 31), "new year's day": (1, 1)
  ]

  /// A short weekday counts only with a part of the day after it: "Sat" and "Sun" are also words.
  private static let dayWords: NSRegularExpression = {
    let part = #"(mornings?|afternoons?|evenings?|nights?|AM|PM)"#
    let pattern = #"\b(?<!\b[Ll]ast )(?<!\b[Nn]ext )(?:(?:[Ee]arly|[Ll]ate|[Mm]id) )?"#
      + #"([Tt]oday|[Tt]onight|[Tt]omorrow|[Tt]his (?:morning|afternoon|evening)"#
      + #"|(?:Mon|Tues|Wednes|Thurs|Fri|Satur|Sun)day"#
      + #"|(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun)(?= (?:AM|PM|morning|afternoon|evening|night))"#
      + #"|Christmas Eve|Christmas Day|Christmas|New Year['’]s Eve|New Year['’]s Day)"#
      + #"(?: "# + part + #")?\b"#
    // A literal, exercised by the tests.
    // swiftlint:disable:next force_try
    return try! NSRegularExpression(pattern: pattern)
  }()

  // MARK: - More from the discussion

  static let mostSentences = 6

  /// The office's own section for this point where it writes one, else the sentences elsewhere in the
  /// discussion about the same hazard.
  static func passages(
    about point: String, number: Int, hazards: Set<WeatherHazard>, in reading: WeatherReportReading
  ) -> [Passage] {
    if let own = ownSection(number, point: point, in: reading) { return [own] }
    guard !hazards.isEmpty else { return [] }
    var left = mostSentences
    return reading.sections.compactMap { section -> Passage? in
      guard left > 0, !section.isKeyMessages, !isForSpecialists(section.heading) else { return nil }
      let about = (section.paragraphs + section.bullets).flatMap(sentences)
        .filter { !WeatherHazard.named(in: $0).isDisjoint(with: hazards) }
        .prefix(left)
      guard !about.isEmpty else { return nil }
      left -= about.count
      return Passage(heading: section.heading, period: section.period, text: about.joined(separator: " "))
    }
  }

  /// New York follows its list with ".KEY MESSAGE 1..." and Washington with "KEY MESSAGE 1..." inside
  /// the discussion.
  private static func ownSection(_ number: Int, point: String, in reading: WeatherReportReading) -> Passage? {
    let name = "KEY MESSAGE \(number)"
    var body: String?
    if let section = reading.sections.first(where: { $0.heading == name }) {
      body = (section.paragraphs + section.bullets).joined(separator: " ")
    } else {
      for section in reading.sections where !section.isKeyMessages {
        let text = (section.paragraphs + section.bullets).joined(separator: " ")
        guard let start = text.range(of: name + "...") else { continue }
        let rest = text[start.upperBound...]
        body = String(rest[..<(rest.range(of: "KEY MESSAGE ")?.lowerBound ?? rest.endIndex)])
        break
      }
    }
    guard var body = body?.trimmingCharacters(in: .whitespaces) else { return nil }
    // The point again, word for word, before what it is about.
    if body.hasPrefix(point) { body = body.dropFirst(point.count).trimmingCharacters(in: .whitespaces) }
    return body.isEmpty ? nil : Passage(heading: nil, period: nil, text: body)
  }

  private static func isForSpecialists(_ heading: String?) -> Bool {
    guard let heading = heading?.uppercased() else { return false }
    return ["AVIATION", "PRELIMINARY", "WHAT HAS CHANGED", "CLIMATE"].contains { heading.hasPrefix($0) }
      || heading.contains("WATCHES/WARNINGS")
  }

  static func sentences(_ text: String) -> [String] {
    var found: [String] = []
    text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { sentence, _, _, _ in
      if let sentence = sentence?.trimmingCharacters(in: .whitespaces), !sentence.isEmpty { found.append(sentence) }
    }
    return found
  }

  // MARK: - Where

  /// The counties and forecast zones the point names, of those in the office's own area. A name two
  /// states share is settled by the outlines: the county has to lie in one of the office's zones.
  public static func namedAreas(
    in point: String, office: String, tables: MeshWXTables, geometry: MeshWXGeometry
  ) -> [Area] {
    let zones = tables.zones(ofOffice: office)
    let named = zones
      // One word is too little to go on: a zone called "Lake" is not what "lake effect" means.
      .filter { $0.name.contains(" ") && point.contains($0.name) }
      .map { Area(ugc: $0.id, name: $0.name) }
    let counties = tables.counties(inStates: Set(zones.map(\.state)))
      .filter { county in
        guard point.contains("\(county.name) County") || point.contains("\(county.name) Parish") else { return false }
        let centre = MeshWXCoordinate(latitude: county.lat, longitude: county.lon)
        return zones.contains { geometry.contains(centre, ugc: $0.id) == true }
      }
      .map { county in
        Area(ugc: county.ugc, name: "\(county.name) \(point.contains("\(county.name) Parish") ? "Parish" : "County")")
      }
    return (named + counties).sorted { $0.name < $1.name }
  }

  // MARK: - Alerts

  /// The active alerts about the same hazard from the same office, or over the place itself. An alert
  /// is what carries exact counties and an exact end.
  public static func alerts(
    _ alerts: [WeatherAlertItem], hazards: Set<WeatherHazard>, office: String, tables: MeshWXTables
  ) -> [WeatherAlertItem] {
    alerts.filter { item in
      guard !item.isEnded, let hazard = tables.vtec(for: item.warning.event).flatMap(WeatherHazard.init(vtec:)),
            hazards.contains(hazard)
      else { return false }
      return item.placement == .here || tables.officeCode(item.identity.office) == office
    }
  }
}

/// The kinds of weather a key point and an alert can both be about.
public enum WeatherHazard: Sendable, Hashable, CaseIterable {
  case storms, flood, wind, winter, cold, heat, fire, coast, marine, fog, tropical

  /// Off the hazard half of an alert's code: "FZ" of "FZ.W".
  init?(vtec: String) {
    let code = String(vtec.prefix { $0 != "." })
    guard let hazard = Self.allCases.first(where: { $0.codes.contains(code) }) else { return nil }
    self = hazard
  }

  private var codes: Set<String> {
    switch self {
    case .storms: ["TO", "SV", "EW"]
    case .flood: ["FF", "FA", "FL"]
    case .wind: ["WI", "HW", "LW", "DS", "DU"]
    case .winter: ["WS", "WW", "BZ", "IS", "LE", "ZR", "SQ"]
    case .cold: ["FZ", "FR", "HZ", "EC", "CW", "WC"]
    case .heat: ["HT", "EH", "XH"]
    case .fire: ["FW"]
    case .coast: ["CF", "LS", "SU", "RP", "BH"]
    case .marine: ["SC", "GL", "SR", "SE", "HF", "MA"]
    case .fog: ["FG", "ZF", "MF", "SM"]
    case .tropical: ["TR", "HU", "SS"]
    }
  }

  private var words: String {
    switch self {
    case .storms: #"thunderstorm|tornado|\bhail|severe (?:thunder)?(?:storm|weather)|strong (?:to severe )?storms|showers and storms|damaging wind"#
    case .flood: #"flood|heavy rain|rainfall"#
    case .wind: #"\bwinds?\b(?! chill)|\bwindy\b|\bgust|\bbreez"#
    case .winter: #"\bsnow|\bsleet|\bic(?:e|y|ing)\b|freezing rain|freezing drizzle|blizzard|wintry|winter storm"#
    case .cold: #"\bfreezes?\b|\bfrost|frigid|wind chill|(?:sub|near)-?\s?freezing|(?:very|bitter(?:ly)?|extreme|dangerously) cold|cold temperatures|cold conditions"#
    case .heat: #"\bheat\b|\bhot\b"#
    case .fire: #"fire weather|red flag|fire danger|wildfire|relative humidity"#
    case .coast: #"coastal flood|\bsurf\b|rip current|\btid(?:e|es|al)\b|\bbeach"#
    case .marine: #"\bgale|\bmarine\b|\bseas\b|small craft"#
    case .fog: #"\bfog|\bsmoke\b"#
    case .tropical: #"tropical storm|tropical depression|hurricane|storm surge"#
    }
  }

  static func named(in text: String) -> Set<WeatherHazard> {
    Set(allCases.filter { text.range(of: $0.words, options: [.regularExpression, .caseInsensitive]) != nil })
  }
}
