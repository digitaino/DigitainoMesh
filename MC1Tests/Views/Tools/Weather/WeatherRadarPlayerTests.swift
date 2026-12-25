import Foundation
import MC1Services
import MeshWX
import Testing
import UIKit

@testable import MC1

/// The loop on the Map's radar page: which picture is up, whatever arrives or ages out meanwhile
/// (docs/MESHWX_UI.md §18.5).
@Suite("Weather radar player")
@MainActor
struct WeatherRadarPlayerTests {
  typealias R = WeatherRadarFixture

  /// The loop of pictures so many minutes old.
  private func loop(_ minutesOld: [UInt32]) -> WeatherRadarLoop {
    R.page(R.closest, minutesOld.map { R.picture(minutesOld: $0) }).loop
  }

  private func taken(_ minutesOld: UInt32) -> UInt32 {
    MeshWXPresentation.unixMinutes(for: WeatherFormattingTests.now) - minutesOld
  }

  @Test
  func `Play starts at the oldest picture, and from a pause where it paused`() {
    let player = WeatherRadarPlayer()
    let hour = loop([45, 30, 15, 0])
    #expect(player.position(in: hour) == nil)
    player.toggle(loop: hour)
    #expect(player.isPlaying && player.position(in: hour) == taken(45))
    player.advance(loop: hour)
    #expect(player.position(in: hour) == taken(30))
    player.toggle(loop: hour)
    #expect(!player.isPlaying && player.position(in: hour) == taken(30))
    player.toggle(loop: hour)
    #expect(player.isPlaying && player.position(in: hour) == taken(30))
  }

  @Test
  func `the loop goes round, and pausing on the newest is at rest`() {
    let player = WeatherRadarPlayer()
    let hour = loop([15, 0])
    player.toggle(loop: hour)
    player.advance(loop: hour)
    #expect(player.position(in: hour) == taken(0))
    player.toggle(loop: hour)
    #expect(!player.isPlaying && player.shown == nil)
    player.toggle(loop: hour)
    player.advance(loop: hour)
    player.advance(loop: hour)
    #expect(player.position(in: hour) == taken(15))
  }

  /// Leaving the page, the Map or the app pauses wherever the loop is.
  @Test
  func `paused from outside on the newest, a newer picture is the one shown`() {
    let player = WeatherRadarPlayer()
    let hour = loop([45, 30, 15])
    player.toggle(loop: hour)
    player.advance(loop: hour)
    player.advance(loop: hour)
    #expect(player.isPlaying && player.position(in: hour) == taken(15))
    player.pause()
    #expect(player.position(in: hour) == nil)
    #expect(player.position(in: loop([45, 30, 15, 0])) == nil)
    player.toggle(loop: hour)
    #expect(player.position(in: hour) == taken(45))
  }

  @Test
  func `choosing a picture pauses, and choosing the newest is at rest`() {
    let player = WeatherRadarPlayer()
    let hour = loop([30, 15, 0])
    player.toggle(loop: hour)
    player.show(taken(15), loop: hour)
    #expect(!player.isPlaying && player.position(in: hour) == taken(15))
    player.show(taken(0), loop: hour)
    #expect(player.shown == nil)
  }

  @Test
  func `a picture arriving keeps the position`() {
    let player = WeatherRadarPlayer()
    player.show(taken(15), loop: loop([30, 15, 5]))
    #expect(player.position(in: loop([45, 30, 15, 5])) == taken(15))
    #expect(player.position(in: loop([30, 15, 5, 0])) == taken(15))
  }

  @Test
  func `a picture that leaves the hour gives way to the oldest while playing and to rest while paused`() {
    let player = WeatherRadarPlayer()
    player.toggle(loop: loop([60, 30, 15, 0]))
    #expect(player.position(in: loop([30, 15, 0])) == taken(30))
    player.advance(loop: loop([30, 15, 0]))
    #expect(player.shown == taken(15))
    player.pause()
    #expect(player.position(in: loop([30, 0])) == nil)
  }

  @Test
  func `with fewer than two pictures it stops, and a later one does not start it`() {
    for left in [[], [UInt32(0)]] {
      let player = WeatherRadarPlayer()
      player.toggle(loop: loop([15, 0]))
      player.advance(loop: loop(left))
      #expect(!player.isPlaying && player.shown == nil)
      #expect(player.position(in: loop([15, 0])) == nil)
      player.toggle(loop: loop(left))
      #expect(!player.isPlaying)
    }
  }

  @Test
  func `pause keeps the picture and reset goes back to the newest`() {
    let player = WeatherRadarPlayer()
    let hour = loop([30, 15, 0])
    player.toggle(loop: hour)
    player.pause()
    #expect(!player.isPlaying && player.position(in: hour) == taken(30))
    player.toggle(loop: hour)
    player.reset()
    #expect(!player.isPlaying && player.position(in: hour) == nil)
  }

  // MARK: - A new square under the person's zoom

  @Test
  func `playing goes on from the same minute, and from the oldest without it`() {
    let player = WeatherRadarPlayer()
    let hour = loop([45, 30, 15, 0])
    player.toggle(loop: hour)
    player.advance(loop: hour)
    #expect(player.position(in: hour) == taken(30))
    let same = loop([30, 15, 0])
    player.follow(loop: same)
    #expect(player.isPlaying && player.position(in: same) == taken(30))
    let without = loop([44, 14])
    player.follow(loop: without)
    #expect(player.isPlaying && player.position(in: without) == taken(44))
    // On the newest it goes on from the newest.
    player.advance(loop: without)
    #expect(player.position(in: without) == taken(14))
    player.follow(loop: hour)
    #expect(player.isPlaying && player.position(in: hour) == taken(0))
  }

  @Test
  func `playing stops on a square with fewer than two pictures`() {
    for left in [[], [UInt32(15)]] {
      let player = WeatherRadarPlayer()
      player.toggle(loop: loop([15, 0]))
      player.follow(loop: loop(left))
      #expect(!player.isPlaying && player.shown == nil)
    }
  }

  @Test
  func `paused on an older picture stays on its minute, and goes to the newest without it`() {
    let player = WeatherRadarPlayer()
    player.show(taken(15), loop: loop([30, 15, 0]))
    player.follow(loop: loop([45, 15, 5]))
    #expect(!player.isPlaying && player.position(in: loop([45, 15, 5])) == taken(15))
    player.follow(loop: loop([45, 30, 5]))
    #expect(!player.isPlaying && player.shown == nil)
    // The minute is forgotten: a picture of it that arrives later does not come up.
    #expect(player.position(in: loop([45, 30, 15, 5])) == nil)
  }

  @Test
  func `paused on what is the new square's newest is at rest, so the next picture to arrive is shown`() {
    let player = WeatherRadarPlayer()
    player.show(taken(15), loop: loop([30, 15, 0]))
    player.follow(loop: loop([45, 30, 15]))
    #expect(player.position(in: loop([45, 30, 15])) == nil)
    #expect(player.position(in: loop([45, 30, 15, 0])) == nil)
  }

  @Test
  func `at rest stays at rest`() {
    let player = WeatherRadarPlayer()
    player.follow(loop: loop([30, 15, 0]))
    #expect(!player.isPlaying && player.shown == nil)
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
    R.page(R.closest, minutesOld.enumerated().map { index, age in
      R.picture(minutesOld: age, receivedAt: Self.now.addingTimeInterval(index < seconds.count ? seconds[index] : 0))
    }).loop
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
