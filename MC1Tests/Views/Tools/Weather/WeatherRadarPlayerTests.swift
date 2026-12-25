import Foundation
import MC1Services
import MeshWX
import Testing
import UIKit

@testable import MC1

/// Play on the Map's radar page: which mark is up, and when a run ends (docs/MESHWX_UI.md §18.5).
@Suite("Weather radar player")
@MainActor
struct WeatherRadarPlayerTests {
  typealias R = WeatherRadarFixture

  /// A run over pictures of Austin's own square so many minutes old.
  private func run(_ minutesOld: [UInt32] = [48, 33, 18, 3]) throws -> WeatherRadarRun {
    try #require(R.page(minutesOld.map { R.picture(minutesOld: $0) }).run)
  }

  @Test
  func `Play begins with the first mark a moment after the tap, and from a pause where it paused`() throws {
    let player = WeatherRadarPlayer()
    let hour = try run()
    #expect(hour.marks.count == 4)
    player.toggle(hour)
    // The button is Pause at once, and the pictures at rest stay until the first mark.
    #expect(player.isPlaying && player.mark == nil && player.seconds == 0.4)
    player.advance()
    #expect(player.mark == 0 && player.seconds == 0.8)
    player.advance()
    player.toggle(nil)
    #expect(!player.isPlaying && player.mark == 1)
    player.toggle(nil)
    #expect(player.isPlaying && player.mark == 1)
  }

  @Test
  func `it goes round, longest on the last mark, and pausing there ends the run`() throws {
    let player = WeatherRadarPlayer()
    let hour = try run([18, 3])
    player.toggle(hour)
    for _ in 0..<2 { player.advance() }
    #expect(player.mark == 1 && player.seconds == 2)
    player.advance()
    #expect(player.mark == 0)
    player.advance()
    player.toggle(hour)
    #expect(!player.isPlaying && player.run == nil && player.mark == nil)
  }

  @Test
  func `paused before the first mark the run is over`() throws {
    let player = WeatherRadarPlayer()
    player.toggle(try run())
    player.pause()
    #expect(player.run == nil && !player.isPlaying)
  }

  @Test
  func `a touch on the strip begins a run, choosing a mark pauses, and choosing the last ends it`() throws {
    let player = WeatherRadarPlayer()
    let hour = try run()
    player.show(1, of: hour)
    #expect(player.run == hour && player.mark == 1 && !player.isPlaying)
    player.toggle(hour)
    player.show(2, of: hour)
    #expect(!player.isPlaying && player.mark == 2)
    player.show(9, of: hour)
    #expect(player.mark == 2)
    player.show(3, of: hour)
    #expect(player.run == nil)
  }

  @Test
  func `a run is fixed, whatever arrives`() throws {
    let player = WeatherRadarPlayer()
    let hour = try run()
    player.show(1, of: hour)
    let newer = try run([63, 48, 33, 18, 3])
    #expect(newer != hour)
    player.toggle(newer)
    player.advance()
    #expect(player.run == hour && player.mark == 2)
  }

  @Test
  func `nothing plays without a run to play`() {
    let player = WeatherRadarPlayer()
    player.toggle(nil)
    player.show(0, of: nil)
    player.advance()
    #expect(!player.isPlaying && player.run == nil && player.mark == nil)
  }

  @Test
  func `pause keeps the mark and reset goes back to the newest`() throws {
    let player = WeatherRadarPlayer()
    player.toggle(try run())
    player.advance()
    player.pause()
    #expect(!player.isPlaying && player.mark == 0)
    player.reset()
    #expect(player.run == nil && player.mark == nil)
  }
}

/// The last hour while it arrives (docs/MESHWX_UI.md §18.5).
@Suite("Weather radar loop ask")
@MainActor
struct WeatherRadarLoopAskTests {
  typealias R = WeatherRadarFixture

  static let now = WeatherFormattingTests.now
  static let request = WeatherRequest.radarLoop(latitude: 30, longitude: -98, zoom: 0, held: [])
  static let ask = WeatherRadarLoopAsk(square: R.closest, request: request, sentAt: now)

  private func loop(_ minutesOld: [UInt32], receivedAfter seconds: [TimeInterval] = []) -> WeatherRadarLoop {
    WeatherRadarLoop.make(tile: R.closest, tiles: minutesOld.enumerated().map { index, age in
      R.picture(minutesOld: age, receivedAt: Self.now.addingTimeInterval(index < seconds.count ? seconds[index] : 0))
    }, now: Self.now)
  }

  @Test
  func `it is arriving for a minute, or until the hour is full`() {
    #expect(Self.ask.isArriving(loop: .empty, now: Self.now))
    // The first answer has come.
    #expect(Self.ask.isArriving(loop: loop([60]), now: Self.now.addingTimeInterval(12)))
    let late = loop([60, 45], receivedAfter: [12, 50])
    #expect(Self.ask.isArriving(loop: late, now: Self.now.addingTimeInterval(59)))
    #expect(!Self.ask.isArriving(loop: late, now: Self.now.addingTimeInterval(60)))
    #expect(!Self.ask.isArriving(loop: loop([60, 45, 30, 15, 0]), now: Self.now))
  }

