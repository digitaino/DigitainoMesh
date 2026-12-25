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

/// How high the map's panel is at each detent, in a room `available` high. The radar page has heights of its own
/// (`WeatherRadarPanelHeights`).
struct WeatherMapPanelHeights: Equatable {
  var available: CGFloat
  /// The title and the count, over the Now / Map switch.
  var peek: CGFloat

  var half: CGFloat { min(max(available * 0.56, 330), available - 120) }
  var full: CGFloat { available - 56 }

  func height(_ detent: WeatherMapDetent) -> CGFloat {
    switch detent {
    case .peek: peek
    case .half: half
    case .full: full
    }
  }
}

/// The two heights of the panel on the radar page, in a room `available` high (docs/MESHWX_UI.md §18.3): resting,
/// which is its header, and open, which is its header and its details. It is never higher than what it holds.
struct WeatherRadarPanelHeights: Equatable {
  /// The buttons over the map.
  static let top: CGFloat = 60
  /// Over the panel, for the map's own credits.
  static let credits: CGFloat = 36
  /// The least height of map that is left between the two.
  static let leastRoom: CGFloat = 200

  var available: CGFloat
  /// The header as it is without a line longer than it reserves room for. What counts as on screen goes by this, so
  /// that no answer changes it.
  var nominal: CGFloat
  /// The header as it is laid out, 0 before it has been.
  var header: CGFloat
  /// The tallest header since the page was opened at this text size and width.
  var tallestHeader: CGFloat = 0
  /// The details (`WeatherRadarHeight`), 0 before they have been laid out.
  var details: CGFloat = 0
  var isAccessibilitySize = false

  /// The handle with the room over and under it.
  static let handle: CGFloat = 29

  /// The height of the panel's header on the radar page, from its fonts and its own measures: with the title and the
  /// two lines on one row each, but for `rows` under the Get button.
  static func nominalHeader(rows: Int, at size: DynamicTypeSize) -> CGFloat {
    let title = max(line(.title3, at: size) + 2 + line(.subheadline, at: size), 32)
    let button = max(line(.body, at: size) + 16, 44)
    return handle + title + 8 + button + 4 + CGFloat(rows) * line(.footnote, at: size) + 10
  }

  /// One row of text.
  static func line(_ style: UIFont.TextStyle, at size: DynamicTypeSize) -> CGFloat {
    UIFont.preferredFont(
      forTextStyle: style, compatibleWith: UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(size))
    ).lineHeight
  }

  /// The room it leaves with nothing opened, at the nominal height.
  static func nominalRoom(available: CGFloat, nominal: CGFloat) -> CGFloat {
    available - top - credits - nominal - WeatherMapView.switchHeight
  }

  /// The highest that leaves the room its least height. At the accessibility sizes the header may take half of
  /// the screen even so.
  var most: CGFloat {
    let most = available - Self.top - Self.credits - Self.leastRoom
    return isAccessibilitySize ? max(most, available / 2) : most
  }

  var resting: CGFloat { capped(over: header > 0 ? header : nominal) }

  /// At the accessibility sizes the header alone takes what there is, so the details may cover the map.
  var open: CGFloat {
    let whole = (header > 0 ? header : nominal) + details + WeatherMapView.switchHeight
    return max(resting, min(whole, isAccessibilitySize ? available - 56 : most))
  }

  /// The height of the resting panel as the camera and the view over it take it. Opened details lie over the map and
  /// change neither.
  var camera: CGFloat {
    guard isAccessibilitySize else { return nominal + WeatherMapView.switchHeight }
    let tallest = max(tallestHeader, header)
    return capped(over: tallest > 0 ? tallest : nominal)
  }

  /// The panel under the finger: from one height to the other, so that nothing blank is pulled up.
  func height(isOpen: Bool, drag: CGFloat) -> CGFloat {
    min(max((isOpen ? open : resting) + drag, resting), open)
  }

  /// Whether the panel is open after a drag: at the height nearer to where it was heading.
  func release(from isOpen: Bool, predicted: CGFloat) -> Bool {
    let target = (isOpen ? open : resting) + predicted
    return abs(open - target) < abs(resting - target)
  }

  /// The panel at the side of the map, as tall as what it holds.
  var card: CGFloat {
    let most = available - 12
    return header > 0 ? min(header + details + 12, most) : most
  }

  /// The room under the details: the Now / Map switch is over the foot of the panel, but not over a card that ends
  /// above it.
  func detailsBottom(isWide: Bool) -> CGFloat {
    isWide && header + details + 12 <= available - 12 ? 12 : WeatherMapView.switchHeight
  }

  private func capped(over content: CGFloat) -> CGFloat {
    let height = content + WeatherMapView.switchHeight
    return isAccessibilitySize ? min(height, most) : height
  }
}

