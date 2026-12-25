import Foundation

/// The accessibility identifiers the Weather tool carries for these tests, and the handful of
/// on-screen words that have no identifier behind them.
///
/// A UI test bundle does not link the app, so it cannot read `L10n` or the app's own constants:
/// this file is the mirror of the `.accessibilityIdentifier(…)` calls in
/// `MC1/Views/Tools/Weather/`. Change one and change the other.
enum WeatherID {
  // The weather card in Tools (WeatherToolsCard.swift); a plain "Weather" row without a reading.
  static let toolsCard = "tools.weatherCard"

  // The pager, its title and the switch under it (WeatherToolView.swift).
  static let pager = "weather.pager"
  static let pageDots = "weather.pageDots"
  /// The place's name, which is a menu of the places.
  static let title = "weather.title"
  /// "Add or edit places…", inside that menu.
  static let placesButton = "weather.places.button"

  // Update (WeatherUpdateControl.swift, WeatherPlacePageView.swift)
  static let updateButton = "weather.update.button"
  /// The caption under a station screen's Update button; hidden from accessibility unless it is
  /// carrying a blocking reason.
  static let updateCaption = "weather.update.caption"
  /// The line under a place page's weather while an Update runs and after it, or when nothing can
  /// be asked. What Update *would* ask for is the Update button's value.
  static let pageCaption = "weather.page.caption"

  // Rows on a place page (WeatherPlacePageView.swift, WeatherConditionsSection.swift)
  static let warningBanner = "weather.warningBanner"
  static let honestyLine = "weather.honestyLine"
  static let radioRow = "weather.radioRow"

  /// The way to every text report (WeatherPlacePageView.swift)
  static let reports = "weather.reports"

  // The five text-report rows, on their own screen (WeatherReportsView.swift)
  static let reportDiscussion = "weather.report.discussion"
  static let reportOutlook = "weather.report.outlook"
  static let reportStormReports = "weather.report.stormReports"
  static let reportRainfall = "weather.report.rainfall"
  static let reportSpaceWeather = "weather.report.spaceWeather"

  // Places (WeatherPlacePickerView.swift)
  static let placesSearch = "weather.places.search"
  static let placesDone = "weather.places.done"
  static let placesMyLocationRow = "weather.places.row.myLocation"
  /// A saved place's row, named by the label the place was saved under ("Llano, TX").
  static func placesRow(_ label: String) -> String { "weather.places.row.\(label)" }
  /// A search result's row, named by the same label the pick would save.
  static func placesResult(_ label: String) -> String { "weather.places.result.\(label)" }
  static func placesStation(_ icao: String) -> String { "weather.places.station.\(icao)" }
  static func placesBell(_ placeName: String) -> String { "weather.places.bell.\(placeName)" }

  /// The Now / Map switch (WeatherToolView.swift), and the map and its panel (WeatherMapView.swift,
  /// WeatherMapPanel.swift, WeatherRadarPanel.swift)
  static let section = "weather.section"
  static let alertsLine = "weather.alertsLine"
  static let map = "weather.map"
  static let mapPanel = "weather.map.panel"
  static let mapHandle = "weather.map.handle"
  static let mapBack = "weather.map.back"
  static let mapStates = "weather.map.states"
  static let mapStateSearch = "weather.map.states.search"
  static let mapAlerts = "weather.map.alerts"
  static let mapRadar = "weather.map.radar"
  static let mapRefresh = "weather.map.refresh"
  static let mapBell = "weather.map.bell"
  /// While the map has been moved by hand; on the radar page while the frame is not on the place's own square, or the
  /// map is far out.
  static let mapRecenter = "weather.map.recenter"
  /// The Get button in the panel's header, at every height. It sends; no test taps it.
  static let radarAsk = "weather.radar.ask"
  /// The line under it, which is hidden from accessibility: the button's value says the same.
  static let radarAskLine = "weather.radar.ask.line"
  /// Goes to the square that was asked for, while the map is somewhere else. Sends nothing.
  static let radarAskShow = "weather.radar.ask.show"
  /// "Get the last hour of pictures", the five marks and Play. Only the first sends.
  static let radarLoopAsk = "weather.radar.loop.ask"
  static let radarStrip = "weather.radar.strip"
  static let radarPlay = "weather.radar.loop.play"
  /// Opens and folds the details while one picture is held. Sends nothing.
  static let radarLastHour = "weather.radar.lastHour"
  static let radarWarning = "weather.radar.warning"
  /// The words in the frame over the map, hidden from accessibility: the panel's title says the same.
  static let radarLabel = "weather.radar.label"

  // The radio page and Advanced (WeatherRadioView.swift, WeatherRadioAdvancedView.swift)
  static let radioStatus = "weather.radio.status"
  static let radioAdvanced = "weather.radio.advanced"
  static let radioTraffic = "weather.radio.traffic"
  static let radioAlerts = "weather.radio.alerts"
  static let radioStations = "weather.radio.stations"
  static let radioCached = "weather.radio.cached"
  static let notificationsPromise = "weather.notifications.promise"
}

/// Words that appear on screen with no identifier of their own. English only: these tests run
/// against the owner's phone and the project's own simulator, both in English.
enum WeatherLabel {
  static let toolsTab = "Tools"
  static let weatherTool = "Weather"
  static let done = "Done"
  static let remove = "Remove"
  static let places = "Places"
  static let now = "Now"
  static let map = "Map"
  static let alertNotifications = "Alert notifications"
  static let forecastDiscussion = "Forecast discussion"
  static let myLocation = "My location"
}

/// How long a step is given. A radio is on the other end of some of these, so the numbers are
/// the bot's, not a local view's.
enum WeatherTimeout {
  /// A control that is already on screen.
  static let short: TimeInterval = 5
  /// A screen being pushed, a sheet being presented, a page being built.
  static let screen: TimeInterval = 20
  /// A radio reconnecting after a launch.
  static let radio: TimeInterval = 30
  /// A request on the air: two channel sends 10 s apart, or the DM fallback's three sends 15 s apart; 60 leaves room to settle.
  static let answer: TimeInterval = 60
}

/// Reading the Update caption without the app's string table.
///
/// Mirrors `Weather.strings`: `weather.request.*` and `weather.update.*`. Matching is on the
/// distinctive part of each sentence, so a reworded prefix does not break the test.
enum WeatherCaption {
  /// A request is on the air, or is being held back for one that is.
  static func isPending(_ text: String) -> Bool {
    let t = text.lowercased()
    // "Asking WX-AUS… (up to 30 s)" — and not "Asking WX-AUS for: conditions", which is the
    // plan a tap *would* send.
    return t.contains("up to 30 s")
      || t.contains("asking again")
      || t.contains("waiting for another answer")
      || t.contains("wait a few seconds")
  }

  /// The run is over, one way or another: an answer, a refusal, a silence, or "nothing to ask".
  static func isSettled(_ text: String) -> Bool {
    guard !isPending(text) else { return false }
    let t = text.lowercased()
    let endings = [
      "answered", // "… answered at 8:24 PM", "… answered in the last 5 minutes"
      "didn't answer",
      "no answer",
      "no newer",
      "received",
      "everything is current",
      "couldn't send",
      "no data for that",
      "didn't recognize",
      "is busy",
      "had an error",
      "can't answer",
      "can't do that"
    ]
    return endings.contains { t.contains($0) }
  }
}
