import MC1Services
import MeshWX
import SwiftUI

/// One alert in full (docs/MESHWX_UI.md §12): the ground it covers, whether that includes the
/// place, when it ends, who issued it, its narrative on request, its tags and areas.
///
/// Read from the page's build by identity rather than held as a value, so an update or a cancel
/// that arrives while the screen is open shows here.
struct WeatherAlertDetailView: View {
  @Environment(\.appTheme) private var theme

  /// The page this alert was opened from. "Covers Austin" and the map's framing are that
  /// place's — including for an alert a notification opened, which named the place it watched.
  let screen: WeatherPageScreen
  let identity: MeshWXWarningIdentity

  private var model: WeatherToolModel { screen.model }

  @State private var drawing = WeatherMapDrawing()
  @State private var isWide = false

  /// Side by side only when the column itself is wide: an iPad split column can be narrow while
  /// the size class says regular.
  nonisolated static let sideBySideWidth: CGFloat = 700

  private struct DrawingKey: Hashable {
    var map: WeatherMapKey
    var framesPlace: Bool
  }

  private var item: WeatherAlertItem? {
    screen.snapshot.alerts.first { $0.identity == identity }
  }

  private var eventName: String {
    WeatherFormatting.eventName(identity.event, tables: .shared)
  }

  private var identityString: String? {
    WeatherAlertRequests.identityString(identity, tables: .shared)
  }

  var body: some View {
    Group {
      if let item {
        if isWide {
          HStack(spacing: 0) {
            WeatherAlertMapView(drawing: drawing, isInteractive: true)
            Divider()
            details(item)
              .frame(maxWidth: 440)
          }
        } else {
          VStack(spacing: 0) {
            WeatherAlertMapView(drawing: drawing, isInteractive: true)
              .containerRelativeFrame(.vertical) { height, _ in height * 0.4 }
            details(item)
          }
        }
      } else {
        ContentUnavailableView(L10n.Weather.Weather.AlertDetail.gone, systemImage: "tray")
      }
    }
    .onGeometryChange(for: Bool.self) { proxy in
      proxy.size.width >= Self.sideBySideWidth
    } action: { wide in
      isWide = wide
    }
    .navigationTitle(eventName)
    .navigationBarTitleDisplayMode(.inline)
    // Over the screen, not an inset: the map's height is a share of the space it is given.
    .weatherPendingOverlay(model: model, requestsOnScreen: Set([identityString.map { WeatherRequest.warningText(identity: $0) }].compactMap { $0 }))
    .weatherAskBar(screen: screen, ask: item == nil ? nil : identityString.map {
      WeatherBarAsk(title: L10n.Weather.Weather.Request.askFullText, request: .warningText(identity: $0))
    })
    .weatherToolChrome()
    .task(id: drawingKey) {
      guard let key = drawingKey else { return }
      // The outlines are a large parse on a cold cache; never on the main actor.
      drawing = await Task.detached(priority: .userInitiated) {
        WeatherMapDrawing.make(
          warnings: key.map.warnings, place: key.map.place, framesPlace: key.framesPlace, loadOutlines: true,
          tables: .shared, geometry: .shared)
      }.value
    }
  }

  private var drawingKey: DrawingKey? {
    guard let item else { return nil }
    let framesPlace = switch item.placement {
    case .here, .near: true
    case .checking, .unplaced, .elsewhere: false
    }
    return DrawingKey(
      map: WeatherMapKey(warnings: [item.warning], place: screen.place, isGeometryLoaded: screen.context.isGeometryLoaded),
      framesPlace: framesPlace)
  }

  private func details(_ item: WeatherAlertItem) -> some View {
    List {
      WeatherAlertDetailSections(screen: screen, item: item)
    }
    .listStyle(.insetGrouped)
    .weatherReadableWidth()
    .themedCanvas(theme)
  }
}

/// What there is to say about one alert, as rows: under its map on a screen of its own, and in the
/// panel over the tool's map (docs/MESHWX_UI.md §23), whose title is already the alert's name.
struct WeatherAlertDetailSections: View {
  @Environment(\.appTheme) private var theme
  @ScaledMetric(relativeTo: .largeTitle) private var countdownSize: CGFloat = 36

  let screen: WeatherPageScreen
  let item: WeatherAlertItem
  var isInPanel = false

  private var eventName: String {
    WeatherFormatting.eventName(item.identity.event, tables: .shared)
  }

  private var identityString: String? {
    WeatherAlertRequests.identityString(item.identity, tables: .shared)
  }

  var body: some View {
    let tables = MeshWXTables.shared
    let tags = WeatherFormatting.tagTexts(for: item.warning)
    let areas = WeatherFormatting.uniqueAreas(tables.namedAreas(for: item.warning))

    Group {
      Section {
        headline(item)
      }
      .themedRowBackground(theme)

      if let identityString {
        Section {
          WeatherCardLabel(title: L10n.Weather.Weather.AlertDetail.fullText)
            .weatherAskResult()
          // The tap is the bar's (docs/MESHWX_UI.md §3.1 U-51); what it is doing is said here,
          // over the text it brings.
          if isInPanel {
            WeatherAskButton(
              screen: screen, title: L10n.Weather.Weather.Request.askFullText,
              request: .warningText(identity: identityString), showsFootnotes: true
            )
          } else {
            WeatherAskStatusRow(screen: screen, request: .warningText(identity: identityString))
          }
          if let narrative = narrative(identityString) {
            Text(WeatherReportText.body(narrative.assembly))
              .font(.system(.footnote, design: .monospaced))
              .textSelection(.enabled)
          }
        }
        .themedRowBackground(theme)
      }

      if !tags.isEmpty {
        Section {
          WeatherCardLabel(title: L10n.Weather.Weather.AlertDetail.details)
          ForEach(tags, id: \.self) { tag in
            Text(tag)
          }
        }
        .themedRowBackground(theme)
      }

      if !areas.isEmpty {
        Section {
          WeatherCardLabel(title: L10n.Weather.Weather.AlertDetail.areas, systemImage: "map")
          ForEach(areas, id: \.ugc) { area in
            LabeledContent(WeatherFormatting.areaName(area)) {
              Text(area.isCounty ? L10n.Weather.Weather.AlertDetail.county : L10n.Weather.Weather.AlertDetail.zone)
            }
          }
        }
        .themedRowBackground(theme)
      }
    }
  }