/// How high a part of the radar page's panel is taken to be: at its highest since the page was opened at this width and
/// text size, but for what a move of the map adds to details that are pulled up. That scrolls, so that no pan or zoom
/// changes the height of the panel.
struct WeatherRadarHeight: Equatable {
  private(set) var taken: CGFloat = 0
  /// As it is laid out at this moment, 0 before it has been.
  private(set) var measured: CGFloat = 0
  /// The width `taken` is for. Nil takes the next height as it is.
  private var width: CGFloat?

  /// - Parameter isHeld: the details are pulled up, and other ground has come on screen.
  mutating func measured(_ size: CGSize, isHeld: Bool = false) {
    measured = size.height
    if size.width != width {
      width = size.width
      taken = size.height
    } else if !isHeld {
      taken = max(taken, size.height)
    }
  }

  /// The page is opened, or laid out for another text size. What is on screen can be as high as before, and then
  /// nothing reports it again, so the height it has is kept until something does.
  mutating func startAnew() {
    taken = measured
    width = nil
  }

  /// Folded, the next pull goes as far as there is something to see.
  mutating func folded() { taken = max(taken, measured) }
}

/// Whether the panel is over the foot of the map or at its side, the same on every page of the map, so that
/// opening radar does not turn the layout.
struct WeatherMapLayout: Equatable {
  private static let wideFrom: CGFloat = 700
  private static let widePanel: CGFloat = 380

  var isWide: Bool
  /// Of the panel at the side.
  var panelWidth: CGFloat

  /// - Parameters:
  ///   - size: between the safe areas, and over the keyboard while one is up.
  ///   - wholeHeight: of the screen or window. A keyboard makes the rest of an upright phone wider than it is high,
  ///     and that does not turn the layout.
  ///   - nominal: the header of the resting radar panel (`WeatherRadarPanelHeights.nominal`).
  static func make(size: CGSize, wholeHeight: CGFloat, nominal: CGFloat) -> WeatherMapLayout {
    if size.width >= wideFrom { return WeatherMapLayout(isWide: true, panelWidth: widePanel) }
    // A phone on its side: over the foot of the map the panel would leave nothing of it.
    let room = WeatherRadarPanelHeights.nominalRoom(available: size.height, nominal: nominal)
    let isWide = size.width > wholeHeight && room < WeatherRadarPanelHeights.leastRoom
    return WeatherMapLayout(isWide: isWide, panelWidth: min(widePanel, size.width * 0.45))
  }
}

/// Whether a tap on the map itself does anything.
enum WeatherMapTap {
  /// On the radar page none does: a stray one on an alert would take the page away.
  static func counts(on focus: WeatherMapFocus, showsAlerts: Bool) -> Bool {
    showsAlerts && focus != .radar
  }
}

/// What a tap on the round refresh button does. On the radar page it is the page's own ask, at every height
/// of the panel; it never asks for the alert map from there.
enum WeatherMapRefreshTap: Equatable {
  /// No position, so no page to ask from: says why. Sends nothing.
  case sayNoPlace
  case askRadar
  /// The alert list or the map of the chosen states.
  case asToday

  static func make(isRadarPage: Bool, hasPlace: Bool) -> WeatherMapRefreshTap {
    guard isRadarPage else { return .asToday }
    return hasPlace ? .askRadar : .sayNoPlace
  }
}

