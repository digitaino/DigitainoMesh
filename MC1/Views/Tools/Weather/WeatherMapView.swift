import MC1Services
import MeshWX
import SwiftUI

/// How much of the screen the map's panel takes.
enum WeatherMapDetent: CaseIterable {
  /// The title and the count: the map is the screen.
  case peek
  case half
  case full
}

/// The tool's **Map** (docs/MESHWX_UI.md §23): one map, one list.
///
/// It replaced ten screens with four maps between them. The map fills the screen; a panel over its
/// foot holds the list of alerts in the chosen states, and becomes the alert, or the state picker,
/// when one is asked for. Nothing here pushes a screen except the radar's loop, and the map frames
/// whatever the panel is about, in the part of it the panel leaves free.
struct WeatherMapView: View {
  @Environment(\.appTheme) private var theme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let screen: WeatherPageScreen
  let onOpenNotifications: () -> Void

  @State private var drawing = WeatherMapDrawing()
  /// How far the panel has been dragged since the finger came down; positive is up.
  @State private var drag: CGFloat = 0

  /// The room the Now / Map switch takes at the foot of the panel.
  static let switchHeight: CGFloat = 68
  /// Grows with the text: folded, the panel is its title and count, and the switch under them.
  @ScaledMetric(relativeTo: .title3) private var peekHeight: CGFloat = 156
  private static let wideFrom: CGFloat = 700
  private static let widePanel: CGFloat = 380

  private var model: WeatherToolModel { screen.model }

