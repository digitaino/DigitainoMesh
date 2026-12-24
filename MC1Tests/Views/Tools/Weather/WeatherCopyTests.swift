import Foundation
import MC1Services
import MeshWX
import Testing

@testable import MC1

/// The sentences of docs/MESHWX_UI.md §7.4, §10 and §11, as the implementation reviews worded them.
@Suite("Weather copy")
struct WeatherCopyTests {
  typealias F = WeatherFormattingTests

  static let now = F.now
  static let austin = WeatherPlace(
    kind: .current, coordinate: MeshWXCoordinate(latitude: 30.2672, longitude: -97.7431), label: "Austin, TX",
    uncertaintyKilometres: 0.5, locatedAt: now)
  static let dallas = WeatherPlace(
    kind: .current, coordinate: MeshWXCoordinate(latitude: 32.7767, longitude: -96.7970), label: "Dallas, TX",
    uncertaintyKilometres: 0.5, locatedAt: now)
  static let roundRock = WeatherPlace(
    kind: .searched, coordinate: MeshWXCoordinate(latitude: 30.5083, longitude: -97.6789), label: "Round Rock, TX",
    uncertaintyKilometres: 5)

  /// 11:02 PM and 8:02 PM on the fixture's evening.
  static let elevenOhTwo = now.addingTimeInterval(-18 * 60)
  static let eightOhTwo = now.addingTimeInterval(-198 * 60)

  func status(_ status: WeatherAlertStatus, place: WeatherPlace? = WeatherCopyTests.austin, area: String? = nil,
              source: String = "WX-AUS") -> WeatherCopy.AlertStatusLine? {
    WeatherCopy.alertStatus(
      status, source: source, place: place, areaName: area, now: Self.now, calendar: F.calendar, locale: F.locale)
      .map { line in
        var line = line
        line.text = F.plain(line.text)
        line.caption = line.caption.map(F.plain)
        return line
      }
  }

  // MARK: - Alert status line (§7.4)

  @Test
  func `no place and out of coverage say what cannot be known`() {
    #expect(status(.noPlace, place: nil)?.text == "Choose a place to see which alerts cover it")
    #expect(status(.outOfCoverage, place: Self.dallas)?.text == "Dallas, TX is outside WX-AUS's area, so alerts there are unknown.")
  }