/// The tool's **Map** (docs/MESHWX_UI.md §23): one map, one list.
///
/// The map fills the screen; a panel over its foot holds the list of alerts in the chosen states, and
/// becomes the alert, the state picker or the radar page when one is asked for. Nothing here pushes a
/// screen, and the map frames whatever the panel is about, in the part of it the panel leaves free. On the radar
/// page the map goes where the person takes it.
///
/// The body works out the whole alert list, so it never reads the radar's player: a step of the loop would
/// do that again. The canvas, the Radar button and the panel's header line read it.
struct WeatherMapView: View {
  @Environment(\.appTheme) private var theme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.appState) private var appState
  @Environment(\.mapColorSchemePreference) private var mapColorSchemePreference
  @Environment(\.colorScheme) private var colorScheme
  @AppStorage(AppStorageKey.mapStyleSelection.rawValue)
  private var mapStyleSelection: MapStyleSelection = .standard

  let screen: WeatherPageScreen
  let onOpenNotifications: () -> Void

  @State private var camera = WeatherMapCamera()
  /// The panel's header, and the radar page's details under it.
  @State private var header = WeatherRadarHeight()
  @State private var details = WeatherRadarHeight()
  /// How far the panel has been dragged since the finger came down; positive is up.
  @State private var drag: CGFloat = 0

  /// The room the Now / Map switch takes at the foot of the panel.
  static let switchHeight: CGFloat = 68
  /// Grows with the text: folded, the panel is its title and count, and the switch under them.
  @ScaledMetric(relativeTo: .title3) private var peekHeight: CGFloat = 156
  /// The rows the line under the radar page's Get button always takes. Measured on every page, so that it is known
  /// when radar opens.
  @State private var radarRows = 1

  private var model: WeatherToolModel { screen.model }

  var body: some View {
    let list = screen.mapList
    GeometryReader { proxy in
      let layout = WeatherMapLayout.make(
        size: proxy.size,
        wholeHeight: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom,
        nominal: WeatherRadarPanelHeights.nominalHeader(rows: 1, at: dynamicTypeSize)
      )
      let isWide = layout.isWide
      let radarHeights = isRadarPage ? radarHeights(in: proxy.size.height, isWide: isWide) : nil
      let height = panelHeight(in: proxy.size.height, isWide: isWide, radar: radarHeights)
      let padding = padding(proxy, layout: layout, radar: radarHeights)
      ZStack(alignment: isWide ? .topLeading : .bottom) {
        WeatherRadarRowMeter(
          source: screen.sourceName, width: (isWide ? layout.panelWidth : proxy.size.width) - 40,
          onRows: { radarRows = $0 }
        )

        WeatherMapCanvas(
          screen: screen, key: sceneKey(list), basemap: basemap, camera: $camera,
          onTap: { tapped($0, list: list) }, view: radarView(proxy, layout: layout), fitPadding: padding,
          ornamentMargin: isWide
            ? Self.switchHeight : min(height, radarHeights.map { max($0.most, $0.resting) } ?? proxy.size.height * 0.6) + 8
        )
        .ignoresSafeArea()
        .accessibilityIdentifier("weather.map")

        scrim(proxy.safeAreaInsets.top + 34)
        chips
          .padding(.leading, isWide ? layout.panelWidth + 12 : 0)
          .frame(maxHeight: .infinity, alignment: .top)

        if !isRadarPage, isWide || model.mapDetent != .full {
          recenterButton
            .padding(.trailing, 16)
            .padding(.bottom, (isWide ? Self.switchHeight : height) + 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }

        WeatherMapPanel(
          screen: screen, list: list, isWide: isWide,
          isFolded: isFolded(isWide: isWide, height: height, peek: heights(in: proxy.size.height).peek),
          onOpenNotifications: onOpenNotifications, onHeaderSize: { header.measured($0) },
          onDetailsSize: { details.measured($0, isHeld: !isWide && model.isRadarOpen && model.isRadarGroundNew) },
          detailsBottom: radarHeights?.detailsBottom(isWide: isWide) ?? Self.switchHeight, onDrag: { drag = $0 },
          onRelease: { release($0, in: proxy.size.height, radar: radarHeights) }, onDragEnd: letGo,
          onShowRadar: showAskedRadar,
          onCloseRadar: closeRadar
        )
        .frame(width: isWide ? layout.panelWidth : nil, height: height, alignment: .top)
        .clipShape(WeatherRadarCardClip(isOn: isWide && isRadarPage))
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
      .animation(reduceMotion ? nil : .snappy(duration: 0.3), value: model.isRadarOpen)
      .onChange(of: isWide || model.isRadarOpen, initial: true) { _, isShown in
        model.areRadarDetailsShown = isShown
      }
    }
    .onChange(of: isRadarPage) {
      startHeightsAnew()
      drag = 0
    }
    .onChange(of: dynamicTypeSize) { startHeightsAnew() }
    .onChange(of: model.isRadarOpen) { _, isOpen in
      if !isOpen { details.folded() }
    }
    .onDisappear { model.radarPlayer.pause() }
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        WeatherMapRefreshButton(screen: screen)
      }
    }
    // The details of an alert that was only a shape on the map have arrived: show the alert.
    .onChange(of: list.alerts) { _, alerts in
      guard case let .mapOnly(event, area?) = model.mapFocus,
            let alert = alerts.first(where: { item in
              item.warning.event == event
                && MeshWXTables.shared.namedAreas(for: item.warning).contains { $0.ugc == area }
            })
      else { return }
      // Nobody tapped: the map stays where it is.
      camera.promoted(from: model.mapFocus, to: .alert(alert.identity))
      model.mapFocus = .alert(alert.identity)
    }
  }

  private var isRadarPage: Bool { model.mapFocus == .radar }

  static func panelColor(_ theme: Theme) -> Color {
    theme.surfaces?.card ?? Color(.secondarySystemGroupedBackground)
  }

  private func sceneKey(_ list: WeatherMapList) -> WeatherMapSceneKey {
    WeatherMapSceneKey(
      alerts: list.alerts, mapOnly: list.mapOnly, isMapOld: list.isMapOld(now: screen.now),
      selection: model.areaSelection(forPageID: screen.pageID), showsAlerts: model.mapShowsAlerts,
      showsStates: !isRadarPage, alertLook: isRadarPage ? .onRadarPage(basemap) : .colored, place: screen.place,
      subject: subject
    )
  }

  /// What the map under the radar looks like, by the maps' own setting and not the app's look.
  private var basemap: WeatherRadarPalette.Basemap {
    WeatherRadarPalette.Basemap(
      style: mapStyleSelection,
      isDarkMode: resolvedMapIsDark(preference: mapColorSchemePreference, colorScheme: colorScheme),
      isOffline: !appState.offlineMapService.isNetworkAvailable)
  }

  /// What the panel is about now.
  private var subject: WeatherMapSubject { model.mapSubject(forPageID: screen.pageID) }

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

  /// The buttons over the map, in one order on every page, so that none moves when radar opens. The radar page is
  /// not about the chosen states: in their place the way back to the selected place is at the end of the row.
  ///
  /// Not a scroll view: one right under the bar brings the bar's own band back over the map.
  private var chips: some View {
    ViewThatFits(in: .horizontal) {
      chipRow(.whole)
      chipRow(.noHomeSymbol)
      chipRow(.noAlertsTitle)
      chipRow(.noRadarTitle)
    }
    // Bar buttons, and they stop growing where the bar's own do: past that three of them are three
    // ellipses. Pressing and holding one shows it large, as it does in a tab bar.
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    .padding(.horizontal, 16)
    .padding(.vertical, 6)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  /// - Parameter fit: what the radar page's row leaves out. On the other pages the name of the states is cut.
  private func chipRow(_ fit: WeatherMapChipFit) -> some View {
    HStack(spacing: 8) {
      WeatherMapChip(
        title: L10n.Weather.Weather.TitleMenu.alerts, symbol: "exclamationmark.triangle.fill",
        isOn: model.mapShowsAlerts, showsTitle: !isRadarPage || fit.showsAlertsTitle
      ) {
        model.mapShowsAlerts.toggle()
      }
      .accessibilityIdentifier("weather.map.alerts")
      // It stays while the page of a place just picked is being built.
      if screen.radar != .noCoordinate || model.build(for: screen.pageID) == nil {
        WeatherRadarChip(screen: screen, showsTitle: !isRadarPage || fit.showsRadarTitle, onTap: tapRadar)
      }
      if isRadarPage {
        if screen.radarPage?.offersWayHome == true {
          wayHome(showsSymbol: fit.showsHomeSymbol)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
      } else {
        WeatherMapChip(
          title: WeatherAreaMapCopy.selectionName(model.areaSelection(forPageID: screen.pageID)),
          symbol: "chevron.down", isOn: model.mapFocus == .states, symbolTrails: true
        ) {
          show(model.mapFocus == .states ? .list : .states)
        }
        .accessibilityIdentifier("weather.map.states")
      }
    }
  }

  /// "Back to Austin", while the place is off the screen or the map is far out. Sends nothing.
  private func wayHome(showsSymbol: Bool) -> some View {
    let isPhone = screen.pageID == WeatherPage.myLocationID
    return WeatherMapChip(
      title: L10n.Weather.Weather.Radar.backTo(screen.town ?? L10n.Weather.Weather.Place.thisLocation),
      symbol: showsSymbol ? (isPhone ? "location.fill" : "mappin") : nil, isOn: false
    ) {
      withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.showRadarHome() }
    }
    .accessibilityIdentifier("weather.map.recenter")
  }

  /// Brings back what the panel is about, once the map has been moved by hand. The radar page has its way back in
  /// the row over the map.
  @ViewBuilder
  private var recenterButton: some View {
    if camera.isHeld {
      Button {
        camera.recenter()
      } label: {
        Image(systemName: "scope")
          .font(.body.weight(.semibold))
          .frame(width: 44, height: 44)
          .liquidGlass(in: .circle)
          .contentShape(.circle)
      }
      .buttonStyle(.plain)
      .accessibilityLabel(L10n.Weather.Weather.Map.show(screen.framedName))
      .accessibilityIdentifier("weather.map.recenter")
    }
  }

  // MARK: - The panel's height

  private func heights(in available: CGFloat) -> WeatherMapPanelHeights {
    WeatherMapPanelHeights(available: available, peek: peekHeight)
  }

  private func radarHeights(in available: CGFloat, isWide: Bool) -> WeatherRadarPanelHeights {
    WeatherRadarPanelHeights(
      available: available, nominal: WeatherRadarPanelHeights.nominalHeader(rows: radarRows, at: dynamicTypeSize),
      // The card at the side grows and does not shrink.
      header: isWide ? header.taken : header.measured, tallestHeader: header.taken, details: details.taken,
      isAccessibilitySize: dynamicTypeSize.isAccessibilitySize
    )
  }

  /// The radar page is opened, or laid out for another text size. Another width reports itself.
  private func startHeightsAnew() {
    header.startAnew()
    details.startAnew()
  }

  private func panelHeight(in available: CGFloat, isWide: Bool, radar: WeatherRadarPanelHeights?) -> CGFloat {
    if isWide { return radar?.card ?? available - 12 }
    if let radar { return radar.height(isOpen: model.isRadarOpen, drag: drag) }
    let heights = heights(in: available)
    return min(max(heights.height(model.mapDetent) + drag, heights.peek - 20), max(available - 40, heights.peek))
  }

  /// Down to the header. The radar page's details are drawn from the first point of a drag upward.
  private func isFolded(isWide: Bool, height: CGFloat, peek: CGFloat) -> Bool {
    if isWide { return false }
    return isRadarPage ? !model.isRadarOpen && drag <= 0 : height < peek + 24
  }

  /// Where the panel was heading when it was let go, not where it was.
  private func release(_ predicted: CGFloat, in available: CGFloat, radar: WeatherRadarPanelHeights?) {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) {
      drag = 0
      if let radar {
        model.isRadarOpen = radar.release(from: model.isRadarOpen, predicted: predicted)
        return
      }
      let heights = heights(in: available)
      let target = heights.height(model.mapDetent) + predicted
      model.mapDetent = WeatherMapDetent.allCases.min {
        abs(heights.height($0) - target) < abs(heights.height($1) - target)
      } ?? .half
    }
  }

  /// The radar page's panel goes to one of its two heights also when the system took the drag away, which is no
  /// release: it would stay between the two. After a release there is nothing left to do.
  private func letGo() {
    guard isRadarPage, drag != 0 else { return }
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { drag = 0 }
  }

  /// The camera fits its box between the chips and the panel. A panel at full height covers the map,
  /// so the map stays as it was at half.
  private func padding(
    _ proxy: GeometryProxy, layout: WeatherMapLayout, radar: WeatherRadarPanelHeights?
  ) -> UIEdgeInsets {
    if radar != nil {
      // As much on every side as the shared map leaves at the top and at the left at least, so that the middle of
      // what the camera frames is the middle of the view.
      let edges = radarEdges(proxy, layout: layout)
      return UIEdgeInsets(
        top: edges.top + Self.viewMargin, left: edges.left + Self.viewMargin, bottom: edges.bottom + Self.viewMargin,
        right: edges.right + Self.viewMargin)
    }
    let top = proxy.safeAreaInsets.top + 60
    guard !layout.isWide else {
      return UIEdgeInsets(top: top, left: layout.panelWidth + 24, bottom: Self.switchHeight + 24, right: 24)
    }
    let detent = model.mapDetent == .full ? .half : model.mapDetent
    let bottom = heights(in: proxy.size.height).height(detent) + proxy.safeAreaInsets.bottom + 12
    return UIEdgeInsets(top: top, left: 16, bottom: bottom, right: 16)
  }

  private static let viewMargin: CGFloat = 20

  /// What lies over the map round the part the person sees with the radar panel resting.
  private func radarEdges(_ proxy: GeometryProxy, layout: WeatherMapLayout) -> UIEdgeInsets {
    var heights = radarHeights(in: proxy.size.height, isWide: layout.isWide)
    // The header on screen is another page's.
    if !isRadarPage { (heights.header, heights.tallestHeader) = (0, 0) }
    return WeatherRadarPanelHeights.edges(
      safeArea: UIEdgeInsets(
        top: proxy.safeAreaInsets.top, left: proxy.safeAreaInsets.leading, bottom: proxy.safeAreaInsets.bottom,
        right: proxy.safeAreaInsets.trailing
      ),
      layout: layout, panel: heights.camera
    )
  }

  /// That part, in the points of the map, which reaches past the safe area. Everything the radar page says is about it.
  private func radarView(_ proxy: GeometryProxy, layout: WeatherMapLayout) -> CGRect {
    let whole = CGSize(
      width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
      height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom)
    return CGRect(origin: .zero, size: whole).inset(by: radarEdges(proxy, layout: layout))
  }

  // MARK: - Actions

  private func show(_ focus: WeatherMapFocus) {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.showInPanel(focus) }
  }

  /// The Radar button: the page opens on the home view while the map stands where the app put it, and on what the map
  /// shows otherwise.
  private func tapRadar() {
    guard !isRadarPage else { return closeRadar() }
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) {
      model.tapRadarButton(isMapUntouched: camera.isUntouched(on: model.mapFocus))
    }
  }

  /// X, and the Radar button with its page open: back to the list, on the map as it is.
  private func closeRadar() {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) {
      model.closeRadar()
      camera.stay(on: subject)
    }
  }

  /// Show, under the Get button.
  private func showAskedRadar() {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.showAskedRadar() }
  }

  /// A tap on the map: the alert there.
  private func tapped(_ point: MeshWXCoordinate, list: WeatherMapList) {
    guard WeatherMapTap.counts(on: model.mapFocus, showsAlerts: model.mapShowsAlerts) else { return }
    Task {
      let hit = await Task.detached(priority: .userInitiated) {
        WeatherMapScene.hit(point, alerts: list.alerts, mapOnly: list.mapOnly, tables: .shared, geometry: .shared)
      }.value
      // Radar can have been opened meanwhile.
      guard WeatherMapTap.counts(on: model.mapFocus, showsAlerts: true) else { return }
      // Bare ground while an alert is open is the way back to the list, as it is on any map.
      if let hit {
        show(hit)
      } else if model.mapFocus != .list {
        show(.list)
      }
    }
  }
}

