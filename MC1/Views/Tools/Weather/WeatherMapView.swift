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
  /// The buttons over the map, down to the room.
  static let top: CGFloat = 60
  /// Between the panel and the room, for the map's own credits.
  static let credits: CGFloat = 36
  /// The least height of the room that is left between the two.
  static let leastRoom: CGFloat = 200

  var available: CGFloat
  /// The header as it is without a line longer than it reserves room for. The camera goes by this, so that no
  /// answer moves the map.
  var nominal: CGFloat
  /// The header as it is laid out, 0 before it has been.
  var header: CGFloat
  /// The tallest header since the page was opened at this text size and width.
  var tallestHeader: CGFloat = 0
  /// The details as they are laid out, 0 when there are none.
  var details: CGFloat = 0
  var isAccessibilitySize = false

  var hasDetails: Bool { details > 0 }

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
    guard hasDetails else { return resting }
    let whole = (header > 0 ? header : nominal) + details + WeatherMapView.switchHeight
    return max(resting, min(whole, isAccessibilitySize ? available - 56 : most))
  }

  /// What the camera takes for the height of the panel.
  func camera(isOpen: Bool) -> CGFloat {
    if isAccessibilitySize { return capped(over: max(tallestHeader, header) > 0 ? max(tallestHeader, header) : nominal) }
    let resting = nominal + WeatherMapView.switchHeight
    return isOpen && hasDetails ? max(resting, min(resting + details, most)) : resting
  }

  /// The panel under the finger: from one height to the other, so that nothing blank is pulled up.
  func height(isOpen: Bool, drag: CGFloat) -> CGFloat {
    min(max((isOpen ? open : resting) + drag, resting), open)
  }

  /// Whether the panel is open after a drag: at the height nearer to where it was heading.
  func release(from isOpen: Bool, predicted: CGFloat) -> Bool {
    guard hasDetails else { return false }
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

/// What a tap on the Radar button over the map does. Turning radar off takes a tap with its page open, so
/// closing the page never loses the layer and one tap brings the page back.
enum WeatherRadarButtonTap: Equatable {
  case turnOn, openPage, turnOff

  /// The button is lit while there is something of the radar to see: its page, or a picture on the map.
  static func isLit(isOn: Bool, isPageOpen: Bool, hasPicture: Bool) -> Bool {
    isPageOpen || (isOn && hasPicture)
  }

  static func make(isOn: Bool, isPageOpen: Bool) -> WeatherRadarButtonTap {
    guard isOn else { return .turnOn }
    return isPageOpen ? .turnOff : .openPage
  }
}

/// Whether a tap on the map itself does anything.
enum WeatherMapTap {
  /// On the radar page none does: a stray one on an alert would take the page and its frame away.
  static func counts(on focus: WeatherMapFocus, showsAlerts: Bool) -> Bool {
    showsAlerts && focus != .radar
  }
}

/// What a tap on the round refresh button does. On the radar page it is the page's own ask, at every height
/// of the panel; it never asks for the alert map from there.
enum WeatherMapRefreshTap: Equatable {
  /// No position, so no square to ask for: says why. Sends nothing.
  case sayNoPlace
  case askRadar
  /// The alert list or the map of the chosen states.
  case asToday

  static func make(isRadarPage: Bool, hasPage: Bool) -> WeatherMapRefreshTap {
    guard isRadarPage else { return .asToday }
    return hasPage ? .askRadar : .sayNoPlace
  }
}

/// The tool's **Map** (docs/MESHWX_UI.md §23): one map, one list.
///
/// The map fills the screen; a panel over its foot holds the list of alerts in the chosen states, and
/// becomes the alert, the state picker or the radar page when one is asked for. Nothing here pushes a
/// screen, and the map frames whatever the panel is about, in the part of it the panel leaves free.
///
/// The body works out the whole alert list, so it never reads the radar's player: a step of the loop would
/// do that again. The canvas, the Radar button and the panel's header line read it.
struct WeatherMapView: View {
  @Environment(\.appTheme) private var theme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let screen: WeatherPageScreen
  let onOpenNotifications: () -> Void

  @State private var camera = WeatherMapCamera()
  /// Where the map is, for the Radar button and the canvas. Written each time the map comes to rest, so the
  /// body never reads it.
  @State private var watch = WeatherMapRestWatch()
  /// The panel's header as it is laid out.
  @State private var headerHeight: CGFloat = 0
  /// The tallest header since the radar page was opened at this text size and width.
  @State private var tallestHeader: CGFloat = 0
  /// The radar page's details as they are laid out, 0 when there are none.
  @State private var detailsHeight: CGFloat = 0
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
    let page = screen.radarPage
    let layer = WeatherMapRadarLayer.make(
      page: page, isOn: model.mapShowsRadar, isPageOpen: model.mapFocus == .radar
    )
    GeometryReader { proxy in
      let layout = WeatherMapLayout.make(
        size: proxy.size,
        wholeHeight: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom,
        nominal: WeatherRadarPanelHeights.nominalHeader(rows: 1, at: dynamicTypeSize)
      )
      let isWide = layout.isWide
      let radarHeights = isRadarPage ? radarHeights(in: proxy.size.height) : nil
      let height = panelHeight(in: proxy.size.height, isWide: isWide, radar: radarHeights)
      let padding = padding(proxy, layout: layout, radar: radarHeights)
      ZStack(alignment: isWide ? .topLeading : .bottom) {
        WeatherRadarRowMeter(
          source: screen.sourceName, width: (isWide ? layout.panelWidth : proxy.size.width) - 40,
          onRows: { radarRows = $0 }
        )

        WeatherMapCanvas(
          screen: screen, key: sceneKey(list, layer: layer), layer: layer, loop: page?.loop ?? .empty,
          camera: $camera, watch: $watch, onTap: { tapped($0, list: list) }, fitPadding: padding,
          ornamentMargin: isWide
            ? Self.switchHeight : min(height, radarHeights.map { max($0.most, $0.resting) } ?? proxy.size.height * 0.6) + 8
        )
        .ignoresSafeArea()
        .accessibilityIdentifier("weather.map")

        scrim(proxy.safeAreaInsets.top + 34)
        chips(hasPicture: layer?.picture != nil) { tapRadar(proxy, layout: layout, padding: padding) }
          .padding(.leading, isWide ? layout.panelWidth + 12 : 0)
          .frame(maxHeight: .infinity, alignment: .top)

        if !isRadarPage, isWide || model.mapDetent != .full {
          recenterButton(drawsRadar: layer != nil)
            .padding(.trailing, 16)
            .padding(.bottom, (isWide ? Self.switchHeight : height) + 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }

        WeatherMapPanel(
          screen: screen, list: list, isWide: isWide,
          isFolded: isFolded(isWide: isWide, height: height, peek: heights(in: proxy.size.height).peek),
          onOpenNotifications: onOpenNotifications, onHeaderHeight: measured(header:),
          onDetailsHeight: { detailsHeight = $0 },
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
      // Also when a square without details folds them, which nobody's tap animates.
      .animation(reduceMotion ? nil : .snappy(duration: 0.3), value: model.isRadarOpen)
      .onChange(of: isWide || model.isRadarOpen, initial: true) { _, isShown in
        model.areRadarDetailsShown = isShown
      }
      .onChange(of: proxy.size.width) { tallestHeader = 0 }
    }
    .onChange(of: isRadarPage) {
      tallestHeader = 0
      drag = 0
    }
    .onChange(of: dynamicTypeSize) { tallestHeader = 0 }
    .onAppear { model.isMapOnScreen = true }
    .onDisappear {
      model.isMapOnScreen = false
      model.radarPlayer.pause()
    }
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        WeatherMapRefreshButton(screen: screen)
      }
    }
    // The square a page shows is written down once shown, so a picture that arrives cannot move it.
    .onChange(
      of: WeatherRadarSettleKey(
        pageID: screen.pageID, isOn: model.mapShowsRadar, square: model.radarSquare(forPageID: screen.pageID),
        place: screen.place?.coordinate
      ),
      initial: true
    ) { _, key in
      if key.isOn { model.settleRadarSquare(forPageID: key.pageID) }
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

  private func sceneKey(_ list: WeatherMapList, layer: WeatherMapRadarLayer?) -> WeatherMapSceneKey {
    WeatherMapSceneKey(
      alerts: list.alerts, mapOnly: list.mapOnly, isMapOld: list.isMapOld(now: screen.now),
      selection: model.areaSelection(forPageID: screen.pageID), showsAlerts: model.mapShowsAlerts,
      // The radar page's alerts go over the radar from the start, also while its place is being built.
      drawsRadar: layer != nil || isRadarPage, radarSquare: isRadarPage ? nil : layer?.outline, place: screen.place,
      subject: subject
    )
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
  private func chips(hasPicture: Bool, onRadar: @escaping () -> Void) -> some View {
    ViewThatFits(in: .horizontal) {
      chipRow(.whole, hasPicture: hasPicture, onRadar: onRadar)
      chipRow(.noHomeSymbol, hasPicture: hasPicture, onRadar: onRadar)
      chipRow(.noAlertsTitle, hasPicture: hasPicture, onRadar: onRadar)
      chipRow(.noRadarTitle, hasPicture: hasPicture, onRadar: onRadar)
    }
    // Bar buttons, and they stop growing where the bar's own do: past that three of them are three
    // ellipses. Pressing and holding one shows it large, as it does in a tab bar.
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    .padding(.horizontal, 16)
    .padding(.vertical, 6)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  /// - Parameter fit: what the radar page's row leaves out. On the other pages the name of the states is cut.
  private func chipRow(_ fit: WeatherMapChipFit, hasPicture: Bool, onRadar: @escaping () -> Void) -> some View {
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
        WeatherRadarChip(
          screen: screen, hasPicture: hasPicture, showsTitle: !isRadarPage || fit.showsRadarTitle, onTap: onRadar
        )
      }
      if isRadarPage {
        if model.radarLook(forPageID: screen.pageID)?.offersWayHome == true {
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

  /// "Back to Austin", while the frame is somewhere else or the map is far out. Sends nothing.
  private func wayHome(showsSymbol: Bool) -> some View {
    let isPhone = screen.pageID == WeatherPage.myLocationID
    return WeatherMapChip(
      title: L10n.Weather.Weather.Radar.backTo(screen.town ?? L10n.Weather.Weather.Place.thisLocation),
      symbol: showsSymbol ? (isPhone ? "location.fill" : "mappin") : nil, isOn: false
    ) {
      withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { _ = model.showRadarHome() }
    }
    .accessibilityIdentifier("weather.map.recenter")
  }

  /// Brings back what the panel is about, once the map has been moved by hand. The radar page has its way back in
  /// the row over the map.
  @ViewBuilder
  private func recenterButton(drawsRadar: Bool) -> some View {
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
      .accessibilityLabel(L10n.Weather.Weather.Map.show(screen.framedName(drawsRadar: drawsRadar)))
      .accessibilityIdentifier("weather.map.recenter")
    }
  }

  // MARK: - The panel's height

  private func heights(in available: CGFloat) -> WeatherMapPanelHeights {
    WeatherMapPanelHeights(available: available, peek: peekHeight)
  }

  private func radarHeights(in available: CGFloat) -> WeatherRadarPanelHeights {
    WeatherRadarPanelHeights(
      available: available, nominal: WeatherRadarPanelHeights.nominalHeader(rows: radarRows, at: dynamicTypeSize),
      header: headerHeight, tallestHeader: tallestHeader, details: screen.hasRadarDetails ? detailsHeight : 0,
      isAccessibilitySize: dynamicTypeSize.isAccessibilitySize
    )
  }

  private func measured(header height: CGFloat) {
    headerHeight = height
    tallestHeader = max(tallestHeader, height)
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
  /// release: it would stay over the frame. After a release there is nothing left to do.
  private func letGo() {
    guard isRadarPage, drag != 0 else { return }
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { drag = 0 }
  }

  /// The camera fits its box between the chips and the panel. A panel at full height covers the map,
  /// so the map stays as it was at half.
  private func padding(
    _ proxy: GeometryProxy, layout: WeatherMapLayout, radar: WeatherRadarPanelHeights?
  ) -> UIEdgeInsets {
    if let radar { return radarPadding(proxy, layout: layout, panel: radar.camera(isOpen: model.isRadarOpen)) }
    let top = proxy.safeAreaInsets.top + 60
    guard !layout.isWide else {
      return UIEdgeInsets(top: top, left: layout.panelWidth + 24, bottom: Self.switchHeight + 24, right: 24)
    }
    let detent = model.mapDetent == .full ? .half : model.mapDetent
    let bottom = heights(in: proxy.size.height).height(detent) + proxy.safeAreaInsets.bottom + 12
    return UIEdgeInsets(top: top, left: 16, bottom: bottom, right: 16)
  }

  /// The edges of the radar page's room, all of them past the safe area, so that the frame and the map go by
  /// the same ones.
  private func radarPadding(_ proxy: GeometryProxy, layout: WeatherMapLayout, panel: CGFloat) -> UIEdgeInsets {
    WeatherRadarPanelHeights.padding(
      safeArea: UIEdgeInsets(
        top: proxy.safeAreaInsets.top, left: proxy.safeAreaInsets.leading, bottom: proxy.safeAreaInsets.bottom,
        right: proxy.safeAreaInsets.trailing
      ),
      layout: layout, panel: panel
    )
  }

  // MARK: - Actions

  private func show(_ focus: WeatherMapFocus) {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.showInPanel(focus) }
  }

  /// The Radar button (`WeatherToolModel.openRadar(on:camera:watch:resting:present:)`).
  private func tapRadar(_ proxy: GeometryProxy, layout: WeatherMapLayout, padding: UIEdgeInsets) {
    guard WeatherRadarButtonTap.make(isOn: model.mapShowsRadar, isPageOpen: isRadarPage) != .turnOff else {
      model.mapShowsRadar = false
      closeRadar()
      return
    }
    // The header on screen is another page's.
    var resting = radarHeights(in: proxy.size.height)
    (resting.header, resting.tallestHeader) = (0, 0)
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) {
      model.openRadar(
        on: screen.pageID, camera: camera, watch: watch,
        resting: radarPadding(proxy, layout: layout, panel: resting.camera(isOpen: false)), present: padding)
    }
  }

  /// X, and the Radar button with its page open: back to the list, on the map as it is.
  private func closeRadar() {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) {
      model.closeRadar(on: screen.pageID, camera: &camera, watch: &watch)
    }
  }

  /// Show, under the Get button.
  private func showAskedRadar() {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { _ = model.showAskedRadar() }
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
  /// The edges of the radar page's room (docs/MESHWX_UI.md §18.2).
  ///
  /// - Parameters:
  ///   - safeArea: of the whole map.
  ///   - panel: `camera(isOpen:)`.
  static func padding(safeArea: UIEdgeInsets, layout: WeatherMapLayout, panel: CGFloat) -> UIEdgeInsets {
    let top = safeArea.top + Self.top
    guard !layout.isWide else {
      return UIEdgeInsets(
        top: top, left: safeArea.left + layout.panelWidth + 24, bottom: WeatherMapView.switchHeight + 24,
        right: safeArea.right + 24
      )
    }
    return UIEdgeInsets(
      // The least the shared map leaves at the left.
      top: top, left: safeArea.left + 20, bottom: panel + safeArea.bottom + credits, right: safeArea.right + 16
    )
  }
}

extension WeatherRadarLook {
  /// The way back to the place is worth a button: the frame is somewhere else, or the map is far out.
  var offersWayHome: Bool { !isHome || isFar }
}

/// What the row over the map gives up, one thing after another, until it fits: on the radar page the way home has
/// a town's name in it. The last step cuts that name.
private enum WeatherMapChipFit {
  case whole, noHomeSymbol, noAlertsTitle, noRadarTitle

  var showsHomeSymbol: Bool { self == .whole }
  var showsAlertsTitle: Bool { self == .whole || self == .noHomeSymbol }
  var showsRadarTitle: Bool { self != .noRadarTitle }
}

/// When what the radar is about has to be written down: on another page, when radar comes on, and when the
/// place moves. The page id counts by itself, since two places can share a square.
private struct WeatherRadarSettleKey: Equatable {
  var pageID: String
  var isOn: Bool
  var square: MeshWXRadarTile?
  var place: MeshWXCoordinate?
}

/// The pictures of a loop to draw ahead, and in which line.
private struct WeatherMapLoopKey: Equatable {
  var frames: [WeatherStoredRadarTile]
  var isBox: Bool
}

/// The map itself: the scenery and the rain, drawn apart and put on the map together.
private struct WeatherMapCanvas: View {
  let screen: WeatherPageScreen
  let key: WeatherMapSceneKey
  /// The radar at rest, with the newest picture.
  let layer: WeatherMapRadarLayer?
  /// The last hour of the page's square.
  let loop: WeatherRadarLoop
  @Binding var camera: WeatherMapCamera
  /// Only closures and the label read it.
  @Binding var watch: WeatherMapRestWatch
  let onTap: (MeshWXCoordinate) -> Void
  let fitPadding: UIEdgeInsets
  let ornamentMargin: CGFloat

  @State private var scenery: WeatherMapScenery?
  /// The radar on the map. Until the next picture is ready, this one stays.
  @State private var radar: [MapOverlay]?
  /// `layer` as last drawn.
  @State private var still: [MapOverlay]?
  /// The pictures of the last hour by square and minute, each drawn once: a step only swaps them.
  @State private var pictures: [MeshWXRadarTile: [UInt32: [MapOverlay]]] = [:]
  /// Of the whole map.
  @State private var size = CGSize.zero
  /// Raised when the map comes to rest with the person's gesture still to be judged.
  @State private var rests = 0
  /// Raised when that has not been judged in good time.
  @State private var overdue = 0
  /// Raised when the map has rested for long enough after a gesture.
  @State private var waited = 0
  /// Raised when a move of the app's own has brought no rest in good time.
  @State private var glided = 0

  private var motion: WeatherRadarMotion { screen.model.radarMotion }
  /// What the map frames, with the radar page open and its place built. Worked out from the look each time, so
  /// that none is left behind when the page is closed.
  private var course: WeatherRadarCourse {
    let look = key.subject.focus == .radar && screen.model.mapFocus == .radar
      ? screen.model.radarLook(forPageID: screen.pageID) : nil
    return WeatherRadarCourse(
      target: look.map(WeatherMapTarget.init), pageID: screen.pageID, openings: key.subject.openings, cuts: motion.cuts,
      padding: fitPadding, size: size
    )
  }

  private var player: WeatherRadarPlayer { screen.model.radarPlayer }

  var body: some View {
    let position = player.position(in: loop)
    let isRadarPage = key.subject.focus == .radar
    let isLoopInUse = layer != nil && loop.canPlay && (isRadarPage || position != nil)
    let course = course
    // While the person has the map, and until it goes to the square, a change of the room moves nothing.
    let isSteered = motion.phase == .gliding || motion.phase == .still
    let ahead = WeatherMapLoopKey(frames: isLoopInUse ? loop.frames : [], isBox: layer?.isBox ?? false)
    WeatherAlertMapView(
      // Alerts drawn to go over the radar reach the map with all of its overlays, empty ones if the
      // cells are not ready: one made later would be stacked over the alerts.
      drawing: scenery?.drawing(radar: radar ?? WeatherRadarDrawing.mapOverlays(nil)) ?? WeatherMapDrawing(),
      isInteractive: true, onTap: onTap, fitPadding: fitPadding, ornamentMargin: ornamentMargin,
      holdsCamera: camera.isHeld, frameRequest: camera.frameRequest,
      onUserCameraMove: {
        watch.began(camera: camera)
        if !camera.isHeld || camera.isParked { camera.moved() }
        if isRadarPage { motion.beginMoving() }
      },
      // Also after the app's own moves, so it chooses nothing by itself. The shared map reports a rest at once
      // and the beginning of a gesture a turn later, so this waits a turn too: a gesture that is over within
      // one would otherwise end before it began.
      onSettle: { room in DispatchQueue.main.async { settled(room, padding: fitPadding) } },
      onUserCameraSettle: followMap, target: isSteered ? course.target : nil, framesTargetOnly: isRadarPage,
      onTargetFrame: { motion.glide() }, locksNorth: true, allowsPitch: false
    )
    .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
    .overlay {
      if let target = course.target {
        WeatherRadarFrameView(screen: screen, target: target, course: course, watch: $watch)
      }
    }
    .onAppear { motion.steer(from: nil, to: course, camera: &camera) }
    .onChange(of: course) { old, new in motion.steer(from: old, to: new, camera: &camera) }
    .task(id: rests) {
      guard rests > 0 else { return }
      try? await Task.sleep(for: WeatherRadarMotion.overdue)
      if !Task.isCancelled { overdue += 1 }
    }
    // From here and not from the tasks, which keep the values they started with.
    .onChange(of: overdue) {
      if motion.phase == .moving { followMap() }
    }
    .task(id: motion.waits) {
      guard motion.phase == .waiting else { return }
      try? await Task.sleep(for: WeatherRadarMotion.wait)
      if !Task.isCancelled { waited += 1 }
    }
    .onChange(of: waited) {
      if motion.endWait(course: course, watch: watch, camera: &camera) { land() }
    }
    .task(id: motion.glides) {
      guard motion.phase == .gliding else { return }
      try? await Task.sleep(for: WeatherRadarMotion.overdue)
      if !Task.isCancelled { glided += 1 }
    }
    .onChange(of: glided) { endGlide() }
    .task(id: key) {
      let key = key
      let made = await Task.detached(priority: .userInitiated) {
        if !MeshWXGeometry.shared.isLoaded { await MeshWXGeometry.shared.preload() }
        return WeatherMapScene.make(key, tables: .shared, geometry: .shared)
      }.value
      guard !Task.isCancelled else { return }
      // Made before the page of its place was built: the drawing with the place follows.
      guard screen.model.isCurrent(made.subject) else { return }
      scenery = made
      // In the same update, so the map frames the new drawing and never the old one first. The radar page's
      // frames nothing.
      camera.landed(made.subject)
    }
    .task(id: layer) {
      let layer = layer
      let made = await Task.detached(priority: .userInitiated) {
        WeatherMapRadarOverlays(overlays: WeatherRadarDrawing.mapOverlays(layer))
      }.value
      guard !Task.isCancelled else { return }
      still = made.overlays
      showPicture()
    }
    .task(id: ahead) {
      let (frames, isBox) = (ahead.frames, ahead.isBox)
      let made = await Task.detached(priority: .userInitiated) {
        frames.map { frame in
          let layer = WeatherMapRadarLayer(outline: frame.tile, isBox: isBox, picture: frame.radar)
          return (frame.takenMinutes, WeatherMapRadarOverlays(overlays: WeatherRadarDrawing.mapOverlays(layer)))
        }
      }.value
      guard !Task.isCancelled else { return }
      pictures = frames.first.map {
        [$0.tile: Dictionary(uniqueKeysWithValues: made.map { ($0, $1.overlays) })]
      } ?? [:]
      showPicture()
    }
    .onChange(of: position) { showPicture() }
    .task(id: player.isPlaying) { await play() }
  }

  /// The map came to rest, whoever moved it.
  private func settled(_ room: WeatherRadarRoom, padding: UIEdgeInsets) {
    watch.settled(room, padding: padding)
    switch motion.phase {
    case .moving: rests += 1
    case .waiting: motion.beginWaiting()
    // A turn later: a finger that catches the map ends the move, and its gesture is reported right after.
    case .gliding: DispatchQueue.main.async { endGlide() }
    case .still: break
    }
  }

  /// The person's gesture came to rest: the radar page's square follows it, and the map waits before it goes
  /// there. With another gesture begun meanwhile, that one's rest decides.
  private func followMap() {
    guard !watch.isMoving else { return }
    let rest = watch.userSettled(camera: camera, subject: key.subject)
    guard key.subject.focus == .radar else { return }
    screen.model.followMap(rest, forPageID: screen.pageID)
  }

  private func endGlide() {
    if motion.endGlide(course: course, watch: watch, camera: &camera) { land() }
  }

  private func land() {
    screen.model.radarCameToRest(forPageID: screen.pageID)
  }

  /// Puts the picture the player is on over the scenery, or the newest at rest. It reads the player and the
  /// page through the model, since it also runs from tasks that keep the values they started with.
  private func showPicture() {
    guard let page = screen.radarPage, let position = player.position(in: page.loop) else {
      radar = still
      return
    }
    if let picture = pictures[page.square]?[position] { radar = picture }
  }

  /// One picture after another until paused. The hour can change while it plays, so each turn reads it again.
  private func play() async {
    while !Task.isCancelled, player.isPlaying {
      let loop = screen.radarPage?.loop ?? .empty
      if let strip = WeatherRadarStrip(loop: loop), let position = player.position(in: loop) {
        try? await Task.sleep(for: .seconds(strip.seconds(for: position)))
        guard !Task.isCancelled, player.isPlaying else { return }
      }
      player.advance(loop: screen.radarPage?.loop ?? .empty)
    }
  }
}

/// Carries overlays out of the task that makes them. `@unchecked Sendable` for the reason
/// ``WeatherMapDrawing`` is.
private struct WeatherMapRadarOverlays: @unchecked Sendable {
  let overlays: [MapOverlay]
}

/// Keeps what scrolls inside the radar page's card at the side of the map: a scroll view draws on into the safe area
/// under it.
private struct WeatherRadarCardClip: Shape {
  let isOn: Bool

  func path(in rect: CGRect) -> Path {
    isOn ? RoundedRectangle(cornerRadius: 28, style: .continuous).path(in: rect) : Path(rect.insetBy(dx: -1000, dy: -1000))
  }
}

/// The Radar button over the map: the time of the picture on the map while its page is closed, and "Radar" with
/// the page open and when there is no picture. A view of its own, so that a step of the loop redraws it alone.
private struct WeatherRadarChip: View {
  let screen: WeatherPageScreen
  let hasPicture: Bool
  let showsTitle: Bool
  let onTap: () -> Void

  var body: some View {
    let model = screen.model
    let page = screen.radarPage
    let isPageOpen = model.mapFocus == .radar
    let shown = model.radarPlayer.position(in: page?.loop ?? .empty)
    let label = WeatherCopy.radarButton(
      isOn: model.mapShowsRadar, isPageOpen: isPageOpen, page: page, shown: shown, now: screen.now,
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )
    let header = WeatherCopy.radarHeader(
      page: page, shown: shown, isPlaying: model.radarPlayer.isPlaying, isSpoken: true, now: screen.now,
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )
    let isLit = WeatherRadarButtonTap.isLit(isOn: model.mapShowsRadar, isPageOpen: isPageOpen, hasPicture: hasPicture)
    WeatherMapChip(
      title: label.text, symbol: "cloud.rain.fill", isOn: isLit, showsTitle: showsTitle, isWhole: label.isTime,
      isCaution: label.isCaution, spoken: L10n.Weather.Weather.Radar.title, action: onTap
    )
    .accessibilityValue(isLit ? header.text : "")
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
  /// The title is never cut; in a narrow row the other buttons give way.
  var isWhole = false
  var isCaution = false
  /// What VoiceOver and the large content viewer call the button, when that is not `title`.
  var spoken: String?
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      HStack(spacing: 6) {
        if let symbol, !symbolTrails { Image(systemName: symbol) }
        if showsTitle {
          Text(title)
            .lineLimit(1)
            .monospacedDigit()
            .fixedSize(horizontal: isWhole, vertical: false)
        }
        if let symbol, symbolTrails { Image(systemName: symbol).font(.caption2.weight(.bold)) }
      }
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(isOn ? AnyShapeStyle(Color(.systemBackground)) : AnyShapeStyle(.primary))
      .padding(.horizontal, 14)
      .frame(minHeight: 40)
      .modifier(WeatherMapChipGround(isOn: isOn, isCaution: isCaution))
      .contentShape(.capsule)
    }
    .buttonStyle(.plain)
    .accessibilityShowsLargeContentViewer {
      if let symbol { Label(spoken ?? title, systemImage: symbol) } else { Text(spoken ?? title) }
    }
    .accessibilityLabel(spoken ?? title)
    .accessibilityAddTraits(isOn ? .isSelected : [])
  }
}

/// Solid when on: under glass a white capsule turns the gray of a button that cannot be tapped.
private struct WeatherMapChipGround: ViewModifier {
  let isOn: Bool
  /// The picture on the map is old: the ground turns, since caution-colored words on it cannot be read.
  let isCaution: Bool

  func body(content: Content) -> some View {
    if isOn {
      content.background(isCaution ? Color.weatherCaution : Color.primary, in: .capsule)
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

  /// What the map frames, for the button that frames it: the alert that is open, the place while the map
  /// is on the radar's square, else the chosen states.
  func framedName(drawsRadar: Bool) -> String {
    switch model.mapFocus {
    case let .alert(identity):
      return WeatherFormatting.eventName(identity.event, tables: .shared)
    case let .mapOnly(event, _):
      return WeatherFormatting.eventName(event, tables: .shared)
    case .list, .states, .radar:
      guard model.mapFocus == .radar || (drawsRadar && !model.mapShowsAlerts) else {
        return WeatherAreaMapCopy.selectionName(model.areaSelection(forPageID: pageID))
      }
      return town ?? L10n.Weather.Weather.Place.thisLocation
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
    let request = isRadarPage ? screen.radarPage?.ask.request : screen.mapRefresh.request
    Button {
      Task { await model.tapMapRefresh(on: screen) }
    } label: {
      WeatherRefreshIcon(isBusy: screen.isMapRefreshBusy)
    }
    .disabled(!screen.isMapRefreshEnabled)
    .accessibilityLabel(L10n.Weather.Weather.Update.button)
    .accessibilityValue(value(request))
    .accessibilityIdentifier("weather.map.refresh")
  }

  /// On the radar page what the line under the Get button says.
  private func value(_ request: WeatherRequest?) -> String {
    if screen.model.mapFocus == .radar, let line = screen.radarAskLineText { return line.text }
    return request.flatMap { screen.model.statusText(for: $0, source: screen.sourceName) } ?? ""
  }
}
