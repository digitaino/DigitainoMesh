import Foundation
import MC1Services
import MeshWX

/// Where the screen stands on finding a place, for the header and the empty cards.
enum WeatherPlaceState: Sendable, Hashable {
  case resolved
  /// Waiting for a fix: up to five seconds on arrival, or after "Back to my location".
  case locating
  /// Location permission never asked: only "Use my location" may ask.
  case needsPermission
  case denied
  /// Authorized, but no fix came.
  case unavailable
}

/// What an answer did to what the phone holds, for the confirmation under its button.
enum WeatherAnswerNote: Sendable, Hashable {
  enum Kind: Sendable, Hashable {
    case forecast
    case readings
    case other
  }

  case changed
  case unchanged(Kind)
}

/// What is in force, in one line (``WeatherCopy/alertsLine(screen:)``).
struct WeatherAlertsLine {
  /// "No alerts here as of 8:02 PM", or why that cannot be said. Nil when the rows speak.
  var status: String?
  /// Under a "No alerts here as of 8:02 PM" that something missed since then qualifies.
  var caution: String?
  /// "2 alerts nearby or in the wider area".
  var elsewhere: String?
  /// When the list that says so was made, "8:02 PM".
  var asOf: String?
  /// This phone knows nothing covers the place.
  var isClear: Bool
  /// How many alerts are out that do not cover the place.
  var away: Int
}

/// The sentences the Weather screen is built from (docs/MESHWX_UI.md §7.4, §10, §11), each a
/// pure function of the snapshot's values.
enum WeatherCopy {
  // MARK: - Banners (§10)

  static func banner(_ banner: WeatherScreenSnapshot.Banner) -> String {
    switch banner {
    case let .firmwareTooOld(version):
      L10n.Weather.Weather.Banner.firmware(WeatherFormatting.firmwareVersion(version))
    case .channelMissing:
      L10n.Weather.Weather.Banner.channelMissing
    case .noBotHeard:
      L10n.Weather.Weather.Banner.noBot
    case let .botConflict(label):
      L10n.Weather.Weather.Banner.botConflict(label)
    }
  }

  // MARK: - Alert status line (§7.4)

  struct AlertStatusLine: Equatable {
    enum Action: Equatable {
      case askForAlerts
      case updateLocation
    }

    var text: String
    var action: Action?
    /// A second line under the text: what blocks a request while offline, or what qualifies "No alerts
    /// here as of 8:02 PM".
    var caption: String?
  }

  /// - Parameter botName: names a bot other than the source, for the lines that can be about another
  ///   bot: what was missed was missed from a particular bot (phase 2), which need not be the page's
  ///   source. Left out, or naming nothing, the source stands in.
  static func alertStatus(
    _ status: WeatherAlertStatus,
    source: String,
    place: WeatherPlace?,
    areaName: String?,
    botName: (UInt16) -> String? = { _ in nil },
    now: Date,
    calendar: Calendar,
    locale: Locale
  ) -> AlertStatusLine? {
    func time(_ date: Date) -> String {
      WeatherFormatting.clockTime(date, now: now, calendar: calendar, locale: locale)
    }
    let placeName = place.map { WeatherFormatting.placeName($0.label) } ?? ""
    let sourceStart = WeatherFormatting.sentenceStart(source)
    let named = status.namedBotID.flatMap(botName) ?? source

    switch status {
    case .noPlace:
      return AlertStatusLine(text: L10n.Weather.Weather.AlertStatus.noPlace)
    case .outOfCoverage:
      return AlertStatusLine(text: L10n.Weather.Weather.AlertStatus.outOfCoverage(placeName, source))
    case .notChecked:
      return AlertStatusLine(text: L10n.Weather.Weather.AlertStatus.notChecked(source), action: .askForAlerts)
    case .feedNeverReceived:
      return AlertStatusLine(text: L10n.Weather.Weather.AlertStatus.feedNone(sourceStart))
    case let .radioOffline(listAsOf):
      return AlertStatusLine(
        text: L10n.Weather.Weather.AlertStatus.radioOffline(time(listAsOf)),
        caption: requestBlocked(.radioOffline, source: source))
    case let .listedAlert(_, identity):
      return AlertStatusLine(
        text: L10n.Weather.Weather.AlertStatus.listedAlert(
          WeatherFormatting.sentenceStart(named), WeatherFormatting.eventName(identity.event, tables: .shared)),
        action: .askForAlerts)
    case .lostAlert:
      return AlertStatusLine(text: L10n.Weather.Weather.AlertStatus.lostAlert(named), action: .askForAlerts)
    case .missedSomething(_, nil, _, _):
      return AlertStatusLine(text: L10n.Weather.Weather.Radio.mayMiss, action: .askForAlerts)
    case let .missedSomething(_, since?, showsNone, isWaiting):
      let missed = L10n.Weather.Weather.AlertStatus.missedMessages(time(since), named)
      guard showsNone else { return AlertStatusLine(text: missed, action: .askForAlerts) }
      let none = L10n.Weather.Weather.AlertsLine.none(time(since))
      // For half a minute it may only be late: the check mark is gone, and nothing is asked for yet.
      return isWaiting
        ? AlertStatusLine(text: none) : AlertStatusLine(text: none, action: .askForAlerts, caption: missed)
    case let .listOld(asOf):
      return AlertStatusLine(text: L10n.Weather.Weather.AlertStatus.listOld(time(asOf)), action: .askForAlerts)
    case let .locationOld(since):
      return AlertStatusLine(
        text: L10n.Weather.Weather.AlertStatus.locationOld(WeatherFormatting.age(since, now: now)),
        action: .updateLocation)
    case .coverageUnknown:
      return AlertStatusLine(text: L10n.Weather.Weather.AlertStatus.coverageUnknown(sourceStart))
    case let .officeMayNotBeCovered(office):
      return AlertStatusLine(
        text: L10n.Weather.Weather.AlertStatus.officeNotCovered(
          sourceStart, areaName ?? placeName, WeatherReferenceNames.officeName(office)))
    case .rowsSpeak:
      return nil
    case let .feedQuiet(minutes):
      return AlertStatusLine(
        text: L10n.Weather.Weather.AlertStatus.feedQuiet(sourceStart, WeatherFormatting.quietDuration(minutes: minutes)))
    case .noneHere, .clear:
      // Nothing is said on a quiet day: no green check, no "none for your location", no status
      // line at all. Silence is still not calm — but the owner put that honesty in the radio row
      // and on the radio page, and a line here would be the reassurance he took out.
      return nil
    }
  }

  /// The place page's line about alerts (docs/MESHWX_UI.md §3.3). `status` speaks for this place
  /// and `elsewhere` for the rest of the area; either can be nil.
  ///
  /// "No alerts here" is a claim, so it is made only on the statuses that can carry it. A list too
  /// old, missing, or from a radio whose area is not known says that instead, in the words the
  /// alerts view uses.
  @MainActor
  static func alertsLine(screen: WeatherPageScreen) -> WeatherAlertsLine {
    let snapshot = screen.snapshot
    let active = snapshot.alerts.filter { !$0.isEnded }
    let here = active.contains { $0.placement == .here }
    let away = active.filter { $0.placement != .here }.count
    let elsewhere: String? = switch away {
    case 0: nil
    case 1: L10n.Weather.Weather.AlertsLine.elsewhereOne
    default: L10n.Weather.Weather.AlertsLine.elsewhere(away)
    }
    let calendar = Calendar.autoupdatingCurrent
    let locale = Locale.autoupdatingCurrent

    let status: String?
    var caution: String?
    var isClear = false
    var asOfText: String?
    func clock(_ date: Date) -> String {
      WeatherFormatting.clockTime(date, now: screen.now, calendar: calendar, locale: locale)
    }
    func statusLine() -> AlertStatusLine? {
      alertStatus(
        snapshot.alertStatus, source: screen.sourceName, place: snapshot.place,
        areaName: screen.context.placeCounty?.name, botName: { screen.model.botName($0) },
        now: screen.now, calendar: calendar, locale: locale
      )
    }
    switch snapshot.alertStatus {
    case .noPlace, .outOfCoverage:
      // The page already says it has no place, or that warnings are not pushed here.
      status = nil
    case let .noneHere(_, asOf), let .clear(asOf):
      isClear = true
      asOfText = clock(asOf)
      status = L10n.Weather.Weather.AlertsLine.none(
        WeatherFormatting.clockTime(asOf, now: screen.now, calendar: calendar, locale: locale)
      )
    case .rowsSpeak:
      // Something is near or still being placed. Only "near" leaves this place known to be clear.
      let isPlaced = active.allSatisfy { $0.placement != .checking && $0.placement != .unplaced }
      status = here || !isPlaced ? nil : screen.context.radioRow.listBuiltAt.map {
        L10n.Weather.Weather.AlertsLine.none(
          WeatherFormatting.clockTime($0, now: screen.now, calendar: calendar, locale: locale)
        )
      }
      isClear = status != nil
      asOfText = screen.context.radioRow.listBuiltAt.map(clock)
    case .listedAlert, .lostAlert:
      // Another alert may be out beside the one that covers the place.
      status = statusLine()?.text
    case let .missedSomething(botID, _, _, _):
      // Under an alert that covers the place the last row says it, and that row is about the page's
      // source: another radio's loss is said here.
      let line = here && botID == snapshot.source?.botID ? nil : statusLine()
      status = line?.text
      caution = line?.caption
    default:
      status = here ? nil : statusLine()?.text
    }
    return WeatherAlertsLine(
      status: status, caution: caution, elsewhere: elsewhere, asOf: asOfText, isClear: isClear, away: away)
  }