extension WeatherRadarPanelHeights {
  /// What lies over the map round the part the person sees (docs/MESHWX_UI.md §18.2): the bar, the resting panel or
  /// the one at the side, and the Now / Map switch. The buttons lie over that part.
  ///
  /// - Parameters:
  ///   - safeArea: of the whole map.
  ///   - panel: `camera`.
  static func edges(safeArea: UIEdgeInsets, layout: WeatherMapLayout, panel: CGFloat) -> UIEdgeInsets {
    var edges = safeArea
    if layout.isWide {
      // The panel has a margin of 6 on either side.
      edges.left += layout.panelWidth + 12
      edges.bottom += WeatherMapView.switchHeight
    } else {
      edges.bottom += panel
    }
    return edges
  }
}

/// What the row over the map gives up, one thing after another, until it fits: on the radar page the way home has
/// a town's name in it. The last step cuts that name.
private enum WeatherMapChipFit {
  case whole, noHomeSymbol, noAlertsTitle, noRadarTitle

  var showsHomeSymbol: Bool { self == .whole }
  var showsAlertsTitle: Bool { self == .whole || self == .noHomeSymbol }
  var showsRadarTitle: Bool { self != .noRadarTitle }
}

/// What of the radar is on the map, and on which.
private struct WeatherRadarCanvasKey: Equatable {
  /// Nil takes the radar off the map: with its page closed neither veil nor rain is drawn.
  var rest: WeatherRadarMosaic.Key?
  var film: WeatherRadarRun.Key?
  var mark: Int?
  var basemap: WeatherRadarPalette.Basemap
}

