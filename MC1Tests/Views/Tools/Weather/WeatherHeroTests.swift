import CoreGraphics
import Foundation
@testable import MC1
import MC1Services
import MeshWX
import Testing

/// The top of the weather page and the card it grows out of (docs/MESHWX_UI.md §21).
@Suite("Weather hero")
@MainActor
struct WeatherHeroTests {
  private func degrees(_ fahrenheit: Int) -> String { WeatherFormatting.temperature(fahrenheit: fahrenheit) }

  @Test func `the line under the temperature says what is known and nothing else`() {
    #expect(WeatherCopy.heroLine(sky: "Clear", high: 56, low: 31) == "Clear, high \(degrees(56)), low \(degrees(31))")
    #expect(WeatherCopy.heroLine(sky: nil, high: 56, low: 31) == "High \(degrees(56)), low \(degrees(31))")
    #expect(WeatherCopy.heroLine(sky: "Clear", high: nil, low: 31) == "Clear, low \(degrees(31))")
    #expect(WeatherCopy.heroLine(sky: "Clear", high: nil, low: nil) == "Clear")
    #expect(WeatherCopy.heroLine(sky: nil, high: nil, low: nil) == nil)
  }

  @Test func `only a swipe from the left edge closes the page`() {
    // The way back everywhere else.
    #expect(WeatherCardZoom.closes(from: CGPoint(x: 4, y: 400), velocity: CGVector(dx: 600, dy: 30)))
    // The pull that refreshes.
    #expect(!WeatherCardZoom.closes(from: CGPoint(x: 200, y: 300), velocity: CGVector(dx: 5, dy: 900)))
    #expect(!WeatherCardZoom.closes(from: CGPoint(x: 10, y: 300), velocity: CGVector(dx: 5, dy: 900)))
    // The previous place.
    #expect(!WeatherCardZoom.closes(from: CGPoint(x: 150, y: 400), velocity: CGVector(dx: 900, dy: 0)))
  }

  @Test func `the navigation bar is told once that text has reached it, page by page`() {
    let scroll = WeatherHeroScroll()
    scroll.moved("a", to: 10)
    #expect(scroll.scrolled.isEmpty)
    scroll.moved("a", to: 80)
    scroll.moved("b", to: -40)
    #expect(scroll.scrolled == ["a"])
    scroll.moved("a", to: 0)
    #expect(scroll.scrolled.isEmpty)
  }

  @Test func `a visit opens on what the card read, and only for the page it read`() async {
    let store = WeatherModelStore()
    let build = await WeatherScreenBuilder.build(WeatherBuildRequest(
      pageID: WeatherPage.myLocationID, place: .none, isRadioConnected: false, isChannelSyncDone: false,
      firmwareSupportsWeather: nil, firmwareVersion: "", now: Date(), calendar: .autoupdatingCurrent,
      offlineStates: [:], stationTowns: [:]
    )).page
    #expect(WeatherModelStore().rootAppeared { true }.screen == nil)
    store.openingBuild = build
    #expect(store.rootAppeared { true }.screen != nil)

    let elsewhere = WeatherToolModel()
    elsewhere.showPage("another place")
    elsewhere.open(on: build)
    #expect(elsewhere.build(for: "another place") == nil)
  }
}
