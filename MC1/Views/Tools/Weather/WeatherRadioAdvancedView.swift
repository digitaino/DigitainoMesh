import MC1Services
import MeshWX
import SwiftUI

/// Everything about the weather radio that is about the radio and not the weather (docs/MESHWX_UI.md §24):
/// the channel and what went past on it, what this phone asked for and is holding, and the radio's own
/// statement of its limits.
struct WeatherRadioAdvancedView: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen

  private var model: WeatherToolModel { screen.model }

  @State private var isConfirmingClear = false
  /// The radio the confirmation names, fixed when it is presented: the source can change while the alert is
  /// up, and what is removed must be what the alert said.
  @State private var clearBotID: UInt16?
  @State private var clearsAfterAlert = false

  var body: some View {
    List {
      channelSection
      phoneSection
      detailsSection
      Section {
        NavigationLink {
          WeatherReportProductView(screen: screen, product: .spaceWeather)
        } label: {
          Label {
            VStack(alignment: .leading, spacing: 2) {
              Text(WeatherReportProduct.spaceWeather.title)
              Text(WeatherReportProduct.spaceWeather.description)
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
          } icon: {
            Image(systemName: "sun.max")
          }
        }
        .accessibilityIdentifier(WeatherReportProduct.spaceWeather.accessibilityIdentifier)
      }
      .themedRowBackground(theme)
      deleteSection
    }
    .listStyle(.insetGrouped)
    .listSectionSpacing(.compact)
    .contentMargins(.top, 8, for: .scrollContent)
    .weatherReadableWidth()
    .themedCanvas(theme)
    .navigationTitle(L10n.Weather.Weather.Radio.advanced)
    .navigationBarTitleDisplayMode(.inline)
    .weatherToolChrome()
    .alert(L10n.Weather.Weather.About.Alert.title(clearName), isPresented: $isConfirmingClear) {
      Button(L10n.Weather.Weather.About.Alert.clear, role: .destructive) {
        clearsAfterAlert = true
      }
      Button(L10n.Weather.Weather.Common.cancel, role: .cancel) {}
    } message: {
      Text(L10n.Weather.Weather.About.Alert.message(clearName))
    }
    .onChange(of: isConfirmingClear) { _, isShowing in
      guard !isShowing else { return }
      let botID = clearBotID
      clearBotID = nil
      guard clearsAfterAlert, let botID else { return }
      clearsAfterAlert = false
      Task { await model.clearReceivedWeather(botID: botID) }
    }
  }

  private var clearName: String {
    clearBotID.map(model.botName) ?? screen.sourceName
  }

  private func clock(_ date: Date) -> String {
    WeatherFormatting.clockTime(date, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }

  // MARK: - Channel

  private var channelSection: some View {
    Section {
      LabeledContent(WeatherChannel.name) {
        // Without a radio, or before its channel sync, the table can be empty: that is not "not on your
        // radio".
        Text(screen.context.channelSlot.map { L10n.Weather.Weather.Radio.slot(Int($0)) }
          ?? (model.isRadioConnected && model.isChannelSyncDone
            ? L10n.Weather.Weather.About.noSlot : L10n.Weather.Weather.About.radioOffline))
      }
      LabeledContent(L10n.Weather.Weather.About.lastMessage) {
        // This session's last datagram; without one, the last time any weather radio was heard live.
        Text((screen.context.session.lastChannelDatagramAt ?? model.liveHeardAt).map(clock)
          ?? L10n.Weather.Weather.About.noMessage)
      }
      NavigationLink(L10n.Weather.Weather.Radio.heardAll) {
        WeatherTrafficView(screen: screen)
      }
      .accessibilityIdentifier("weather.radio.traffic")
    } header: {
      WeatherRadioHeader(L10n.Weather.Weather.Radio.channel)
    }
    .themedRowBackground(theme)
  }

  // MARK: - On this phone

  private var phoneSection: some View {
    Section {
      NavigationLink {
        WeatherRequestsListView(screen: screen)
      } label: {
        LabeledContent(L10n.Weather.Weather.Radio.asked, value: model.requestLog.count.formatted())
      }
      .accessibilityIdentifier("weather.radio.allRequests")
      if screen.snapshot.cache.total > 0 {
        NavigationLink {
          WeatherCachedView(screen: screen)
        } label: {
          LabeledContent(L10n.Weather.Weather.Radio.saved, value: screen.snapshot.cache.total.formatted())
        }
        .accessibilityIdentifier("weather.radio.cached")
      }
    } header: {
      WeatherRadioHeader(L10n.Weather.Weather.Radio.onPhone)
    }
    .themedRowBackground(theme)
  }

  // MARK: - The radio's own facts

  @ViewBuilder
  private var detailsSection: some View {
    if let source = screen.snapshot.source {
      let stated = screen.snapshot.coverage.stated[source.botID]
      Section {
        LabeledContent(L10n.Weather.Weather.Radio.id, value: WeatherBot.idText(source.botID))
        if let coverage = stated?.coverage {
          if let zones = Self.zones(coverage) {
            LabeledContent(L10n.Weather.Weather.Covers.zones, value: zones)
          }
          if let offices = Self.offices(coverage) {
            VStack(alignment: .leading, spacing: 2) {
              Text(L10n.Weather.Weather.Covers.offices)
              Text(offices)
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
          }
          if coverage.stationCap > 0 {
            LabeledContent(
              L10n.Weather.Weather.Radio.perReport,
              value: L10n.Weather.Weather.Covers.stationCap(Int(coverage.stationCap))
            )
          }
        }
      } header: {
        WeatherRadioHeader(L10n.Weather.Weather.Radio.details(screen.sourceName))
      } footer: {
        // The statement carries no time of its own, so receipt is the only age there is.
        if let stated {
          Text(L10n.Weather.Weather.Radio.stated(screen.sourceName, clock(stated.receivedAt)))
        }
      }
      .themedRowBackground(theme)
    }
  }

  /// A list the radio had to cut says "and more it didn't list", never that the rest are uncovered (spec §10).
  static func zones(_ coverage: MeshWXCoverage) -> String? {
    guard !coverage.areas.isEmpty else { return nil }
    let count = coverage.areas.reduce(0) { $0 + Int($1.run) }.formatted()
    return coverage.areasCut ? L10n.Weather.Weather.Covers.andMore(count) : count
  }

  static func offices(_ coverage: MeshWXCoverage) -> String? {
    let names = coverage.officeIndices
      .compactMap { MeshWXTables.shared.officeCode($0) }
      .map(WeatherReferenceNames.officeName)
    guard !names.isEmpty else { return nil }
    let text = names.joined(separator: ", ")
    return coverage.officesCut ? L10n.Weather.Weather.Covers.andMore(text) : text
  }

  private var deleteSection: some View {
    Section {
      Button(L10n.Weather.Weather.Radio.delete, role: .destructive) {
        clearBotID = screen.snapshot.source?.botID
        isConfirmingClear = clearBotID != nil
      }
      .disabled(screen.snapshot.source == nil)
    } footer: {
      Text(L10n.Weather.Weather.Radio.deleteNote(screen.sourceName))
    }
    .themedRowBackground(theme)
  }
}

/// Every request this phone has sent, newest first, and how each ended. The log is capped at forty and a week
/// by `WeatherRequestLog`, so this is the log and not a history of one.
struct WeatherRequestsListView: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen

  private var model: WeatherToolModel { screen.model }

  var body: some View {
    List {
      Section {
        if model.requestLog.isEmpty {
          Text(L10n.Weather.Weather.Requests.none)
            .foregroundStyle(.secondary)
        }
        ForEach(model.requestLog) { entry in
          let sent = WeatherFormatting.clockTime(
            entry.sentAt, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
          )
          VStack(alignment: .leading, spacing: 2) {
            Text(WeatherCopy.requestName(entry.request))
            Text("\(sent) · \(WeatherCopy.requestOutcome(entry.outcome))")
              .font(.footnote)
              .foregroundStyle(.secondary)
          }
          .accessibilityElement(children: .combine)
        }
      } footer: {
        Text(L10n.Weather.Weather.Requests.footer)
      }
      .themedRowBackground(theme)
    }
    .listStyle(.insetGrouped)
    .weatherReadableWidth()
    .themedCanvas(theme)
    .navigationTitle(L10n.Weather.Weather.Radio.asked)
    .navigationBarTitleDisplayMode(.inline)
    .weatherPendingBar(model: model, requestsOnScreen: [])
    .weatherToolChrome()
  }
}