  @Test
  func `no alert list yet says the phone cannot tell, and offers to ask`() {
    let line = status(.notChecked)
    #expect(line?.text
      == "This phone hasn't received WX-AUS's alert list yet, so it can't tell whether any alerts are active. The list comes every 3 hours.")
    #expect(line?.action == .askForAlerts)
  }

  @Test
  func `a quiet home office says it may be normal, never that alerts may not arrive, and has no button`() {
    let line = status(.feedQuiet(minutesSinceProduct: 300))
    #expect(line?.text
      == "WX-AUS hasn't had anything from its home Weather Service office for 5 h. That's normal on a quiet night, but its feed could also be down.")
    #expect(line?.action == nil)
  }

  @Test
  func `a feed that never delivered says new alerts may not reach you, with no button`() {
    let line = status(.feedNeverReceived)
    #expect(line?.text == "WX-AUS hasn't received anything from the Weather Service. New alerts may not reach you.")
    #expect(line?.action == nil)
  }

  @Test
  func `an unknown area says the station report has not come, with no button`() {
    let line = status(.coverageUnknown)
    #expect(line?.text
      == "WX-AUS hasn't sent its station report yet, so the area it covers isn't known. It comes about every hour.")
    #expect(line?.action == nil)
    #expect(status(.coverageUnknown, source: "the weather radio")?.text.hasPrefix("The weather radio hasn't") == true)
  }

  @Test
  func `a generic source is capitalised where it starts a sentence`() {
    #expect(status(.feedNeverReceived, source: "the weather radio")?.text
      == "The weather radio hasn't received anything from the Weather Service. New alerts may not reach you.")
  }

  @Test
  func `offline says your radio is not connected and names the list's time`() {
    let line = status(.radioOffline(listAsOf: Self.elevenOhTwo))
    #expect(line?.text == "Your radio isn't connected. Last alert list as of 11:02 PM.")
    #expect(line?.caption == "Connect your radio to ask WX-AUS")
  }

  @Test
  func `missed messages and an old list ask for alerts`() {
    let bot: UInt16 = 0x041D
    let storm = MeshWXWarningIdentity(event: 3, office: 35, etn: 42)
    func missed(_ since: Date?, showsNone: Bool = false, isWaiting: Bool = false) -> WeatherCopy.AlertStatusLine? {
      status(.missedSomething(botID: bot, since: since, showsNone: showsNone, isWaiting: isWaiting))
    }
    let since = "Since 8:02 PM, this phone missed something from WX-AUS. It could have been an alert."
    #expect(missed(Self.eightOhTwo) == .init(text: since, action: .askForAlerts))
    #expect(missed(Self.eightOhTwo, showsNone: true)
      == .init(text: "No alerts here as of 8:02 PM", action: .askForAlerts, caption: since))
    #expect(missed(Self.eightOhTwo, showsNone: true, isWaiting: true) == .init(text: "No alerts here as of 8:02 PM"))
    #expect(missed(nil) == .init(text: "Some alerts may be missing", action: .askForAlerts))

    #expect(status(.listedAlert(botID: bot, identity: storm)) == .init(
      text: "WX-AUS lists an alert this phone didn't get: Severe Thunderstorm Warning. It may cover this place.",
      action: .askForAlerts))
    #expect(status(.listedAlert(botID: bot, identity: storm), source: "the weather radio")?.text
      .hasPrefix("The weather radio lists") == true)
    #expect(status(.lostAlert(botID: bot))
      == .init(text: "This phone missed an alert message from WX-AUS.", action: .askForAlerts))

    // Phase 2: what was missed is one bot's, and the line names that bot, not the page's source.
    func other(_ status: WeatherAlertStatus) -> String? {
      WeatherCopy.alertStatus(
        status, source: "WX-AUS", place: Self.austin, areaName: nil,
        botName: { $0 == 0x112B ? "WX-SAT" : nil }, now: Self.now, calendar: F.calendar, locale: F.locale)
        .map { F.plain($0.text) }
    }
    #expect(other(.missedSomething(botID: 0x112B, since: Self.eightOhTwo, showsNone: false, isWaiting: false))
      == "Since 8:02 PM, this phone missed something from WX-SAT. It could have been an alert.")
    #expect(other(.lostAlert(botID: 0x112B)) == "This phone missed an alert message from WX-SAT.")
    #expect(status(.listOld(asOf: Self.eightOhTwo))?.text == "Last alert list as of 8:02 PM.")
    #expect(status(.listOld(asOf: Self.eightOhTwo))?.action == .askForAlerts)
  }

  @Test
  func `an old location offers to update it`() {
    let line = status(.locationOld(since: Self.now.addingTimeInterval(-3 * 3600)))
    #expect(line?.text == "Your location is 3 h old.")
    #expect(line?.action == .updateLocation)
  }

  @Test
  func `an office the radio has not shown names the county and office`() {
    #expect(status(.officeMayNotBeCovered(office: "FWD"), area: "Bell County")?.text
      == "WX-AUS may not carry alerts for Bell County (NWS Fort Worth).")
    #expect(status(.officeMayNotBeCovered(office: "FWD"))?.text
      == "WX-AUS may not carry alerts for Austin, TX (NWS Fort Worth).")
  }

  @Test
  func `rows speak for themselves`() {
    #expect(status(.rowsSpeak) == nil)
  }

  /// Answer 13: nothing about alerts on a quiet day. No check, no "none for your location", no
  /// status line — the honesty moved to the radio row and the radio page.
  @Test
  func `a quiet day says nothing at all`() {
    #expect(status(.noneHere(elsewhere: 2, asOf: Self.elevenOhTwo)) == nil)
    #expect(status(.noneHere(elsewhere: 2, asOf: Self.elevenOhTwo), place: Self.roundRock) == nil)
    #expect(status(.clear(asOf: Self.elevenOhTwo)) == nil)
  }

  // MARK: - Request status (§11)

  func request(
    _ status: WeatherRequestStatus, for asked: WeatherRequest? = nil, answer: WeatherAnswerNote? = nil, source: String = "WX-AUS"
  ) -> String? {
    WeatherCopy.requestStatus(
      status, source: source, request: asked, answer: answer, now: Self.now, calendar: F.calendar, locale: F.locale)
      .map(F.plain)
  }

  @Test
  func `idle says nothing and blocks replace the button`() {
    #expect(request(.idle) == nil)
    #expect(request(.blocked(.radioOffline)) == "Connect your radio to ask WX-AUS")
    #expect(request(.blocked(.botNotAnnounced)) == "Can't ask until it announces itself")
    #expect(request(.blocked(.firmwareTooOld)) == "Your radio's firmware can't ask for weather")
    #expect(request(.blocked(.channelMissing)) == "Add #meshwx to your radio to ask")
    #expect(request(.blocked(.noBot)) != nil)
  }

  @Test
  func `pending, retrying, flooding and waiting`() {
    // No duration in the pending line: a channel request settles within 20 s, the DM fallback
    // within 45 s, and one number would be wrong for the other.
    #expect(request(.pending(attempt: 0, sentAt: Self.now)) == "Asking WX-AUS…")
    #expect(request(.pending(attempt: 1, sentAt: Self.now)) == "Asking again…")
    // The DM ladder's third send, after the route was forgotten.
    #expect(request(.pending(attempt: 2, sentAt: Self.now)) == "Asking again by flood…")
    #expect(request(.waitingForOther) == "Waiting for another answer…")
  }

  @Test
  func `every answer confirms, and one that changed nothing says so`() {
    let at = Self.now.addingTimeInterval(-60)
    #expect(request(.settled(.answered, at: at)) == "WX-AUS answered at 11:19 PM")
    #expect(request(.settled(.answered, at: at), answer: .changed) == "WX-AUS answered at 11:19 PM")
    #expect(request(.settled(.answered, at: at), answer: .unchanged(.other)) == "WX-AUS answered at 11:19 PM · nothing new")
  }

  @Test
  func `an unchanged forecast or reading never reads as up to date`() {
    let at = Self.now
    #expect(request(.settled(.answered, at: at), answer: .unchanged(.forecast)) == "No newer forecast from WX-AUS")
    #expect(request(.settled(.answered, at: at), answer: .unchanged(.readings)) == "No newer readings from WX-AUS")
  }

  @Test
  func `an answer the channel already delivered names its age and what it was as of`() {
    let received = Self.now.addingTimeInterval(-40)
    let settled = { (asOf: Date?) in WeatherRequestStatus.settled(.alreadyReceived(receivedAt: received, contentAsOf: asOf), at: Self.now) }
    #expect(request(settled(nil), for: .spaceWeather) == "Received 40 s ago")
    #expect(request(settled(Self.elevenOhTwo), for: .digest) == "Received 40 s ago · list as of 11:02 PM")
    #expect(request(settled(Self.elevenOhTwo), for: .activeWarnings) == "Received 40 s ago · list as of 11:02 PM")
    #expect(request(settled(Self.elevenOhTwo), for: .observations) == "Received 40 s ago · readings as of 11:02 PM")
    #expect(request(settled(Self.eightOhTwo), for: .forecast(point: 103)) == "Received 40 s ago · issued 8:02 PM")
    #expect(request(settled(Self.eightOhTwo), for: .metar(station: "KAUS")) == "Received 40 s ago")
  }

  @Test
  func `an answer this phone already holds stands in for its button`() {
    #expect(F.plain(WeatherCopy.ownedReply(
      source: "WX-AUS", at: Self.elevenOhTwo, now: Self.now, calendar: F.calendar, locale: F.locale))
      == "WX-AUS answered at 11:02 PM")
  }

  /// Out of range, one request per sender every five seconds, and 60 answers an hour all end in
  /// silence (spec §9): the copy allows for all three.
  @Test
  func `timeouts allow for range and a busy radio, and name the time`() {
    let at = Self.now.addingTimeInterval(6 * 60)
    #expect(request(.settled(.timedOut(botWasHeard: false), at: at)) == "No answer at 11:26 PM. WX-AUS may be out of range or busy.")
    #expect(request(.settled(.timedOut(botWasHeard: true), at: at)) == "WX-AUS was heard but didn't answer at 11:26 PM. It may be busy.")
  }

  /// The bot's radio confirmed the request, so the copy leaves out range: the bot may be busy, or
  /// its answer was lost. Unconfirmed keeps "may be out of range or busy".
  @Test
  func `a timeout the bot's radio confirmed says the request arrived`() {
    let at = Self.now.addingTimeInterval(6 * 60)
    let received = "WX-AUS received the request, but no answer reached this phone by 11:26 PM. It may be busy, or its answer was lost."
    #expect(request(.settled(.timedOut(botWasHeard: false, botRadioReceived: true), at: at)) == received)
    #expect(request(.settled(.timedOut(botWasHeard: true, botRadioReceived: true), at: at)) == received)
    #expect(request(.settled(.timedOut(botWasHeard: false, botRadioReceived: false), at: at))
      == "No answer at 11:26 PM. WX-AUS may be out of range or busy.")
  }

  @Test
  func `an ask for one missing warning names it`() {
    #expect(WeatherCopy.askAlertsTitle(for: .warning(identity: "TO.W.EWX.30"), tables: .shared) == "Ask for Tornado Warning")
    #expect(WeatherCopy.askAlertsTitle(for: .digest, tables: .shared) == "Ask for alerts")
    #expect(WeatherCopy.askAlertsTitle(for: .warningsTouching(ugc: "TXC453"), tables: .shared) == "Ask for alerts")
  }

  @Test
  func `the Update caption names the warning, the county or the list`() {
    func asks(_ steps: [(WeatherUpdatePlan.Item, WeatherRequest)]) -> String {
      var plan = WeatherUpdatePlan.empty
      plan.steps = steps.map { WeatherUpdatePlan.Step(item: $0.0, request: $0.1) }
      return WeatherCopy.updateAsks(plan, source: "WX-AUS")
    }
    #expect(asks([(.alerts, .digest), (.readings, .observations)]) == "Update will ask WX-AUS for: alert list, readings")
    #expect(asks([(.alerts, .activeWarnings)]) == "Update will ask WX-AUS for: alert list")
    #expect(asks([(.alerts, .warning(identity: "TO.W.EWX.30")), (.forecast, .forecast(point: 103))])
      == "Update will ask WX-AUS for: Tornado Warning, forecast")
    #expect(asks([(.alerts, .warning(identity: "ZZ.W.EWX.30"))]) == "Update will ask WX-AUS for: alert list")
    #expect(asks([(.alerts, .warningsTouching(ugc: "TXC453"))])
      == "Update will ask WX-AUS for: Alerts for Travis County")
    #expect(asks([(.alerts, .warningsTouching(ugc: "TXC999"))]) == "Update will ask WX-AUS for: Alerts for TXC999")
    #expect(asks([
      (.areaAlerts, .warningsTouching(ugc: "TXZ103")), (.areaAlerts, .warningsTouching(ugc: "TXC113"))
    ]) == "Update will ask WX-AUS for: alerts for this county and zone")
  }

  @Test
  func `refusals name the radio and a failed send names your radio`() {
    #expect(request(.settled(.notAvailable(.noData), at: Self.now)) == "WX-AUS has no data for that yet")
    #expect(request(.settled(.notAvailable(.unknownLocation), at: Self.now)) == "WX-AUS didn't recognize that place")
    #expect(request(.settled(.notAvailable(.unsupported), at: Self.now)) == "WX-AUS can't do that")
    #expect(request(.settled(.notAvailable(.botError), at: Self.now)) == "WX-AUS had an error")
    #expect(request(.settled(.notAvailable(.rateLimited), at: Self.now)) == "WX-AUS is busy, try again in a few minutes")
    #expect(request(.settled(.notAvailable(.noData), at: Self.now), source: "the weather radio")
      == "The weather radio has no data for that yet")
    #expect(request(.settled(.failed("disconnected"), at: Self.now)) == "Your radio couldn't send this at 11:20 PM.")
  }

  @Test
  func `a quiet radio caption names when it was last heard`() {
    #expect(F.plain(WeatherCopy.quietCaption(
      source: "WX-AUS", since: Self.eightOhTwo, now: Self.now, calendar: F.calendar, locale: F.locale))
      == "WX-AUS not heard since 8:02 PM — it may not answer")
  }

  @Test
  func `no station nearby names the nearest one's town`() {
    #expect(WeatherCopy.noStationNearby(placeName: "Dallas", nearestTown: "Temple", kilometres: 190)
      == "No weather station near Dallas. Nearest: Temple, \(WeatherFormatting.kilometres(190)).")
  }

  // MARK: - Whether the radio is working (§24)

  private func radio(_ status: WeatherRadioStatus, source: String = "WX-AUS") -> [String] {
    [
      WeatherRadioCopy.headline(status, source: source),
      F.plain(WeatherRadioCopy.detail(status, source: source, now: Self.now, calendar: F.calendar, locale: F.locale))
    ]
  }

  @Test
  func `the radio's page answers whether it works, and says what is wrong when it does not`() {
    let heard = Self.now.addingTimeInterval(-120)
    #expect(radio(.working(heardAt: heard, feedQuietMinutes: nil))
      == ["WX-AUS is working", "Heard 2 min ago, and it's getting data from the Weather Service."])
    #expect(radio(.working(heardAt: heard, feedQuietMinutes: 300))[1]
      == "Heard 2 min ago. Its Weather Service office has sent nothing new for 5 h, which is usual on a quiet day.")
    #expect(radio(.notHeard(since: Self.eightOhTwo))
      == ["Not hearing WX-AUS", "Last heard 3 h ago (8:02 PM). New warnings may not reach this phone."])
    #expect(radio(.mayMiss(.listOld(asOf: Self.eightOhTwo)))
      == ["Some alerts may be missing", "The last full alert list is from 8:02 PM. A new one comes every 3 hours."])
    let other = "It could also have been a reading or a radar picture. The full alert list will tell. "
      + "It comes every 3 hours, or ask for it now."
    #expect(radio(.mayMiss(.missedSomething(since: Self.eightOhTwo))) == [
      "Some alerts may be missing",
      "Since 8:02 PM, this phone missed something from WX-AUS. It could have been an alert.\n" + other
    ])
    #expect(radio(.mayMiss(.missedSomething(since: nil))) == ["Some alerts may be missing", other])
    #expect(radio(.mayMiss(.lostAlert)) == ["Some alerts may be missing", "This phone missed an alert message from WX-AUS."])
    #expect(radio(.mayMiss(.listedAlert(MeshWXWarningIdentity(event: 3, office: 35, etn: 42)))) == [
      "Some alerts may be missing",
      "WX-AUS lists an alert this phone didn't get: Severe Thunderstorm Warning. It may cover this place."
    ])
    #expect(radio(.mayMiss(.unfinished(asOf: Self.eightOhTwo))) == radio(.mayMiss(.listOld(asOf: Self.eightOhTwo))))
    #expect(radio(.offline(lastHeard: heard))[0] == "Your radio isn't connected")
    // Unannounced, its name is a phrase, and still starts the sentence.
    #expect(radio(.working(heardAt: heard, feedQuietMinutes: nil), source: "the weather radio")[0]
      == "The weather radio is working")
  }

  @Test
  func `the last row on Now gives a time only for having been heard`() {
    let heard = Self.now.addingTimeInterval(-120)
    func time(_ status: WeatherRadioStatus) -> Date? { WeatherRadioCopy.rowTime(WeatherRadioRow(status: status, heardAt: heard)) }
    #expect(time(.working(heardAt: heard, feedQuietMinutes: nil)) == heard)
    #expect(time(.notHeard(since: heard)) == heard)
    #expect(time(.mayMiss(.missedSomething(since: Self.eightOhTwo))) == nil)
    #expect(time(.offline(lastHeard: heard)) == nil)
  }

  @Test
  func `only a working radio is green`() {
    let others: [WeatherRadioStatus] = [
      .blocked(.channelMissing), .offline(lastHeard: nil), .noRadio, .notHeard(since: nil), .noFeed,
      .mayMiss(.missedSomething(since: nil)), .mayMiss(.lostAlert), .mayMiss(.noList),
      .mayMiss(.listedAlert(MeshWXWarningIdentity(event: 3, office: 35, etn: 42))),
      .mayMiss(.unfinished(asOf: Self.now))
    ]
    #expect(WeatherRadioCopy.tint(.working(heardAt: Self.now, feedQuietMinutes: nil)) == .green)
    #expect(others.allSatisfy { WeatherRadioCopy.tint($0) != .green && WeatherRadioCopy.symbol($0) != "checkmark.circle.fill" })
  }

  @Test
  func `the circle a radio states is as wide as it says`() throws {
    let circle = WeatherCoverageCircle(centre: MeshWXCoordinate(latitude: 30.27, longitude: -97.74), kilometres: 120)
    #expect(circle.ring.allSatisfy {
      abs(MeshWXGeo.distanceKilometres(
        fromLat: 30.27, lon: -97.74, toLat: $0.latitude, lon: $0.longitude
      ) - 120) < 2
    })
    let bounds = try #require(circle.drawing.bounds)
    #expect(bounds.minLatitude < 29.2 && bounds.maxLatitude > 31.34)
  }

  // MARK: - The temperature block (§8)

  @Test
  func `the one line under the temperature is the station, the distance and the reading's own time`() {
    #expect(F.plain(WeatherCopy.conditionsSource(
      stationName: "Austin-Camp Mabry", kilometres: 6.2, observedAt: Self.now.addingTimeInterval(-2 * 60),
      now: Self.now, calendar: F.calendar, locale: F.locale)) == "Austin-Camp Mabry · \(WeatherFormatting.kilometres(6.2)) · as of 11:18 PM")
    // No place, no distance: the time still stands, because the reading has one of its own.
    #expect(F.plain(WeatherCopy.conditionsSource(
      stationName: "Llano Municipal Airport", kilometres: nil, observedAt: Self.now.addingTimeInterval(-2 * 60),
      now: Self.now, calendar: F.calendar, locale: F.locale)) == "Llano Municipal Airport · as of 11:18 PM")
  }

  /// From 25 to 40 km the reading is shown, but under its station: the station and distance lead,
  /// above the number, and the line at the foot keeps only the time (§3.1 U-2a).
  @Test
  func `a reading from 25 to 40 km names its station above the number and its time below`() {
    #expect(F.plain(WeatherCopy.nearbyReadingLead(stationName: "San Marcos", kilometres: 25.51))
      == "Nearest report: San Marcos, \(WeatherFormatting.kilometres(25.51)) away")
    #expect(F.plain(WeatherCopy.nearbyReadingLead(stationName: "San Marcos", kilometres: nil))
      == "Nearest report: San Marcos")
    #expect(F.plain(WeatherCopy.conditionsSource(
      stationName: nil, kilometres: nil, observedAt: Self.now.addingTimeInterval(-2 * 60),
      now: Self.now, calendar: F.calendar, locale: F.locale)) == "As of 11:18 PM")
  }

  /// Owner decision 2026-10-16: a reading two to twelve hours old is shown rather than replaced by
  /// "No current conditions", and the foot line ends with its age so it never passes for current.
  @Test
  func `a stale reading says how old it is at the end of the line under the temperature`() {
    let observedAt = Self.now.addingTimeInterval(-(5 * 60 + 2) * 60)
    func line(_ stationName: String?, _ kilometres: Double?, isStale: Bool = false) -> String {
      F.plain(WeatherCopy.conditionsSource(
        stationName: stationName, kilometres: kilometres, observedAt: observedAt,
        now: Self.now, calendar: F.calendar, locale: F.locale, isStale: isStale))
    }
    #expect(line("Austin-Camp Mabry", 6.2, isStale: true) == "Austin-Camp Mabry · \(WeatherFormatting.kilometres(6.2)) · as of 6:18 PM · 5 h old")
    #expect(line(nil, nil, isStale: true) == "As of 6:18 PM · 5 h old")
    // A current reading's line is unchanged.
    #expect(line("Austin-Camp Mabry", 6.2) == "Austin-Camp Mabry · \(WeatherFormatting.kilometres(6.2)) · as of 6:18 PM")
  }

  /// No good reading means no temperature at all — only the ask, and the code it would spend
  /// airtime on (answer 11).
  @Test
  func `no good reading names the place, the radio and the station's code`() {
    #expect(WeatherCopy.conditionsAsk(placeName: "Llano", source: "WX-AUS", icao: "KAQO")
      == "No current conditions for Llano. Pull down to ask WX-AUS for KAQO.")
  }

  // MARK: - Places rows (§12)

  @Test
  func `a places row is the temperature and the condition, aged when stale and a dash when empty`() {
    let fresh = WeatherPlaceRowReading(
      tempF: 86, sky: .broken, observedAt: Self.now.addingTimeInterval(-12 * 60), isStale: false)
    #expect(F.plain(WeatherCopy.placeRow(fresh, now: Self.now, locale: F.locale)) == "86° Mostly cloudy")

    var stale = fresh
    stale.observedAt = Self.now.addingTimeInterval(-3 * 3600)
    stale.isStale = true
    #expect(F.plain(WeatherCopy.placeRow(stale, now: Self.now, locale: F.locale)) == "86° Mostly cloudy · 3 h old")

    #expect(WeatherCopy.placeRow(WeatherPlaceRowReading(), now: Self.now, locale: F.locale) == "—")

    // From 25 to 40 km the page names the station, so the row does too.
    var attributed = fresh
    attributed.attributedStation = "San Marcos"
    #expect(F.plain(WeatherCopy.placeRow(attributed, now: Self.now, locale: F.locale))
      == "86° Mostly cloudy · San Marcos")
  }

  @Test
  func `banners speak of your radio`() {
    #expect(WeatherCopy.banner(.firmwareTooOld(version: "v1.14.0")) == "Your radio has firmware 1.14. Weather needs MeshCore 1.15 or newer.")
    #expect(WeatherCopy.banner(.channelMissing) == "#meshwx isn't set up on your radio.")
    #expect(WeatherCopy.banner(.noBotHeard) == "No weather radio heard yet. They appear as nodes named like WX-AUS.")
  }

  // MARK: - Alert rows (§7.3)

  static func warning(event: UInt8, etn: UInt16, minutes: Int = 60, polygonAt latitude: Double, longitude: Double = -97.74,
                      areas: [MeshWXAreaRun]? = nil) -> WeatherStoredWarning {
    let polygon = [
      MeshWXCoordinate(latitude: latitude + 0.05, longitude: longitude - 0.06),
      MeshWXCoordinate(latitude: latitude + 0.05, longitude: longitude + 0.06),
      MeshWXCoordinate(latitude: latitude - 0.05, longitude: longitude + 0.06),
      MeshWXCoordinate(latitude: latitude - 0.05, longitude: longitude - 0.06)
    ]
    let expires = UInt32((now.timeIntervalSince1970 + Double(minutes * 60)) / 60)
    return WeatherStoredWarning(
      warning: MeshWXWarning(
        identity: MeshWXWarningIdentity(event: event, office: 35, etn: etn), expiresMinutes: expires,
        polygon: polygon, areas: areas),
      receivedAt: now)
  }

  static func items(_ warnings: [WeatherStoredWarning], place: WeatherPlace? = austin) -> [WeatherAlertItem] {
    var state = WeatherBotState(botID: 0x041D)
    for stored in warnings {
      state.warnings[stored.identity] = stored
    }
    return WeatherAlertItems.make(
      states: [0x041D: state], place: place, geometry: MeshWXGeometry.shared, tables: .shared, now: now)
  }

  @Test
  func `the card folds after two rows, but never a storm warning`() {
    let tables = MeshWXTables.shared
    let tornadoes = Self.items([
      Self.warning(event: 1, etn: 1, polygonAt: 30.2672),
      Self.warning(event: 1, etn: 2, polygonAt: 30.2672),
      Self.warning(event: 1, etn: 3, polygonAt: 30.2672)
    ])
    let unfolded = WeatherAlertFolding.fold(tornadoes, tables: tables)
    #expect(unfolded.rows.count == 3)
    #expect(unfolded.folded == 0)

    // Heat Advisory.
    let advisories = Self.items([
      Self.warning(event: 14, etn: 11, polygonAt: 30.2672),
      Self.warning(event: 14, etn: 12, polygonAt: 30.2672),
      Self.warning(event: 14, etn: 13, polygonAt: 30.2672)
    ])
    let folded = WeatherAlertFolding.fold(advisories, tables: tables)
    #expect(folded.rows.count == 2)
    #expect(folded.folded == 1)
  }

  @Test
  func `the covers line says here, how far, or that it cannot tell`() {
    #expect(WeatherCopy.coversLine(.here, placeName: "Austin") == "Covers Austin")
    #expect(WeatherCopy.coversLine(.near(kilometres: 25, direction: .north), placeName: "Austin") == "Doesn't cover Austin (\(WeatherFormatting.kilometres(25)) N)")
    #expect(WeatherCopy.coversLine(.elsewhere, placeName: "Austin") == "Doesn't cover Austin")
    #expect(WeatherCopy.coversLine(.unplaced, placeName: "Austin") == "Not sure it covers Austin")
  }

  @Test
  func `an alert elsewhere says which county and how far`() {
    // Llano County (TXC299), about 100 km west-northwest of downtown Austin.
    let llano = Self.warning(
      event: 3, etn: 44, polygonAt: 30.75, longitude: -98.67,
      areas: [MeshWXAreaRun(stateIndex: 42, isCounty: true, start: 299, run: 1)])
    let located = WeatherCopy.alertLocation(llano.warning, place: Self.austin, tables: .shared)
    #expect(located?.hasPrefix("Llano County · ") == true)
    #expect(located?.contains(Locale.autoupdatingCurrent.measurementSystem == .metric ? " km W" : " mi W") == true)
    #expect(WeatherCopy.alertLocation(llano.warning, place: nil, tables: .shared) == "Llano County")
  }

  // MARK: - Forecast (§9)

  @Test
  func `row labels read against now in the phone's calendar`() {
    let calendar = F.calendar
    let wednesday = calendar.date(from: DateComponents(year: 2026, month: 9, day: 16)) ?? Self.now
    #expect(WeatherCopy.rowLabel(.today, calendar: calendar, locale: F.locale) == "Today")
    #expect(WeatherCopy.rowLabel(.tonight, calendar: calendar, locale: F.locale) == "Tonight")
    #expect(WeatherCopy.rowLabel(.tomorrow, calendar: calendar, locale: F.locale) == "Tomorrow")
    #expect(WeatherCopy.rowLabel(.tomorrowNight, calendar: calendar, locale: F.locale) == "Tomorrow night")
    #expect(WeatherCopy.rowLabel(.day(wednesday), calendar: calendar, locale: F.locale) == "Wednesday")
    #expect(WeatherCopy.rowLabel(.night(wednesday), calendar: calendar, locale: F.locale) == "Wednesday night")
  }

  @Test
  func `temperatures show what the row carries`() {
    let degrees = { WeatherFormatting.temperature(fahrenheit: $0, locale: F.locale) }
    #expect(WeatherCopy.temperatures(highF: 90, lowF: 70, locale: F.locale) == "\(degrees(90)) / \(degrees(70))")
    #expect(WeatherCopy.temperatures(highF: 90, lowF: nil, locale: F.locale) == "High \(degrees(90))")
    #expect(WeatherCopy.temperatures(highF: nil, lowF: 70, locale: F.locale) == "Low \(degrees(70))")
    #expect(WeatherCopy.temperatures(highF: nil, lowF: nil, locale: F.locale) == nil)
  }

  /// docs/MESHWX_UI.md §9: "No forecast point near Albuquerque." is gone. `pfm_points.json`
  /// version 1 had no point at all for nine offices, so the app said that and offered nothing
  /// while the bot held a forecast fifteen kilometres away — the owner's fourth ask. A place
  /// with no bundled point in reach says only that there is no forecast yet, and Update sends
  /// `>f <lat>,<lon>`.
  @Test
  func `a missing forecast names a far point, and with no point at all says only that`() throws {
    let point = try #require(MeshWXTables.shared.point(at: 103))
    let name = WeatherNames.pointLabel(point.name)
    #expect(WeatherCopy.forecastMissing(placeName: "Austin", point: point, kilometres: 4) == "No forecast for Austin yet.")
    #expect(WeatherCopy.forecastMissing(placeName: "Big Spring", point: point, kilometres: 60)
      == "No forecast for Big Spring yet. The nearest forecast point is \(name), \(WeatherFormatting.kilometres(60)).")
    #expect(WeatherCopy.forecastMissing(placeName: "Santa Fe", point: nil, kilometres: nil)
      == "No forecast for Santa Fe yet.")
    // A point with no distance cannot claim one either.
    #expect(WeatherCopy.forecastMissing(placeName: "Santa Fe", point: point, kilometres: nil)
      == "No forecast for Santa Fe yet.")
  }

  /// A forecast the **bot** picked the point for has no bundled point to name (docs/MESHWX_UI.md
  /// §9), so the card says who picked it rather than leaving the rows unattributed.
  @Test
  func `a bot-chosen forecast point is labelled as the radio's choice`() {
    #expect(L10n.Weather.Weather.Forecast.chosenByBot("WX-AUS") == "Forecast point chosen by WX-AUS")
  }

  // MARK: - Now (§8)

  /// The station screen says each fact once: the name is its headline, the distance is its
  /// "from Austin" line, and this is the message the reading arrived in (§3.1 U-8).
  @Test
  func `the report line names the radio and the message, and nothing the screen already says`() {
    let reported = Self.now.addingTimeInterval(-2 * 60)
    #expect(F.plain(WeatherCopy.stationReport(
      botName: "WX-AUS", reportedAt: reported, now: Self.now, calendar: F.calendar, locale: F.locale))
      == "in WX-AUS's 11:18 PM report")
  }

  // MARK: - Where the data came from (§12.1)

  @Test
  func `the source line names the path the data took, and says nothing when the radio did not`() {
    #expect(WeatherCopy.dataSource(.goesSatellite) == "Via GOES satellite")
    #expect(WeatherCopy.dataSource(.internet) == "Via internet")
    #expect(WeatherCopy.dataSource(.mixed) == "Via GOES and internet")
    // A radio older than revision 7 has made no claim, and no screen may invent one for it.
    #expect(WeatherCopy.dataSource(.unstated) == nil)
  }

  @Test
  func `a shortened reply says so, beside the source when there is one`() {
    #expect(WeatherCopy.reportFootnote(source: .goesSatellite, wasCut: false) == "Via GOES satellite")
    #expect(WeatherCopy.reportFootnote(source: .unstated, wasCut: true) == "Shortened for radio")
    #expect(WeatherCopy.reportFootnote(source: .internet, wasCut: true)
      == "Via internet · Shortened for radio")
    // Neither fact: no row at all, so a card from an older radio reads exactly as it did.
    #expect(WeatherCopy.reportFootnote(source: .unstated, wasCut: false) == nil)
  }
  // MARK: - The alert map (§17, revision 10)

  static func sweep(
    builtMinutesAgo: Int = 0,
    group: UInt8 = 7,
    total: UInt8 = 1,
    packets: [UInt8: [MeshWXAreaSweep.Entry]] = [0: []],
    wasCut: Bool = false,
    includesAdvisories: Bool = false,
    isScoped: Bool = false,
    scope: [UInt8]? = []
  ) -> WeatherAreaSweepAssembly {
    let built = UInt32(now.timeIntervalSince1970 / 60) - UInt32(builtMinutesAgo)
    return WeatherAreaSweepAssembly(
      builtMinutes: built, group: group, total: total, packets: packets,
      firstReceivedAt: now, lastReceivedAt: now, wasCut: wasCut,
      includesAdvisories: includesAdvisories, isScoped: isScoped, scope: scope)
  }

  static func picture(_ sweeps: [WeatherAreaSweepAssembly]) -> WeatherAlertMapPicture {
    WeatherAlertMapPicture.make(sweeps: sweeps, states: MeshWXTables.shared.states, now: now)
  }

  static func stateIndex(_ code: String) -> UInt8 {
    UInt8(MeshWXTables.shared.states.firstIndex(of: code) ?? 0)
  }

  /// Reason 4 on a sweep is not the radio being broken and not the radio being busy: somebody
  /// else has just spent those packets, and this phone is about to be handed the same map.
  @Test
  func `a refused map reads as another radio having asked, never as an error`() {
    let refused = WeatherRequestStatus.settled(.notAvailable(.rateLimited), at: Self.now)
    #expect(request(refused, for: .areaSweep(includesAdvisories: false, states: []))
      == "Another radio asked WX-AUS for the map recently — try again in a few minutes.")
    #expect(request(refused, for: .areaSweep(includesAdvisories: true, states: ["TX"]))
      == "Another radio asked WX-AUS for the map recently — try again in a few minutes.")
    // Every other request keeps the wording it had.
    #expect(request(refused, for: .digest) == "WX-AUS is busy, try again in a few minutes")
    #expect(request(.settled(.notAvailable(.botError), at: Self.now), for: .areaSweep(includesAdvisories: false, states: []))
      == "WX-AUS had an error")
  }

  /// The owner's third ask: *have a way for the user to select which areas they want to request
  /// the warnings for. One, a few, or all.* The row shows the choice, the button names what the
  /// tap will ask for, and past fifteen states the two deliberately differ — with the reason said
  /// before the tap rather than after it.
  @Test
  func `the chosen states are named, and too many to name are counted`() {
    #expect(WeatherAreaMapCopy.selectionName(.wholeCountry) == "The whole country")

    let one = WeatherAreaSelection(isWholeCountry: false, states: ["tx"])
    #expect(WeatherAreaMapCopy.selectionName(one) == "Texas")

    let two = WeatherAreaSelection(isWholeCountry: false, states: ["TX", "OK"])
    #expect(WeatherAreaMapCopy.selectionName(two) == "Oklahoma and Texas")

    let three = WeatherAreaSelection(isWholeCountry: false, states: ["TX", "OK", "NM"])

    // Past three the names are a wall and the count is the fact.
    let four = WeatherAreaSelection(isWholeCountry: false, states: ["TX", "OK", "NM", "LA"])
    #expect(WeatherAreaMapCopy.selectionName(four) == "4 states")

    // Sixteen states cannot be named in a forty-byte request, so the tap asks for the country.
    let sixteen = WeatherAreaSelection(
      isWholeCountry: false, states: Array(WeatherReferenceNames.stateNames.keys.sorted().prefix(16)))
    #expect(sixteen.isAskingWholeCountryByOverflow)
    #expect(L10n.Weather.Weather.AreaMap.tooManyStates(MeshWXWire.maxSweepScopeStates)
      == "More than 15 states asks for the whole country.")
    // Fifteen still names itself, by count.
    let fifteen = WeatherAreaSelection(
      isWholeCountry: false, states: Array(WeatherReferenceNames.stateNames.keys.sorted().prefix(15)))
    #expect(fifteen.isAskingWholeCountryByOverflow == false)
  }

  /// Every tap on this screen says what it will spend before it spends it — the sweep in "About N
  /// packets", the parts offer in the exact number it asks the radio to send again.
  @Test
  func `each ask says what it will spend`() {
    let held = Self.picture([Self.sweep(total: 5)])
    #expect(WeatherAreaSweepCost.packets(for: .wholeCountry, advisories: false, held: held) == 5)
    #expect(WeatherAreaMapCopy.cost(5) == "About 5 packets on the shared channel.")
    // One state is often one packet, which is the whole point of asking by state.
    #expect(WeatherAreaMapCopy.cost(1) == "About 1 packet on the shared channel.")
    #expect(WeatherAreaSweepCost.packets(
      for: WeatherAreaSelection(isWholeCountry: false, states: ["TX"]), advisories: false,
      held: Self.picture([])) == 1)
    #expect(WeatherAreaMapCopy.packets(1) == "1 packet")
    #expect(WeatherAreaMapCopy.packets(3) == "3 packets")

    let three = WeatherRequest.parts(group: 212, indexes: [1, 4, 6], of: .areaSweep)
    #expect(WeatherAreaMapCopy.packetCount(three) == 3)
    #expect(WeatherAreaMapCopy.askPartsTitle(three) == "Ask for the 3 missing parts")
    #expect(WeatherAreaMapCopy.askPartsTitle(three, isReport: true) == "Ask for the 3 missing parts")

    let one = WeatherRequest.parts(group: 212, indexes: [4], of: .text(subject: 3))
    #expect(WeatherAreaMapCopy.askPartsTitle(one) == "Ask for the missing part")
    #expect(WeatherAreaMapCopy.askPartsTitle(one, isReport: true) == "Ask for the missing part")
    // Anything that is not a parts request asks for no packets, and never claims one.
    #expect(WeatherAreaMapCopy.packetCount(.digest) == 0)
  }

  /// The log is where somebody works out what those packets were spent on, so a scoped ask names
  /// its states and a `>part` names what it is filling in.
  @Test
  func `the log names a scoped map, its missing parts and a forecast by coordinate`() {
    #expect(WeatherCopy.requestName(.areaSweep(includesAdvisories: false, states: []))
      == "National alert map")
    #expect(WeatherCopy.requestName(.areaSweep(includesAdvisories: true, states: []))
      == "National alert map · with advisories")
    // Normalised in the row as on the wire: two selections of the same states are one log entry.
    #expect(WeatherCopy.requestName(.areaSweep(includesAdvisories: false, states: ["TX", "OK"]))
      == "Alert map · Oklahoma and Texas")
    #expect(WeatherCopy.requestName(.areaSweep(includesAdvisories: false, states: ["ok", "tx"]))
      == "Alert map · Oklahoma and Texas")
    #expect(WeatherCopy.requestName(.areaSweep(includesAdvisories: true, states: ["TX"]))
      == "Alert map · Texas · with advisories")
    #expect(WeatherCopy.requestName(.parts(group: 212, indexes: [1, 4], of: .areaSweep))
      == "Missing parts of Alert map")
    #expect(WeatherCopy.requestName(.parts(group: 9, indexes: [1], of: .text(subject: 3)))
      == "Missing parts of Storm reports")
    // A subject code this build does not know has no name to put in the sentence.
    #expect(WeatherCopy.requestName(.parts(group: 9, indexes: [1], of: .text(subject: 200)))
      == "Missing parts")
    #expect(WeatherCopy.requestName(.forecastAt(latitude: 35.687, longitude: -105.938))
      == "Forecast for 35.687,-105.938")
    #expect(L10n.Weather.Weather.Request.publicNote == "Everyone listening on #meshwx gets the answer.")
  }

  /// The state picker finds a state by its code or by its name, and matches nothing on a query
  /// that is neither (§3.1 U-37).
  @Test
  func `the state picker matches a code or a name`() {
    #expect(WeatherStateSearch.matches("TX", search: ""))
    #expect(WeatherStateSearch.matches("TX", search: "tx"))
    #expect(WeatherStateSearch.matches("TX", search: "Tex"))
    #expect(WeatherStateSearch.matches("TX", search: "  "))
    #expect(WeatherStateSearch.matches("TX", search: "Okla") == false)
    #expect(L10n.Weather.Weather.AreaMap.pickerNoMatches == "No states match that search.")
  }
}
