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

/// How high the map's panel is at each detent, in a room `available` high.
struct WeatherMapPanelHeights: Equatable {
  var available: CGFloat
  /// The title and the count, over the Now / Map switch.
  var peek: CGFloat
  /// What the radar page's Get button and its line add to that; nil on the other pages of the panel.
  var ask: CGFloat?
  /// The header as it is laid out, 0 before it has been.
  var header: CGFloat
  var isAccessibilitySize: Bool

  /// The panel down to its header, over the switch. On the radar page the header holds the ask as well, and
  /// leaves some map between folded and half.
  var folded: CGFloat {
    guard let ask else { return peek }
    if let largest { return min(largest, half) }
    // Its line takes a third row for the longest of its texts.
    let height = isAccessibilitySize ? peek + ask : max(peek + ask, header + WeatherMapView.switchHeight)
    return min(height, max(half - 40, peek))
  }

  /// At the largest text the radar page's half holds the whole header, or the button would lie under the
  /// switch with nothing to say that it is there. The buttons over the map keep their room.
  var half: CGFloat {
    min(max(available * 0.56, 330, largest ?? 0), available - 120)
  }

  var full: CGFloat { available - 56 }

  /// The radar page's header and the switch, where its lines wrap and only the header itself knows how many
  /// there are.
  private var largest: CGFloat? {
    ask != nil && isAccessibilitySize && header > 0 ? header + WeatherMapView.switchHeight : nil
  }

  func height(_ detent: WeatherMapDetent) -> CGFloat {
    switch detent {
    case .peek: folded
    case .half: half
    case .full: full
    }
  }
}

/// What a tap on the Radar button over the map does. Turning radar off takes a tap with its page open, so
/// closing the page never loses the layer and one tap brings the page back.
enum WeatherRadarButtonTap: Equatable {
  case turnOn, openPage, turnOff

