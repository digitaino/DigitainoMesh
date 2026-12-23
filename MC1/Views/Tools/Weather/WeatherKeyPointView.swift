import CoreLocation
import MC1Services
import MeshWX
import SwiftUI

/// One of the forecaster's key points, opened (docs/MESHWX_UI.md §22): the days it names as dates, the
/// area its office covers, the active alerts about the same weather, and what else the discussion says.
///
/// Everything is read off what this phone holds and says where it stops: a key point is a sentence
/// about a region, and only an alert carries exact counties and an exact end.
struct WeatherKeyPointView: View {
  @Environment(\.appTheme) private var theme
  @Environment(\.verticalSizeClass) private var verticalSizeClass

  let screen: WeatherPageScreen
  /// The points as they were when this was opened: a newer discussion must not put another point
  /// under the reader's thumb.
  let points: WeatherKeyPoints
  let index: Int
  let office: String

  @State private var map = WeatherKeyPointMap()

  private var offset: Int {
    points.clockOffset ?? TimeZone.autoupdatingCurrent.secondsFromGMT(for: points.writtenAt)
  }

  var body: some View {
    let detail = WeatherKeyPointDetail.make(points: points, index: index, fallbackOffset: offset)
    let items = WeatherKeyPointDetail.alerts(
      screen.snapshot.alerts, hazards: detail?.hazards ?? [], office: office, tables: .shared
    )
    List {
      if let detail {
        Section {
          VStack(alignment: .leading, spacing: 8) {
            Text(detail.point)
              .font(.title3.weight(.semibold))
              .textSelection(.enabled)
            Text(WeatherCopy.keyPointsSource(points, office: office, now: screen.now))
              .font(.footnote)
              .foregroundStyle(.secondary)
          }
          .fixedSize(horizontal: false, vertical: true)
          .padding(.vertical, 4)
        }
        .themedRowBackground(theme)
        when(detail)
        whereSection
        alerts(items)
        more(detail)
      }
    }
    .listStyle(.insetGrouped)
    .weatherReadableWidth()
    .themedCanvas(theme)
    .weatherScreenTitle(L10n.Weather.Weather.KeyPoint.title)
    .weatherToolChrome()
    // Again when an alert about this arrives or ends while the screen is open.
    .task(id: items.map(\.warning)) {
      guard let detail else { return }
      map = await WeatherKeyPointMap.make(
        point: detail.point, office: office, place: screen.place, alerts: items.map(\.warning)
      )
    }
  }

  private func when(_ detail: WeatherKeyPointDetail) -> some View {
    Section {
      WeatherCardHeading(title: L10n.Weather.Weather.KeyPoint.when)
      ForEach(detail.days) { day in
        let isPast = day.isPast(now: screen.now)
        VStack(alignment: .leading, spacing: 2) {
          Text(WeatherCopy.keyPointDay(day, offset: offset, now: screen.now, locale: .autoupdatingCurrent))
            .foregroundStyle(isPast ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.primary))
          Text(verbatim: "“\(day.quote)”")
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
      }
      if detail.days.isEmpty {
        Text(L10n.Weather.Weather.KeyPoint.noDay)
          .foregroundStyle(.secondary)
      }
    }
    .themedRowBackground(theme)
    .accessibilityIdentifier("weather.keyPoint.when")
  }