  // MARK: - The forecaster's key points (docs/MESHWX_UI.md §22)

  /// "For the whole NWS Austin/San Antonio area · written 5:22 AM": the points are a region's, not the
  /// town's, and the card has to say so.
  static func keyPointsSource(_ points: WeatherKeyPoints, office: String, now: Date) -> String {
    let time = WeatherFormatting.clockTime(
      points.writtenAt, now: now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )
    return L10n.Weather.Weather.KeyPoints.area(
      WeatherReferenceNames.officeName(office),
      points.isOfficeTime ? L10n.Weather.Weather.KeyPoints.written(time) : L10n.Weather.Weather.KeyPoints.received(time)
    )
  }

  /// "Today, Wed, Dec 23", in the office's own days, with "already past" once the words have run out.
  static func keyPointDay(_ day: WeatherKeyPointDetail.Day, offset: Int, now: Date, locale: Locale) -> String {
    let calendar = WeatherKeyPointDetail.calendar(offset: offset)
    var style = Date.FormatStyle.dateTime.weekday(.abbreviated).month(.abbreviated).day().locale(locale)
    style.timeZone = calendar.timeZone
    style.calendar = calendar
    let ahead = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: day.date).day
    let name: String? = switch ahead {
    case 0: L10n.Weather.Weather.Forecast.Label.today
    case 1: L10n.Weather.Weather.Forecast.Label.tomorrow
    default: nil
    }
    let date = [name, day.date.formatted(style)].compactMap(\.self).joined(separator: ", ")
    return day.isPast(now: now) ? "\(date) · \(L10n.Weather.Weather.KeyPoint.past)" : date
  }

  // MARK: - The top of the page (docs/MESHWX_UI.md §21)

  /// "Clear, high 56°, low 31°": the sky and today's range, with whatever is missing left out.
  static func heroLine(sky: String?, high: Int8?, low: Int8?) -> String? {
    let high = high.map { WeatherFormatting.temperature(fahrenheit: Int($0)) }
    let low = low.map { WeatherFormatting.temperature(fahrenheit: Int($0)) }
    switch (sky, high, low) {
    case let (sky?, high?, low?): return L10n.Weather.Weather.Hero.skyHighLow(sky, high, low)
    case let (nil, high?, low?): return L10n.Weather.Weather.Hero.highLow(high, low)
    case let (sky?, nil, low?): return L10n.Weather.Weather.Hero.skyLow(sky, low)
    case let (sky, high, low):
      let parts = [sky, high.map(L10n.Weather.Weather.Forecast.high), low.map(L10n.Weather.Weather.Forecast.low)]
        .compactMap(\.self)
      return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }
  }

  /// "NNW 10 mph, gusts 23. Feels like 44°."
  static func heroWind(_ observation: MeshWXStationObservation) -> String? {
    let reading = MeshWXWindReading(observation: observation)
    var wind: String?
    if let speed = reading.speedMph {
      if speed > 0, let direction = reading.direction {
        wind = if let gust = reading.gustMph, gust > 0 {
          L10n.Weather.Weather.Hero.windGusts(direction.abbreviation, Int(speed), Int(gust))
        } else {
          L10n.Weather.Weather.Hero.wind(direction.abbreviation, Int(speed))
        }
      } else {
        wind = WeatherFormatting.sentenceStart(L10n.Weather.Weather.Wind.calm)
      }
    }
    guard observation.feelsDeltaF != 0, let feelsLike = observation.feelsLikeF else { return wind }
    let feels = WeatherFormatting.temperature(fahrenheit: feelsLike)
    return wind.map { L10n.Weather.Weather.Hero.windFeels($0, feels) } ?? L10n.Weather.Weather.Now.feelsLike(feels)
  }

  // MARK: - Alert rows (§7.3)

  /// The one line under an alert's name that says where it is or what became of it. `botName`
  /// names the bot whose cancel ended an `.ended` one (phase 2); left out, "the weather radio".
  static func alertQualifier(
    _ item: WeatherAlertItem,
    placeName: String?,
    now: Date,
    botName: (UInt16) -> String? = { _ in nil }
  ) -> String? {
    switch item.kind {
    case .upgradedAwaitingReplacement:
      return L10n.Weather.Weather.Alerts.upgraded
    case .expiredRecently:
      return L10n.Weather.Weather.Alerts.expired(WeatherFormatting.duration(seconds: now.timeIntervalSince(item.expiresAt)))
    case let .ended(endedAt, botID):
      return L10n.Weather.Weather.Alerts.ended(
        WeatherFormatting.duration(seconds: max(0, now.timeIntervalSince(endedAt))),
        botName(botID) ?? L10n.Weather.Weather.Bot.generic)
    case .active:
      break
    }
    switch item.placement {
    case let .near(kilometres, direction):
      return WeatherFormatting.distance(kilometres, direction: direction)
    case .checking:
      return L10n.Weather.Weather.Alerts.checking
    case .unplaced:
      return placeName.map { L10n.Weather.Weather.Coverage.unknown($0) }
    case .here, .elsewhere:
      return nil
    }
  }

  /// Where an alert away from the place is: "Llano County · 105 km W" — its first named area,
  /// and the distance and direction from the place to the alert's centre. Only the area with no
  /// place.
  static func alertLocation(
    _ warning: MeshWXWarning,
    place: WeatherPlace?,
    tables: MeshWXTables
  ) -> String? {
    let areas = tables.namedAreas(for: warning)
    let areaName = areas.first.map(WeatherFormatting.shortAreaName)
    let centre: MeshWXCoordinate? = if let polygon = warning.polygon, polygon.count >= 3 {
      Self.centre(polygon)
    } else {
      Self.centre(areas.compactMap { area in
        area.lat.flatMap { lat in area.lon.map { MeshWXCoordinate(latitude: lat, longitude: $0) } }
      })
    }
    var distance: String?
    if let place, let centre {
      let kilometres = MeshWXGeo.distanceKilometres(
        fromLat: place.coordinate.latitude, lon: place.coordinate.longitude,
        toLat: centre.latitude, lon: centre.longitude)
      distance = WeatherFormatting.distance(
        kilometres, direction: WeatherFormatting.direction(from: place.coordinate, to: centre))
    }
    switch (areaName, distance) {
    case let (area?, distance?): return L10n.Weather.Weather.Alerts.areaDistance(area, distance)
    case let (area?, nil): return area
    case let (nil, distance?): return distance
    case (nil, nil): return nil
    }
  }

  static func centre(_ coordinates: [MeshWXCoordinate]) -> MeshWXCoordinate? {
    guard !coordinates.isEmpty else { return nil }
    let latitude = coordinates.reduce(0) { $0 + $1.latitude } / Double(coordinates.count)
    let longitude = coordinates.reduce(0) { $0 + $1.longitude } / Double(coordinates.count)
    return MeshWXCoordinate(latitude: latitude, longitude: longitude)
  }

  /// "Covers Austin" / "Doesn't cover Austin (25 km N)" / "Not sure it covers Austin".
  static func coversLine(_ placement: WeatherAlertPlacement, placeName: String) -> String {
    switch placement {
    case .here:
      L10n.Weather.Weather.Coverage.covers(placeName)
    case let .near(kilometres, direction):
      L10n.Weather.Weather.Coverage.near(placeName, WeatherFormatting.distance(kilometres, direction: direction))
    case .elsewhere:
      L10n.Weather.Weather.Coverage.doesNotCover(placeName)
    case .checking:
      L10n.Weather.Weather.Coverage.checking(placeName)
    case .unplaced:
      L10n.Weather.Weather.Coverage.unknown(placeName)
    }
  }

  // MARK: - Requests (§11)

  static func requestBlocked(_ block: WeatherRequestBlock, source: String) -> String {
    switch block {
    case .radioOffline: L10n.Weather.Weather.Request.Blocked.offline(source)
    case .firmwareTooOld: L10n.Weather.Weather.Request.Blocked.firmware
    case .channelMissing: L10n.Weather.Weather.Request.Blocked.channel
    case .noBot: L10n.Weather.Weather.Request.Blocked.noBot
    case .botNotAnnounced: L10n.Weather.Weather.Request.Blocked.notAnnounced
    case .botConflict: L10n.Weather.Weather.Request.Blocked.botConflict
    }
  }

  /// What a button shows for a request's status, or nil when the button speaks for itself.
  ///
  /// - Parameters:
  ///   - request: what was asked, for naming the content time of an answer already received.
  ///   - answer: for an answered request, whether it changed what the phone holds.
  ///   - holdsPicture: for radar, `radarRefusal(_:source:holdsPicture:)`.
  static func requestStatus(
    _ status: WeatherRequestStatus,
    source: String,
    request: WeatherRequest? = nil,
    answer: WeatherAnswerNote? = nil,
    holdsPicture: Bool = true,
    now: Date,
    calendar: Calendar,
    locale: Locale
  ) -> String? {
    func time(_ date: Date) -> String {
      WeatherFormatting.clockTime(date, now: now, calendar: calendar, locale: locale)
    }
    let sourceStart = WeatherFormatting.sentenceStart(source)
    switch status {
    case .idle:
      return nil
    case let .blocked(block):
      return requestBlocked(block, source: source)
    case let .pending(attempt, _):
      // Attempt 0 on the route, 1 the same again, 2 by flood after the route was forgotten
      // (`WeatherService.floodAttempt`).
      switch attempt {
      case 0: return L10n.Weather.Weather.Request.pending(source)
      case 1: return L10n.Weather.Weather.Request.retrying
      default: return L10n.Weather.Weather.Request.flooding
      }
    case .waitingForOther:
      return L10n.Weather.Weather.Request.waiting
    case let .settled(outcome, at):
      switch outcome {
      case .answered:
        switch answer {
        case .unchanged(.forecast): return L10n.Weather.Weather.Request.noNewerForecast(source)
        case .unchanged(.readings): return L10n.Weather.Weather.Request.noNewerReadings(source)
        case .unchanged(.other): return L10n.Weather.Weather.Request.answeredNothingNew(sourceStart, time(at))
        case .changed, nil: return L10n.Weather.Weather.Request.answeredAt(sourceStart, time(at))
        }
      case let .alreadyReceived(receivedAt, contentAsOf):
        // Receipt says how fresh the copy is; the content time says how fresh the weather is.
        let received = L10n.Weather.Weather.Request.received(WeatherFormatting.ago(receivedAt, now: now))
        guard let contentAsOf, let content = heldContent(request, time: time(contentAsOf)) else { return received }
        return L10n.Weather.Weather.Request.receivedContent(received, content)
      case let .timedOut(botWasHeard, botRadioReceived):
        // The bot's radio confirmed the request, so range is not why no answer came.
        if botRadioReceived {
          return L10n.Weather.Weather.Request.receivedNoAnswer(sourceStart, time(at))
        }
        return botWasHeard
          ? L10n.Weather.Weather.Request.heardNoAnswer(sourceStart, time(at))
          : L10n.Weather.Weather.Request.noAnswer(time(at), source)
      case let .notAvailable(reason):
        // The map's own rate limit is not the radio being busy and is certainly not an error:
        // the sweep is the one answer the whole channel shares, so a refusal means somebody else
        // has just spent those eight packets and this phone is about to be handed the same map
        // (docs/MESHWX_UI.md §17).
        if case .rateLimited = reason, case .areaSweep? = request {
          return L10n.Weather.Weather.AreaMap.busy(source)
        }
        // Radar refuses under its own letter and says four different things (docs/MESHWX_UI.md
        // §18.3): "no recent picture here", "this radio has no dish", "it sent this picture minutes
        // ago and has nothing newer". A generic "not available" for all three is a reader tapping
        // again for ever.
        switch request {
        case .radar?, .radarLoop?:
          return radarRefusal(WeatherRadarRefusal(reason: reason), source: source, holdsPicture: holdsPicture)
        default:
          break
        }
        return notAvailable(reason, source: sourceStart)
      case .failed:
        return L10n.Weather.Weather.Request.failed(time(at))
      }
    }
  }

  static func notAvailable(_ reason: MeshWXNotAvailableReason, source: String) -> String {
    switch reason {
    case .noData: L10n.Weather.Weather.Request.NotAvailable.noData(source)
    case .unknownLocation: L10n.Weather.Weather.Request.NotAvailable.unknownPlace(source)
    case .unsupported: L10n.Weather.Weather.Request.NotAvailable.unsupported(source)
    case .botError: L10n.Weather.Weather.Request.NotAvailable.error(source)
    case .rateLimited: L10n.Weather.Weather.Request.NotAvailable.busy(source)
    case .other: L10n.Weather.Weather.Request.NotAvailable.other(source)
    }
  }

  static func quietCaption(source: String, since: Date, now: Date, calendar: Calendar, locale: Locale) -> String {
    L10n.Weather.Weather.Request.quiet(
      WeatherFormatting.sentenceStart(source),
      WeatherFormatting.clockTime(since, now: now, calendar: calendar, locale: locale))
  }

  // MARK: - Forecast (§9)

  static func rowLabel(_ label: WeatherForecastRow.Label, calendar: Calendar, locale: Locale) -> String {
    func weekday(_ date: Date) -> String {
      var style = Date.FormatStyle.dateTime.weekday(.wide).locale(locale)
      style.calendar = calendar
      style.timeZone = calendar.timeZone
      return date.formatted(style)
    }
    switch label {
    case .today: return L10n.Weather.Weather.Forecast.Label.today
    case .tonight: return L10n.Weather.Weather.Forecast.Label.tonight
    case .tomorrow: return L10n.Weather.Weather.Forecast.Label.tomorrow
    case .tomorrowNight: return L10n.Weather.Weather.Forecast.Label.tomorrowNight
    case let .day(date): return weekday(date)
    case let .night(date): return L10n.Weather.Weather.Forecast.Label.night(weekday(date))
    }
  }

  /// "70% rain tonight" for a paired row whose night carries the rain chance; "30% rain" otherwise.
  static func rainChance(_ row: WeatherForecastRow) -> String? {
    guard let pop = row.popPercent, pop > 0 else { return nil }
    return row.popIsNight && row.highF != nil
      ? L10n.Weather.Weather.Forecast.rainTonight(Int(pop))
      : L10n.Weather.Weather.Forecast.rain(Int(pop))
  }

  /// "Storms · Windy": every hazard flag the row carries.
  static func hazards(_ row: WeatherForecastRow) -> String? {
    var words: [String] = []
    if row.thunder { words.append(L10n.Weather.Weather.Forecast.Hazard.thunder) }
    if row.wintry { words.append(L10n.Weather.Weather.Forecast.Hazard.wintry) }
    if row.windy { words.append(L10n.Weather.Weather.Forecast.Hazard.windy) }
    if row.fog { words.append(L10n.Weather.Weather.Forecast.Hazard.fog) }
    return words.isEmpty ? nil : words.joined(separator: " · ")
  }

  /// "102° / 77°", or the one temperature the row carries, labelled.
  static func temperatures(highF: Int8?, lowF: Int8?, locale: Locale = .autoupdatingCurrent) -> String? {
    func degrees(_ value: Int8) -> String { WeatherFormatting.temperature(fahrenheit: Int(value), locale: locale) }
    switch (highF, lowF) {
    case let (high?, low?): return L10n.Weather.Weather.Forecast.highLow(degrees(high), degrees(low))
    case let (high?, nil): return L10n.Weather.Weather.Forecast.high(degrees(high))
    case let (nil, low?): return L10n.Weather.Weather.Forecast.low(degrees(low))
    case (nil, nil): return nil
    }
  }

  /// "No forecast for Austin yet."; with the point more than 10 km off, "No forecast for Big
  /// Spring yet. The nearest forecast point is Midland, 60 km."
  ///
  /// **There is no "No forecast point near Albuquerque" any more** (docs/MESHWX_UI.md §9,
  /// §3.1 U-38). `pfm_points.json` version 1 had no point at all for nine
  /// offices, so the app said that sentence and offered nothing while the bot held a forecast
  /// fifteen kilometres away — which is what the owner saw: *Forecast works in chat (`forecast
  /// santa fe nm`) but not in the app. I thought we were using the same engine.* A place with a
  /// coordinate can always be asked about, so an empty card with no point to name says only that
  /// there is no forecast yet, and Update sends `>f <lat>,<lon>`.
  static func forecastMissing(placeName: String, point: MeshWXPoint?, kilometres: Double?) -> String {
    guard let point, let kilometres, kilometres > WeatherForecastCard.nearbyPointKilometres else {
      return L10n.Weather.Weather.Forecast.missing(placeName)
    }
    return L10n.Weather.Weather.Forecast.missingFar(
      placeName, WeatherNames.pointLabel(point.name), WeatherFormatting.kilometres(kilometres))
  }

  // MARK: - Where the data came from (§12.1)

  /// "Via GOES satellite", "Via internet", "Via GOES and internet" — and **nil**
  /// when the radio did not say (spec §2.2, revision 7).
  ///
  /// Nil rather than a phrase, because a bot older than revision 7 has made no claim and a screen
  /// that filled the silence with one would be inventing provenance. A page fed by such a bot
  /// looks exactly as it did.
  static func dataSource(_ source: MeshWXDataSource) -> String? {
    switch source {
    case .unstated: nil
    case .goesSatellite: L10n.Weather.Weather.Source.goes
    case .internet: L10n.Weather.Weather.Source.internet
    case .mixed: L10n.Weather.Weather.Source.mixed
    }
  }

  /// The last line of a text reply's card: where the product came from, and whether the bot had to
  /// drop its tail. Nil when it would say neither.
  ///
  /// The cut is worth its own sentence rather than a marker in the body: a hole in the text is a
  /// chunk the air ate and asking again may fill it, while this is the whole reply that bot will
  /// ever send for that request (spec §8, revision 7).
  static func reportFootnote(source: MeshWXDataSource, wasCut: Bool) -> String? {
    let parts = [dataSource(source), wasCut ? L10n.Weather.Weather.Reports.cut : nil]
      .compactMap { $0 }
    return parts.isEmpty ? nil : parts.joined(separator: " · ")
  }

  // MARK: - Answers already held (§11)

  /// "Ask for Tornado Warning" when the tap asks for one warning by identity, "Ask for alerts"
  /// otherwise.
  static func askAlertsTitle(for request: WeatherRequest, tables: MeshWXTables) -> String {
    guard case let .warning(identity) = request,
          let parsed = WeatherAlertRequests.identity(from: identity, tables: tables)
    else { return L10n.Weather.Weather.Request.askAlerts }
    return L10n.Weather.Weather.Request.askWarning(WeatherFormatting.eventName(parsed.event, tables: tables))
  }

  /// "list as of 3:02 PM", "readings as of 1:13 AM", "issued 7:52 PM": what an answer already
  /// received was as of, in the words for what was asked.
  static func heldContent(_ request: WeatherRequest?, time: String) -> String? {
    guard let request else { return nil }
    switch request {
    case .digest, .activeWarnings, .warning, .warningsTouching:
      return L10n.Weather.Weather.Request.contentList(time)
    case .observations, .observation:
      return L10n.Weather.Weather.Request.contentReadings(time)
    case .forecast, .forecastForPlace, .homeForecast, .forecastAt:
      return L10n.Weather.Weather.Request.contentIssued(time)
    default:
      return nil
    }
  }

  /// "WX-AUS answered at 1:32 AM", in place of a button whose answer this phone already holds.
  static func ownedReply(source: String, at: Date, now: Date, calendar: Calendar, locale: Locale) -> String {
    L10n.Weather.Weather.Request.answeredAt(
      WeatherFormatting.sentenceStart(source), WeatherFormatting.clockTime(at, now: now, calendar: calendar, locale: locale))
  }

  // MARK: - Update (§11)

  /// "Asks WX-AUS for: alert list, readings" — every tap says what it will spend airtime on
  /// before it spends it. Each step is named from its request, in send order, each name once.
  static func updateAsks(_ plan: WeatherUpdatePlan, source: String, tables: MeshWXTables = .shared) -> String {
    var seen: Set<String> = []
    let names = plan.steps.map { stepName($0, tables: tables) }.filter { seen.insert($0).inserted }
    return L10n.Weather.Weather.Update.asks(source, names.joined(separator: ", "))
  }

  /// "Tornado Warning", "Alerts for Travis County" or "alert list" for the alerts step, whichever
  /// it asks for; the item's own name for every other step.
  static func stepName(_ step: WeatherUpdatePlan.Step, tables: MeshWXTables) -> String {
    guard step.item == .alerts else { return itemName(step.item) }
    switch step.request {
    case let .warning(identity):
      guard let parsed = WeatherAlertRequests.identity(from: identity, tables: tables) else {
        return itemName(step.item)
      }
      return WeatherFormatting.eventName(parsed.event, tables: tables)
    case let .warningsTouching(ugc):
      let area = tables.county(ugc).map { L10n.Weather.Weather.Area.county($0.name) }
        ?? tables.zone(ugc)?.name ?? ugc
      return L10n.Weather.Weather.RequestName.areaWarnings(area)
    default:
      return itemName(step.item)
    }
  }

  static func itemName(_ item: WeatherUpdatePlan.Item) -> String {
    switch item {
    case .alerts: L10n.Weather.Weather.Update.Item.alerts
    case .areaAlerts: L10n.Weather.Weather.Update.Item.areaAlerts
    case .readings: L10n.Weather.Weather.Update.Item.readings
    case .forecast: L10n.Weather.Weather.Update.Item.forecast
    case .coverage: L10n.Weather.Weather.Update.Item.coverage
    }
  }

  /// "Everything is current · WX-AUS 4:25 PM": true as of the oldest of the things the plan
  /// checked, on the bot's clock.
  static func everythingCurrent(
    source: String, asOf: Date?, now: Date, calendar: Calendar, locale: Locale
  ) -> String {
    guard let asOf else { return L10n.Weather.Weather.Update.currentUnknown }
    return L10n.Weather.Weather.Update.current(
      source, WeatherFormatting.clockTime(asOf, now: now, calendar: calendar, locale: locale))
  }

  /// Nothing to ask for because the channel just delivered it — which is not the same as
  /// everything being current (spec §19).
  static func updateJustReceived(source: String) -> String {
    L10n.Weather.Weather.Update.justReceived(WeatherFormatting.sentenceStart(source))
  }

  // MARK: - Now (§8)

  /// "in WX-AUS's 9:40 AM report" — which message a reading arrived in, and nothing else.
  ///
  /// The station screen already carries the station's name as its headline and its distance from
  /// the place on its own line, so `stationSource` said both of them a second and third time
  /// ("Austin-Bergstrom International Airport · under 1 km N · in …'s 9:40 AM report", above
  /// "under 1 km N from Austin"). This is the part that is not said anywhere else.
  static func stationReport(botName: String, reportedAt: Date, now: Date, calendar: Calendar, locale: Locale) -> String {
    L10n.Weather.Weather.Now.report(
      botName, WeatherFormatting.clockTime(reportedAt, now: now, calendar: calendar, locale: locale))
  }

  /// "No weather station near Dallas. Nearest: Temple, 190 km."
  static func noStationNearby(placeName: String, nearestTown: String, kilometres: Double?) -> String {
    guard let kilometres else { return L10n.Weather.Weather.Now.noneNearbyUnknown(placeName, nearestTown) }
    return L10n.Weather.Weather.Now.noneNearby(placeName, nearestTown, WeatherFormatting.kilometres(kilometres))
  }

  /// The one line under the temperature: "Camp Mabry · 6 km · as of 8:24 PM" (docs/MESHWX_UI.md
  /// §8). The station, how far it is, and when it read — and nothing else on the page unless it
  /// is tapped. The radio that carried it is named by the radio row, once, at the foot.
  ///
  /// With no station name — a reading the block already attributes above its number (§3.1 U-2a)
  /// — it is the time alone: "As of 6:56 AM".
  ///
  /// A stale reading — over two hours old, shown until twelve rather than replaced by "No current
  /// conditions" (owner decision 2026-10-16) — ends with its age: "Camp Mabry · 6 km · as of
  /// 2:24 PM · 5 h old". The clock time alone reads as recent at a glance; the age cannot.
  static func conditionsSource(
    stationName: String?,
    kilometres: Double?,
    observedAt: Date,
    now: Date,
    calendar: Calendar,
    locale: Locale,
    isStale: Bool = false
  ) -> String {
    let asOf = L10n.Weather.Weather.Stations.asOf(
      WeatherFormatting.clockTime(observedAt, now: now, calendar: calendar, locale: locale))
    var parts = [asOf]
    if isStale { parts.append(WeatherFormatting.age(observedAt, now: now)) }
    guard let stationName else { return WeatherFormatting.sentenceStart(parts.joined(separator: " · ")) }
    if let kilometres { parts.insert(WeatherFormatting.kilometres(kilometres), at: 0) }
    return ([stationName] + parts).joined(separator: " · ")
  }

  /// A fresh reading too far off to be the weather here, shown anyway under its station: "Nearest
  /// report: San Marcos, 26 km away" (docs/MESHWX_UI.md §3.1 U-2a). It sits above the number, so
  /// the number is never read as the town's.
  static func nearbyReadingLead(stationName: String, kilometres: Double?) -> String {
    guard let kilometres else { return L10n.Weather.Weather.Now.nearbyReadingUnknown(stationName) }
    return L10n.Weather.Weather.Now.nearbyReading(stationName, WeatherFormatting.kilometres(kilometres))
  }

  /// No reading good enough to be the weather here: the ask, and the station a refresh would
  /// spend airtime on — "No current conditions for Llano. Pull down to ask WX-AUS for KAQO."
  ///
  /// With something blocking every request, the sentence **stops offering the pull**: the gesture
  /// cannot send anything, and telling someone to pull while a disconnected radio makes it inert
  /// is the app describing a screen it does not have (docs/MESHWX_UI.md §3.1 U-6). It names the
  /// station and leaves it there; the reason is already at the top of the list.
  static func conditionsAsk(
    placeName: String, source: String, icao: String, block: WeatherRequestBlock? = nil
  ) -> String {
    guard block == nil else { return L10n.Weather.Weather.Conditions.askBlocked(placeName, icao) }
    return L10n.Weather.Weather.Conditions.ask(placeName, source, icao)
  }

  // MARK: - A place with nothing held (§3.1 U-13)

  /// "No weather for Llano yet."
  static func emptyPlaceTitle(placeName: String) -> String {
    L10n.Weather.Weather.Empty.title(placeName)
  }

  /// What is nearest, in one line: "Nearest station Burnet Municipal Cradock Field Airport, 18 km
  /// · Nearest forecast point Burnet Airport, 43 km". Nil when neither is in reach — then the
  /// action line says so instead.
  ///
  /// **Both halves name their subject.** The sentence used to code the station and name the point
  /// — "Nearest station TJIG, 1 km · Nearest forecast point Luis Munoz Marin International
  /// Airport-San Juan, 12 km" — so one clause was for a pilot and the other for a reader
  /// (docs/MESHWX_UI.md §3.1 U-27). The airport code is on the station's own screen, which this
  /// card's Update opens onto.
  static func emptyPlaceNearest(_ empty: WeatherEmptyPlace, tables: MeshWXTables = .shared) -> String? {
    var parts: [String] = []
    if let icao = empty.stationICAO {
      let station = tables.station(icao: icao).map { WeatherNames.stationName($0.name) } ?? icao
      parts.append(empty.stationKilometres.map {
        L10n.Weather.Weather.Empty.station(station, WeatherFormatting.kilometres($0))
      } ?? L10n.Weather.Weather.Empty.stationOnly(station))
    }
    if let point = empty.pointName {
      parts.append(empty.pointKilometres.map {
        L10n.Weather.Weather.Empty.point(WeatherNames.pointLabel(point), WeatherFormatting.kilometres($0))
      } ?? L10n.Weather.Weather.Empty.pointOnly(WeatherNames.pointLabel(point)))
    }
    return parts.isEmpty ? nil : parts.joined(separator: " · ")
  }

  /// The one thing to do about it: ask, or — with nothing in reach to ask about — that there is
  /// nothing to ask for.
  ///
  /// Nil when nothing can be asked at all. **The reason is said once on the page** and this is
  /// not where: the caption at the top, or the banner when there is one, already carries it, and
  /// this card printed a third copy of "Your radio's firmware can't ask for weather" two lines
  /// under the second (docs/MESHWX_UI.md §3.1 U-24).
  static func emptyPlaceAction(
    _ empty: WeatherEmptyPlace, placeName: String, source: String, block: WeatherRequestBlock?
  ) -> String? {
    guard block == nil else { return nil }
    guard !empty.hasNothingToAsk else { return L10n.Weather.Weather.Empty.nothing(placeName) }
    return L10n.Weather.Weather.Empty.ask(source)
  }

  // MARK: - Places rows (§12)

  /// "86° Cloudy", and "—" when the place's own page would show no temperature either
  /// (docs/MESHWX_UI.md §12, §3.1 U-2). The row and the page ask the same question of the same
  /// reading, so they can never disagree about the same town one tap apart.
  static func placeRow(_ reading: WeatherPlaceRowReading, now: Date, locale: Locale = .autoupdatingCurrent) -> String {
    guard let observedAt = reading.observedAt else { return L10n.Weather.Weather.Picker.noReading }
    var parts: [String] = []
    if let tempF = reading.tempF {
      parts.append(WeatherFormatting.temperature(fahrenheit: Int(tempF), locale: locale))
    }
    if let sky = reading.sky, let condition = WeatherFormatting.condition(sky) {
      parts.append(condition)
    }
    var head = parts.joined(separator: " ")
    // Shown under its station on the page, so under its station here (§3.1 U-2a).
    if let station = reading.attributedStation, !head.isEmpty { head += " · \(station)" }
    guard reading.isStale else { return head.isEmpty ? L10n.Weather.Weather.Picker.noReading : head }
    let age = WeatherFormatting.age(observedAt, now: now)
    return head.isEmpty ? age : "\(head) · \(age)"
  }

  // MARK: - The weather radio's page (§12)

  /// What a request asked for, in a few words: for the log of this phone's own requests, and for
  /// the rows of what the channel carried. It names what was asked for and never who asked.
  static func requestName(_ request: WeatherRequest, tables: MeshWXTables = .shared) -> String {
    func withSubject(_ name: String, _ subject: String) -> String {
      L10n.Weather.Weather.RequestName.withSubject(name, subject)
    }
    switch request {
    case .digest:
      return L10n.Weather.Weather.RequestName.alertList
    case .activeWarnings:
      return L10n.Weather.Weather.RequestName.activeWarnings
    case let .warning(identity):
      return warningName(identity, tables: tables)
    case let .warningsTouching(ugc):
      return L10n.Weather.Weather.RequestName.areaWarnings(ugc)
    case let .warningText(identity):
      return L10n.Weather.Weather.RequestName.warningText(warningName(identity, tables: tables))
    case .observations:
      return L10n.Weather.Weather.RequestName.readings
    case let .observation(station):
      return L10n.Weather.Weather.RequestName.stationReading(station)
    case .homeForecast:
      return L10n.Weather.Weather.Forecast.titleGeneric
    case let .forecast(point):
      return L10n.Weather.Weather.RequestName.forecast(pointName(point, tables: tables) ?? String(point))
    case let .forecastForPlace(place):
      return L10n.Weather.Weather.RequestName.forecast(place)
    case let .forecastDiscussion(office):
      return withSubject(L10n.Weather.Weather.Reports.Discussion.title, WeatherReferenceNames.officeName(office))
    case .spaceWeather:
      return L10n.Weather.Weather.Reports.Space.title
    case let .stormReports(state):
      return withSubject(L10n.Weather.Weather.Reports.Storms.title, WeatherReferenceNames.stateName(state))
    case let .rainfall(state):
      return withSubject(L10n.Weather.Weather.Reports.Rainfall.title, WeatherReferenceNames.stateName(state))
    case let .metar(station):
      return withSubject(L10n.Weather.Weather.RequestName.metar, station)
    case let .taf(station):
      return withSubject(L10n.Weather.Weather.RequestName.taf, station)
    case .hazardousOutlook:
      return L10n.Weather.Weather.Reports.Outlook.title
    case .coverage:
      return L10n.Weather.Weather.RequestName.coverage
    case let .areaSweep(includesAdvisories, states):
      // A scoped ask names its states, because the log is where somebody works out what those
      // packets were spent on and "Alert map" twice over answers nothing (docs/MESHWX_UI.md §12).
      guard !states.isEmpty else {
        return includesAdvisories
          ? L10n.Weather.Weather.RequestName.areaMapAll
          : L10n.Weather.Weather.RequestName.areaMap
      }
      // Normalised here as well as on the wire: two selections of the same states have to be one
      // row in the log, whatever order the value was built with.
      let named = WeatherAreaMapCopy.stateList(WeatherRequest.sweepStates(states))
      return includesAdvisories
        ? L10n.Weather.Weather.RequestName.areaMapStatesAll(named)
        : L10n.Weather.Weather.RequestName.areaMapStates(named)
    case let .parts(_, _, kind):
      // The kind is carried for exactly this: the wire says only `>part 212 1,4,6`, and a log row
      // reading "Missing parts" with no subject is a row nobody can act on (docs/MESHWX_UI.md §12).
      return partsName(kind)
    case let .forecastAt(latitude, longitude):
      // The coordinate is the only name such a forecast has: the bot picks the point, and this
      // bundle may hold no index for it at all (docs/MESHWX_UI.md §12).
      return L10n.Weather.Weather.RequestName.forecastAt(
        WeatherRequest.coordinateKey(latitude: latitude, longitude: longitude))
    case let .radar(latitude, longitude, _):
      // The coordinate as the request writes it, "30,-98"; the lattice turns it into the tile
      // (revision 11, §13).
      return withSubject(
        L10n.Weather.Weather.Radar.Request.title,
        WeatherRequest.radarKey(latitude: latitude, longitude: longitude))
    case let .radarLoop(latitude, longitude, _, _):
      // "Radar, last hour · 30,-98" (revision 13, §13.5). The pictures it listed as held are the
      // wire's business, not the row's.
      return withSubject(
        L10n.Weather.Weather.Radar.Loop.Request.title,
        WeatherRequest.radarKey(latitude: latitude, longitude: longitude))
    }
  }

  /// "Missing parts of Alert map", "Missing parts of Storm reports".
  static func partsName(_ kind: WeatherPartsKind) -> String {
    switch kind {
    case .areaSweep:
      return L10n.Weather.Weather.RequestName.parts(L10n.Weather.Weather.AreaMap.title)
    case let .text(subject):
      let parsed = MeshWXTextSubject(rawValue: subject)
      // A subject code this build does not know has no name to put in the sentence, and
      // "Missing parts of Text" claims one. The bare noun is the honest row.
      if case .other = parsed { return L10n.Weather.Weather.RequestName.partsGeneric }
      return L10n.Weather.Weather.RequestName.parts(textSubjectName(parsed))
    }
  }

  /// "Tornado Warning" for an identity the tables can read; the identity itself when a newer bot
  /// names an event this bundle does not have.
  static func warningName(_ identity: String, tables: MeshWXTables) -> String {
    guard let parsed = WeatherAlertRequests.identity(from: identity, tables: tables) else { return identity }
    return WeatherFormatting.eventName(parsed.event, tables: tables)
  }

  static func pointName(_ point: UInt16, tables: MeshWXTables) -> String? {
    tables.point(at: point).map { WeatherNames.pointLabel($0.name) }
  }

  /// How one of this phone's requests ended (§12). Four outcomes; which reason the bot gave, and
  /// whether its radio confirmed the request, stay under the button that sent it (§11.2).
  static func requestOutcome(_ outcome: WeatherRequestLogEntry.Outcome?) -> String {
    switch outcome {
    case .answered: L10n.Weather.Weather.Requests.answered
    case .noAnswer: L10n.Weather.Weather.Requests.noAnswer
    case .notAvailable: L10n.Weather.Weather.Requests.notAvailable
    case .refused: L10n.Weather.Weather.Requests.refused
    case nil: L10n.Weather.Weather.Requests.pending
    }
  }

  /// What one thing on the channel was, in words. A name for the row, never a claim about who
  /// asked for it.
  static func channelSubject(_ subject: WeatherChannelSubject, tables: MeshWXTables = .shared) -> String {
    switch subject {
    case .alertList:
      return L10n.Weather.Weather.RequestName.alertList
    case let .warning(identity):
      return WeatherFormatting.eventName(identity.event, tables: tables)
    case let .readings(stations):
      return stations == 1
        ? L10n.Weather.Weather.Heard.readingsOne
        : L10n.Weather.Weather.Heard.readings(stations)
    case let .reading(station):
      return tables.station(at: station).map { WeatherNames.stationName($0.name) }
        ?? L10n.Weather.Weather.RequestName.readings
    case let .forecast(point, label):
      // A forecast the bot resolved from a place string has no bundled point, and the request
      // that fetched it is the only name it has (spec §7).
      let name = pointName(point, tables: tables) ?? label ?? String(point)
      return L10n.Weather.Weather.RequestName.forecast(name)
    case let .text(subject, request):
      // A chunk carries only its subject: with no request of this phone's behind it, the subject
      // is all the row can say.
      return request.map { requestName($0, tables: tables) } ?? textSubjectName(subject)
    case .coverage:
      return L10n.Weather.Weather.RequestName.coverage
    case let .radar(tile, frames):
      // The square of earth, named the way Channel traffic names it: the width, then the centre
      // in degrees. Nothing on the wire says who asked for a tile and the lattice means several
      // people may have, so the row names the picture and claims nothing about the question
      // (spec revision 11, §13). Several frames of it held: "5 pictures" (revision 13).
      return [
        L10n.Weather.Weather.Radar.Request.title, radarWidthName(tile.zoom), radarCentre(tile),
        frames > 1 ? L10n.Weather.Weather.Radar.Cached.frames(frames) : nil
      ].compactMap { $0 }.joined(separator: " · ")
    }
  }

  static func textSubjectName(_ subject: MeshWXTextSubject) -> String {
    switch subject {
    case .warningNarrative: L10n.Weather.Weather.AlertDetail.fullText
    case .forecastDiscussion: L10n.Weather.Weather.Reports.Discussion.title
    case .spaceWeather: L10n.Weather.Weather.Reports.Space.title
    case .stormReports: L10n.Weather.Weather.Reports.Storms.title
    case .rainfall: L10n.Weather.Weather.Reports.Rainfall.title
    case .metarOrTAF: L10n.Weather.Weather.Station.airportReports
    case .hazardousOutlook: L10n.Weather.Weather.Reports.Outlook.title
    case .nowcast, .general, .other: L10n.Weather.Weather.Heard.text
    }
  }

  /// "as of 1:13 AM · received 1:14 AM": the content's own time on the bot's clock and when this
  /// phone got it. A message that carries no time of its own says only the second (§2).
  static func channelTimes(
    contentAt: Date?, receivedAt: Date, now: Date, calendar: Calendar, locale: Locale
  ) -> String {
    func time(_ date: Date) -> String {
      WeatherFormatting.clockTime(date, now: now, calendar: calendar, locale: locale)
    }
    let received = L10n.Weather.Weather.Reports.received(time(receivedAt))
    guard let contentAt else { return received }
    return "\(L10n.Weather.Weather.Stations.asOf(time(contentAt))) · \(received)"
  }

  static func cacheGroup(_ group: WeatherCacheGroup) -> String {
    switch group {
    case .readings: L10n.Weather.Weather.RequestName.readings
    case .forecasts: L10n.Weather.Weather.Cache.forecasts
    case .airportReports: L10n.Weather.Weather.Cache.airportReports
    case .warningNarratives: L10n.Weather.Weather.Cache.narratives
    case .warningsElsewhere: L10n.Weather.Weather.Cache.warningsElsewhere
    case .radarPictures: L10n.Weather.Weather.Radar.Cached.title
    }
  }

  // MARK: - Radar (§18)

  /// "Local", "Regional", "Wide": what Channel traffic and Saved weather call a packet's size. **Nil** for
  /// zoom 3, which exists on the wire and is never asked for (docs/MESHWX_UI.md §3.1 U-44).
  ///
  /// Not kilometres: a tile is two degrees, 222 km tall everywhere and a different width at every
  /// latitude, so a number would be wrong everywhere but one parallel.
  static func radarWidthName(_ zoom: Int) -> String? {
    switch zoom {
    case 0: L10n.Weather.Weather.Radar.Width.local
    case 1: L10n.Weather.Weather.Radar.Width.regional
    case 2: L10n.Weather.Weather.Radar.Width.wide
    default: nil
    }
  }

  /// The tile's centre, in three decimals — a square of earth has
  /// no name, and its middle is the one thing about it a reader can place on a map.
  static func radarCentre(_ tile: MeshWXRadarTile) -> String {
    let half = tile.spanDegrees / 2
    return WeatherRequest.coordinateKey(latitude: tile.south + half, longitude: tile.west + half)
  }

  /// "Picture from 6:38 PM · 12 min old".
  ///
  /// The age is the **picture's** own, measured from the time printed on it (``WeatherRadarAge``)
  /// and never from when the packet arrived: a tile drained from the radio's queue an hour late is
  /// an hour older than it looks. Under a minute the age is left off rather than shown as "0 s
  /// old", which reads as a stopwatch and not as a picture.
  ///
  /// - Parameter isSpoken: with the minutes written out, "12 minutes old".
  static func radarTime(
    _ picture: WeatherRadarPicture, isSpoken: Bool = false, now: Date, calendar: Calendar, locale: Locale
  ) -> String {
    var parts = [L10n.Weather.Weather.Radar.time(WeatherFormatting.clockTime(
      picture.stored.takenAt, now: now, calendar: calendar, locale: locale))]
    if picture.age.minutes >= 1 {
      let minutes = Measurement(value: Double(picture.age.minutes), unit: UnitDuration.minutes)
      parts.append(L10n.Weather.Weather.Time.old(
        isSpoken
          ? minutes.formatted(.measurement(width: .wide, usage: .asProvided).locale(locale))
          : WeatherFormatting.duration(seconds: Double(picture.age.minutes) * 60)))
    }
    return parts.joined(separator: " · ")
  }

  /// The title of the map's panel on the radar page: the ground the page is about. "Radar" alone while the
  /// page of a place is being built.
  static func radarTitle(_ page: WeatherRadarPage?) -> String {
    guard let page else { return L10n.Weather.Weather.Radar.title }
    return page.title.map { L10n.Weather.Weather.Radar.near($0.name) } ?? L10n.Weather.Weather.Radar.thisArea
  }

  /// The line under the title in the map's panel, at every height: which picture is on the map and how
  /// old it is, in the caution tone from half an hour. Without one it says how to choose the area: that there is
  /// none stands in the frame on the map, and only VoiceOver, which cannot see that, is told so here. A picture of only part of the
  /// square says that in place of its age. Empty without a page.
  ///
  /// While the loop plays, or is paused on an older picture, that picture's time and its place among the
  /// ones held: "6:08 PM · 2 of 4".
  ///
  /// - Parameters:
  ///   - shown: `WeatherRadarPlayer.position(in:)`.
  ///   - isSpoken: for VoiceOver, also as in `radarTime(_:isSpoken:now:calendar:locale:)`.
  static func radarHeader(
    page: WeatherRadarPage?, shown: UInt32? = nil, isPlaying: Bool = false, isSpoken: Bool = false, now: Date,
    calendar: Calendar, locale: Locale
  ) -> (text: String, isCaution: Bool) {
    guard let page else { return ("", false) }
    guard let picture = page.picture else {
      return (isSpoken ? L10n.Weather.Weather.Radar.noneHere : L10n.Weather.Weather.Radar.moveHint, false)
    }
    let frames = page.loop.frames
    if let index = frames.firstIndex(where: { $0.takenMinutes == shown }), isPlaying || index < frames.count - 1 {
      let time = WeatherFormatting.clockTime(frames[index].takenAt, now: now, calendar: calendar, locale: locale)
      return (
        L10n.Weather.Weather.Radar.Loop.frame(time, index + 1, frames.count),
        WeatherRadarAge.make(takenMinutes: frames[index].takenMinutes, now: now).isOld
      )
    }
    guard page.reach != .part else {
      let time = WeatherFormatting.clockTime(picture.stored.takenAt, now: now, calendar: calendar, locale: locale)
      return (L10n.Weather.Weather.Radar.partOnly(time), true)
    }
    return (
      radarTime(picture, isSpoken: isSpoken, now: now, calendar: calendar, locale: locale), picture.age.isOld
    )
  }

  /// What a picture of the whole square says of it (`WeatherRadarPage.reading`). Nil when the label in the frame
  /// says it already.
  ///
  /// - Parameter isFull: with a separate heavy core in it. The line under the Get button has no room for one.
  static func radarReading(_ page: WeatherRadarPage, isFull: Bool) -> (text: String, isCaution: Bool)? {
    typealias Area = L10n.Weather.Weather.Radar.Area
    switch page.reading {
    case nil: return nil
    case .place(var summary, let name):
      if !isFull { summary.nearestHeavy = nil }
      return (radarSummary(summary, placeName: name).joined(separator: " "), false)
    case .partlyCovered: return (L10n.Weather.Weather.Radar.partial, true)
    case .area(.none): return (Area.none, false)
    case .area(.little): return (Area.little, false)
    case .area(.light): return (Area.light, false)
    case .area(.moderate): return (Area.moderate, false)
    case .area(.heavy): return (Area.heavy, false)
    case .area(.heavySpot): return (Area.heavySpot, false)
    }
  }

  /// The panel's title, the line under it and what the picture says, as VoiceOver reads them: "Radar near
  /// Houston. Picture from 3:29 PM, 6 minutes old. No precipitation at 3:29 PM." Where the picture has no
  /// reading, the words standing in the frame on the map are read.
  ///
  /// - Parameters:
  ///   - shown: `WeatherRadarPlayer.position(in:)`.
  ///   - namesButton: for the announcement of another square: with what the Get button brings.
  static func radarSpoken(
    page: WeatherRadarPage?, shown: UInt32? = nil, isPlaying: Bool = false, namesButton: Bool = false, now: Date,
    calendar: Calendar, locale: Locale
  ) -> String {
    var parts = [radarTitle(page)]
    if let page {
      let header = radarHeader(
        page: page, shown: shown, isPlaying: isPlaying, isSpoken: true, now: now, calendar: calendar, locale: locale)
      parts.append(header.text.replacingOccurrences(of: " · ", with: ", "))
      // Both are about the newest picture, so nothing is said over another one of the loop.
      if shown == nil {
        if let reading = radarReading(page, isFull: true) {
          parts.append(reading.text)
        } else if page.reach == .own || page.reach == .whole, let label = page.emptyLabel {
          parts.append(radarEmptyLabel(label, now: now, calendar: calendar, locale: locale))
        }
      }
      if namesButton { parts.append(radarGetTitle(page.button)) }
    }
    guard parts.count > 1 else { return parts[0] }
    return parts.map { part in part.last.map { ".。?!…".contains($0) } == true ? part : part + "." }
      .joined(separator: " ")
  }

  /// What the Get button says: what a tap brings.
  static func radarGetTitle(_ button: WeatherRadarPage.Button) -> String {
    switch button {
    case .here: L10n.Weather.Weather.Radar.Get.here
    case .newer: L10n.Weather.Weather.Radar.Get.newer
    case .sharper: L10n.Weather.Weather.Radar.Get.sharper
    }
  }

  /// The line under the Get button, in words, and whether it is a caution.
  ///
  /// - Parameters:
  ///   - request: the square's own ask, the one an outcome is about.
  ///   - answer: as in `requestStatus`, for that request.
  ///   - holdsPicture: a picture of the square is on the phone.
  ///   - reading: what the picture says (`radarReading(_:isFull:)`), while nothing else in the panel says it.
  static func radarAskLine(
    _ line: WeatherRadarAskLine, source: String, request: WeatherRequest, answer: WeatherAnswerNote? = nil,
    holdsPicture: Bool, reading: (text: String, isCaution: Bool)? = nil, now: Date, calendar: Calendar, locale: Locale
  ) -> (text: String, isCaution: Bool) {
    typealias Radar = L10n.Weather.Weather.Radar
    switch line {
    case let .own(status):
      let text = requestStatus(
        status, source: source, request: request, answer: answer, holdsPicture: holdsPicture, now: now,
        calendar: calendar, locale: locale)
      return (text ?? "", false)
    case .lastHour: return (Radar.Loop.arriving, false)
    case let .blocked(block): return (requestBlocked(block, source: source), false)
    case let .elsewherePending(name): return (Radar.Elsewhere.pending(name), false)
    case .waiting: return (L10n.Weather.Weather.Request.waiting, false)
    case .tooSoon: return (L10n.Weather.Weather.Request.rateLimited, false)
    case let .elsewhereArrived(name): return (radarElsewhere(isArrived: true, name: name), false)
    case let .elsewhereMissing(name): return (radarElsewhere(isArrived: false, name: name), false)
    case let .quiet(since):
      return (quietCaption(source: source, since: since, now: now, calendar: calendar, locale: locale), true)
    case .smallest: return (Radar.smallest, false)
    case .newest: return (Radar.newest(source), false)
    case .pictureUp: return reading ?? (Radar.moveHint, false)
    case .tapToAsk: return (Radar.Get.tap(source), false)
    }
  }

  /// VoiceOver's name for moving the square one step.
  static func radarMove(_ direction: WeatherRadarLook.Direction) -> String {
    switch direction {
    case .north: L10n.Weather.Weather.Radar.Move.north
    case .south: L10n.Weather.Weather.Radar.Move.south
    case .east: L10n.Weather.Weather.Radar.Move.east
    case .west: L10n.Weather.Weather.Radar.Move.west
    }
  }

  /// What stands in the frame on the map while there is nothing in it to see: that no picture is held, or none of
  /// this part, that the one drawn is empty, or that the radar may not see this far (docs/MESHWX_UI.md §18.2).
  static func radarEmptyLabel(
    _ label: WeatherRadarPage.EmptyLabel, now: Date, calendar: Calendar, locale: Locale
  ) -> String {
    switch label {
    case .noPicture: L10n.Weather.Weather.Radar.noneHere
    case .partMissing: L10n.Weather.Weather.Radar.nonePart
    case let .clear(takenAt):
      L10n.Weather.Weather.Radar.clearAt(
        WeatherFormatting.clockTime(takenAt, now: now, calendar: calendar, locale: locale))
    case .farOut: L10n.Weather.Weather.Radar.farOut
    }
  }

  /// What became of a radar ask for ground the map has left.
  ///
  /// - Parameter name: the town that ground is called by; nil when it has none, or the one in the title.
  static func radarElsewhere(isArrived: Bool, name: String?) -> String {
    guard let name else {
      return isArrived ? L10n.Weather.Weather.Radar.Asked.arrived : L10n.Weather.Weather.Radar.Asked.missing
    }
    return isArrived
      ? L10n.Weather.Weather.Radar.Elsewhere.arrived(name) : L10n.Weather.Weather.Radar.Elsewhere.missing(name)
  }

  /// "Up to 4 packets", or "1 packet" when only one can be missing. The figure is
  /// `WeatherRadarLoop.packetCost`, an estimate.
  static func radarLoopCost(_ packets: Int) -> String {
    packets == 1 ? WeatherAreaMapCopy.packets(1) : L10n.Weather.Weather.Radar.Loop.cost(packets)
  }

  /// What the Radar button over the map says: the time of the picture on the map while there is one and the
  /// radar page is closed, else "Radar". The open page has the time in its header.
  ///
  /// - Parameter shown: `WeatherRadarPlayer.position(in:)`.
  static func radarButton(
    isOn: Bool, isPageOpen: Bool = false, page: WeatherRadarPage?, shown: UInt32? = nil, now: Date,
    calendar: Calendar, locale: Locale
  ) -> (text: String, isTime: Bool, isCaution: Bool) {
    guard isOn, !isPageOpen, let page, let picture = page.picture else {
      return (L10n.Weather.Weather.Radar.title, false, false)
    }
    let stored = page.loop.frames.first { $0.takenMinutes == shown } ?? picture.stored
    return (
      WeatherFormatting.timeOfDay(stored.takenAt, calendar: calendar, locale: locale), true,
      WeatherRadarAge.make(takenMinutes: stored.takenMinutes, now: now).isOld
    )
  }

  /// A color's name in the key: "Light", "Moderate", "Heavy".
  static func radarLevel(_ level: MeshWXRadarLevel) -> String {
    switch level {
    case .heavy: L10n.Weather.Weather.Radar.Level.heavy
    case .moderate: L10n.Weather.Weather.Radar.Level.moderate
    // A dry cell has no color, so the key never names it.
    case .light, .none: L10n.Weather.Weather.Radar.Level.light
    }
  }

  /// "Cut from the Southern Plains mosaic. · Via GOES satellite": which of the Weather Service's
  /// pictures the square came out of, and how the radio got it (§12.1). Nil when neither is known.
  static func radarOrigin(_ picture: WeatherRadarPicture) -> String? {
    let parts = [radarMosaic(picture.stored.radar.product), dataSource(picture.stored.source)].compactMap(\.self)
    return parts.isEmpty ? nil : parts.joined(separator: " · ")
  }

  /// What the picture says about the place, in the sentences of docs/MESHWX_UI.md §18.3.
  ///
  /// "Nearest precipitation" is named only when it is **not** raining on the place: standing in
  /// the rain, the nearest other wet cell is seven kilometres away and means nothing. A separate
  /// heavy core is named either way — that is the one thing on the picture worth walking inside
  /// for — and ``WeatherRadarSummary`` has already dropped it when it is the cell just named or
  /// when the reader is in it.
  static func radarSummary(_ summary: WeatherRadarSummary, placeName: String) -> [String] {
    func reach(_ value: WeatherRadarSummary.Reach, heavy: Bool) -> String {
      let distance = WeatherFormatting.kilometres(value.kilometres)
      return heavy
        ? L10n.Weather.Weather.Radar.nearestHeavy(distance, value.bearing.abbreviation)
        : L10n.Weather.Weather.Radar.nearest(distance, value.bearing.abbreviation)
    }

    // Inside the square, outside the picture. Never "dry": the mosaic did not look here.
    guard let here = summary.here else {
      return [L10n.Weather.Weather.Radar.Here.outside(placeName)]
    }

    var lines: [String] = []
    switch here {
    case .none:
      guard let nearest = summary.nearest else { return [L10n.Weather.Weather.Radar.none] }
      lines.append(L10n.Weather.Weather.Radar.Here.dry(placeName))
      lines.append(reach(nearest, heavy: false))
    case .light:
      lines.append(L10n.Weather.Weather.Radar.Here.light(placeName))
    case .moderate:
      lines.append(L10n.Weather.Weather.Radar.Here.moderate(placeName))
    case .heavy:
      lines.append(L10n.Weather.Weather.Radar.Here.heavy(placeName))
    }
    if let heavy = summary.nearestHeavy { lines.append(reach(heavy, heavy: true)) }
    return lines
  }

  /// Why the radio would not send a tile (docs/MESHWX_UI.md §18.3).
  ///
  /// Radar is the request whose refusal carries most of the information: "no recent picture for
  /// this area" and "this radio has no dish at all" ask the reader to do entirely different
  /// things, and one "not available" for both would leave them tapping for ever.
  ///
  /// - Parameter holdsPicture: a picture of the square asked for is on the phone. Without one, "nothing newer
  ///   than what was just sent" is about a picture that did not arrive.
  static func radarRefusal(_ refusal: WeatherRadarRefusal, source: String, holdsPicture: Bool = true) -> String {
    let start = WeatherFormatting.sentenceStart(source)
    switch refusal {
    case .noPicture: return L10n.Weather.Weather.Radar.Refused.noPicture(start)
    case .unsupported: return L10n.Weather.Weather.Radar.Refused.unsupported(start)
    case .sentRecently:
      return holdsPicture
        ? L10n.Weather.Weather.Radar.Refused.recent(start) : L10n.Weather.Weather.Radar.Refused.missed(start)
    // The place did not resolve: the forecast's sentence, because it is the same fact and this
    // app sends a coordinate, so it means the radio could not place it at all.
    case .unknownPlace: return L10n.Weather.Weather.Request.NotAvailable.unknownPlace(start)
    case let .other(reason): return notAvailable(reason, source: start)
    }
  }

  /// "Cut from the Southern Plains mosaic." — which of the fourteen pictures this square came out
  /// of. Nil for a product index this bundle does not know: a newer radio, not a bad packet, and
  /// losing the mosaic's name must not lose the picture.
  static func radarMosaic(_ product: UInt8, tables: MeshWXTables = .shared) -> String? {
    tables.radarProductName(product).map { L10n.Weather.Weather.Radar.mosaic($0) }
  }
}
