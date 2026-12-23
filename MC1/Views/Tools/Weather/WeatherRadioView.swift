import CoreLocation
import MC1Services
import MeshWX
import SwiftUI

/// The weather radio's own page, in plain words (docs/MESHWX_UI.md §24), pushed from the last row on
/// Now: is it working, what comes by itself and how old each thing is, what only comes when somebody
/// asks, and where it reaches. Everything technical is one row down, under Advanced.
struct WeatherRadioView: View {
  @Environment(\.appTheme) private var theme
  @Environment(\.dismiss) private var dismiss

  /// The page this was opened from: the ages, the coverage verdict and the radio are that place's.
  let screen: WeatherPageScreen

  private var model: WeatherToolModel { screen.model }
  private var status: WeatherRadioStatus { screen.context.radioRow.status }

  /// Which one to listen to is the first question while the one in use is no good, and a footnote while
  /// it works.
  private var radiosLead: Bool {
    switch status {
    case .notHeard, .noFeed, .blocked(.botConflict): true
    default: false
    }
  }

  var body: some View {
    List {
      headline
      if case .notHeard = status { checksSection }
      if radiosLead { WeatherRadioPicker(screen: screen) }
      byItselfSection
      onAskSection
      WeatherRadioCoverageSection(screen: screen)
      if !radiosLead { WeatherRadioPicker(screen: screen) }
      Section {
        NavigationLink {
          WeatherRadioAdvancedView(screen: screen)
        } label: {
          Label(L10n.Weather.Weather.Radio.advanced, systemImage: "gearshape")
        }
        .accessibilityIdentifier("weather.radio.advanced")
      }
      .themedRowBackground(theme)
    }
    .listStyle(.insetGrouped)
    .listSectionSpacing(.compact)
    .contentMargins(.top, 8, for: .scrollContent)
    .weatherReadableWidth()
    .themedCanvas(theme)
    .navigationTitle(L10n.Weather.Weather.Radio.title)
    .navigationBarTitleDisplayMode(.inline)
    .weatherToolChrome()
  }

  // MARK: - Is it working

