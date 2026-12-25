import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// What the line under the Get button says, and in what order (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar ask line")
struct WeatherRadarAskLineTests {
  typealias L = WeatherRadarLookTests

  static let now = WeatherRadarPageTests.now
  static let austin = look(MeshWXRadarTile(south: 29, west: -99, zoom: 0), "Austin")
  static let houston = look(MeshWXRadarTile(south: 29, west: -96, zoom: 0), "Houston")
  static let request = WeatherRequest.radar(latitude: 30, longitude: -95, zoom: 0)
  static let pending = WeatherRequestStatus.pending(attempt: 0, sentAt: now)
  static let refused = WeatherRequestOutcome.notAvailable(.noData)

  static func look(_ square: MeshWXRadarTile, _ name: String?) -> WeatherRadarLook {
    var look = L.look(on: square)
    look.spot = name.map { WeatherRadarSpot(name: $0, coordinate: look.point) }
    return look
  }

  static func settled(_ outcome: WeatherRequestOutcome = .answered, _ secondsAgo: Double = 0) -> WeatherRequestStatus {
    .settled(outcome, at: now.addingTimeInterval(-secondsAgo))
  }

  static func asked(
    _ look: WeatherRadarLook = houston, reaskedAt: Date? = nil, isSeen: Bool = false
  ) -> WeatherRadarAsked {
    WeatherRadarAsked(
      look: look, request: request, sentAt: now.addingTimeInterval(-60), reaskedAt: reaskedAt, isSeen: isSeen)
  }

  static func line(
    look: WeatherRadarLook = austin, reach: WeatherRadarPage.Reach? = nil, own: WeatherRequestStatus = .idle,
    asked: WeatherRadarAsked? = nil, _ askedStatus: WeatherRequestStatus? = nil, covers: Bool = false,
    arriving: MeshWXRadarTile? = nil, isTooSoon: Bool = false, quietSince: Date? = nil
  ) -> WeatherRadarAskLine {
    .make(
      look: look, reach: reach, ownStatus: own, asked: asked, askedStatus: askedStatus, askedCoversLook: covers,
      arrivingSquare: arriving, isTooSoon: isTooSoon, quietSince: quietSince)
  }