/// The map itself: the scenery, and the radar in a layer of its own.
///
/// On the radar page the map is the person's (docs/MESHWX_UI.md §18.2). The one way the app moves it is a trip the
/// model asks for, in `travel(to:)`. A map that comes to rest tells the model what it shows, and raises nothing.
private struct WeatherMapCanvas: View {
  let screen: WeatherPageScreen
  let key: WeatherMapSceneKey
  let basemap: WeatherRadarPalette.Basemap
  @Binding var camera: WeatherMapCamera
  let onTap: (MeshWXCoordinate) -> Void
  /// The part of the map the person sees over the resting radar panel, in the map's own points.
  let view: CGRect
  let fitPadding: UIEdgeInsets
  let ornamentMargin: CGFloat

  @State private var scenery: WeatherMapScenery?
  @State private var layer = WeatherRadarMapLayer()
  /// The marks of the run under way, or of the one Play would begin, made ahead.
  @State private var film: WeatherRadarFilm?
  /// The radar through the shared overlays, for `WeatherRadarMapLayer.Way.overlays` alone.
  @State private var overlays: [MapOverlay] = []

  private var model: WeatherToolModel { screen.model }
  private var player: WeatherRadarPlayer { model.radarPlayer }
  private var isRadarPage: Bool { model.mapFocus == .radar }

