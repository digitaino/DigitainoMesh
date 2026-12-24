import MC1Services
import MeshWX
import SwiftUI

/// One place's page, the tool's **Now** view (docs/MESHWX_UI.md §3.3, §4, §21): one list, top to
/// bottom, answering "what's it like here, and what should I know".
///
///     ⚠︎ Tornado Warning · 40 min left                     (first, when one covers this place)
///     86°                                                  (on the wind-lined ground)
///     Cloudy, high 92°, low 71°
///     ↖ SSE 12 mph, gusts 21. Feels like 91°.
///     No alerts here                          1 nearby ›
///     This week  ‹ highs and lows as one band ›
///     What to know  ‹ the forecaster's key points ›
///     No recent radar                     Last 5:22 AM ›   (a map when there is rain on it)
///     Weather Service text reports ›
///     WX-AUS · heard 2 min ago · alerts as of 8:02 PM ›
///
/// Nothing here asks the radio by itself: the pull and the Update button are the same plan (§11.1).
struct WeatherPlacePageView: View {
  @Environment(\.appTheme) private var theme

  let model: WeatherToolModel
  let page: WeatherPage
  /// Told how far this page has scrolled, so the ground behind it goes up with it.
  let scroll: WeatherHeroScroll
  let onOpenRadio: () -> Void
  let onOpenAlerts: () -> Void
  let onOpenAlert: (MeshWXWarningIdentity) -> Void
  let onOpenRadar: () -> Void
  let onAddChannel: () -> Void
  let onOpenSettings: () -> Void
  let onUseMyLocation: () -> Void

  /// This page's own build, and nothing else's. A page being swiped past shows what the phone
  /// already holds for its own place instead of the neighbouring page's weather under its name —
  /// and every screen opened from here is handed this, so it answers for this place too.
  private var screen: WeatherPageScreen? {
    model.screen(for: page.id)
  }

  var body: some View {
    List {
      if let screen {
        content(screen)
      } else {
        preview
      }
    }
    .listStyle(.insetGrouped)
    // Clear, so the tool's one ground shows through every page of the pager (`WeatherHeroGround`).
    .scrollContentBackground(.hidden)
    .listSectionSpacing(.compact)
    // The list's own margin over the first section, and the row's, left a hole above the number.
    .contentMargins(.top, 4, for: .scrollContent)
    .weatherSwitchInset()
    .ignoresSafeArea(.container, edges: .bottom)
    .weatherReadableWidth()
    .onScrollGeometryChange(for: CGFloat.self) { geometry in
      geometry.contentOffset.y + geometry.contentInsets.top
    } action: { _, offset in
      scroll.moved(page.id, to: offset)
    }
    .refreshable {
      // Inert until this page has a build: a pull in that window would send the previous place's
      // requests under this page's name.
      guard let screen else { return }
      // Nothing can be asked at all. A pull that silently does nothing reads as a broken gesture,
      // so it says why instead (docs/MESHWX_UI.md §3.1 U-6).
      if let block = screen.snapshot.requestBlock {
        model.noteBlockedPull(WeatherCopy.requestBlocked(block, source: screen.sourceName))
        return
      }
      await model.refresh(pageID: page.id)
    }
  }

  // MARK: - The page

  @ViewBuilder
  private func content(_ screen: WeatherPageScreen) -> some View {
    // Something about the radio blocks weather altogether: said first, above everything.
    if let banner = screen.snapshot.banner {
      WeatherRadioBannerSection(model: model, banner: banner, onAddChannel: onAddChannel)
    }

    // Before the weather: a page that led with "48° Clear" over a tornado warning was answering
    // the wrong question (docs/MESHWX_UI.md §3.3, overturning §3.2 Q1 and Q7 for warnings).
    if let warning = screen.context.banner {
      if screen.isUnderWarning {
        WeatherWarningCard(
          screen: screen, banner: warning, onOpen: { onOpenAlert(warning.item.identity) },
          onOpenAll: onOpenAlerts
        )
      } else {
        WeatherWarningBannerSection(screen: screen, banner: warning) {
          if warning.more > 0 { onOpenAlerts() } else { onOpenAlert(warning.item.identity) }
        }
      }
    }

    // The blocking reason is said **once on the page** (docs/MESHWX_UI.md §3.1 U-24). A banner is
    // the loudest thing on the list and carries it whenever there is one, so the status line
    // under the weather stands down rather than printing the same sentence a card below it.
    WeatherConditionsSection(
      screen: screen, onOpenSettings: onOpenSettings, onUseMyLocation: onUseMyLocation,
      showsStatus: !bannerSaysTheBlock(screen)
    )

    WeatherAlertsLineSection(screen: screen, onOpen: onOpenAlerts)

    // Where the storm is comes before next Tuesday, but only while a warning is in force here:
    // the owner's word on the last version was that the radar was in the way of the forecast.
    let radarLeads = screen.isUnderWarning && WeatherRadarSection.isWorthDrawing(screen)
    if radarLeads { WeatherRadarSection(screen: screen, onOpen: onOpenRadar) }

    // Nothing held for this place at all: the block above already says so, once, and names what
    // is nearest (docs/MESHWX_UI.md §3.1 U-13). With no place at all it is already the whole of
    // what the page can say (§3.1 U-19).
    if WeatherEmptyPlace.make(screen: screen) == nil, screen.context.conditions != .noPlace {
      WeatherWeekSection(screen: screen)
    }

    if screen.context.conditions != .noPlace {
      WeatherKeyPointsSection(screen: screen)
    }

    // Outside the empty-place rule above: radar is the one product that always has something to
    // say about a coordinate — the square is two degrees and no bundle has to hold a point or a
    // station in it — so a place with nothing else is exactly the place where it is worth offering.
    if !radarLeads { WeatherRadarSection(screen: screen, onOpen: onOpenRadar) }

    reports(screen)

    WeatherRadioRowSection(screen: screen, onOpen: onOpenRadio)
  }

