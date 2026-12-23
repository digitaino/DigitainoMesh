import Foundation
@testable import MC1Services
import MeshWX
import Testing

@Suite("Reading a Weather Service report")
struct WeatherReportReadingTests {
  /// NWS Austin/San Antonio, 23 December 2026, as the bot sends it: one line, cut at a sentence.
  static let discussion = """
  ...New AVIATION... .KEY MESSAGES... Updated at 522 AM CST Wed Dec 23 2026 - Isolated strong to \
  severe storms possible early Wednesday morning ahead of a strong cold front moving across South \
  Central Texas - Breezy to windy conditions and low relative humidity values bring fire weather \
  concerns across the Southern Edwards Plateau and Rio Grande Plains throughout the day on Wednesday \
  - Hard and light freezes are in store for Thursday and Friday mornings && .SHORT TERM... (Tonight \
  through Thursday night) Issued at 1055 PM CST Tue Dec 22 2026 A strong cold is moving across South \
  Central Texas late tonight into early this Wednesday morning. However, thunderstorm development is \
  favored from now (11 PM) tonight through 3 or 4 AM Wednesday.
  """

  static let writtenAt = Date(timeIntervalSince1970: 1_798_024_920) // 2026-12-23 11:22 UTC

  @Test func `key messages come back as bullets with the time the office wrote them`() throws {
    let section = try #require(WeatherReportReading(Self.discussion).keyMessages)
    #expect(section.heading == "KEY MESSAGES")
    #expect(section.writtenAt == Self.writtenAt)
    #expect(section.bullets.count == 3)
    #expect(section.bullets.last == "Hard and light freezes are in store for Thursday and Friday mornings")
    #expect(section.paragraphs.isEmpty)
  }

  @Test func `a section keeps its period and its prose`() throws {
    let reading = WeatherReportReading(Self.discussion)
    #expect(reading.sections.map(\.heading) == ["KEY MESSAGES", "SHORT TERM"])
    let short = try #require(reading.sections.last)
    #expect(short.period == "Tonight through Thursday night")
    #expect(short.bullets.isEmpty)
    #expect(short.paragraphs.count == 1)
    #expect(short.paragraphs[0].hasPrefix("A strong cold is moving"))
    #expect(short.paragraphs[0].hasSuffix("3 or 4 AM Wednesday."))
  }

  @Test func `no word is lost`() {
    let text = WeatherReportReading(Self.discussion).sections
      .flatMap { $0.paragraphs + $0.bullets }
      .joined(separator: " ")
    for words in ["Isolated strong to severe", "fire weather concerns", "freezes are in store", "now (11 PM) tonight"] {
      #expect(text.contains(words))
    }
  }

  @Test func `a reply that stops inside the key messages drops the half point`() {
    let cut = ".KEY MESSAGES... - Freezes Thursday and Friday - Windy conditions with low hum"
    #expect(WeatherReportReading(cut).keyMessages?.bullets == ["Freezes Thursday and Friday"])
    let whole = ".KEY MESSAGES... - Freezes Thursday and Friday. - Windy today."
    #expect(WeatherReportReading(whole).keyMessages?.bullets.count == 2)
  }

  @Test func `a report with no marks is one paragraph`() {
    let text = "3 storm reports Texas: Hail 1.25 Bastrop; Wind 60 mph Austin, 3 - 5 PM low-level jet"
    let reading = WeatherReportReading(text)
    #expect(reading.sections.count == 1)
    #expect(reading.sections[0].paragraphs == [text])
    #expect(reading.keyMessages == nil)
    #expect(WeatherReportReading("").sections.isEmpty)
  }

  @Test func `office clocks are read in the office's zone`() {
    #expect(WeatherReportReading.date(from: "1200 AM CST Wed Dec 23 2026")
      == Date(timeIntervalSince1970: 1_798_005_600))
    #expect(WeatherReportReading.date(from: "1230 PM EDT Tue Jul 7 2026")
      == Date(timeIntervalSince1970: 1_783_441_800))
    #expect(WeatherReportReading.date(from: "1330 PM CST Wed Dec 23 2026") == nil)
    #expect(WeatherReportReading.date(from: "522 AM XYZ Wed Dec 23 2026") == nil)
  }

  // MARK: - Key points on a page

  private func choice(
    _ chunks: [String?], isOwn: Bool = true, receivedAt: Date = writtenAt.addingTimeInterval(600)
  ) -> WeatherReportSelection.Choice {
    var held: [UInt8: String] = [:]
    for (index, chunk) in chunks.enumerated() { held[UInt8(index)] = chunk }
    let assembly = WeatherTextAssembly(
      subject: .forecastDiscussion, group: 1, total: UInt8(chunks.count), chunks: held,
      firstReceivedAt: receivedAt, lastReceivedAt: receivedAt,
      request: isOwn ? .forecastDiscussion(office: "EWX") : nil
    )
    return WeatherReportSelection.Choice(
      item: WeatherTextItem(botID: 1053, assembly: assembly), isOwn: isOwn, isUnknownArea: !isOwn
    )
  }

  @Test func `key points need a reply to this page's own request`() {
    let now = Self.writtenAt.addingTimeInterval(3600)
    let points = WeatherKeyPoints.make(choice: choice([Self.discussion]), now: now)
    #expect(points?.points.count == 3)
    #expect(points?.writtenAt == Self.writtenAt)
    #expect(WeatherKeyPoints.make(choice: choice([Self.discussion], isOwn: false), now: now) == nil)
    #expect(WeatherKeyPoints.make(choice: nil, now: now) == nil)
  }

  @Test func `key points a day old are gone`() {
    let held = choice([Self.discussion])
    #expect(WeatherKeyPoints.make(choice: held, now: Self.writtenAt.addingTimeInterval(23 * 3600)) != nil)
    #expect(WeatherKeyPoints.make(choice: held, now: Self.writtenAt.addingTimeInterval(24 * 3600)) == nil)
  }

  @Test func `nothing is read past a part that never arrived`() {
    let now = Self.writtenAt.addingTimeInterval(3600)
    let held = choice([".KEY MESSAGES... - Freezes Thursday. - Windy con", nil, "&& - Snow in Dallas."])
    #expect(WeatherKeyPoints.make(choice: held, now: now)?.points == ["Freezes Thursday."])
    #expect(WeatherKeyPoints.make(choice: choice([nil, "- Snow."]), now: now) == nil)
  }
}
