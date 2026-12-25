import CoreGraphics
import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// What the line under the Get button says, and in what order (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar ask line")
struct WeatherRadarAskLineTests {
  typealias G = WeatherRadarGroundTests
  typealias P = WeatherRadarPageTests

  static let now = P.now
  static let austin = P.closest
  static let houston = P.houstons[0]
  static let overAustin = G.home()
  static let overHouston = G.view(30, -95, width: 1.2)
  static let request = WeatherRadarCard.ask(square: houston)
  static let pending = WeatherRequestStatus.pending(attempt: 0, sentAt: now)
  static let refused = WeatherRequestOutcome.notAvailable(.noData)

  static func settled(_ outcome: WeatherRequestOutcome = .answered, _ secondsAgo: Double = 0) -> WeatherRequestStatus {
    .settled(outcome, at: now.addingTimeInterval(-secondsAgo))
  }

  static func asked(
    _ tile: MeshWXRadarTile = houston, name: String? = "Houston", reaskedAt: Date? = nil, isSeen: Bool = false
  ) -> WeatherRadarAsked {
    WeatherRadarAsked(
      tile: tile, request: WeatherRadarCard.ask(square: tile), spot: overHouston.spot, name: name,
      sentAt: now.addingTimeInterval(-60), reaskedAt: reaskedAt, isSeen: isSeen)
  }

  /// The line for a view, by default over Austin with everything asked for over Houston.
  static func line(
    _ ground: WeatherRadarGround = overAustin, title: String? = "Austin", asked: WeatherRadarAsked? = nil,
    _ status: WeatherRequestStatus? = nil, arriving: MeshWXRadarTile? = nil, block: WeatherRequestBlock? = nil,
    isOtherPending: Bool = false, isTooSoon: Bool = false, brought: WeatherRadarAskLine.Brought? = nil,
    quietSince: Date? = nil, isRunning: Bool = false, isMiddleGray: Bool = false, isWiderNews: Bool = false,
    isPartlyOld: Bool = false
  ) -> WeatherRadarAskLine {
    .make(
      asked: asked, askedStatus: status, isOnScreen: asked?.isOnScreen(ground) ?? false, title: title,
      arriving: arriving, isArrivingOnScreen: arriving.map { WeatherRadarAsked.isOnScreen($0, ground) } ?? false,
      block: block, isOtherPending: isOtherPending, isTooSoon: isTooSoon, brought: brought, quietSince: quietSince,
      isRunning: isRunning, isMiddleGray: isMiddleGray, isWiderNews: isWiderNews, isPartlyOld: isPartlyOld)
  }

  // MARK: - The order