  @Test
  func `three pictures and then silence: it ends 15 seconds after the last`() {
    let three = loop([45, 30, 15], receivedAfter: [10, 14, 18])
    #expect(Self.ask.isArriving(loop: three, now: Self.now.addingTimeInterval(32)))
    #expect(!Self.ask.isArriving(loop: three, now: Self.now.addingTimeInterval(33)))
    // Pictures held from before the ask say nothing of it.
    let before = loop([45, 30, 15], receivedAfter: [-300, -200, -100])
    #expect(Self.ask.isArriving(loop: before, now: Self.now.addingTimeInterval(59)))
  }

  @Test
  func `an answer leaves it and anything else ends it`() {
    #expect(Self.ask.settled(.answered, reaskedAt: nil) == Self.ask)
    let ends: [WeatherRequestOutcome] = [
      .timedOut(botWasHeard: false), .notAvailable(.noData), .notAvailable(.rateLimited), .failed("no radio"),
      .alreadyReceived(receivedAt: Self.now, contentAsOf: nil)
    ]
    for outcome in ends {
      #expect(Self.ask.settled(outcome, reaskedAt: nil) == nil)
    }
  }

  @Test
  func `a second weather radio being asked starts the minute again`() throws {
    let later = Self.now.addingTimeInterval(45)
    let again = try #require(Self.ask.settled(.timedOut(botWasHeard: false), reaskedAt: later))
    #expect(again.request == Self.request && again.square == R.closest)
    #expect(again.isArriving(loop: .empty, now: Self.now.addingTimeInterval(100)))
    #expect(!again.isArriving(loop: .empty, now: Self.now.addingTimeInterval(105)))
  }

  /// The first picture changes what the next ask would list, so the row stands for the ask that was sent.
  @Test
  func `while it arrives its own row is busy and every other radar ask waits`() {
    let next = WeatherRequest.radarLoop(latitude: 30, longitude: -98, zoom: 0, held: [1])
    let picture = WeatherRequest.radar(latitude: 30, longitude: -98, zoom: 0)
    let own = WeatherRadarAskRow.ask(next, loopSquare: R.closest, arriving: Self.ask)
    #expect(own.request == Self.request && own.hold == .busy)
    let other = WeatherRadarAskRow.ask(next, loopSquare: R.middle, arriving: Self.ask)
    #expect(other.request == next && other.hold == .waiting)
    let one = WeatherRadarAskRow.ask(picture, loopSquare: nil, arriving: Self.ask)
    #expect(one.request == picture && one.hold == .waiting)
    #expect(WeatherRadarAskRow.ask(picture, loopSquare: nil, arriving: nil).hold == nil)
  }

  @Test
  func `a request on the air or a reason not to ask speaks for itself`() {
    #expect(WeatherAskButton.hold(.busy, over: .idle) == .busy)
    #expect(WeatherAskButton.hold(.busy, over: .settled(.answered, at: Self.now)) == .busy)
    #expect(WeatherAskButton.hold(.waiting, over: .waitingForOther) == .waiting)
    #expect(WeatherAskButton.hold(.busy, over: .pending(attempt: 0, sentAt: Self.now)) == nil)
    #expect(WeatherAskButton.hold(.waiting, over: .blocked(.noBot)) == nil)
    #expect(WeatherAskButton.hold(nil, over: .idle) == nil)
  }
}

/// Which gestures wait for a drag along the strip (docs/MESHWX_UI.md §18.5).
@Suite("Weather radar strip drag")
@MainActor
struct WeatherRadarStripPanTests {
  @Test
  func `the swipe back from anywhere waits for the strip, and the edge swipe and scrolling do not`() throws {
    guard #available(iOS 26, *) else { return }
    let page = UIViewController()
    let navigation = UINavigationController(rootViewController: page)
    navigation.loadViewIfNeeded()
    navigation.view.layoutIfNeeded()
    let list = UIScrollView()
    page.view.addSubview(list)
    let strip = UIView()
    list.addSubview(strip)
    let pan = UIPanGestureRecognizer()
    strip.addGestureRecognizer(pan)
    let coordinator = WeatherRadarStripPan.Coordinator()

    let anywhere = try #require(navigation.interactiveContentPopGestureRecognizer)
    let edge = try #require(navigation.interactivePopGestureRecognizer)
    #expect(coordinator.gestureRecognizer(pan, shouldBeRequiredToFailBy: anywhere))
    #expect(!coordinator.gestureRecognizer(pan, shouldBeRequiredToFailBy: edge))
    #expect(!coordinator.gestureRecognizer(pan, shouldBeRequiredToFailBy: list.panGestureRecognizer))
  }
}
