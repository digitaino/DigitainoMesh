import Foundation

/// A Weather Service text report, read back into the shape it was written in
/// (docs/MESHWX_UI.md §19).
///
/// The bot joins every line of a product with single spaces, because line breaks are airtime. What
/// arrives is one run of text in which the office's own markup survives: `.SHORT TERM...` opens a
/// section, `&&` closes one, and a `-`, a `*`, a `1)` or a `1.` opens a point. This finds those marks again.
/// It never rewrites a word: a mark it does not recognise stays in the text it was found in.
public struct WeatherReportReading: Sendable, Hashable {
  public struct Section: Sendable, Hashable {
    /// The office's own heading, in its own words ("KEY MESSAGES"); nil for text before the first.
    public var heading: String?
    /// What the section says it is about: "Tonight through Thursday night".
    public var period: String?
    /// When the office wrote this section, off its "Issued at 1055 PM CST Tue Dec 22 2026".
    public var writtenAt: Date?
    /// The office's own clock, in seconds from GMT, off the same line.
    public var clockOffset: Int?
    public var paragraphs: [String]
    public var bullets: [String]
    /// The office closed this section, or opened the next one. False for the section a shortened
    /// reply stops in, whose last bullet may be half a sentence.
    public var isClosed: Bool

    /// The section a forecaster writes for everybody else.
    public var isKeyMessages: Bool {
      guard let heading else { return false }
      return Self.keyHeadings.contains { heading.uppercased().hasPrefix($0) }
    }

    static let keyHeadings = ["KEY MESSAGE", "KEY POINT", "HIGHLIGHT"]
  }

  public var sections: [Section]

  /// The forecaster's own key points, whole ones only.
  public var keyMessages: Section? {
    guard var section = sections.first(where: { $0.isKeyMessages && !$0.bullets.isEmpty }) else { return nil }
    if !section.isClosed, let last = section.bullets.last, !Self.endsSentence(last) {
      section.bullets.removeLast()
    }
    return section.bullets.isEmpty ? nil : section
  }

  public init(_ raw: String) {
    let text = raw.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    let full = NSRange(text.startIndex..., in: text)
    let headings = Self.heading.matches(in: text, range: full)
    var sections: [Section] = []

    func string(_ range: NSRange) -> String {
      Range(range, in: text).map { String(text[$0]) } ?? ""
    }
    let lead = NSRange(location: 0, length: headings.first?.range.location ?? full.length)
    if let section = Self.section(heading: nil, body: string(lead), isClosed: !headings.isEmpty) {
      sections.append(section)
    }
    for (index, match) in headings.enumerated() {
      let start = match.range.location + match.range.length
      let end = index + 1 < headings.count ? headings[index + 1].range.location : full.length
      // `&&` ends the section, whatever follows. San Juan's next heading is ".Short Term(Today through
      // Friday)...", which is not in capitals: the forecast ran on from the last key point.
      let body = string(NSRange(location: start, length: end - start))
      let mark = body.range(of: "&&")
      let own = mark.map { String(body[..<$0.upperBound]) } ?? body
      if let section = Self.section(
        heading: string(match.range(at: 1)), body: own, isClosed: index + 1 < headings.count
      ) {
        sections.append(section)
      }
      if let mark, let rest = Self.section(
        heading: nil, body: String(body[mark.upperBound...]), isClosed: index + 1 < headings.count, isLead: false
      ) {
        sections.append(rest)
      }
    }
    self.sections = sections
  }

  // MARK: - One section

