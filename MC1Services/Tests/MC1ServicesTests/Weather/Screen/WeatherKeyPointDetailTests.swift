import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// The texts are the Weather Service's own, 23 December 2026.
@Suite("More about a key point")
struct WeatherKeyPointDetailTests {
  static let central = -6 * 3600
  static let eastern = -5 * 3600
  static let austin = WeatherReportReadingTests.discussion
  static let austinAt = WeatherReportReadingTests.writtenAt

  static let newYork = """
  .WHAT HAS CHANGED... Wind Advisory expanded into portions of NE NJ and the Lower Hudson Valley. High wind \
  Warning now in effect for Suffolk County and New London County. && .KEY MESSAGES... 1) An impactful, \
  multi-hazard storm system affects the region tonight through Christmas Day morning with heavy rainfall that \
  could lead to flooding and strong to damaging wind gusts. 2) Widespread moderate coastal flood impacts \
  possible around times of high tide Thursday morning. Widespread oceanfront dune erosion and localized \
  overwash potential due to high surf Thu AM into Fri AM. && .DISCUSSION... .KEY MESSAGE 1... No significant \
  changes to forecast thinking that an impactful storm system moves through the region tonight into Christmas Day.
  """

  private func points(_ text: String, at written: Date) throws -> WeatherKeyPoints {
    let reading = WeatherReportReading(text)
    let section = try #require(reading.keyMessages)
    return WeatherKeyPoints(
      points: section.bullets, writtenAt: section.writtenAt ?? written, isOfficeTime: section.writtenAt != nil,
      clockOffset: section.clockOffset, reading: reading, wasCut: true
    )
  }