  var body: some View {
    let list = screen.mapList
    GeometryReader { proxy in
      let isWide = proxy.size.width >= Self.wideFrom
      let height = isWide ? proxy.size.height - 12 : panelHeight(in: proxy.size.height)
      ZStack(alignment: isWide ? .topLeading : .bottom) {
        WeatherAlertMapView(
          drawing: drawing, isInteractive: true, onTap: { tapped($0, list: list) },
          fitPadding: padding(proxy, isWide: isWide),
          ornamentMargin: isWide ? Self.switchHeight : min(height, proxy.size.height * 0.6) + 8
        )
        .ignoresSafeArea()
        .accessibilityIdentifier("weather.map")

        scrim(proxy.safeAreaInsets.top + 34)
        chips
          .padding(.leading, isWide ? Self.widePanel + 12 : 0)
          .frame(maxHeight: .infinity, alignment: .top)

        WeatherMapPanel(
          screen: screen, list: list, isWide: isWide, isFolded: !isWide && height < peekHeight + 24,
          onOpenNotifications: onOpenNotifications,
          onDrag: { drag = $0 }, onRelease: { release($0, in: proxy.size.height) }
        )
        .frame(width: isWide ? Self.widePanel : nil, height: height, alignment: .top)
        .background {
          UnevenRoundedRectangle(
            topLeadingRadius: 28, bottomLeadingRadius: isWide ? 28 : 0, bottomTrailingRadius: isWide ? 28 : 0,
            topTrailingRadius: 28, style: .continuous
          )
          .fill(Self.panelColor(theme))
          .shadow(color: .black.opacity(0.25), radius: 12, y: -2)
          .ignoresSafeArea(edges: isWide ? [] : .bottom)
        }
        .padding(isWide ? 6 : 0)
      }
    }
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        WeatherMapRefreshButton(screen: screen)
      }
    }
    .task(id: sceneKey(list)) {
      let key = sceneKey(list)
      drawing = await Task.detached(priority: .userInitiated) {
        if !MeshWXGeometry.shared.isLoaded { await MeshWXGeometry.shared.preload() }
        return WeatherMapScene.make(key, tables: .shared, geometry: .shared)
      }.value
    }
    // The details of an alert that was only a shape on the map have arrived: show the alert.
    .onChange(of: list.alerts) { _, alerts in
      guard case let .mapOnly(event, area?) = model.mapFocus,
            let alert = alerts.first(where: { item in
              item.warning.event == event
                && MeshWXTables.shared.namedAreas(for: item.warning).contains { $0.ugc == area }
            })
      else { return }
      model.mapFocus = .alert(alert.identity)
    }
  }

  static func panelColor(_ theme: Theme) -> Color {
    theme.surfaces?.card ?? Color(.secondarySystemGroupedBackground)
  }

  private func sceneKey(_ list: WeatherMapList) -> WeatherMapSceneKey {
    var radar: MeshWXRadar?
    if model.mapShowsRadar, case let .held(picture) = screen.radar { radar = picture.stored.radar }
    return WeatherMapSceneKey(
      alerts: list.alerts, mapOnly: list.mapOnly, isMapOld: list.isMapOld(now: screen.now),
      selection: model.areaSelection(forPageID: screen.pageID), focus: model.mapFocus,
      showsAlerts: model.mapShowsAlerts, radar: radar, place: screen.place
    )
  }

  // MARK: - Over the map

  /// The bar's own ground: a place name straight on a map is unreadable over half of it.
  private func scrim(_ height: CGFloat) -> some View {
    let canvas = theme.surfaces?.canvas ?? Color(.systemBackground)
    return LinearGradient(
      stops: [
        .init(color: canvas.opacity(0.95), location: 0), .init(color: canvas.opacity(0.9), location: 0.72),
        .init(color: canvas.opacity(0), location: 1)
      ],
      startPoint: .top, endPoint: .bottom
    )
    .frame(height: height)
    .frame(maxHeight: .infinity, alignment: .top)
    .ignoresSafeArea(edges: .top)
    .allowsHitTesting(false)
  }

  /// Not a scroll view: one right under the bar brings the bar's own band back over the map.
  private var chips: some View {
    HStack(spacing: 8) {
      chip(
        WeatherAreaMapCopy.selectionName(model.areaSelection(forPageID: screen.pageID)), symbol: "chevron.down",
        isOn: model.mapFocus == .states, symbolTrails: true
      ) {
        show(model.mapFocus == .states ? .list : .states)
      }
      .accessibilityIdentifier("weather.map.states")
      chip(L10n.Weather.Weather.TitleMenu.alerts, symbol: "exclamationmark.triangle.fill", isOn: model.mapShowsAlerts) {
        model.mapShowsAlerts.toggle()
      }
      .accessibilityIdentifier("weather.map.alerts")
      if screen.radar != .noCoordinate {
        chip(L10n.Weather.Weather.Radar.title, symbol: "cloud.rain.fill", isOn: model.mapShowsRadar) {
          model.mapShowsRadar.toggle()
          show(model.mapShowsRadar ? .radar : .list)
        }
        .accessibilityIdentifier("weather.map.radar")
      }
    }
    // Bar buttons, and they stop growing where the bar's own do: past that three of them are three
    // ellipses. Pressing and holding one shows it large, as it does in a tab bar.
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    .padding(.horizontal, 16)
    .padding(.vertical, 6)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func chip(
    _ title: String, symbol: String, isOn: Bool, symbolTrails: Bool = false, action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      HStack(spacing: 6) {
        if !symbolTrails { Image(systemName: symbol) }
        Text(title)
          .lineLimit(1)
        if symbolTrails { Image(systemName: symbol).font(.caption2.weight(.bold)) }
      }
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(isOn ? AnyShapeStyle(Color(.systemBackground)) : AnyShapeStyle(.primary))
      .padding(.horizontal, 14)
      .frame(minHeight: 40)
      .modifier(WeatherMapChipGround(isOn: isOn))
      .contentShape(.capsule)
    }
    .buttonStyle(.plain)
    .accessibilityShowsLargeContentViewer {
      Label(title, systemImage: symbol)
    }
    .accessibilityAddTraits(isOn ? .isSelected : [])
  }

  // MARK: - The panel's height

  private func height(_ detent: WeatherMapDetent, in available: CGFloat) -> CGFloat {
    switch detent {
    case .peek: peekHeight
    case .half: min(max(available * 0.56, 330), available - 120)
    case .full: available - 56
    }
  }

  private func panelHeight(in available: CGFloat) -> CGFloat {
    let height = height(model.mapDetent, in: available) + drag
    return min(max(height, peekHeight - 20), max(available - 40, peekHeight))
  }

  /// Where the panel was heading when it was let go, not where it was.
  private func release(_ predicted: CGFloat, in available: CGFloat) {
    let target = height(model.mapDetent, in: available) + predicted
    let nearest = WeatherMapDetent.allCases.min {
      abs(height($0, in: available) - target) < abs(height($1, in: available) - target)
    }
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) {
      drag = 0
      model.mapDetent = nearest ?? .half
    }
  }

  /// The camera fits its box between the chips and the panel. A panel at full height covers the map,
  /// so the map stays as it was at half.
  private func padding(_ proxy: GeometryProxy, isWide: Bool) -> UIEdgeInsets {
    let top = proxy.safeAreaInsets.top + 60
    guard !isWide else {
      return UIEdgeInsets(top: top, left: Self.widePanel + 24, bottom: Self.switchHeight + 24, right: 24)
    }
    let detent = model.mapDetent == .full ? .half : model.mapDetent
    let bottom = height(detent, in: proxy.size.height) + proxy.safeAreaInsets.bottom + 12
    return UIEdgeInsets(top: top, left: 16, bottom: bottom, right: 16)
  }

  // MARK: - Actions

  private func show(_ focus: WeatherMapFocus) {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) {
      model.mapFocus = focus
      if model.mapDetent == .peek { model.mapDetent = .half }
    }
  }

  private func tapped(_ point: MeshWXCoordinate, list: WeatherMapList) {
    guard model.mapShowsAlerts else { return }
    Task {
      let hit = await Task.detached(priority: .userInitiated) {
        WeatherMapScene.hit(point, alerts: list.alerts, mapOnly: list.mapOnly, tables: .shared, geometry: .shared)
      }.value
      // Bare ground while an alert is open is the way back to the list, as it is on any map.
      if let hit {
        show(hit)
      } else if model.mapFocus != .list {
        show(.list)
      }
    }
  }
}