  /// Each case with the ones after it also true, as far as they can be.
  @Test
  func `the lines come in the order of the contract`() {
    let quiet = Self.now.addingTimeInterval(-7200)
    let here = Self.asked(Self.austin, name: "Austin")
    let block = WeatherRequestBlock.radioOffline
    #expect(Self.line(asked: here, Self.pending, arriving: Self.austin, block: block) == .own(Self.pending))
    #expect(Self.line(arriving: Self.austin, block: block) == .lastHour)
    #expect(Self.line(asked: Self.asked(), Self.pending, block: block, isOtherPending: true) == .blocked(block))
    #expect(Self.line(asked: Self.asked(), Self.pending, isOtherPending: true) == .elsewherePending(name: "Houston"))
    #expect(Self.line(isOtherPending: true, isTooSoon: true) == .waiting)
    #expect(Self.line(asked: here, Self.settled(), isTooSoon: true) == .tooSoon)
    #expect(Self.line(asked: here, Self.settled(Self.refused), quietSince: quiet, isWiderNews: true)
      == .own(Self.settled(Self.refused)))
    #expect(Self.line(asked: Self.asked(), Self.settled(), quietSince: quiet, isWiderNews: true)
      == .elsewhereArrived(name: "Houston"))
    #expect(Self.line(quietSince: quiet, isRunning: true, isWiderNews: true) == .wider)
    #expect(Self.line(quietSince: quiet, isRunning: true) == .quiet(quiet))
    #expect(Self.line(isRunning: true, isMiddleGray: true) == .lastHourShown)
    #expect(Self.line(isMiddleGray: true, isPartlyOld: true) == .gray)
    #expect(Self.line(isPartlyOld: true) == .someOld)
    #expect(Self.line() == .idle)
  }

  @Test
  func `an outcome goes after five minutes`() {
    func line(_ secondsAgo: Double, over ground: WeatherRadarGround) -> WeatherRadarAskLine {
      let status = WeatherRequestStatus.resolve(
        request: Self.request, block: nil, pending: [],
        outcomes: [Self.request: WeatherSettledOutcome(outcome: .answered, at: Self.now.addingTimeInterval(-secondsAgo))],
        now: Self.now)
      return Self.line(ground, asked: Self.asked(), status)
    }
    #expect(line(299, over: Self.overHouston) == .own(Self.settled(.answered, 299)))
    #expect(line(300, over: Self.overHouston) == .idle)
    #expect(line(299, over: Self.overAustin) == .elsewhereArrived(name: "Houston"))
    #expect(line(300, over: Self.overAustin) == .idle)
  }

  @Test
  func `of two asks the one on the air is told of, else the newer outcome`() {
    let (here, there) = (Self.asked(Self.austin, name: "Austin"), Self.asked())
    func leading(_ first: WeatherRequestStatus, _ second: WeatherRequestStatus) -> MeshWXRadarTile? {
      WeatherRadarAsked.leading([(there, first), (here, second)], on: Self.overAustin)?.tile
    }
    #expect(leading(Self.settled(.answered, 30), Self.settled(Self.refused, 60)) == Self.houston)
    #expect(leading(Self.settled(.answered, 90), Self.settled(Self.refused, 60)) == Self.austin)
    #expect(leading(Self.settled(), Self.pending) == Self.austin)
    #expect(leading(.idle, .idle) == Self.houston)
    // A seen one says nothing here.
    let seen = WeatherRadarAsked.leading(
      [(Self.asked(isSeen: true), Self.settled()), (here, Self.settled(Self.refused, 60))], on: Self.overAustin)
    #expect(seen?.tile == Self.austin)
    #expect(WeatherRadarAsked.leading([], on: Self.overAustin) == nil)
  }

  // MARK: - On screen

  @Test
  func `a small pan while waiting keeps Asking`() {
    let home = Self.overAustin
    let asked = Self.asked(Self.austin, name: "Austin")
    // Over several lines of the grid, one after the other.
    for (right, down) in [(20.0, 0.0), (120, 0), (-150, 60), (0, 200), (200, -100), (300, 0)] {
      #expect(Self.line(G.panned(home, right: right, down: down), asked: asked, Self.pending) == .own(Self.pending))
    }
    #expect(Self.line(G.panned(home, right: 700), title: "Houston", asked: asked, Self.pending)
      == .elsewherePending(name: "Austin"))
  }

  @Test
  func `zoomed out over the patch it is on screen`() {
    let asked = Self.asked(Self.austin)
    for width in [0.05, 1, 4, 12, 40] {
      #expect(asked.isOnScreen(G.view(31.5, -96, width: max(width, 6))))
      #expect(asked.isOnScreen(G.view(30, -98, width: width)))
    }
    // A corner of it, and neither half of it nor a quarter of the view.
    #expect(!asked.isOnScreen(G.view(31.4, -96.5, width: 1.4)))
    // Over 180 degrees.
    #expect(Self.asked(MeshWXRadarTile(south: 9, west: 178, zoom: 0)).isOnScreen(G.view(10, -178, width: 8)))
  }

  // MARK: - Names

  @Test
  func `ground asked for with the title's own name, or with none, is not named`() {
    for (name, title) in [("Houston", "Houston"), (nil, "Austin")] as [(String?, String?)] {
      let asked = Self.asked(name: name)
      #expect(Self.line(title: title, asked: asked, Self.pending) == .waiting)
      #expect(Self.line(title: title, asked: asked, Self.settled()) == .elsewhereArrived(name: nil))
      #expect(Self.line(title: title, asked: asked, Self.settled(Self.refused)) == .elsewhereMissing(name: nil))
      #expect(Self.line(title: title, asked: asked, Self.settled()).offersShow)
    }
    #expect(Self.line(title: nil, asked: Self.asked(), Self.settled()) == .elsewhereArrived(name: "Houston"))
  }

  @Test
  func `a last hour arriving elsewhere, and a second weather radio being asked, are still on their way`() {
    let onItsWay = WeatherRadarAskLine.elsewherePending(name: "Houston")
    #expect(Self.line(asked: Self.asked(), Self.settled(), arriving: Self.houston) == onItsWay)
    #expect(Self.line(arriving: Self.houston) == .waiting)
    let noAnswer = Self.settled(.timedOut(botWasHeard: false), 10)
    let again = Self.asked(reaskedAt: Self.now.addingTimeInterval(-9))
    #expect(Self.line(asked: again, noAnswer) == onItsWay)
    #expect(!Self.line(asked: again, noAnswer).canAsk)
    // The second one's own outcome is the outcome.
    #expect(Self.line(asked: again, Self.settled(.timedOut(botWasHeard: false), 1)) == .elsewhereMissing(name: "Houston"))
    // No verdict in between over the ground asked for either.
    #expect(Self.line(Self.overHouston, asked: again, noAnswer).isBusy)
  }

  @Test
  func `a seen ask gives no notice, and its reason over its own ground`() {
    let status = Self.settled(Self.refused, 20)
    #expect(Self.line(asked: Self.asked(isSeen: true), status) == .idle)
    #expect(Self.line(Self.overHouston, asked: Self.asked(isSeen: true), status) == .own(status))
  }

  // MARK: - An answer that is on the map

  /// What an answer to an ask a minute ago brought, with this picture held.
  private static func brought(
    madeMinutesBefore age: UInt32, receivedAt: Date = now, isUnchanged: Bool = false,
    outcome: WeatherRequestOutcome = .answered, tile: MeshWXRadarTile = houston, over: [WeatherStoredRadarTile] = [],
    request: WeatherRequest? = nil
  ) -> WeatherRadarAskLine.Brought? {
    let held = WeatherRadarScreenTests.tile(
      south: tile.south, west: tile.west, zoom: tile.zoom,
      takenMinutes: MeshWXPresentation.unixMinutes(for: receivedAt) - age, receivedAt: receivedAt)
    var asked = asked()
    if let request { asked.request = request }
    let tiles = over + [held]
    return .some(WeatherRadarAskLine.brought(
      by: asked, status: settled(outcome), isUnchanged: isUnchanged, tiles: tiles,
      mosaic: .make(tiles: tiles, now: now), on: overHouston)) ?? nil
  }

  private static func said(_ brought: WeatherRadarAskLine.Brought?) -> WeatherRadarAskLine {
    line(overHouston, title: "Houston", asked: asked(), settled(), brought: brought)
  }

  @Test
  func `a fresh answer says nothing, and one ten minutes old is the newest there is`() {
    for (age, line) in [(UInt32(0), WeatherRadarAskLine.idle), (9, .idle), (10, .newest), (40, .newest)] {
      #expect(Self.said(Self.brought(madeMinutesBefore: age)) == line, "\(age)")
    }
  }

  @Test
  func `an answer mostly under a newer picture says so`() {
    // The answer was made 12 minutes before it came, and the wide picture over it is from now.
    let wide = P.held(P.houstons[1], receivedAt: Self.now)
    var newer = wide
    newer.radar.takenMinutes = MeshWXPresentation.unixMinutes(for: Self.now)
    #expect(Self.said(Self.brought(madeMinutesBefore: 12, over: [newer])) == .behind)
    // Within ten minutes the sharper one is on top.
    #expect(Self.said(Self.brought(madeMinutesBefore: 10, over: [newer])) == .newest)
    #expect(Self.said(Self.brought(madeMinutesBefore: 5, over: [newer])) == .idle)
    // Over less than half of it, it is there to see.
    var east = P.held(MeshWXRadarTile(south: 29, west: -95, zoom: 0))
    east.radar.takenMinutes = newer.takenMinutes
    let view = G.view(30, -95.3, width: 1.2)
    #expect(view.share(of: east.tile) < 0.5)
    let came = P.held(Self.houston, minutesOld: 12, receivedAt: Self.now)
    #expect(WeatherRadarAskLine.brought(
      by: Self.asked(), status: Self.settled(), isUnchanged: false, tiles: [came, east],
      mosaic: .make(tiles: [came, east], now: Self.now), on: view) == .newest)
  }

  @Test
  func `an answer that brought nothing on the map keeps its line`() {
    #expect(Self.brought(madeMinutesBefore: 12, receivedAt: Self.now.addingTimeInterval(-61)) == nil)
    #expect(Self.brought(madeMinutesBefore: 12, isUnchanged: true) == nil)
    #expect(Self.brought(madeMinutesBefore: 12, tile: P.houstons[1]) == nil, "not the patch asked for")
    #expect(Self.said(nil) == .own(Self.settled()))
    let held = WeatherRequestOutcome.alreadyReceived(receivedAt: Self.now, contentAsOf: Self.now)
    for outcome in [Self.refused, .timedOut(botWasHeard: false), held] {
      #expect(Self.brought(madeMinutesBefore: 12, outcome: outcome) == nil)
      #expect(Self.line(Self.overHouston, asked: Self.asked(), Self.settled(outcome)) == .own(Self.settled(outcome)))
    }
    // A last hour of only older pictures: the one drawn is another.
    let loop = WeatherRequest.radarLoop(latitude: 30, longitude: -95, zoom: 0, held: [])
    let drawn = P.held(Self.houston, receivedAt: Self.now.addingTimeInterval(-600))
    #expect(Self.brought(madeMinutesBefore: 30, over: [drawn], request: loop) == nil)
  }

  // MARK: - Pictures nobody here asked for

  @Test
  func `a coarser picture of somebody else's over the middle is said for 5 minutes, and an own one is not`() {
    let sharp = P.held(Self.austin, minutesOld: 14)
    let wide = P.held(P.widest)
    let (before, after) = (
      WeatherRadarMosaic.make(tiles: [sharp], now: Self.now), WeatherRadarMosaic.make(tiles: [sharp, wide], now: Self.now)
    )
    let middle = Self.overAustin.middle
    #expect(WeatherRadarAskLine.isWider(after, than: before, at: middle, isAnswer: false))
    #expect(!WeatherRadarAskLine.isWider(after, than: before, at: middle, isAnswer: true))
    #expect(!WeatherRadarAskLine.isWider(before, than: after, at: middle, isAnswer: false))
    // Over gray ground it is a gain, and elsewhere it is not here.
    let none = WeatherRadarMosaic.make(tiles: [], now: Self.now)
    #expect(!WeatherRadarAskLine.isWider(after, than: none, at: middle, isAnswer: false))
    #expect(!WeatherRadarAskLine.isWider(
      after, than: before, at: MeshWXCoordinate(latitude: 40, longitude: -80), isAnswer: false))

    let aim = WeatherRadarAimTests.aim(Self.overAustin, [sharp, wide], now: Self.now)
    #expect(aim.isMiddleCoarse && aim.button == .sharper)
    func came(_ secondsAgo: Double) -> WeatherStoredRadarTile {
      var came = wide
      came.receivedAt = Self.now.addingTimeInterval(-secondsAgo)
      return came
    }
    func isNews(_ secondsAgo: Double, _ aim: WeatherRadarAim) -> Bool {
      WeatherRadarAskLine.isWiderNews(came(secondsAgo), shown: wide, aim: aim, now: Self.now)
    }
    #expect(isNews(0, aim) && isNews(299, aim) && !isNews(300, aim))
    // Also while the sharp one cannot be asked for yet, and no more once a sharp one is drawn.
    #expect(isNews(0, WeatherRadarAimTests.aim(Self.overAustin, [sharp, wide], pending: [Self.austin], now: Self.now)))
    #expect(!isNews(0, WeatherRadarAimTests.aim(Self.overAustin, [P.held(Self.austin)], now: Self.now)))
    #expect(!WeatherRadarAskLine.isWiderNews(nil, shown: wide, aim: aim, now: Self.now))
    // Only over the ground it took: another coarse picture is no news.
    #expect(!WeatherRadarAskLine.isWiderNews(came(0), shown: P.held(P.houstons[1]), aim: aim, now: Self.now))
    #expect(!WeatherRadarAskLine.isWiderNews(came(0), shown: nil, aim: aim, now: Self.now))
  }

  @Test
  func `old ground beside a fresh middle is said`() {
    let east = MeshWXRadarTile(south: 29, west: -97, zoom: 0)
    let page = P.page(G.view(30, -97.3, width: 1.2), [P.held(P.closest), P.held(east, minutesOld: 40)])
    #expect(page.isPartlyOld)
    #expect(Self.line(isMiddleGray: page.middle == .gray, isPartlyOld: page.isPartlyOld) == .someOld)
  }

  @Test
  func `the button waits while anything is on the air, and spins only for ground on screen`() {
    let here = Self.asked(Self.austin)
    let waiting = [
      Self.line(asked: here, Self.pending), Self.line(arriving: Self.austin), Self.line(block: .radioOffline),
      Self.line(asked: Self.asked(), Self.pending), Self.line(isOtherPending: true)
    ]
    #expect(waiting.allSatisfy { !$0.canAsk && !$0.offersShow })
    #expect(waiting.map(\.isBusy) == [true, false, false, false, false])
    let free = [
      Self.line(asked: here, Self.settled(Self.refused)), Self.line(quietSince: Self.now), Self.line(isRunning: true),
      Self.line(isMiddleGray: true), Self.line(isWiderNews: true), Self.line(isPartlyOld: true), Self.line()
    ]
    #expect(free.allSatisfy { $0.canAsk && !$0.isBusy && !$0.offersShow })
  }
}