  /// The trip the model asks for, once it is known where it ends.
  private var trip: WeatherMapTrip? {
    guard isRadarPage, let trip = model.mapTrip, model.destination(of: trip) != nil else { return nil }
    return trip
  }

  var body: some View {
    let shapes = isRadarPage ? model.radarShapes : nil
    let run = isRadarPage ? player.run ?? screen.radarPage?.run : nil
    let drawn = WeatherRadarCanvasKey(
      rest: shapes?.key, film: film?.key, mark: film?.key == player.run?.key ? player.mark : nil, basemap: basemap)
    WeatherAlertMapView(
      drawing: scenery?.drawing(radar: overlays) ?? WeatherMapDrawing(), isInteractive: true, onTap: onTap,
      fitPadding: fitPadding, ornamentMargin: ornamentMargin, holdsCamera: camera.isHeld,
      frameRequest: camera.frameRequest,
      onUserCameraMove: {
        camera.moved()
        model.radarMoveBegan()
      },
      spot: isRadarPage ? camera.destination?.spot(in: view.size) : nil, layer: layer, framesDrawing: !isRadarPage,
      // The shared map reports a rest at once and the beginning of a gesture a turn later, so this waits a turn too: a
      // gesture that is over within one would otherwise end before it began. A camera set within the report would
      // count as the person's own.
      onSettle: { ground in DispatchQueue.main.async { settled(on: ground) } }
    )
    .onAppear {
      layer.view = view
      model.readRadarGround = { [weak layer] in layer?.ground() }
      // Only a map made anew has to be taken to what was left. One that was under a pushed screen or another tab still
      // stands there, turned and tilted as the person has it.
      if layer.mapView == nil { model.resumeRadarMap() }
    }
    .onChange(of: view) {
      layer.view = view
      // A map that stays where it is shows other ground in another room. One the app has placed is framed anew in
      // another size of the whole map, and comes to rest once more.
      DispatchQueue.main.async { readGround() }
    }
    .onChange(of: isRadarPage) { _, isOpen in
      // Opened on a map that stays: there is no rest to wait for.
      if isOpen, model.mapTrip == nil { readGround() }
    }
    .onChange(of: trip, initial: true) { _, trip in
      if let trip, let destination = model.destination(of: trip) { travel(to: destination) }
    }
    .onChange(of: drawn, initial: true) { _, drawn in draw(drawn, shapes) }
    .task(id: run?.key) {
      guard let run else {
        film = nil
        return
      }
      let made = await Task.detached(priority: .userInitiated) { WeatherRadarFilm(run) }.value
      if !Task.isCancelled { film = made }
    }
    .task(id: key) {
      let key = key
      let made = await Task.detached(priority: .userInitiated) {
        if !MeshWXGeometry.shared.isLoaded { await MeshWXGeometry.shared.preload() }
        return WeatherMapScene.make(key, tables: .shared, geometry: .shared)
      }.value
      guard !Task.isCancelled else { return }
      scenery = made
      // In the same update, so the map frames the new drawing and never the old one first. The radar page's
      // frames nothing.
      camera.landed(made.subject)
    }
    .task(id: player.isPlaying) { await play() }
  }