  static func make(isOn: Bool, isPageOpen: Bool) -> WeatherRadarButtonTap {
    guard isOn else { return .turnOn }
    return isPageOpen ? .turnOff : .openPage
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
  /// How far the panel has been dragged since the finger came down; positive is up.
  @State private var drag: CGFloat = 0

  /// The room the Now / Map switch takes at the foot of the panel.
  static let switchHeight: CGFloat = 68
  /// Grows with the text: folded, the panel is its title and count, and the switch under them.
  @ScaledMetric(relativeTo: .title3) private var peekHeight: CGFloat = 156
  /// What the radar page's Get button and the line under it add to the header.
  @ScaledMetric(relativeTo: .title3) private var getHeight: CGFloat = 92
  private static let wideFrom: CGFloat = 700
  private static let widePanel: CGFloat = 380

  private var model: WeatherToolModel { screen.model }

  var body: some View {
    let list = screen.mapList
    let page = screen.radarPage
    let layer = WeatherMapRadarLayer.make(
      page: page, isOn: model.mapShowsRadar, isPageOpen: model.mapFocus == .radar
    )
    GeometryReader { proxy in
      let isWide = proxy.size.width >= Self.wideFrom
      let height = isWide ? proxy.size.height - 12 : panelHeight(in: proxy.size.height)
      let padding = padding(proxy, isWide: isWide)
      ZStack(alignment: isWide ? .topLeading : .bottom) {
        WeatherMapCanvas(
          screen: screen, key: sceneKey(list, layer: layer), layer: layer, loop: page?.loop ?? .empty,
          camera: $camera, watch: $watch, onTap: { tapped($0, list: list) }, fitPadding: padding,
          ornamentMargin: isWide ? Self.switchHeight : min(height, proxy.size.height * 0.6) + 8
        )
        .ignoresSafeArea()
        .accessibilityIdentifier("weather.map")

        scrim(proxy.safeAreaInsets.top + 34)
        chips(padding)
          .padding(.leading, isWide ? Self.widePanel + 12 : 0)
          .frame(maxHeight: .infinity, alignment: .top)

        if isWide || model.mapDetent != .full {
          recenterButton(drawsRadar: layer != nil)
            .padding(.trailing, 16)
            .padding(.bottom, (isWide ? Self.switchHeight : height) + 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }

        WeatherMapPanel(
          screen: screen, list: list, isWide: isWide,
          isFolded: !isWide && height < self.height(.peek, in: proxy.size.height) + 24,
          onOpenNotifications: onOpenNotifications, onHeaderHeight: { headerHeight = $0 },
          onDrag: { drag = $0 }, onRelease: { release($0, in: proxy.size.height) }, onShowRadar: showAskedRadar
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
      .onChange(of: !isWide && model.mapDetent == .peek, initial: true) { _, isFolded in
        model.isMapPanelFolded = isFolded
      }
    }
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

  static func panelColor(_ theme: Theme) -> Color {
    theme.surfaces?.card ?? Color(.secondarySystemGroupedBackground)
  }

  private func sceneKey(_ list: WeatherMapList, layer: WeatherMapRadarLayer?) -> WeatherMapSceneKey {
    WeatherMapSceneKey(
      alerts: list.alerts, mapOnly: list.mapOnly, isMapOld: list.isMapOld(now: screen.now),
      selection: model.areaSelection(forPageID: screen.pageID), showsAlerts: model.mapShowsAlerts,
      drawsRadar: layer != nil, radarSquare: layer?.outline, place: screen.place,
      subject: WeatherMapSubject(
        pageID: screen.pageID, focus: model.mapFocus, openings: model.mapOpenings,
        chosen: model.chosenAreas[screen.pageID], square: layer?.outline
      )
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
  private func chips(_ padding: UIEdgeInsets) -> some View {
    HStack(spacing: 8) {
      WeatherMapChip(
        title: WeatherAreaMapCopy.selectionName(model.areaSelection(forPageID: screen.pageID)), symbol: "chevron.down",
        isOn: model.mapFocus == .states, symbolTrails: true
      ) {
        show(model.mapFocus == .states ? .list : .states)
      }
      .accessibilityIdentifier("weather.map.states")
      WeatherMapChip(
        title: L10n.Weather.Weather.TitleMenu.alerts, symbol: "exclamationmark.triangle.fill",
        isOn: model.mapShowsAlerts
      ) {
        model.mapShowsAlerts.toggle()
      }
      .accessibilityIdentifier("weather.map.alerts")
      // It stays while the page of a place just picked is being built.
      if screen.radar != .noCoordinate || model.build(for: screen.pageID) == nil {
        WeatherRadarChip(screen: screen) { tapRadar(padding) }
      }
    }
    // Bar buttons, and they stop growing where the bar's own do: past that three of them are three
    // ellipses. Pressing and holding one shows it large, as it does in a tab bar.
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    .padding(.horizontal, 16)
    .padding(.vertical, 6)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  /// Brings back what the panel is about, once the map has been moved by hand. On the radar page it is the
  /// way back to the place, in words, and also there while the page is about other ground. Sends nothing.
  @ViewBuilder
  private func recenterButton(drawsRadar: Bool) -> some View {
    let title = L10n.Weather.Weather.Map.show(screen.framedName(drawsRadar: drawsRadar))
    if model.mapFocus == .radar {
      if let look = model.radarLook(forPageID: screen.pageID), camera.isHeld || !look.isHome {
        Button(action: showHome) {
          Label(title, systemImage: screen.pageID == WeatherPage.myLocationID ? "location.fill" : "mappin")
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .liquidGlass(in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel(title)
        .accessibilityIdentifier("weather.map.recenter")
      }
    } else if camera.isHeld {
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
      .accessibilityLabel(title)
      .accessibilityIdentifier("weather.map.recenter")
    }
  }

  // MARK: - The panel's height

  private func height(_ detent: WeatherMapDetent, in available: CGFloat) -> CGFloat {
    WeatherMapPanelHeights(
      available: available, peek: peekHeight, ask: model.mapFocus == .radar && screen.place != nil ? getHeight : nil,
      header: headerHeight, isAccessibilitySize: dynamicTypeSize.isAccessibilitySize
    ).height(detent)
  }

  private func panelHeight(in available: CGFloat) -> CGFloat {
    let height = height(model.mapDetent, in: available) + drag
    let folded = self.height(.peek, in: available)
    return min(max(height, folded - 20), max(available - 40, folded))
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
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.showInPanel(focus) }
  }

  /// The Radar button. A map moved by hand stays where it is, and radar opens on what it shows.
  private func tapRadar(_ padding: UIEdgeInsets) {
    let room = camera.isHeld ? watch.room(for: padding) : nil
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) {
      guard let square = model.tapRadarButton(room: room) else { return }
      camera.stay(on: WeatherMapSubject(
        pageID: screen.pageID, focus: .radar, openings: model.mapOpenings, square: square
      ))
      // Tapped while the map still drifts: the square is decided when it stops.
      if watch.isMoving { model.radarMotion.beginMoving() }
    }
  }

  /// A new square is framed when its drawing lands. Framed any sooner, the map would go to the old one first.
  private func showHome() {
    if !model.showRadarHome() { camera.recenter() }
  }

  /// Show, under the Get button: as `showHome`.
  private func showAskedRadar() {
    if !model.showAskedRadar() { camera.recenter() }
  }

  private func tapped(_ point: MeshWXCoordinate, list: WeatherMapList) {
    guard model.mapShowsAlerts else { return }
    Task {
      let hit = await Task.detached(priority: .userInitiated) {
        WeatherMapScene.hit(point, alerts: list.alerts, mapOnly: list.mapOnly, tables: .shared, geometry: .shared)
      }.value
      // Bare ground while an alert is open is the way back to the list, as it is on any map. On the radar
      // page the ground is the picture, and a tap on it does nothing.
      if let hit {
        show(hit)
      } else if model.mapFocus != .list, model.mapFocus != .radar {
        show(.list)
      }
    }
  }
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
  /// Not on its way to something the app frames.
  @State private var isAtRest = false
  /// Raised when the app moves the map.
  @State private var framings = 0
  /// Raised when the map comes to rest with the person's gesture still to be judged.
  @State private var rests = 0
  /// Raised when that has not been judged in good time.
  @State private var overdue = 0

  private var player: WeatherRadarPlayer { screen.model.radarPlayer }

  var body: some View {
    let position = player.position(in: loop)
    let isRadarPage = key.subject.focus == .radar
    let isLoopInUse = layer != nil && loop.canPlay && (isRadarPage || position != nil)
    let ahead = WeatherMapLoopKey(frames: isLoopInUse ? loop.frames : [], isBox: layer?.isBox ?? false)
    WeatherAlertMapView(
      // Alerts drawn to go over the radar reach the map with all of its overlays, empty ones if the
      // cells are not ready: one made later would be stacked over the alerts.
      drawing: scenery?.drawing(radar: radar ?? WeatherRadarDrawing.mapOverlays(nil)) ?? WeatherMapDrawing(),
      isInteractive: true, onTap: onTap, fitPadding: fitPadding, ornamentMargin: ornamentMargin,
      holdsCamera: camera.isHeld, frameRequest: camera.frameRequest,
      onUserCameraMove: {
        watch.began(camera: camera)
        if !camera.isHeld { camera.moved() }
        if isRadarPage { screen.model.radarMotion.beginMoving() }
      },
      // Also after the app's own moves, so it changes nothing by itself. The shared map reports a rest at once
      // and the beginning of a gesture a turn later, so this waits a turn too: a gesture that is over within
      // one would otherwise end before it began.
      onSettle: { room in DispatchQueue.main.async { settled(room, padding: fitPadding) } },
      onUserCameraSettle: followMap, keepsMiddle: isRadarPage
    )
    .overlay {
      if isRadarPage {
        WeatherRadarEmptyLabel(screen: screen, watch: $watch, fitPadding: fitPadding, isAtRest: isAtRest)
      }
    }
    .onChange(of: camera.frameRequest) {
      screen.model.radarFramed(forPageID: screen.pageID)
      moves()
    }
    .onChange(of: fitPadding) { moves() }
    .task(id: framings) {
      // A frame that moves nothing brings no rest.
      try? await Task.sleep(for: .seconds(1))
      if !Task.isCancelled { isAtRest = true }
    }
    .task(id: rests) {
      guard rests > 0 else { return }
      try? await Task.sleep(for: .milliseconds(500))
      if !Task.isCancelled { overdue += 1 }
    }
    // From here and not from the task, which keeps the values it started with.
    .onChange(of: overdue) {
      if screen.model.radarMotion.isMoving { followMap() }
    }
    .task(id: key) {
      let key = key
      let made = await Task.detached(priority: .userInitiated) {
        if !MeshWXGeometry.shared.isLoaded { await MeshWXGeometry.shared.preload() }
        return WeatherMapScene.make(key, tables: .shared, geometry: .shared)
      }.value
      guard !Task.isCancelled else { return }
      // Made for a square the page has left: the drawing of the new one follows.
      guard screen.model.isCurrent(made.subject) else { return }
      scenery = made
      // In the same update, so the map frames the new drawing and never the old one first.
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

  /// The app moves the map from here on.
  private func moves() {
    isAtRest = false
    framings += 1
  }

  /// The map came to rest, whoever moved it.
  private func settled(_ room: WeatherRadarRoom, padding: UIEdgeInsets) {
    watch.settled(room, padding: padding, camera: camera)
    isAtRest = true
    if screen.model.radarMotion.isMoving { rests += 1 }
  }

  /// The person's gesture came to rest: the radar page's square follows the map, and the camera learns of it
  /// in the same turn, so that the drawing of the new square is not framed. With another gesture begun
  /// meanwhile, that one's rest decides.
  private func followMap() {
    guard !watch.isMoving else { return }
    let rest = watch.userSettled(camera: camera, subject: key.subject)
    // Show or home may have turned the page to another square since this view was last made.
    let model = screen.model
    guard let square = model.followMap(model.isCurrent(key.subject) ? rest : nil, forPageID: screen.pageID)
    else { return }
    camera.follow(to: square, pageID: screen.pageID)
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

/// The Radar button over the map: the time of the picture on the map, whichever page the panel shows, and
/// "Radar" when there is none. A view of its own, so that a step of the loop redraws it alone.
private struct WeatherRadarChip: View {
  let screen: WeatherPageScreen
  let onTap: () -> Void

  var body: some View {
    let model = screen.model
    let page = screen.radarPage
    let shown = model.radarPlayer.position(in: page?.loop ?? .empty)
    let label = WeatherCopy.radarButton(
      isOn: model.mapShowsRadar, page: page, shown: shown, now: screen.now, calendar: .autoupdatingCurrent,
      locale: .autoupdatingCurrent
    )
    let header = WeatherCopy.radarHeader(
      page: page, shown: shown, isPlaying: model.radarPlayer.isPlaying, now: screen.now,
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )
    WeatherMapChip(
      title: label.text, symbol: "cloud.rain.fill", isOn: model.mapShowsRadar, isWhole: label.isTime,
      isCaution: label.isCaution, spoken: L10n.Weather.Weather.Radar.title, action: onTap
    )
    .accessibilityValue(model.mapShowsRadar ? header.text : "")
    .accessibilityIdentifier("weather.map.radar")
  }
}

/// One of the three buttons over the map.
private struct WeatherMapChip: View {
  let title: String
  let symbol: String
  let isOn: Bool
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
        if !symbolTrails { Image(systemName: symbol) }
        Text(title)
          .lineLimit(1)
          .monospacedDigit()
          .fixedSize(horizontal: isWhole, vertical: false)
        if symbolTrails { Image(systemName: symbol).font(.caption2.weight(.bold)) }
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
      Label(spoken ?? title, systemImage: symbol)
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