/// Solid when on: under glass a white capsule turns the gray of a button that cannot be tapped.
private struct WeatherMapChipGround: ViewModifier {
  let isOn: Bool

  func body(content: Content) -> some View {
    if isOn {
      content.background(Color.primary, in: .capsule)
    } else {
      content.liquidGlass(in: .capsule)
    }
  }
}

@MainActor
extension WeatherPageScreen {
  /// Every alert in this page's chosen states, from both of the things that know about alerts.
  var mapList: WeatherMapList {
    WeatherMapList.make(
      alerts: snapshot.alerts, picture: model.areaPicture(forPageID: pageID),
      selection: model.areaSelection(forPageID: pageID), now: now, tables: .shared, geometry: .shared
    )
  }

  /// The map of the chosen states, advisories and all: the list says how many alerts there are, and a
  /// count that left the advisories out would be wrong without saying so.
  var mapRequest: WeatherRequest {
    model.areaSelection(forPageID: pageID).request(includesAdvisories: true)
  }

  /// What refreshing the map asks for: the bot's own alert list while something is wrong with it,
  /// else the map of the chosen states.
  var mapRefresh: (request: WeatherRequest, botID: UInt16?) {
    if alertStatusLine?.action == .askForAlerts {
      return (alertsRequest(for: snapshot.alertStatus), alertsBotID(for: snapshot.alertStatus))
    }
    return (mapRequest, nil)
  }

  /// What is wrong with the alert list, or that all is well with it (docs/MESHWX_UI.md §7.4).
  var alertStatusLine: WeatherCopy.AlertStatusLine? {
    WeatherCopy.alertStatus(
      snapshot.alertStatus, source: sourceName, place: snapshot.place, areaName: context.placeCounty?.name,
      botName: { [model] in model.botName($0) }, now: now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )
  }
}

/// The map's refresh, in Now's place and with Now's manners: it always answers a tap.
struct WeatherMapRefreshButton: View {
  let screen: WeatherPageScreen

  var body: some View {
    let model = screen.model
    let refresh = screen.mapRefresh
    let status = model.status(for: refresh.request)
    let isPending = if case .pending = status { true } else { false }
    Button {
      if status.isAskable, model.freshOwnedReply(for: refresh.request) == nil {
        Task { await model.send(refresh.request, to: refresh.botID) }
      } else if let text = model.statusText(for: refresh.request, source: screen.sourceName) {
        model.noteBlockedPull(text)
      } else {
        model.noteBlockedPull(L10n.Weather.Weather.Update.justReceived(screen.sourceName))
      }
    } label: {
      WeatherRefreshIcon(isBusy: isPending)
    }
    .disabled(isPending)
    .accessibilityLabel(L10n.Weather.Weather.Update.button)
    .accessibilityValue(model.statusText(for: refresh.request, source: screen.sourceName) ?? "")
    .accessibilityIdentifier("weather.map.refresh")
  }
}