  // MARK: - Where the map is

  /// The map came to rest, whoever moved it.
  private func settled(on ground: WeatherRadarGround?) {
    camera.settled()
    guard isRadarPage else { return }
    if camera.trip == nil {
      guard let ground else { return }
      if camera.isUnderWay {
        // The end of the turn before the trip, or of the trip before this one.
        guard isThere(ground) else { return }
        camera.arrived()
      }
      model.radarCameToRest(on: ground)
    } else if !camera.isTurning {
      // It was asked for while the map drifted.
      setOut()
    }
  }

  /// The ground on screen without a rest to tell of it. A map on a trip comes to rest.
  private func readGround() {
    guard isRadarPage, model.mapTrip == nil, camera.trip == nil, !camera.isUnderWay,
          let ground = layer.ground() else { return }
    model.radarCameToRest(on: ground, atOnce: true)
    if camera.isMoving { model.radarMoveBegan() }
  }

  /// The one place the app moves the radar page's map.
  private func travel(to destination: WeatherMapCamera.Destination) {
    camera.plan(destination)
    model.radarSetsOut(for: .flat(destination.spot(in: view.size), size: view.size))
    if !camera.isMoving { setOut() }
  }

  /// Turns the map north up and flat, if it is not, and then goes. A touch meanwhile ends the trip.
  private func setOut() {
    let number = camera.trips
    camera.turn()
    layer.straighten { isStraight in
      guard camera.trips == number, camera.trip != nil else { return }
      if isStraight {
        let start = layer.ground()
        camera.go()
        Task { await watchTrip(from: start) }
      } else {
        camera.drop()
        if let ground = layer.ground() { model.radarCameToRest(on: ground) }
      }
    }
  }

  /// The map shows what it was taken to, to within what nobody sees.
  private func isThere(_ ground: WeatherRadarGround) -> Bool {
    guard let spot = camera.destination?.spot(in: layer.view.size) else { return true }
    let scale = spot.pointsPerDegree
    let up = WeatherRadarMercator.up(ground.middle.latitude) - WeatherRadarMercator.up(spot.middle.latitude)
    let aside = (ground.middle.longitude - spot.middle.longitude).remainder(dividingBy: 360)
    return hypot(up, aside) * scale < 2 && abs(ground.pointsPerDegree / scale - 1) < 0.01
  }

  /// Ends a trip that no rest at its destination ends: the map was there already, a touch has stopped it, or the
  /// destination cannot be framed. It is over once the map stands still, and one that has not moved yet is given a
  /// second to set out.
  private func watchTrip(from start: WeatherRadarGround?) async {
    let number = camera.trips
    var last = start
    for look in 1... {
      try? await Task.sleep(for: .milliseconds(300))
      guard camera.trips == number, camera.isUnderWay else { return }
      let ground = layer.ground()
      let isStill = ground == last && (ground != start || look > 3)
      last = ground
      guard isStill || ground.map(isThere) == true else { continue }
      camera.arrived()
      if isRadarPage, let ground { model.radarCameToRest(on: ground) }
      return
    }
  }

  // MARK: - What is on it

  private func draw(_ drawn: WeatherRadarCanvasKey, _ shapes: WeatherRadarShapes?) {
    if WeatherRadarMapLayer.way == .overlays {
      let blocks = drawn.mark.flatMap { mark in film.map { $0.marks[mark].blocks } } ?? shapes?.blocks
      overlays = blocks.map { WeatherRadarDrawing.mapOverlays($0, on: drawn.basemap) } ?? []
      return
    }
    guard let shapes else { return layer.clear() }
    layer.show(on: drawn.basemap)
    layer.show(rest: shapes)
    // Off the marks before they are emptied, and on them once they are there.
    if drawn.mark == nil { layer.show(mark: nil) }
    layer.prepare(film)
    layer.show(mark: drawn.mark)
  }