  private var headline: some View {
    Section {
      HStack(alignment: .top, spacing: 14) {
        Image(systemName: WeatherRadioCopy.symbol(status))
          .font(.largeTitle)
          .foregroundStyle(WeatherRadioCopy.tint(status))
          .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 10) {
          VStack(alignment: .leading, spacing: 4) {
            Text(WeatherRadioCopy.headline(status, source: screen.sourceName))
              .font(.title2.bold())
              .accessibilityAddTraits(.isHeader)
            Text(WeatherRadioCopy.detail(
              status, source: screen.sourceName, now: screen.now, calendar: .autoupdatingCurrent,
              locale: .autoupdatingCurrent
            ))
            .foregroundStyle(.secondary)
          }
          .fixedSize(horizontal: false, vertical: true)
          .accessibilityElement(children: .combine)
          .accessibilityIdentifier("weather.radio.status")
          if case .mayMiss = status {
            let request = screen.alertsRequest(for: screen.snapshot.alertStatus)
            WeatherAskButton(
              screen: screen, title: WeatherCopy.askAlertsTitle(for: request, tables: .shared), request: request
            )
          }
        }
      }
      .listRowBackground(Color.clear)
      .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
    }
  }

  private var checksSection: some View {
    Section {
      Label(L10n.Weather.Weather.Radio.checkConnected, systemImage: "checkmark.circle")
      Label(L10n.Weather.Weather.Radio.checkSignal, systemImage: "location")
      Label {
        VStack(alignment: .leading, spacing: 2) {
          Text(L10n.Weather.Weather.Radio.checkOff(WeatherFormatting.sentenceStart(screen.sourceName)))
          Text(screen.context.botRows.count >= 2
            ? L10n.Weather.Weather.Radio.checkOther : L10n.Weather.Weather.Radio.checkWait)
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
      } icon: {
        Image(systemName: "antenna.radiowaves.left.and.right")
      }
    } header: {
      WeatherRadioHeader(L10n.Weather.Weather.Radio.check)
    }
    .themedRowBackground(theme)
  }

  // MARK: - What comes, and how old it is

  private var byItselfSection: some View {
    let readings = screen.snapshot.readings
    let newest = readings.filter(\.isInFootprint).map(\.stored.observedAt).max()
      ?? readings.map(\.stored.observedAt).max()
    let active = screen.snapshot.alerts.filter { !$0.isEnded }.count
    return Section {
      Button {
        model.openMap()
        dismiss()
      } label: {
        HStack(spacing: 10) {
          // Alerts, not warnings: the count has advisories in it.
          row(
            L10n.Weather.Weather.TitleMenu.alerts, detail: L10n.Weather.Weather.Radio.asTheyHappen,
            symbol: "exclamationmark.triangle",
            value: active == 0 ? L10n.Weather.Weather.Radio.noneReceived : L10n.Weather.Weather.Radio.active(active)
          )
          Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
        }
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityIdentifier("weather.radio.alerts")
      row(
        L10n.Weather.Weather.Radio.list, detail: L10n.Weather.Weather.Radio.everyThreeHours, symbol: "list.bullet",
        date: screen.context.radioRow.listBuiltAt, oldAfter: WeatherAlertStatus.listFreshFor
      )
      let stations = row(
        L10n.Weather.Weather.Stations.title, detail: L10n.Weather.Weather.Radio.everyHour(readings.count),
        symbol: "thermometer.medium", date: newest, oldAfter: WeatherUpdatePlan.readingFreshFor
      )
      if readings.isEmpty {
        stations
      } else {
        NavigationLink {
          WeatherStationsView(screen: screen)
        } label: {
          stations
        }
        .accessibilityIdentifier("weather.radio.stations")
      }
    } header: {
      WeatherRadioHeader(L10n.Weather.Weather.Radio.byItself)
    }
    .themedRowBackground(theme)
  }

  private var onAskSection: some View {
    Section {
      if case let .forecast(summary) = screen.snapshot.forecast {
        row(L10n.Weather.Weather.Radio.forecast, value: clock(summary.stored.issuedAt), isOld: summary.isStale)
      } else {
        row(L10n.Weather.Weather.Radio.forecast, value: L10n.Weather.Weather.Radio.notYet)
      }
      let points = screen.keyPoints
      row(
        L10n.Weather.Weather.KeyPoints.title,
        value: points.map { clock($0.writtenAt) } ?? L10n.Weather.Weather.Radio.notYet,
        isOld: points?.isOlder(now: screen.now) ?? false
      )
      if case let .held(picture) = screen.snapshot.radar {
        row(L10n.Weather.Weather.Radar.title, value: clock(picture.stored.takenAt), isOld: picture.age.isOld)
      } else {
        row(L10n.Weather.Weather.Radar.title, value: L10n.Weather.Weather.Radio.notYet)
      }
      let map = screen.mapList
      row(
        L10n.Weather.Weather.AreaMap.title, value: map.mapBuiltAt.map(clock) ?? L10n.Weather.Weather.Radio.notYet,
        isOld: map.isMapOld(now: screen.now)
      )
    } header: {
      WeatherRadioHeader(L10n.Weather.Weather.Radio.onAsk)
    } footer: {
      Text(L10n.Weather.Weather.Radio.onAskNote)
    }
    .themedRowBackground(theme)
  }

  private func clock(_ date: Date) -> String {
    WeatherFormatting.clockTime(date, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }

  private func row(
    _ title: String, detail: String, symbol: String, date: Date?, oldAfter: TimeInterval
  ) -> some View {
    row(
      title, detail: detail, symbol: symbol, value: date.map(clock) ?? L10n.Weather.Weather.Radio.notYet,
      isOld: date.map { screen.now.timeIntervalSince($0) > oldAfter } ?? false
    )
  }

  private func row(
    _ title: String, detail: String? = nil, symbol: String? = nil, value: String, isOld: Bool = false
  ) -> some View {
    WeatherValueRow(alignment: .firstTextBaseline, spacing: 8) {
      if let symbol {
        Label { rowTitle(title, detail: detail) } icon: { Image(systemName: symbol) }
      } else {
        rowTitle(title, detail: detail)
      }
    } trailing: {
      Text(value)
        .monospacedDigit()
        .foregroundStyle(isOld ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
    }
    .accessibilityElement(children: .combine)
  }

  private func rowTitle(_ title: String, detail: String?) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(title)
      if let detail {
        Text(detail)
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
    }
  }
}

/// A section's name in the page's own voice, not the list's small capitals.
struct WeatherRadioHeader: View {
  let title: String

  init(_ title: String) { self.title = title }

  var body: some View {
    Text(title)
      .font(.headline)
      // The color, not the style: a header's own primary is gray.
      .foregroundStyle(Color.primary)
      .textCase(nil)
  }
}

// MARK: - Which radio

/// The weather radios to choose from: nothing at all with one, because then there is nothing to choose.
///
/// Inline rows with checkmarks, not a menu: picking reshapes the page around it.
private struct WeatherRadioPicker: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen

  private var model: WeatherToolModel { screen.model }

  var body: some View {
    let rows = screen.context.botRows
    if rows.count >= 2 {
      let isAutomatic = model.preferredBotID == nil
      let using = screen.snapshot.source.map { L10n.Weather.Weather.About.automaticDetail(name($0.botID, in: rows)) }
      Section {
        choice(
          L10n.Weather.Weather.About.automatic,
          // Which one it is using, while it is the one choosing; else what it would do.
          detail: isAutomatic ? using : L10n.Weather.Weather.Radio.nearbyNote, isOn: isAutomatic
        ) {
          model.selectBot(nil)
        }
        ForEach(rows) { row in
          choice(title(row), detail: detail(row), isOn: isPicked(row)) {
            model.selectBot(row.botID, publicKey: row.bot?.isAnnounced == true ? row.bot?.publicKey : nil)
          }
        }
      } header: {
        WeatherRadioHeader(L10n.Weather.Weather.Radio.nearby)
      } footer: {
        // With two radios under one name or id, why neither is used.
        let conflicts = conflicts(rows)
        if !conflicts.isEmpty {
          Text(conflicts.map(L10n.Weather.Weather.About.conflictFooter).joined(separator: " "))
        }
      }
      .themedRowBackground(theme)
    }
  }

  private func choice(_ title: String, detail: String?, isOn: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      HStack(spacing: 12) {
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
          if let detail, !detail.isEmpty {
            Text(detail)
              .font(.footnote)
              .foregroundStyle(.secondary)
          }
        }
        Spacer(minLength: 8)
        if isOn {
          Image(systemName: "checkmark")
            .fontWeight(.semibold)
            .foregroundStyle(.tint)
            .accessibilityHidden(true)
        }
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
  }

  /// Its name, and its id too when two rows would otherwise read the same.
  private func title(_ row: WeatherBotRow) -> String {
    let rows = screen.context.botRows
    let name = WeatherFormatting.sentenceStart(WeatherFormatting.botName(botID: row.botID, bot: row.bot))
    let isShared = row.conflict != nil || rows.count { $0.bot?.name == row.bot?.name } > 1
    return isShared ? WeatherFormatting.botLabel(botID: row.botID, bot: row.bot) : name
  }

  private func name(_ botID: UInt16, in rows: [WeatherBotRow]) -> String {
    rows.first { $0.botID == botID }.map(title) ?? model.botName(botID)
  }

  private func detail(_ row: WeatherBotRow) -> String {
    // "Heard" is live traffic only; one known only from a drained backlog was not heard.
    var parts = [row.lastLiveHeardAt.map {
      L10n.Weather.Weather.About.heard(WeatherFormatting.ago($0, now: screen.now))
    } ?? L10n.Weather.Weather.About.notHeard]
    if row.feed == .neverReceived { parts.append(L10n.Weather.Weather.About.feedNone) }
    if let place = screen.place {
      let town = WeatherRadioCoverageSection.town(place)
      switch screen.snapshot.coverage.verdict(of: row.botID, for: place) {
      case .inside: parts.append(L10n.Weather.Weather.Radio.covers(town))
      case .outside: parts.append(L10n.Weather.Weather.Radio.coversNot(town))
      case .unknown: break
      }
    }
    if let conflict = row.conflict { parts.append(L10n.Weather.Weather.About.conflict(conflict.label)) }
    return WeatherFormatting.sentenceStart(parts.joined(separator: " · "))
  }

  /// The row the user's pick chose: its id, and its key when the pick named one.
  private func isPicked(_ row: WeatherBotRow) -> Bool {
    guard model.preferredBotID == row.botID else { return false }
    guard let key = model.botPick?.publicKey, let rowKey = row.bot?.publicKey else { return true }
    return key == rowKey
  }

  private func conflicts(_ rows: [WeatherBotRow]) -> [String] {
    var seen = Set<String>()
    return rows.compactMap(\.conflict?.label).filter { seen.insert($0).inserted }
  }
}

// MARK: - Where it reaches

/// The radio's own statement of its area, drawn (spec §10), and whether the page's place is in it. Not a
/// guess from its stations: those describe the weather, not the coverage.
private struct WeatherRadioCoverageSection: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen

  @State private var drawing = WeatherMapDrawing()
  @State private var centreName: String?

  private static let mapHeight: CGFloat = 150

  static func town(_ place: WeatherPlace) -> String {
    String(WeatherFormatting.placeName(place.label).prefix { $0 != "," })
  }

  var body: some View {
    if let botID = screen.snapshot.source?.botID {
      let coverage = screen.snapshot.coverage.stated[botID]?.coverage
      Section {
        if let coverage {
          stated(coverage, botID: botID)
        } else {
          // Nothing said is not "covers nothing": until it says, the app cannot tell a place outside from
          // one it has not been told about (§6).
          Text(L10n.Weather.Weather.Covers.none(WeatherFormatting.sentenceStart(screen.sourceName)))
          WeatherAskButton(
            screen: screen, title: L10n.Weather.Weather.Request.askCoverage, request: .coverage, showsPublicNote: false
          )
        }
      } header: {
        WeatherRadioHeader(L10n.Weather.Weather.Covers.header)
      }
      .themedRowBackground(theme)
      .task(id: WeatherCoverageCircle(coverage)) { await draw(WeatherCoverageCircle(coverage)) }
    }
  }

  @ViewBuilder
  private func stated(_ coverage: MeshWXCoverage, botID: UInt16) -> some View {
    if WeatherCoverageCircle(coverage) != nil {
      WeatherAlertMapView(drawing: drawing, isInteractive: false)
        .frame(height: Self.mapHeight)
        .listRowInsets(EdgeInsets())
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityLabel(L10n.Weather.Weather.Radio.areaMap)
        .accessibilityAddTraits(.isImage)
    }
    VStack(alignment: .leading, spacing: 2) {
      Text(area(coverage))
      if let place = screen.place {
        let verdict = screen.snapshot.coverage.verdict(of: botID, for: place)
        Text(WeatherRadioCopy.coverage(
          verdict, town: Self.town(place), isHere: screen.pageID == WeatherPage.myLocationID
        ))
        .font(.footnote)
        .foregroundStyle(verdict == .outside ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
      }
    }
    .fixedSize(horizontal: false, vertical: true)
    .accessibilityElement(children: .combine)
  }

  private func area(_ coverage: MeshWXCoverage) -> String {
    if let circle = WeatherCoverageCircle(coverage) {
      return L10n.Weather.Weather.Radio.area(
        WeatherFormatting.kilometres(circle.kilometres), centreName ?? circle.coordinates
      )
    }
    if coverage.hasNoAreaFilter { return L10n.Weather.Weather.Covers.everywhere }
    return WeatherRadioAdvancedView.offices(coverage) ?? L10n.Weather.Weather.Covers.header
  }

  private func draw(_ circle: WeatherCoverageCircle?) async {
    guard let circle else { return }
    drawing = circle.drawing
    // Thirty-five thousand place names: never on the main actor.
    centreName = await Task.detached(priority: .userInitiated) {
      WeatherNames.placeLabel(near: circle.centre, tables: .shared).map { String($0.prefix { $0 != "," }) }
    }.value
  }
}

/// The circle a coverage statement gives, and its drawing.
struct WeatherCoverageCircle: Hashable {
  var centre: MeshWXCoordinate
  var kilometres: Double

  init?(_ coverage: MeshWXCoverage?) {
    guard let coverage, let centre = coverage.centre, coverage.radiusKilometres > 0 else { return nil }
    self.centre = centre
    kilometres = Double(coverage.radiusKilometres)
  }

  init(centre: MeshWXCoordinate, kilometres: Double) {
    self.centre = centre
    self.kilometres = kilometres
  }

  var coordinates: String {
    let style = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(3))
    return "\(centre.latitude.formatted(style)), \(centre.longitude.formatted(style))"
  }

  /// Seventy-two points around it, round on the map as it is on the ground.
  var ring: [CLLocationCoordinate2D] {
    let kilometresPerDegree = 111.2
    let latitudeRadius = kilometres / kilometresPerDegree
    let longitudeRadius = latitudeRadius / max(cos(centre.latitude * .pi / 180), 0.1)
    return stride(from: 0.0, to: 360, by: 5).map { degrees in
      let angle = degrees * .pi / 180
      return CLLocationCoordinate2D(
        latitude: min(max(centre.latitude + latitudeRadius * cos(angle), -89), 89),
        longitude: centre.longitude + longitudeRadius * sin(angle)
      )
    }
  }

  var drawing: WeatherMapDrawing {
    let ring = ring
    return WeatherMapDrawing(
      overlays: [
        MapOverlay(
          id: "weather-coverage-fill",
          features: [MapOverlay.Feature(id: "fill", geometry: .polygon(ring), weight: 1)],
          paint: .weightedFill(MapOverlay.WeightedFill(color: .systemBlue, opacity: 0.16...0.16))
        ),
        MapOverlay(
          id: "weather-coverage-line",
          features: [MapOverlay.Feature(id: "line", geometry: .polyline(MapOverlay.closedRing(ring)), weight: 1)],
          paint: .weightedLine(MapOverlay.WeightedLine(color: .systemBlue, width: 2...2, opacity: 0.9...0.9))
        )
      ],
      bounds: WeatherMapDrawing.bounds(ring, padding: 0.1)
    )
  }
}