  /// Each case with the next one also true, as far as both can be.
  @Test
  func `the lines come in the order of the contract`() {
    let quiet = Self.now.addingTimeInterval(-7200)
    var small = Self.austin
    small.isSmall = true

    #expect(Self.line(own: Self.pending, arriving: Self.austin.square) == .own(Self.pending))
    #expect(Self.line(own: .blocked(.radioOffline), arriving: Self.austin.square) == .lastHour)
    #expect(Self.line(own: .blocked(.radioOffline), asked: Self.asked(), Self.pending) == .blocked(.radioOffline))
    #expect(Self.line(own: .waitingForOther, asked: Self.asked(), Self.pending) == .elsewherePending(name: "Houston"))
    #expect(Self.line(own: .waitingForOther, isTooSoon: true) == .waiting)
    #expect(Self.line(own: Self.settled(), isTooSoon: true) == .tooSoon)
    #expect(Self.line(own: Self.settled(), quietSince: quiet) == .own(Self.settled()))
    #expect(Self.line(asked: Self.asked(), Self.settled(), quietSince: quiet) == .elsewhereArrived(name: "Houston"))
    #expect(Self.line(look: small, reach: .own, quietSince: quiet) == .quiet(quiet))
    #expect(Self.line(look: small, reach: .own) == .boxOnly)
    #expect(Self.line(reach: .own) == .moveMap)
    for reach in [nil, WeatherRadarPage.Reach.whole, .part] { #expect(Self.line(reach: reach) == .tapToAsk) }
  }

  @Test
  func `the newer of two outcomes is said`() {
    let own = Self.settled(Self.refused, 60)
    #expect(Self.line(own: own, asked: Self.asked(), Self.settled(.answered, 30)) == .elsewhereArrived(name: "Houston"))
    #expect(Self.line(own: own, asked: Self.asked(), Self.settled(.answered, 90)) == .own(own))
    #expect(Self.line(own: own, asked: Self.asked(), Self.settled(Self.refused, 30)) == .elsewhereMissing(name: "Houston"))
  }

  @Test
  func `an outcome goes after five minutes`() {
    func line(_ secondsAgo: Double, on look: WeatherRadarLook) -> WeatherRadarAskLine {
      let status = WeatherRequestStatus.resolve(
        request: Self.request, block: nil, pending: [],
        outcomes: [Self.request: WeatherSettledOutcome(outcome: .answered, at: Self.now.addingTimeInterval(-secondsAgo))],
        now: Self.now)
      return Self.line(look: look, own: look == Self.houston ? status : .idle, asked: Self.asked(), status)
    }
    #expect(line(299, on: Self.houston) == .own(Self.settled(.answered, 299)))
    #expect(line(300, on: Self.houston) == .tapToAsk)
    #expect(line(299, on: Self.austin) == .elsewhereArrived(name: "Houston"))
    #expect(line(300, on: Self.austin) == .tapToAsk)
  }

  @Test
  func `a last hour arriving elsewhere, and a second weather radio being asked, are still on their way`() {
    let onItsWay = WeatherRadarAskLine.elsewherePending(name: "Houston")
    #expect(Self.line(asked: Self.asked(), Self.settled(), arriving: Self.houston.square) == onItsWay)
    let noAnswer = Self.settled(.timedOut(botWasHeard: false), 10)
    let again = Self.asked(reaskedAt: Self.now.addingTimeInterval(-9))
    #expect(Self.line(asked: again, noAnswer) == onItsWay)
    #expect(!Self.line(asked: again, noAnswer).canAsk)
    // The second one's own outcome is the outcome.
    #expect(Self.line(asked: again, Self.settled(.timedOut(botWasHeard: false), 1)) == .elsewhereMissing(name: "Houston"))
    // No verdict in between on the square asked for either.
    #expect(Self.line(look: Self.houston, own: noAnswer, asked: again, noAnswer).isBusy)
  }

  @Test
  func `an asked square with the title's own name is not named`() {
    let next = Self.look(MeshWXRadarTile(south: 29, west: -97, zoom: 0), "Houston")
    #expect(Self.line(look: next, own: .waitingForOther, asked: Self.asked(), Self.pending) == .waiting)
    #expect(Self.line(look: next, asked: Self.asked(), Self.settled()) == .elsewhereArrived(name: nil))
    #expect(Self.line(look: next, asked: Self.asked(), Self.settled(Self.refused)) == .elsewhereMissing(name: nil))
  }

  @Test
  func `an asked square with no town is not named`() {
    let gulf = Self.asked(Self.look(MeshWXRadarTile(south: 26, west: -93, zoom: 0), nil))
    #expect(Self.line(own: .waitingForOther, asked: gulf, Self.pending) == .waiting)
    #expect(Self.line(asked: gulf, Self.settled()) == .elsewhereArrived(name: nil))
    #expect(Self.line(asked: gulf, Self.settled(Self.refused)) == .elsewhereMissing(name: nil))
    #expect(Self.line(asked: gulf, Self.settled()).offersShow)
  }

  @Test
  func `an answer that covers the square in force gives no notice`() {
    #expect(Self.line(asked: Self.asked(), Self.settled(), covers: true) == .tapToAsk)
    #expect(Self.line(asked: Self.asked(), Self.settled(Self.refused), covers: true) == .elsewhereMissing(name: "Houston"))
  }

  /// `ownStatus` is the ask's own there, whether it was for one picture or for the last hour.
  @Test
  func `a seen ask gives no notice, and its reason on its own square`() {
    var loop = Self.asked(isSeen: true)
    loop.request = .radarLoop(latitude: 30, longitude: -95, zoom: 0, held: [])
    for asked in [Self.asked(isSeen: true), loop] {
      let status = Self.settled(Self.refused, 20)
      #expect(Self.line(asked: asked, status) == .tapToAsk)
      #expect(Self.line(look: Self.houston, own: status, asked: asked, status) == .own(status))
    }
  }

  @Test
  func `with nothing asked no line speaks of an answer on its way`() {
    var small = Self.austin
    small.isSmall = true
    for look in [Self.austin, small] {
      for reach in [nil, WeatherRadarPage.Reach.own, .whole, .part] {
        let line = Self.line(look: look, reach: reach)
        #expect([.boxOnly, .moveMap, .tapToAsk].contains(line))
        #expect(line.canAsk && !line.isBusy && !line.offersShow)
      }
    }
  }

  @Test
  func `the button waits while anything is on the air, and spins only for its own square`() {
    let waiting = [
      Self.line(own: Self.pending), Self.line(arriving: Self.austin.square), Self.line(own: .blocked(.radioOffline)),
      Self.line(own: .waitingForOther, asked: Self.asked(), Self.pending), Self.line(own: .waitingForOther)
    ]
    #expect(waiting.allSatisfy { !$0.canAsk && !$0.offersShow })
    #expect(waiting.map(\.isBusy) == [true, false, false, false, false])
    #expect(Self.line(own: Self.settled(Self.refused)).canAsk)
    #expect(Self.line(quietSince: Self.now).canAsk)
  }
}