  /// One mark after another until paused. A run is fixed, and a move of the map does not stop it.
  private func play() async {
    while !Task.isCancelled, player.isPlaying {
      try? await Task.sleep(for: .seconds(player.seconds))
      // The panel never tells the time of a mark that is not on the map. The shared overlays wait for the map to rest.
      while !Task.isCancelled, player.isPlaying,
            film?.key != player.run?.key || (WeatherRadarMapLayer.way == .overlays && camera.isMoving) {
        try? await Task.sleep(for: .milliseconds(50))
      }
      guard !Task.isCancelled else { return }
      player.advance()
    }
  }
}

/// Keeps what scrolls inside the radar page's card at the side of the map: a scroll view draws on into the safe area
/// under it.
private struct WeatherRadarCardClip: Shape {
  let isOn: Bool

  func path(in rect: CGRect) -> Path {
    isOn ? RoundedRectangle(cornerRadius: 28, style: .continuous).path(in: rect) : Path(rect.insetBy(dx: -1000, dy: -1000))
  }
}

/// The Radar button over the map, lit while its page is open. A view of its own, so that a step of the loop redraws it
/// alone.
private struct WeatherRadarChip: View {
  let screen: WeatherPageScreen
  let showsTitle: Bool
  let onTap: () -> Void

  var body: some View {
    let model = screen.model
    let isOpen = model.mapFocus == .radar
    WeatherMapChip(
      title: L10n.Weather.Weather.Radar.title, symbol: "cloud.rain.fill", isOn: isOpen, showsTitle: showsTitle,
      action: onTap
    )
    .accessibilityValue(isOpen ? WeatherCopy.radarHeader(
      page: screen.radarPage, run: model.radarPlayer.run, mark: model.radarPlayer.mark, isSpoken: true, now: screen.now,
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    ).text : "")
    .accessibilityIdentifier("weather.map.radar")
  }
}

/// One of the buttons over the map.
private struct WeatherMapChip: View {
  let title: String
  let symbol: String?
  let isOn: Bool
  /// Off, only the symbol is seen. The name stays for VoiceOver.
  var showsTitle = true
  var symbolTrails = false
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      HStack(spacing: 6) {
        if let symbol, !symbolTrails { Image(systemName: symbol) }
        if showsTitle {
          Text(title)
            .lineLimit(1)
        }
        if let symbol, symbolTrails { Image(systemName: symbol).font(.caption2.weight(.bold)) }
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
      if let symbol { Label(title, systemImage: symbol) } else { Text(title) }
    }
    .accessibilityLabel(title)
    .accessibilityAddTraits(isOn ? .isSelected : [])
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
  /// The place's name without its state, "Austin".
  var town: String? {
    placeName.map { String($0.prefix { $0 != "," }) }
  }

  /// What the map frames, for the button that frames it: the alert that is open, else the chosen states.
  var framedName: String {
    switch model.mapFocus {
    case let .alert(identity): WeatherFormatting.eventName(identity.event, tables: .shared)
    case let .mapOnly(event, _): WeatherFormatting.eventName(event, tables: .shared)
    case .list, .states, .radar: WeatherAreaMapCopy.selectionName(model.areaSelection(forPageID: pageID))
    }
  }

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

/// The map's refresh, in Now's place and with Now's manners: it always answers a tap. While the radar page
/// is open it speaks for that page's own ask (`WeatherMapRefreshTap`).
struct WeatherMapRefreshButton: View {
  let screen: WeatherPageScreen

  var body: some View {
    let model = screen.model
    let isRadarPage = model.mapFocus == .radar
    let request = isRadarPage ? nil : screen.mapRefresh.request
    let aim = isRadarPage ? screen.radarPage?.aim : nil
    Button {
      Task { await model.tapMapRefresh(on: screen) }
    } label: {
      WeatherRefreshIcon(isBusy: screen.isMapRefreshBusy)
    }
    .disabled(!screen.isMapRefreshEnabled)
    // On the radar page it is the Get button, and says what that costs.
    .accessibilityLabel(aim.map(WeatherCopy.radarGetSpoken) ?? L10n.Weather.Weather.Update.button)
    .accessibilityValue(value(request))
    .accessibilityIdentifier("weather.map.refresh")
  }

  /// On the radar page what the line under the Get button says.
  private func value(_ request: WeatherRequest?) -> String {
    if screen.model.mapFocus == .radar, let line = screen.radarAskLineText { return line.text }
    return request.flatMap { screen.model.statusText(for: $0, source: screen.sourceName) } ?? ""
  }
}