  /// - Parameter isLead: this is what comes before the first heading.
  private static func section(
    heading: String?, body raw: String, isClosed: Bool, isLead: Bool = true
  ) -> Section? {
    // `&&` and `$$` close a section; anything after one belongs to no section and is kept.
    let isMarkedClosed = raw.contains("&&") || raw.contains("$$")
    var body = raw
      .replacingOccurrences(of: "&&", with: " ")
      .replacingOccurrences(of: "$$", with: " ")
      .split(separator: " ").joined(separator: " ")
    // "...New AVIATION..." is a note to other offices about which parts changed.
    if heading == nil, isLead { body = replacing(headline, in: body) }

    var section = Section(
      heading: heading, period: nil, writtenAt: nil, clockOffset: nil, paragraphs: [], bullets: [],
      isClosed: isClosed || isMarkedClosed
    )
    if let match = firstMatch(period, in: body) {
      section.period = match.group
      body = match.rest
    }
    if let match = firstMatch(written, in: body), let date = date(from: match.group) {
      section.writtenAt = date
      section.clockOffset = zone(in: match.group)
      body = match.rest
    }

    let isList = section.isKeyMessages || bullet.firstMatch(
      in: body, options: .anchored, range: NSRange(body.startIndex..., in: body)
    ) != nil
    if isList {
      var parts = split(body, by: bullet)
      // New York writes "1) … 2) …" and Greenville "1. … 2. …", with no dash.
      if parts.count == 1, section.isKeyMessages { parts = splitNumbered(body) }
      if let first = parts.first, !first.isEmpty { section.paragraphs.append(first) }
      // Washington writes both: "- 1) …".
      section.bullets = parts.dropFirst().map { replacing(leadingNumber, in: $0) }.filter { !$0.isEmpty }
    } else if !body.isEmpty {
      section.paragraphs = [body]
    }
    return section.paragraphs.isEmpty && section.bullets.isEmpty ? nil : section
  }

  private static func endsSentence(_ text: String) -> Bool {
    text.last.map { ".!?".contains($0) } ?? false
  }

  // MARK: - Marks

  /// `.KEY MESSAGES...` — a full stop, capitals, three full stops, at the start or after a space.
  /// A period between slashes may be in small letters: Boulder writes ".DISCUSSION /Through Tuesday/...".
  private static let heading = regex(
    #"(?:^|(?<=\s))\.([A-Z][A-Z0-9 ,/&'()\-]{2,70}?(?:/[A-Za-z0-9 ]{3,40}/)?)\s?\.\.\."#
  )
  private static let headline = regex(#"(?:^|(?<=\s))\.\.\.[^.]{2,80}\.\.\."#)
  /// "(Tonight through Thursday night)", only straight after the heading.
  private static let period = regex(#"^\(([^)]{3,80})\)\s*"#)
  private static let written = regex(
    #"^(?:Issued|Updated) at (\d{3,4} [AP]M [A-Z][A-Za-z]{2,3} [A-Z][a-z]{2} [A-Z][a-z]{2} \d{1,2} \d{4})\s*"#
  )
  /// A dash or a bullet before a capital or a figure, so "low-level" and "3 - 5 PM" stay whole.
  private static let bullet = regex(#"(?:^|(?<=\s))(?<![0-9]\s)[-*•]\s+(?=[A-Z0-9"])"#)
  /// "2)" anywhere, but "2." only after the end of a sentence: "a level 2. Some hail" is not a point.
  private static let number = regex(#"(?:^|(?<=\s))([0-9]{1,2})(?:\)|(?:(?<=^[0-9])|(?<=[.!?]\s[0-9])|(?<=[.!?]\s[0-9]{2}))\.)\s+(?=[A-Z"])"#)
  private static let leadingNumber = regex(#"^[0-9]{1,2}[.)]\s+(?=[A-Z"])"#)

  private static func regex(_ pattern: String) -> NSRegularExpression {
    // Every pattern is a literal above and is exercised by the tests.
    // swiftlint:disable:next force_try
    try! NSRegularExpression(pattern: pattern)
  }

  private static func firstMatch(
    _ regex: NSRegularExpression, in text: String
  ) -> (group: String, rest: String)? {
    guard let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
          let group = Range(match.range(at: 1), in: text), let whole = Range(match.range, in: text)
    else { return nil }
    return (String(text[group]), String(text[whole.upperBound...]))
  }

  private static func replacing(_ regex: NSRegularExpression, in text: String) -> String {
    regex.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: "")
      .trimmingCharacters(in: .whitespaces)
  }

  private static func split(_ text: String, by regex: NSRegularExpression) -> [String] {
    var parts: [String] = []
    var start = text.startIndex
    for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
      guard let range = Range(match.range, in: text) else { continue }
      parts.append(text[start..<range.lowerBound].trimmingCharacters(in: .whitespaces))
      start = range.upperBound
    }
    parts.append(text[start...].trimmingCharacters(in: .whitespaces))
    return parts
  }

  /// Splits at 1, 2, 3 in turn and at nothing else, so "a level 2. Some storms" stays whole.
  private static func splitNumbered(_ text: String) -> [String] {
    var parts: [String] = []
    var start = text.startIndex
    var next = 1
    for match in number.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
      guard let range = Range(match.range, in: text), let digits = Range(match.range(at: 1), in: text),
            Int(text[digits]) == next
      else { continue }
      parts.append(text[start..<range.lowerBound].trimmingCharacters(in: .whitespaces))
      start = range.upperBound
      next += 1
    }
    parts.append(text[start...].trimmingCharacters(in: .whitespaces))
    return parts
  }

  // MARK: - The office's clock

  private static func zone(in text: String) -> Int? {
    text.split(separator: " ").compactMap { zones[$0.uppercased()] }.first.map { $0 * 3600 }
  }

  /// "522 AM CST Wed Dec 23 2026". The zone is one the Weather Service writes, never the phone's.
  static func date(from text: String) -> Date? {
    let parts = text.split(separator: " ").map(String.init)
    guard parts.count == 7, let clock = Int(parts[0]), let offset = zones[parts[2].uppercased()],
          let month = months.firstIndex(of: parts[4]), let day = Int(parts[5]), let year = Int(parts[6]),
          (1...12).contains(clock / 100), clock % 100 < 60
    else { return nil }
    var calendar = Calendar(identifier: .gregorian)
    guard let zone = TimeZone(secondsFromGMT: offset * 3600) else { return nil }
    calendar.timeZone = zone
    let hour = clock / 100 % 12 + (parts[1] == "PM" ? 12 : 0)
    return calendar.date(from: DateComponents(
      year: year, month: month + 1, day: day, hour: hour, minute: clock % 100
    ))
  }

  private static let months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ]
  private static let zones = [
    "AST": -4, "EST": -5, "EDT": -4, "CST": -6, "CDT": -5, "MST": -7, "MDT": -6, "PST": -8,
    "PDT": -7, "AKST": -9, "AKDT": -8, "HST": -10, "SST": -11, "CHST": 10
  ]
}

/// What a place page puts under "What to know": the forecaster's key points from the discussion
/// this phone asked for, while they are recent enough to be about now (docs/MESHWX_UI.md §19).
public struct WeatherKeyPoints: Sendable, Hashable {
  public var points: [String]
  /// When the office wrote them; the receipt time when the text does not say.
  public var writtenAt: Date
  /// ``writtenAt`` is the office's own time and not when this phone heard it.
  public var isOfficeTime: Bool
  /// The office's clock, for turning its "Thursday" into a date.
  public var clockOffset: Int?
  /// The whole discussion the points head, as far as it was received.
  public var reading: WeatherReportReading
  /// The bot sent only the start of the discussion.
  public var wasCut: Bool