  /// "40 min left", while the clock is the news.
  static func countdown(_ item: WeatherAlertItem, now: Date) -> String? {
    if let beginsAt = item.beginsAt, beginsAt > now { return nil }
    let minutes = Int(ceil(item.expiresAt.timeIntervalSince(now) / 60))
    guard item.kind == .active, minutes > 0, minutes <= WeatherFormatting.alertCountdownMinutes else { return nil }
    return L10n.Weather.Weather.Alerts.left(WeatherFormatting.timeLeft(minutes: minutes))
  }

  private func headline(_ item: WeatherAlertItem) -> some View {
    let tables = MeshWXTables.shared
    let tint = WeatherFormatting.color(for: WeatherFormatting.tint(for: item.warning.event, tables: tables))
    return VStack(alignment: .leading, spacing: 6) {
      if isInPanel {
        if let left = Self.countdown(item, now: screen.now) {
          Text(left)
            .font(.system(size: countdownSize, weight: .bold).width(.expanded))
            .minimumScaleFactor(0.6)
        }
      } else {
        HStack(spacing: 10) {
          Image(systemName: WeatherFormatting.symbol(for: item.warning.event, tables: tables))
            .font(.title2)
            .foregroundStyle(tint)
            .accessibilityHidden(true)
          Text(eventName)
            .font(.title3.weight(.semibold))
        }
      }
      if let placeName = screen.placeName {
        Text(WeatherCopy.coversLine(item.placement, placeName: placeName))
          .font(.subheadline.weight(.medium))
      }
      switch item.kind {
      case .active:
        Text(WeatherFormatting.alertWindow(
          beginsAt: item.beginsAt, expiresAt: item.expiresAt, now: screen.now, calendar: .autoupdatingCurrent,
          locale: .autoupdatingCurrent, countdown: !isInPanel))
        .font(.subheadline)
      case .upgradedAwaitingReplacement, .expiredRecently, .ended:
        if let qualifier = WeatherCopy.alertQualifier(
          item, placeName: nil, now: screen.now, botName: { [model = screen.model] in model.botLabel($0) }) {
          Text(qualifier)
            .font(.subheadline)
            .foregroundStyle(Color.weatherCaution)
        }
      }
      // Since revision 5 the wire carries when NWS issued the warning, and that is the time worth
      // showing: a radio out of range for three hours still says *issued 1:29 PM*. Receipt is the
      // fallback, for a bot older than revision 5 and for an issue time the wire had to saturate,
      // which is a ceiling rather than a time (spec §3).
      Text(timeLine(item))
        .font(.footnote)
        .foregroundStyle(.secondary)
      if let office = tables.officeCode(item.warning.office) {
        Text(L10n.Weather.Weather.AlertDetail.issuedBy(WeatherReferenceNames.officeName(office)))
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
      // Which weather radios hold it, each with its four hex digits (phase 2): "from WX-AUS 1D04".
      // The copy shown first; a name alone is self-asserted.
      if let from = fromLine(item) {
        Text(from)
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
      // How the radio came by this warning (spec §2.2, revision 7): the last of the quiet lines,
      // under who issued it, and absent entirely when the radio did not say.
      if let source = WeatherCopy.dataSource(screen.context.warningSource[item.identity] ?? .unstated) {
        Text(source)
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
    }
    .padding(.vertical, 2)
    .accessibilityElement(children: .combine)
  }

  /// "issued 1:29 PM" when the wire carried the issue time, "received 1:28 AM" when it did not.
  /// The two are different claims: one is when the Weather Service said it, the other is when
  /// this radio happened to be in range — and only the first is the warning's own age.
  /// "from WX-AUS 1D04, WX-SAT 2B11": the shown copy's bot first, then every other bot holding one.
  private func fromLine(_ item: WeatherAlertItem) -> String? {
    let shown = item.botID.map { [$0] } ?? []
    let botIDs = shown + item.botIDs.filter { $0 != item.botID }
    guard !botIDs.isEmpty else { return nil }
    return L10n.Weather.Weather.AlertDetail.from(botIDs.map { screen.model.botLabel($0) }.joined(separator: ", "))
  }

  private func timeLine(_ item: WeatherAlertItem) -> String {
    func time(_ date: Date) -> String {
      WeatherFormatting.clockTime(date, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
    }
    // A saturated field is a ceiling, not a time (spec §3): the receipt time is the honest one.
    if let issuedAt = screen.context.warningIssuedAt[item.identity], !item.warning.isIssueTimeSaturated {
      return L10n.Weather.Weather.AlertDetail.issued(time(issuedAt))
    }
    return L10n.Weather.Weather.AlertDetail.received(time(item.receivedAt))
  }

  /// The narrative, only when it answered this phone's request for this identity: a text reply
  /// names its subject and nothing else.
  private func narrative(_ identityString: String) -> WeatherTextItem? {
    screen.snapshot.texts.first { $0.assembly.request == .warningText(identity: identityString) }
  }
}
