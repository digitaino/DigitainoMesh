import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// Which of this phone's list requests an arriving list answers, and what each has seen since.
@Suite("Weather list asks")
struct WeatherListAsksTests {
  private typealias F = WeatherFixture
  private let other: UInt16 = 0x0102
  private let first = UUID()
  private let second = UUID()

  private func answering(_ asks: WeatherListAsks, bot: UInt16 = F.botID, builtAt: Date = F.t0, after: TimeInterval) -> UUID? {
    var asks = asks
    return asks.answering(botID: bot, builtAt: builtAt, at: F.t0.addingTimeInterval(after))?.id
  }

  @Test
  func `the oldest request on the air is the one a list answers`() {
    var asks = WeatherListAsks()
    #expect(answering(asks, after: 0) == nil)
    asks.open(id: first, botID: F.botID, at: F.t0)
    asks.open(id: second, botID: F.botID, at: F.t0.addingTimeInterval(6))
    asks.sent(id: second, at: F.t0.addingTimeInterval(6))
    #expect(answering(asks, after: 7) == second, "the first has not been handed to the radio")
    asks.sent(id: first, at: F.t0)
    #expect(answering(asks, after: 7) == first)
    #expect(answering(asks, bot: other, after: 7) == nil)
    asks.close(id: first)
    #expect(answering(asks, after: 7) == second)
    asks.sent(id: first, at: F.t0)
    #expect(asks.asks.map(\.id) == [second], "a closed request stays closed")
  }

  @Test
  func `a request not yet on the air answers for nothing but sees a gap`() {
    var asks = WeatherListAsks()
    asks.open(id: first, botID: F.botID, at: F.t0)
    #expect(answering(asks, after: 1) == nil)
    asks.gapNoticed(botID: F.botID)
    asks.sent(id: first, at: F.t0)
    #expect(answering(asks, after: 1) == first)
    #expect(asks.asks.first?.gapSinceSend == true)
  }

  @Test
  func `a request stops waiting two minutes after its last transmission`() {
    var asks = WeatherListAsks()
    asks.open(id: first, botID: F.botID, at: F.t0)
    asks.sent(id: first, at: F.t0)
    #expect(answering(asks, after: 120) == first)
    #expect(answering(asks, after: 121) == nil)
    #expect(answering(asks, after: -121) == nil, "a clock set back")

    asks.sent(id: first, at: F.t0.addingTimeInterval(10))
    #expect(answering(asks, after: 130) == first)
    #expect(answering(asks, after: 131) == nil)
    #expect(asks.asks.first?.sentAt == F.t0)

    _ = asks.answering(botID: F.botID, builtAt: F.t0, at: F.t0.addingTimeInterval(131))
    #expect(asks.asks.isEmpty)
  }

  @Test
  func `a gap marks only that bot's requests`() {
    var asks = WeatherListAsks()
    asks.open(id: first, botID: F.botID, at: F.t0)
    asks.open(id: second, botID: other, at: F.t0)
    asks.gapNoticed(botID: F.botID)
    #expect(asks.asks.map(\.gapSinceSend) == [true, false])
    asks.forget(botID: F.botID)
    #expect(asks.asks.map(\.id) == [second])
  }

  @Test
  func `a list built more than three minutes before the request does not answer it`() {
    var asks = WeatherListAsks()
    asks.open(id: first, botID: F.botID, at: F.t0)
    asks.sent(id: first, at: F.t0)
    #expect(answering(asks, builtAt: F.t0.addingTimeInterval(-180), after: 1) == first)
    #expect(answering(asks, builtAt: F.t0.addingTimeInterval(-181), after: 1) == nil)
  }
}