  /// A discussion is rewritten two to four times a day, and its points name weekdays.
  public static let freshFor: TimeInterval = 24 * 60 * 60
  /// From here the page says how old they are and offers to ask again. Nothing refreshes them by
  /// itself: a discussion is up to four packets on a shared channel, or eight as plain Text.
  public static let olderFrom: TimeInterval = 6 * 60 * 60

  public func isOlder(now: Date) -> Bool { now.timeIntervalSince(writtenAt) >= Self.olderFrom }

  /// Only a reply to **this page's** request qualifies. An overheard discussion does not say which
  /// office wrote it, and another city's freeze is not something to know here.
  public static func make(choice: WeatherReportSelection.Choice?, now: Date) -> WeatherKeyPoints? {
    guard let choice, choice.isOwn else { return nil }
    let assembly = choice.item.assembly
    // Past a chunk that never arrived the text may resume in the middle of anything.
    let chunks = assembly.orderedChunks
    let text = chunks.prefix { $0 != nil }.compactMap(\.self).joined()
    let reading = WeatherReportReading(text)
    guard let section = reading.keyMessages else { return nil }
    let writtenAt = section.writtenAt ?? assembly.lastReceivedAt
    guard now.timeIntervalSince(writtenAt) < freshFor else { return nil }
    return WeatherKeyPoints(
      points: section.bullets, writtenAt: writtenAt, isOfficeTime: section.writtenAt != nil,
      clockOffset: section.clockOffset ?? reading.sections.compactMap(\.clockOffset).first, reading: reading,
      wasCut: assembly.wasCut
    )
  }
}