  /// Nothing can be asked at all **and** the banner already says why: the firmware, the missing
  /// channel and the silent channel are all banners, and each of them was printed twice on one
  /// screen.
  private func bannerSaysTheBlock(_ screen: WeatherPageScreen) -> Bool {
    screen.snapshot.requestBlock != nil && screen.snapshot.banner != nil
  }

  /// The Weather Service's text (docs/MESHWX_UI.md §19): what storm spotters and rain gauges
  /// reported, when this phone holds an answer from today, and one row to everything else. Five
  /// rows stood here, and most of them opened an empty screen.
  private func reports(_ screen: WeatherPageScreen) -> some View {
    Section {
      ForEach([WeatherReportProduct.stormReports, .rainfall], id: \.self) { product in
        if let choice = product.choice(screen: screen), choice.isOwn,
           screen.now.timeIntervalSince(choice.item.assembly.lastReceivedAt) < Self.reportFreshFor {
          NavigationLink {
            WeatherReportProductView(screen: screen, product: product)
          } label: {
            VStack(alignment: .leading, spacing: 4) {
              LabeledContent(product.title) {
                Text(product.received(screen: screen) ?? "")
                  .monospacedDigit()
              }
              Text(WeatherReportText.body(choice.item.assembly))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            }
          }
        }
      }
      NavigationLink {
        WeatherReportsListView(screen: screen)
      } label: {
        Label(L10n.Weather.Weather.Reports.title, systemImage: "doc.text")
      }
      .accessibilityIdentifier("weather.reports")
    }
    .themedRowBackground(theme)
  }

  private static let reportFreshFor: TimeInterval = 12 * 60 * 60

  // MARK: - Swiping past

  /// A page the snapshot does not speak for: its name and what the phone already holds for it,
  /// which is what a Places row shows. It fills in as soon as the swipe settles.
  private var preview: some View {
    Section {
      VStack(spacing: 8) {
        ProgressView()
        Text(previewReading)
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      .frame(maxWidth: .infinity)
      .padding(.vertical, 24)
      .listRowBackground(Color.clear)
      .listRowSeparator(.hidden)
      .accessibilityElement(children: .combine)
    }
  }

  private var previewReading: String {
    guard let coordinate = page.savedPlace?.coordinate ?? model.latestSample?.coordinate else {
      return L10n.Weather.Weather.Picker.noReading
    }
    return WeatherCopy.placeRow(
      WeatherPlaceRowReading.make(
        readings: model.snapshot?.readings ?? [], at: coordinate, now: model.now
      ),
      now: model.now
    )
  }
}

@MainActor
extension WeatherEmptyPlace {
  /// This page's version of the rule: the conditions it would lead with and the forecast it holds.
  static func make(screen: WeatherPageScreen) -> WeatherEmptyPlace? {
    make(conditions: screen.context.conditions, forecast: screen.snapshot.forecast)
  }
}

// MARK: - The warning banner (§7)

extension WeatherPageScreen {
  /// A warning — not a watch or an advisory — is in force over this place.
  var isUnderWarning: Bool {
    guard let item = context.banner?.item else { return false }
    return !item.isEnded && item.rank <= WeatherAppWarning.lowestRank
  }
}

/// A warning in force here (docs/MESHWX_UI.md §3.3, §21): what it is, how long is left, and the two
/// way to the rest of it. In white on red or burnt orange, whatever the theme.
struct WeatherWarningCard: View {
  @ScaledMetric(relativeTo: .largeTitle) private var countdownSize: CGFloat = 38