  private func date(_ day: Int, _ hour: Int = 0, offset: Int = central) -> Date {
    WeatherKeyPointDetail.calendar(offset: offset)
      .date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)) ?? .distantPast
  }

  // MARK: - Reading the list

  @Test func `every style of list an office writes comes back as points`() {
    func bullets(_ list: String) -> [String]? {
      WeatherReportReading(".KEY MESSAGES... \(list) && .DISCUSSION... More.").keyMessages?.bullets
    }
    let two = ["Heavy rain tonight.", "Colder on Thursday."]
    #expect(bullets("- Heavy rain tonight. - Colder on Thursday.") == two)
    #expect(bullets("* Heavy rain tonight. * Colder on Thursday.") == two)
    #expect(bullets("1) Heavy rain tonight. 2) Colder on Thursday.") == two)
    #expect(bullets("1. Heavy rain tonight. 2. Colder on Thursday.") == two)
    #expect(bullets("- 1) Heavy rain tonight. - 2) Colder on Thursday.") == two)
  }

  @Test func `a number inside a point does not open another`() {
    let text = ".KEY MESSAGES... 1. Storms may be severe, level 2. Some hail is possible. 2. Gusts between 3 - 5 PM. &&"
    #expect(WeatherReportReading(text).keyMessages?.bullets
      == ["Storms may be severe, level 2. Some hail is possible.", "Gusts between 3 - 5 PM."])
    let dashed = ".KEY MESSAGES... - Windiest 3 - 5 PM today. - Colder tonight. &&"
    #expect(WeatherReportReading(dashed).keyMessages?.bullets == ["Windiest 3 - 5 PM today.", "Colder tonight."])
  }

  @Test func `the last point stops where the office ends its list`() {
    let last = "Showers from Friday into Saturday, increasing the potential for shower activity."
    let sanJuan = ".KEY MESSAGES... Updated at 435 AM AST Wed Dec 23 2026 * Hazardous coastal conditions today. * \(last) "
      + "&& .Short Term(Today through Friday)... Issued at 435 AM AST Wed Dec 23 2026 Relatively tranquil weather prevailed."
    let reading = WeatherReportReading(sanJuan)
    #expect(reading.keyMessages?.bullets == ["Hazardous coastal conditions today.", last])
    // What follows is kept, on its own.
    #expect(reading.sections.last?.paragraphs.first?.contains("Relatively tranquil weather prevailed.") == true)

    let boulder = ".KEY MESSAGES... - Mountain snow Friday night. && .DISCUSSION /Through Tuesday/... Issued at 1122 PM MST "
      + "Tue Dec 22 2026 A secondary cold front has pushed through."
    #expect(WeatherReportReading(boulder).keyMessages?.bullets == ["Mountain snow Friday night."])
    #expect(WeatherReportReading(boulder).sections.last?.heading == "DISCUSSION /Through Tuesday/")
  }

  @Test func `New York's two points are found past its other headings`() throws {
    let found = try points(Self.newYork, at: date(23, 5))
    #expect(found.points.count == 2)
    #expect(found.points[0].hasPrefix("An impactful, multi-hazard storm"))
    #expect(found.points[1].hasSuffix("Thu AM into Fri AM."))
    #expect(!found.isOfficeTime)
  }

  @Test func `points are older from six hours on`() throws {
    let found = try points(Self.austin, at: Self.austinAt)
    #expect(!found.isOlder(now: Self.austinAt.addingTimeInterval(5 * 3600)))
    #expect(found.isOlder(now: Self.austinAt.addingTimeInterval(6 * 3600)))
  }

  // MARK: - When

  @Test func `a morning is over at noon and a bare day at midnight`() throws {
    let detail = try #require(WeatherKeyPointDetail.make(
      points: points(Self.austin, at: Self.austinAt), index: 0, fallbackOffset: 0
    ))
    let day = try #require(detail.days.first)
    #expect(detail.days.count == 1)
    #expect(day.quote == "early Wednesday morning")
    #expect(day.date == date(23))
    #expect(!day.isPast(now: date(23, 11)))
    #expect(day.isPast(now: date(23, 12)))

    let fire = WeatherKeyPointDetail.days(in: "throughout the day on Wednesday", writtenAt: Self.austinAt, offset: Self.central)
    #expect(fire.map(\.endsAt) == [date(24)])
  }

  @Test func `weekdays look ahead from the day they were written`() {
    func days(_ text: String) -> [Date] {
      WeatherKeyPointDetail.days(in: text, writtenAt: Self.austinAt, offset: Self.central).map(\.date)
    }
    #expect(days("Hard and light freezes are in store for Thursday and Friday mornings") == [date(24), date(25)])
    #expect(days("A brief warm-up into the 70s Saturday followed by a front Saturday night") == [date(26), date(26)])
    #expect(days("Dry tonight, colder tomorrow and next on Tuesday") == [date(23), date(24), date(29)])
    #expect(days("Rain last Tuesday, more next Friday").isEmpty)
    #expect(days("Seasonal weather. Sun and clouds, and what was forecast sat well.").isEmpty)
  }

  @Test func `holidays and short weekdays are dates too`() throws {
    let found = try points(Self.newYork, at: date(23, 5, offset: Self.eastern))
    let first = try #require(WeatherKeyPointDetail.make(points: found, index: 0, fallbackOffset: Self.eastern))
    #expect(first.days.map(\.quote) == ["tonight", "Christmas Day morning"])
    #expect(first.days.map(\.date) == [date(23, offset: Self.eastern), date(25, offset: Self.eastern)])
    #expect(first.days[0].endsAt == date(24, 6, offset: Self.eastern))
    let second = try #require(WeatherKeyPointDetail.make(points: found, index: 1, fallbackOffset: Self.eastern))
    #expect(second.days.map(\.quote) == ["Thursday morning", "Fri AM"])
  }

  // MARK: - What about

  @Test func `hazards are read off the words, and a cold front is not a cold hazard`() {
    #expect(WeatherHazard.named(in: "Isolated strong to severe storms possible ahead of a strong cold front") == [.storms])
    #expect(WeatherHazard.named(in: "Breezy to windy conditions and low relative humidity values bring fire weather concerns")
      == [.wind, .fire])
    #expect(WeatherHazard.named(in: "Hard and light freezes are in store") == [.cold])
    #expect(WeatherHazard.named(in: "wind chill values below zero") == [.cold])
    #expect(WeatherHazard.named(in: "Seasonable and dry for Christmas Day.").isEmpty)
  }

  @Test func `every alert code belongs to at most one hazard`() {
    #expect(WeatherHazard(vtec: "FZ.W") == .cold)
    #expect(WeatherHazard(vtec: "FW.A") == .fire)
    #expect(WeatherHazard(vtec: "TS.W") == nil)
    #expect(WeatherHazard(vtec: "SPS") == nil)
  }

  @Test func `the rest of the discussion is searched for the same hazard`() throws {
    let found = try points(Self.austin, at: Self.austinAt)
    let storms = try #require(WeatherKeyPointDetail.make(points: found, index: 0, fallbackOffset: 0))
    #expect(storms.passages.count == 1)
    #expect(storms.passages.first?.heading == "SHORT TERM")
    #expect(storms.passages.first?.period == "Tonight through Thursday night")
    #expect(storms.passages.first?.text.contains("3 or 4 AM Wednesday.") == true)
    // Nothing the radio sent says more about the freezes, and nothing is offered as if it did.
    let freezes = try #require(WeatherKeyPointDetail.make(points: found, index: 2, fallbackOffset: 0))
    #expect(freezes.passages.isEmpty)
  }

  @Test func `an office's own section for a point is used before any search`() throws {
    let detail = try #require(WeatherKeyPointDetail.make(
      points: points(Self.newYork, at: date(23, 5)), index: 0, fallbackOffset: Self.eastern
    ))
    #expect(detail.passages.count == 1)
    #expect(detail.passages.first?.text.hasPrefix("No significant changes") == true)

    let washington = ".KEY MESSAGES... - 1) Heavy rain tonight. - 2) Mild later. && .DISCUSSION... KEY MESSAGE 1...Heavy "
      + "rain tonight. A strong storm system comes together. KEY MESSAGE 2...Mild later. High pressure builds."
    let second = try #require(WeatherKeyPointDetail.make(
      points: points(washington, at: date(23, 5)), index: 0, fallbackOffset: Self.eastern
    ))
    #expect(second.passages.map(\.text) == ["A strong storm system comes together."])
  }

  @Test func `a point past the end of the list has no detail`() throws {
    #expect(try WeatherKeyPointDetail.make(points: points(Self.austin, at: Self.austinAt), index: 3, fallbackOffset: 0) == nil)
  }

  // MARK: - Where

  @Test func `a named county is the one in the office's own area`() async {
    let geometry = MeshWXGeometry.shared
    await geometry.preload()
    func areas(_ text: String, _ office: String) -> [String] {
      WeatherKeyPointDetail.namedAreas(in: text, office: office, tables: .shared, geometry: geometry).map(\.ugc)
    }
    // Three states have a Suffolk; New York's office means its own. Connecticut's old counties are not
    // in the tables, which carry the planning regions that replaced them.
    #expect(areas("High winds for Suffolk County and New London County", "OKX") == ["NYC103"])
    #expect(areas("High winds for Suffolk County", "BOX") == ["MAC025"])
    // Rio Grande Plains is the forecaster's phrase, not a zone or a county: nothing is claimed.
    #expect(areas("across the Southern Edwards Plateau and Rio Grande Plains", "EWX").isEmpty)
    #expect(MeshWXTables.shared.zones(ofOffice: "EWX").count == 33)
  }
}