  private var whereSection: some View {
    Section {
      WeatherCardHeading(title: L10n.Weather.Weather.KeyPoint.where)
      VStack(alignment: .leading, spacing: 10) {
        WeatherAlertMapView(drawing: map.drawing, isInteractive: false)
          .aspectRatio(4 / 3, contentMode: .fit)
          .frame(maxWidth: verticalSizeClass == .compact ? 260 : .infinity, minHeight: 180)
          .clipShape(.rect(cornerRadius: 10))
          .frame(maxWidth: .infinity)
          .allowsHitTesting(false)
          .accessibilityHidden(true)
        if map.hasAlerts {
          Text(L10n.Weather.Weather.KeyPoint.alertArea)
        }
        if !map.named.isEmpty {
          Text(L10n.Weather.Weather.KeyPoint.named(map.named.formatted(.list(type: .and))))
        }
        Text(L10n.Weather.Weather.KeyPoint.area(WeatherReferenceNames.officeName(office)))
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      .fixedSize(horizontal: false, vertical: true)
      .padding(.bottom, 4)
    }
    .themedRowBackground(theme)
  }

  private func alerts(_ items: [WeatherAlertItem]) -> some View {
    Section {
      WeatherCardHeading(title: L10n.Weather.Weather.KeyPoint.alerts)
      ForEach(items) { item in
        NavigationLink {
          WeatherAlertDetailView(screen: screen, identity: item.identity)
        } label: {
          WeatherAlertRow(
            item: item, placeName: screen.placeName, now: screen.now, endedBy: screen.endedByLabel(item),
            location: item.placement == .here
              ? nil : WeatherCopy.alertLocation(item.warning, place: screen.place, tables: .shared)
          )
          .equatable()
        }
      }
      if items.isEmpty {
        Text(L10n.Weather.Weather.KeyPoint.noAlerts)
          .foregroundStyle(.secondary)
      }
    }
    .themedRowBackground(theme)
  }

  private func more(_ detail: WeatherKeyPointDetail) -> some View {
    Section {
      WeatherCardHeading(title: L10n.Weather.Weather.KeyPoint.more)
      ForEach(Array(detail.passages.enumerated()), id: \.offset) { _, passage in
        VStack(alignment: .leading, spacing: 4) {
          if let heading = passage.heading {
            Text([WeatherReportBody.title(heading), passage.period].compactMap(\.self).joined(separator: " · "))
              .font(.footnote)
              .foregroundStyle(.secondary)
          }
          Text(passage.text)
            .textSelection(.enabled)
        }
        .fixedSize(horizontal: false, vertical: true)
      }
      if detail.passages.isEmpty {
        Text(L10n.Weather.Weather.KeyPoint.noMore)
          .foregroundStyle(.secondary)
      }
      if points.wasCut {
        Text(L10n.Weather.Weather.KeyPoint.cut)
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
      NavigationLink(L10n.Weather.Weather.KeyPoints.readMore) {
        WeatherReportProductView(screen: screen, product: .discussion)
      }
      .foregroundStyle(.tint)
    }
    .themedRowBackground(theme)
  }
}

/// The office's area, the areas the point names, the alerts about it, and the place.
struct WeatherKeyPointMap {
  var drawing = WeatherMapDrawing()
  var named: [String] = []
  var hasAlerts = false

  static func make(
    point: String, office: String, place: WeatherPlace?, alerts: [MeshWXWarning]
  ) async -> WeatherKeyPointMap {
    await Task.detached(priority: .userInitiated) {
      let tables = MeshWXTables.shared
      let geometry = MeshWXGeometry.shared
      if !geometry.isLoaded { await geometry.preload() }
      func rings(_ codes: [String]) -> [[CLLocationCoordinate2D]] {
        codes.flatMap { geometry.rings(for: $0) ?? [] }.filter { $0.count >= 3 }
          .map { $0.map(WeatherMapDrawing.coordinate) }
      }
      let named = WeatherKeyPointDetail.namedAreas(in: point, office: office, tables: tables, geometry: geometry)
      let area = rings(tables.zones(ofOffice: office).map(\.id))
      // The alerts and the place's dot, as every alert map draws them, over the office's area.
      var drawing = WeatherMapDrawing.make(
        warnings: alerts, place: place, framesPlace: true, loadOutlines: false, tables: tables, geometry: geometry
      )
      let hasAlerts = !drawing.overlays.isEmpty
      drawing.overlays = [
        overlay("office", area, opacity: 0.22),
        overlay("named", rings(named.map(\.ugc)), opacity: 0.5)
      ].compactMap(\.self) + drawing.overlays
      if !area.isEmpty { drawing.bounds = WeatherMapDrawing.bounds(area.flatMap(\.self)) }
      return WeatherKeyPointMap(drawing: drawing, named: named.map(\.name), hasAlerts: hasAlerts)
    }.value
  }

  /// Blue, which no alert is drawn in.
  private static func overlay(_ id: String, _ rings: [[CLLocationCoordinate2D]], opacity: Double) -> MapOverlay? {
    guard !rings.isEmpty else { return nil }
    return MapOverlay(
      id: "weather-key-point-\(id)",
      features: rings.enumerated().map { MapOverlay.Feature(id: "\(id)-\($0.offset)", geometry: .polygon($0.element), weight: 1) },
      paint: .weightedFill(MapOverlay.WeightedFill(color: .systemBlue, opacity: opacity...opacity))
    )
  }
}