  let screen: WeatherPageScreen
  let banner: WeatherWarningBanner
  let onOpen: () -> Void
  let onOpenAll: () -> Void

  var body: some View {
    let tables = MeshWXTables.shared
    let item = banner.item
    Section {
      VStack(alignment: .leading, spacing: 12) {
        VStack(alignment: .leading, spacing: 4) {
          Label(
            WeatherFormatting.eventName(item.warning.event, tables: tables),
            systemImage: WeatherFormatting.symbol(for: item.warning.event, tables: tables)
          )
          .font(.title3.bold())
          if let left = WeatherAlertDetailSections.countdown(item, now: screen.now) {
            Text(left)
              .font(.system(size: countdownSize, weight: .bold).width(.expanded))
              .minimumScaleFactor(0.6)
              .lineLimit(2)
          }
          Text(window)
            .font(.headline)
          Text(facts)
            .font(.subheadline)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("weather.warningCard")
        // One button: the alert opens on the map (docs/MESHWX_UI.md §23), so there is nothing left for
        // "Show on map" to do.
        Button(action: onOpen) {
          Text(L10n.Weather.Weather.Warning.details)
            .foregroundStyle(WeatherFormatting.warningFill(rank: item.rank))
            .modifier(WeatherWarningCapsule(fill: .white))
        }
        .buttonStyle(.borderless)
        .accessibilityIdentifier("weather.warningBanner")
        if banner.more > 0 {
          Button(L10n.Weather.Weather.Alerts.more(banner.more), action: onOpenAll)
            .font(.subheadline.weight(.semibold))
            .buttonStyle(.borderless)
        }
      }
      .foregroundStyle(.white)
      .tint(.white)
      .padding(.vertical, 8)
    }
    .listRowBackground(WeatherFormatting.warningFill(rank: item.rank))
  }

  private var window: String {
    WeatherFormatting.sentenceStart(WeatherFormatting.alertWindow(
      beginsAt: banner.item.beginsAt, expiresAt: banner.item.expiresAt, now: screen.now,
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent, countdown: false
    ))
  }

  /// "Covers you · tornado radar indicated · hail 1 in".
  private var facts: String {
    let covers = screen.pageID == WeatherPage.myLocationID
      ? L10n.Weather.Weather.Warning.coversYou
      : L10n.Weather.Weather.Coverage.covers(screen.placeName ?? "")
    let tags = WeatherFormatting.tagLine(for: banner.item.warning)
    return tags.isEmpty ? covers : "\(covers) · \(tags)"
  }
}

private struct WeatherWarningCapsule: ViewModifier {
  let fill: Color

  func body(content: Content) -> some View {
    content
      .font(.subheadline.weight(.semibold))
      .padding(.horizontal, 16)
      .frame(minHeight: 44)
      .background(fill, in: .capsule)
  }
}

/// A watch, an advisory or what has just ended over this place: one quiet row, when it ends, and a
/// count of any others.
///
/// Tapping it opens the alert when it is the only one, and the alerts list when there are others,
/// whose first section is exactly the alerts covering this place (§3.1 U-50).
struct WeatherWarningBannerSection: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen
  let banner: WeatherWarningBanner
  let onOpen: () -> Void

  var body: some View {
    let tables = MeshWXTables.shared
    let item = banner.item
    let tint = WeatherFormatting.color(for: WeatherFormatting.tint(for: item.warning.event, tables: tables))

    Section {
      Button(action: onOpen) {
        WeatherValueRow(spacing: 10) {
          HStack(alignment: .center, spacing: 10) {
            Image(systemName: WeatherFormatting.symbol(for: item.warning.event, tables: tables))
              .font(.title3)
              .foregroundStyle(tint)
              .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
              Text(WeatherFormatting.eventName(item.warning.event, tables: tables))
                .font(.headline)
              Text(qualifier)
                .font(.subheadline)
                .foregroundStyle(item.kind == .active ? AnyShapeStyle(.secondary) : AnyShapeStyle(Color.weatherCaution))
            }
          }
        } trailing: {
          if banner.more > 0 {
            Text(L10n.Weather.Weather.Alerts.more(banner.more))
              .font(.subheadline)
              .foregroundStyle(.secondary)
          }
          Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
        }
        .padding(.vertical, 2)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
      }
      .buttonStyle(.plain)
      .accessibilityIdentifier("weather.warningBanner")
    }
    .themedRowBackground(theme)
  }

