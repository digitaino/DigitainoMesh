import Foundation
import MC1Services
import MeshWX
import SwiftUI

/// The words for ``WeatherRadioStatus``: the last row on Now and the top of the radio's page say the
/// same sentence (docs/MESHWX_UI.md §24).
enum WeatherRadioCopy {
  static func headline(_ status: WeatherRadioStatus, source: String) -> String {
    // Unannounced, a radio is "the weather radio", which here starts the sentence.
    let name = WeatherFormatting.sentenceStart(source)
    return switch status {
    case .blocked: L10n.Weather.Weather.Radio.blocked
    case .offline: L10n.Weather.Weather.About.radioOffline
    case .noRadio: L10n.Weather.Weather.Radio.none
    case .notHeard: WeatherFormatting.sentenceStart(L10n.Weather.Weather.Radio.notHearing(source))
    case .noFeed: L10n.Weather.Weather.Radio.noFeed(name)
    case .mayMiss: L10n.Weather.Weather.Radio.mayMiss
    case .working: L10n.Weather.Weather.Radio.working(name)
    }
  }

  static func detail(
    _ status: WeatherRadioStatus, source: String, now: Date, calendar: Calendar, locale: Locale
  ) -> String {
    func clock(_ date: Date) -> String {
      WeatherFormatting.clockTime(date, now: now, calendar: calendar, locale: locale)
    }
    switch status {
    case let .blocked(banner): return WeatherCopy.banner(banner)
    case .offline: return L10n.Weather.Weather.Radio.offlineDetail
    case .noRadio: return L10n.Weather.Weather.Radio.noneDetail
    case let .notHeard(since?): return L10n.Weather.Weather.Radio.notHearingDetail(WeatherFormatting.ago(since, now: now), clock(since))
    case .notHeard(nil): return L10n.Weather.Weather.Radio.neverHeard
    case .noFeed: return L10n.Weather.Weather.Radio.noFeedDetail
    case let .mayMiss(.listedAlert(identity)):
      return L10n.Weather.Weather.AlertStatus.listedAlert(
        WeatherFormatting.sentenceStart(source), WeatherFormatting.eventName(identity.event, tables: .shared))
    case .mayMiss(.lostAlert): return L10n.Weather.Weather.AlertStatus.lostAlert(source)
    case let .mayMiss(.missedSomething(since?)):
      return L10n.Weather.Weather.AlertStatus.missedMessages(clock(since), source)
        + "\n" + L10n.Weather.Weather.Radio.missedDetail
    case .mayMiss(.missedSomething(nil)): return L10n.Weather.Weather.Radio.missedDetail
    case let .mayMiss(.listOld(asOf)), let .mayMiss(.unfinished(asOf)): return L10n.Weather.Weather.Radio.listOldDetail(clock(asOf))
    case .mayMiss(.noList): return L10n.Weather.Weather.Radio.noListDetail
    case let .working(heardAt, minutes):
      let ago = WeatherFormatting.ago(heardAt, now: now)
      guard let minutes else { return L10n.Weather.Weather.Radio.workingDetail(ago) }
      return L10n.Weather.Weather.Radio.workingQuiet(ago, WeatherFormatting.quietDuration(minutes: minutes))
    }
  }

  /// When it was last heard, beside the two headlines that are about hearing it. Beside "Some alerts may
  /// be missing" a time would read as when they went missing.
  static func rowTime(_ row: WeatherRadioRow) -> Date? {
    switch row.status {
    case .working, .notHeard: row.heardAt
    case .blocked, .offline, .noRadio, .noFeed, .mayMiss: nil
    }
  }

  static func symbol(_ status: WeatherRadioStatus) -> String {
    switch status {
    case .working: "checkmark.circle.fill"
    // Nothing is wrong yet: none has come into range.
    case .noRadio: "antenna.radiowaves.left.and.right"
    case .offline: "antenna.radiowaves.left.and.right.slash"
    case .blocked, .notHeard, .noFeed, .mayMiss: "exclamationmark.triangle.fill"
    }
  }

  static func tint(_ status: WeatherRadioStatus) -> Color {
    switch status {
    case .working: .green
    case .noRadio: .secondary
    case .blocked, .offline, .notHeard, .noFeed, .mayMiss: .weatherCaution
    }
  }

  /// Under the map of its area: whether the page's place is in it. `isHere` is My location, where the
  /// reader is the place.
  static func coverage(_ verdict: WeatherCoverageVerdict, town: String, isHere: Bool) -> String {
    switch verdict {
    case .inside: isHere ? L10n.Weather.Weather.Radio.insideYou : WeatherFormatting.sentenceStart(L10n.Weather.Weather.Radio.inside(town))
    case .outside: WeatherFormatting.sentenceStart(L10n.Weather.Weather.Radio.outside(town))
    case .unknown: L10n.Weather.Weather.Radio.unsure(town)
    }
  }
}