  /// "until 9:41 PM · 40 min left" for a live alert, "from Wed 7:00 PM until Fri 7:00 PM" for
  /// one that has not started (revision 12); for one that just ended, or an upgrade whose
  /// replacement never came, what became of it instead.
  private var qualifier: String {
    WeatherCopy.alertQualifier(banner.item, placeName: screen.placeName, now: screen.now)
      ?? WeatherFormatting.alertWindow(
        beginsAt: banner.item.beginsAt, expiresAt: banner.item.expiresAt, now: screen.now,
        calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
      )
  }
}

// MARK: - What is in force, said out loud (§3.3)

/// The line under the weather that says whether anything is in force: "No alerts here · 1 nearby"
/// when this phone can know that, and what is wrong with the list when it cannot. It opens the
/// Alerts view, which says as of when.
///
/// The page said nothing on a quiet day (§3.2 Q13), which read the same as not having looked: with
/// a Wind Advisory in the area, the only trace of it was a count two screens away.
struct WeatherAlertsLineSection: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen
  let onOpen: () -> Void

  var body: some View {
    let line = WeatherCopy.alertsLine(screen: screen)
    if line.status != nil || line.elsewhere != nil {
      Section {
        Button(action: onOpen) {
          HStack(spacing: 12) {
            Image(systemName: line.isClear ? "checkmark.shield" : "exclamationmark.shield")
              .foregroundStyle(line.isClear ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
              .accessibilityHidden(true)
            WeatherValueRow {
              VStack(alignment: .leading, spacing: 1) {
                Text(line.isClear ? L10n.Weather.Weather.Card.noAlerts : line.status ?? line.elsewhere ?? "")
                if line.isClear, let asOf = line.asOf {
                  Text(L10n.Weather.Weather.Stations.asOf(asOf))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                } else if let caution = line.caution {
                  Text(caution)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
              }
              .fixedSize(horizontal: false, vertical: true)
            } trailing: {
              if line.status != nil, line.away > 0 {
                Text(L10n.Weather.Weather.AlertsLine.nearby(line.away))
                  .foregroundStyle(.secondary)
                  .layoutPriority(1)
              }
            }
            Image(systemName: "chevron.right")
              .font(.footnote.weight(.semibold))
              .foregroundStyle(.tertiary)
              .accessibilityHidden(true)
          }
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        // In full for VoiceOver: as of when, and that "nearby" is the wider area.
        .accessibilityLabel([line.status, line.caution, line.elsewhere].compactMap(\.self).joined(separator: ". "))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("weather.alertsLine")
      }
      .themedRowBackground(theme)
    }
  }
}

// MARK: - The radio row (§10)

/// The last row on every page (docs/MESHWX_UI.md §24): whether the weather radio is working, when it was
/// last heard, and the way to its page.
struct WeatherRadioRowSection: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen
  let onOpen: () -> Void

  var body: some View {
    let row = screen.context.radioRow
    Section {
      Button(action: onOpen) {
        HStack(spacing: 10) {
          WeatherValueRow(alignment: .firstTextBaseline, spacing: 8) {
            Label {
              Text(WeatherRadioCopy.headline(row.status, source: screen.sourceName))
                .fixedSize(horizontal: false, vertical: true)
            } icon: {
              Image(systemName: WeatherRadioCopy.symbol(row.status))
                .foregroundStyle(WeatherRadioCopy.tint(row.status))
            }
          } trailing: {
            if let heardAt = WeatherRadioCopy.rowTime(row) {
              Text(WeatherFormatting.ago(heardAt, now: screen.now))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
          }
          Spacer(minLength: 0)
          Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
        }
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(.isButton)
      .accessibilityIdentifier("weather.radioRow")
    }
    .themedRowBackground(theme)
  }
}

// MARK: - Radio banners (§10)

/// At most one banner, only when something about the radio blocks weather altogether.
struct WeatherRadioBannerSection: View {
  @Environment(\.appTheme) private var theme

  let model: WeatherToolModel
  let banner: WeatherScreenSnapshot.Banner
  let onAddChannel: () -> Void

  var body: some View {
    Section {
      VStack(alignment: .leading, spacing: 10) {
        Label {
          Text(WeatherCopy.banner(banner))
            .font(.subheadline)
        } icon: {
          Image(systemName: banner == .noBotHeard ? "antenna.radiowaves.left.and.right" : "exclamationmark.triangle.fill")
            .foregroundStyle(Color.weatherCaution)
        }
        if banner == .channelMissing, model.isChannelSyncDone {
          HStack(spacing: 10) {
            Button(L10n.Weather.Weather.Banner.addChannel, action: onAddChannel)
              .buttonStyle(.bordered)
              .disabled(model.isAddingChannel)
            if model.isAddingChannel {
              ProgressView()
            }
          }
        }
      }
      .padding(.vertical, 2)
    }
    .themedRowBackground(theme)
  }
}
