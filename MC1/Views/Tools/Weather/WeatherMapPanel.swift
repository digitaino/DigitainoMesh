import MC1Services
import MeshWX
import SwiftUI

/// The panel over the map's foot: the list, one alert, or the choice of states, each in the same place
/// (docs/MESHWX_UI.md §23).
struct WeatherMapPanel: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let screen: WeatherPageScreen
  let list: WeatherMapList
  let isWide: Bool
  /// Down to the title and the count: a sliver of the list under them reads as something broken.
  let isFolded: Bool
  let onOpenNotifications: () -> Void
  /// How high the header is, with the handle.
  let onHeaderHeight: (CGFloat) -> Void
  /// How high the radar page's details are, 0 without any.
  let onDetailsHeight: (CGFloat) -> Void
  /// The room to leave under the radar page's details.
  let detailsBottom: CGFloat
  let onDrag: (CGFloat) -> Void
  let onRelease: (CGFloat) -> Void
  /// A drag is over, released or taken away by the system.
  let onDragEnd: () -> Void
  /// Show, under the radar page's Get button.
  let onShowRadar: () -> Void
  /// X on the radar page.
  let onCloseRadar: () -> Void

  @State private var touch = WeatherPanelTouch()
  /// A drag is under way. SwiftUI takes it back also when the system ends the drag, which `onEnded` never hears
  /// of.
  @GestureState private var isDragging = false

  private var model: WeatherToolModel { screen.model }
  private var isRadarPage: Bool { model.mapFocus == .radar }
  /// At the accessibility sizes the radar page's header can be higher than the panel may be, so it scrolls.
  private var isScrolledWhole: Bool { isRadarPage && dynamicTypeSize.isAccessibilitySize }

  var body: some View {
    VStack(spacing: 0) {
      if isScrolledWhole { scrolledRadar } else { fixedHeader }
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier("weather.map.panel")
  }

  /// The header stays, and what is under it scrolls.
  @ViewBuilder
  private var fixedHeader: some View {
    header
      .contentShape(.rect)
      // Only the header drags the panel: the list under it scrolls. On the radar page the header holds a
      // button as wide as itself, and a button goes before a plain gesture: a short swipe on it would ask.
      .highPriorityGesture(dragging, isEnabled: !isWide && isRadarPage)
      .gesture(dragging, isEnabled: !isWide && !isRadarPage)
      .onChange(of: isDragging) { _, isDragging in
        if !isDragging { endTouch() }
      }
      .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { onHeaderHeight($0) }
    content
      .listStyle(.plain)
      .scrollContentBackground(.hidden)
      .environment(\.defaultMinListRowHeight, 0)
      .contentMargins(.bottom, WeatherMapView.switchHeight + 12, for: .scrollContent)
      .scrollDisabled(isFolded)
      .opacity(isFolded ? 0 : 1)
      .accessibilityHidden(isFolded)
      .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: isFolded)
  }

  /// The radar page under its handle, in one piece. The panel is dragged by the handle alone, and a swipe over the
  /// rest scrolls when there is more than fits.
  @ViewBuilder
  private var scrolledRadar: some View {
    let top: CGFloat = isWide ? 18 : WeatherRadarPanelHeights.handle
    if !isWide {
      handle
        .padding(.top, 8)
        .frame(height: top, alignment: .top)
        .contentShape(.rect)
        .highPriorityGesture(dragging)
        .onChange(of: isDragging) { _, isDragging in
          if !isDragging { endTouch() }
        }
    }
    ScrollView {
      VStack(spacing: 0) {
        VStack(spacing: 8) { headerRows }
          .padding(.horizontal, 20)
          .padding(.top, isWide ? top : 0)
          .padding(.bottom, 10)
          .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { onHeaderHeight($0 + (isWide ? 0 : top)) }
        WeatherRadarDetails(screen: screen, onHeight: onDetailsHeight)
          // Folded they take no room, or the header would scroll on into nothing.
          .frame(height: isFolded ? 0 : nil, alignment: .top)
          .clipped()
          .opacity(isFolded ? 0 : 1)
          .accessibilityHidden(isFolded)
      }
    }
    .contentMargins(.bottom, detailsBottom, for: .scrollContent)
    .scrollBounceBehavior(.basedOnSize)
  }

  private var dragging: some Gesture {
    DragGesture(minimumDistance: 4, coordinateSpace: .global)
      .updating($isDragging) { _, isDragging, _ in isDragging = true }
      .onChanged {
        touch.moved()
        onDrag(-$0.translation.height)
      }
      .onEnded {
        onRelease(-$0.predictedEndTranslation.height)
        endTouch()
      }
  }

  /// After a button under the finger has had its say, and after `onEnded` when there is one.
  private func endTouch() {
    DispatchQueue.main.async {
      touch.ended()
      onDragEnd()
    }
  }

  // MARK: - Header

  private var header: some View {
    VStack(spacing: 8) {
      if !isWide { handle }
      headerRows
    }
    .padding(.horizontal, 20)
    .padding(.top, isWide ? 18 : 8)
    .padding(.bottom, 10)
  }

  /// The title with its buttons, and on the radar page the Get button with its line.
  @ViewBuilder
  private var headerRows: some View {
    HStack(alignment: .top, spacing: 12) {
      VStack(alignment: .leading, spacing: 2) {
        Text(title)
          .font(.title3.bold())
          // The name of a town keeps to one line: the header has the height it was given.
          .lineLimit(isRadarPage && !dynamicTypeSize.isAccessibilitySize ? 1 : nil)
          .minimumScaleFactor(isRadarPage ? 0.8 : 1)
          .frame(minHeight: isRadarPage ? WeatherRadarPanelHeights.line(.title3, at: dynamicTypeSize) : nil)
          .accessibilityAddTraits(.isHeader)
        switch model.mapFocus {
        case .list:
          Text(listSubtitle)
            .font(.subheadline)
            .monospacedDigit()
            .foregroundStyle(isListOld ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
        case .radar:
          // At the accessibility sizes it is under the Get button.
          if !dynamicTypeSize.isAccessibilitySize { WeatherRadarHeaderLine(screen: screen) }
        case .states, .alert, .mapOnly:
          EmptyView()
        }
      }
      .fixedSize(horizontal: false, vertical: true)
      .accessibilityElement(children: .combine)
      .modifier(WeatherRadarMoveActions(screen: screen))
      .modifier(WeatherRadarDimmed(motion: model.radarMotion))
      Spacer(minLength: 0)
      if isRadarPage {
        WeatherRadarPlayButton(screen: screen)
        // At the side the details are always open.
        if !isWide { WeatherRadarLastHourButton(screen: screen) }
      }
      if model.mapFocus != .list {
        Button {
          if isRadarPage { onCloseRadar() } else { show(.list) }
        } label: {
          WeatherPanelButtonLabel(symbol: "xmark")
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.Weather.Weather.Map.back)
        .accessibilityIdentifier("weather.map.back")
        // The symbols stay inside their circles.
        .dynamicTypeSize(...(isRadarPage ? DynamicTypeSize.xxxLarge : .accessibility5))
      }
    }
    if isRadarPage {
      WeatherRadarGetControl(screen: screen, touch: $touch, onShow: onShowRadar)
    }
  }

  /// Dragged, tapped, or turned up and down by VoiceOver. The radar page has two heights, and without details only
  /// one: the handle's room stays, so the header is as high as with it.
  private var handle: some View {
    Button {
      if isRadarPage {
        withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.toggleRadarDetails() }
      } else {
        move(model.mapDetent == .peek ? .half : .peek)
      }
    } label: {
      Capsule()
        .fill(.tertiary)
        .frame(width: 38, height: 5)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .contentShape(.rect)
        .padding(.vertical, -4)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(L10n.Weather.Weather.Map.panel)
    .accessibilityAdjustableAction { direction in
      guard !isRadarPage else { return openRadar(direction == .increment) }
      let all = WeatherMapDetent.allCases
      guard let index = all.firstIndex(of: model.mapDetent) else { return }
      switch direction {
      case .increment where index + 1 < all.count: move(all[index + 1])
      case .decrement where index > 0: move(all[index - 1])
      default: break
      }
    }
    .accessibilityIdentifier("weather.map.handle")
    .opacity(hasHandle ? 1 : 0)
    .disabled(!hasHandle)
    .accessibilityHidden(!hasHandle)
  }

  private var hasHandle: Bool { !isRadarPage || screen.hasRadarDetails }

  private var isListOld: Bool { list.isMapOld(now: screen.now) }

  private var title: String {
    switch model.mapFocus {
    case .states: L10n.Weather.Weather.Map.choose
    case .radar: WeatherCopy.radarTitle(screen.radarPage)
    case let .alert(identity): WeatherFormatting.eventName(identity.event, tables: .shared)
    case let .mapOnly(event, _): WeatherFormatting.eventName(event, tables: .shared)
    case .list: listTitle
    }
  }

  private var listTitle: String {
    guard let town = screen.town else { return L10n.Weather.Weather.TitleMenu.alerts }
    if let first = list.alerts.first(where: { $0.placement == .here && !$0.isEnded }) {
      return L10n.Weather.Weather.Map.covers(WeatherFormatting.eventName(first.warning.event, tables: .shared), town)
    }
    return WeatherCopy.alertsLine(screen: screen).isClear
      ? L10n.Weather.Weather.Map.none(town)
      : L10n.Weather.Weather.TitleMenu.alerts
  }

  private var listSubtitle: String {
    let states = WeatherAreaMapCopy.selectionName(model.areaSelection(forPageID: screen.pageID))
    guard let builtAt = list.mapBuiltAt, list.statesWithoutMap.isEmpty else {
      return L10n.Weather.Weather.Map.countKnown(list.count, states)
    }
    return L10n.Weather.Weather.Map.count(list.count, states, clock(builtAt))
  }

  private func clock(_ date: Date) -> String {
    WeatherFormatting.clockTime(date, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }

  // MARK: - What it holds

  @ViewBuilder
  private var content: some View {
    switch model.mapFocus {
    case .list:
      WeatherMapAlertList(screen: screen, list: list, onOpenNotifications: onOpenNotifications, onShow: show)
    case .states:
      WeatherMapStateList(screen: screen)
    case .radar:
      WeatherRadarPanel(screen: screen, onHeight: onDetailsHeight, bottom: detailsBottom)
    case let .alert(identity):
      List {
        if let item = screen.snapshot.alerts.first(where: { $0.identity == identity }) {
          WeatherAlertDetailSections(screen: screen, item: item, isInPanel: true)
            .weatherPanelRow()
        } else {
          Text(L10n.Weather.Weather.AlertDetail.gone)
            .foregroundStyle(.secondary)
            .weatherPanelRow()
        }
      }
    case let .mapOnly(event, area):
      WeatherMapOnlyDetail(screen: screen, group: list.mapOnly.first { $0.event == event }, area: area)
    }
  }

  private func show(_ focus: WeatherMapFocus) {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.showInPanel(focus) }
  }

  private func openRadar(_ isOpen: Bool) {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.isRadarOpen = isOpen && screen.hasRadarDetails }
  }

  private func move(_ detent: WeatherMapDetent) {
    withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.mapDetent = detent }
  }
}

/// A round button in the panel's header, a little easier to hit than it looks.
struct WeatherPanelButtonLabel: View {
  let symbol: String
  /// Drawn as selected.
  var isOn = false

  var body: some View {
    Image(systemName: symbol)
      .font(.footnote.weight(.bold))
      .foregroundStyle(isOn ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
      .frame(width: 32, height: 32)
      .background(isOn ? AnyShapeStyle(.tint) : AnyShapeStyle(.quaternary), in: .circle)
      .padding(6)
      .contentShape(.circle)
      .padding(-6)
  }
}

extension View {
  /// A row on the panel's own ground: no card inside a card.
  func weatherPanelRow() -> some View {
    listRowBackground(Color.clear)
      .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20))
      .listSectionSeparator(.hidden)
  }
}

// MARK: - The list

/// Every alert in the chosen states, those over the place first, and what to do about the list itself.
struct WeatherMapAlertList: View {
  let screen: WeatherPageScreen
  let list: WeatherMapList
  let onOpenNotifications: () -> Void
  let onShow: (WeatherMapFocus) -> Void

  private var model: WeatherToolModel { screen.model }

  var body: some View {
    List {
      Group {
        status
        ForEach(list.alerts) { item in
          Button {
            onShow(.alert(item.identity))
          } label: {
            WeatherAlertRow(
              item: item, placeName: screen.placeName, now: screen.now, endedBy: screen.endedByLabel(item),
              location: item.placement == .elsewhere
                ? WeatherCopy.alertLocation(item.warning, place: screen.place, tables: .shared) : nil
            )
            .equatable()
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .accessibilityIdentifier("weather.map.alert.\(item.identity.event).\(item.identity.etn)")
        }
        ForEach(list.mapOnly) { group in
          Button {
            onShow(.mapOnly(event: group.event, area: nil))
          } label: {
            WeatherMapOnlyRow(group: group, now: screen.now)
          }
          .buttonStyle(.plain)
          .accessibilityIdentifier("weather.map.kind.\(group.event)")
        }
        missing
        latest
        bell
        Text(screen.snapshot.source == nil
          ? L10n.Weather.Weather.Alerts.sourceGeneric
          : L10n.Weather.Weather.Alerts.source(screen.sourceName))
          .font(.footnote)
          .foregroundStyle(.secondary)
          .listRowSeparator(.hidden)
      }
      .weatherPanelRow()
    }
  }

  /// What is wrong with the alert list, before the list it qualifies. Nothing while all is well: the
  /// panel's title says that.
  @ViewBuilder
  private var status: some View {
    if let line = screen.alertStatusLine, !WeatherCopy.alertsLine(screen: screen).isClear {
      VStack(alignment: .leading, spacing: 6) {
        Text(line.text)
        if let caption = line.caption {
          Text(caption)
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        switch line.action {
        case .askForAlerts:
          let request = screen.alertsRequest(for: screen.snapshot.alertStatus)
          WeatherAskButton(
            screen: screen, title: WeatherCopy.askAlertsTitle(for: request, tables: .shared), request: request,
            botID: screen.alertsBotID(for: screen.snapshot.alertStatus)
          )
        case .updateLocation:
          Button(L10n.Weather.Weather.Place.updateLocation) { model.updateLocation() }
            .buttonStyle(.borderless)
        case nil:
          EmptyView()
        }
      }
      .font(.subheadline)
      .accessibilityIdentifier("weather.map.status")
    }
  }

  /// Alerts the bot's list named that never arrived: something is in force and this is all there is.
  @ViewBuilder
  private var missing: some View {
    if !screen.missingWarnings.isEmpty {
      let notAvailable = screen.missingNotAvailable
      ForEach(screen.missingWarnings, id: \.self) { identity in
        VStack(alignment: .leading, spacing: 2) {
          Text(WeatherFormatting.eventName(identity.event, tables: .shared))
            .font(.headline)
          Text(notAvailable.contains(identity)
            ? L10n.Weather.Weather.AlertsList.notAvailable(screen.sourceName)
            : L10n.Weather.Weather.AlertsList.notReceived)
            .font(.subheadline)
            .foregroundStyle(Color.weatherCaution)
        }
        .accessibilityElement(children: .combine)
      }
      if let request = screen.missingWarningsRequest {
        WeatherAskButton(
          screen: screen, title: WeatherCopy.askAlertsTitle(for: request, tables: .shared), request: request
        )
      }
    }
  }

  /// How far the map can be believed, and the way to a newer one.
  private var latest: some View {
    let selection = model.areaSelection(forPageID: screen.pageID)
    return VStack(alignment: .leading, spacing: 6) {
      if let builtAt = list.mapBuiltAt, list.isMapOld(now: screen.now) {
        Text(L10n.Weather.Weather.Map.old(WeatherFormatting.ago(builtAt, now: screen.now)))
          .font(.subheadline)
          .foregroundStyle(Color.weatherCaution)
      }
      if list.hasHoles {
        Text(L10n.Weather.Weather.AreaMap.cut)
          .font(.subheadline)
          .foregroundStyle(Color.weatherCaution)
      }
      ForEach(model.areaPartsOffers(forPageID: screen.pageID), id: \.self) { offer in
        WeatherAskButton(screen: screen, title: WeatherAreaMapCopy.askPartsTitle(offer), request: offer)
      }
      WeatherMapAsk(screen: screen, selection: selection)
    }
    .fixedSize(horizontal: false, vertical: true)
  }

  /// The place's bell, where the alerts are. It was three screens away.
  private var bell: some View {
    let isMyLocation = screen.pageID == WeatherPage.myLocationID
    return VStack(alignment: .leading, spacing: 10) {
      Toggle(isOn: Binding(
        get: { isMyLocation ? model.isMyLocationWatched : model.isWatched(placeID: screen.pageID) },
        set: { isOn in
          Task {
            if isMyLocation {
              await model.setMyLocationWatch(isOn)
            } else {
              await model.setWatch(isOn, forPlaceID: screen.pageID)
            }
          }
        }
      )) {
        Label(L10n.Weather.Weather.Map.bell, systemImage: "bell")
      }
      .accessibilityIdentifier("weather.map.bell")
      Button(L10n.Weather.Weather.Notifications.title, action: onOpenNotifications)
        .font(.subheadline)
        .buttonStyle(.borderless)
        .accessibilityIdentifier("weather.map.notifications")
    }
  }
}

/// "Get the latest for Texas", what it costs, and what became of it.
private struct WeatherMapAsk: View {
  let screen: WeatherPageScreen
  let selection: WeatherAreaSelection

  var body: some View {
    let model = screen.model
    let request = screen.mapRequest
    VStack(alignment: .leading, spacing: 4) {
      if selection.isAskingWholeCountryByOverflow {
        Text(L10n.Weather.Weather.AreaMap.tooManyStates(MeshWXWire.maxSweepScopeStates))
          .font(.footnote)
          .foregroundStyle(Color.weatherCaution)
      }
      WeatherAskButton(
        screen: screen, title: L10n.Weather.Weather.Map.getLatest(WeatherAreaMapCopy.selectionName(selection)),
        request: request
      )
      if model.status(for: request).isAskable, model.freshOwnedReply(for: request) == nil {
        Text(WeatherAreaMapCopy.cost(WeatherAreaSweepCost.packets(
          for: selection, advisories: true, held: model.areaPicture(forPageID: screen.pageID)
        )))
        .font(.footnote)
        .foregroundStyle(.secondary)
      }
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier("weather.map.ask")
  }
}

/// An alert the map shades and nothing else is known about.
private struct WeatherMapOnlyRow: View {
  let group: WeatherMapList.MapOnly
  let now: Date

  var body: some View {
    let tables = MeshWXTables.shared
    let tint = WeatherFormatting.color(for: WeatherFormatting.tint(for: group.event, tables: tables))
    HStack(alignment: .top, spacing: 10) {
      Image(systemName: WeatherFormatting.symbol(for: group.event, tables: tables))
        .font(.title3)
        .foregroundStyle(tint)
        .frame(width: 28)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 2) {
        Text(WeatherFormatting.eventName(group.event, tables: tables))
          .font(.headline)
        Text(L10n.Weather.Weather.AreaMap.onMapAsOf(WeatherFormatting.clockTime(
          group.builtAt, now: now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
        )))
        .font(.subheadline)
        Text(WeatherMapOnlyDetail.areas(group.codes))
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      Spacer(minLength: 0)
    }
    .padding(.leading, 10)
    .overlay(alignment: .leading) {
      Capsule()
        .fill(tint)
        .frame(width: 4)
        .accessibilityHidden(true)
    }
    .contentShape(.rect)
    .accessibilityElement(children: .combine)
  }
}

/// The same alert, opened: where it is, and the one packet that would say the rest.
struct WeatherMapOnlyDetail: View {
  let screen: WeatherPageScreen
  let group: WeatherMapList.MapOnly?
  /// The area that was tapped; without one, the nearest to the place is asked about.
  let area: String?

  static func areas(_ codes: [String]) -> String {
    codes.count == 1
      ? WeatherAreaMapList.areaName(codes[0], tables: .shared) : L10n.Weather.Weather.Map.areas(codes.count)
  }

  var body: some View {
    List {
      Group {
        if let group {
          let asked = area ?? nearest(group.codes)
          VStack(alignment: .leading, spacing: 8) {
            Text(L10n.Weather.Weather.AreaMap.onMapAsOf(WeatherFormatting.clockTime(
              group.builtAt, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
            )))
            if let asked {
              WeatherAskButton(
                screen: screen, title: L10n.Weather.Weather.Map.getDetails, request: .warningsTouching(ugc: asked)
              )
              Text(WeatherAreaMapCopy.packets(1))
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
          }
          .fixedSize(horizontal: false, vertical: true)
          // The tapped county first, then the rest as the bot sent them.
          ForEach([area].compactMap(\.self) + group.codes.filter { $0 != area }, id: \.self) { code in
            Text(WeatherAreaMapList.areaName(code, tables: .shared))
          }
        } else {
          Text(L10n.Weather.Weather.AlertDetail.gone)
            .foregroundStyle(.secondary)
        }
      }
      .weatherPanelRow()
    }
  }

  private func nearest(_ codes: [String]) -> String? {
    guard let place = screen.place else { return codes.first }
    let tables = MeshWXTables.shared
    return codes.min { distance($0, from: place, tables: tables) < distance($1, from: place, tables: tables) }
  }

  private func distance(_ code: String, from place: WeatherPlace, tables: MeshWXTables) -> Double {
    let centre = tables.county(code).map { ($0.lat, $0.lon) } ?? tables.zone(code).map { ($0.lat, $0.lon) }
    guard let centre else { return .infinity }
    return MeshWXGeo.distanceKilometres(
      fromLat: place.coordinate.latitude, lon: place.coordinate.longitude, toLat: centre.0, lon: centre.1
    )
  }
}

// MARK: - The states

/// Which states the map and its list are about. Saved as it changes, and the map follows each tap.
struct WeatherMapStateList: View {
  let screen: WeatherPageScreen

  @State private var search = ""

  private var model: WeatherToolModel { screen.model }

  var body: some View {
    let selection = model.areaSelection(forPageID: screen.pageID)
    let picture = model.areaPicture(forPageID: screen.pageID)
    let home = screen.context.placeStateCode?.uppercased()
    let all = WeatherReferenceNames.requestableStates(from: MeshWXTables.shared.states)
      .filter { WeatherStateSearch.matches($0, search: search) }
    // The page's own state first, then the other chosen ones, then the rest by name.
    let first = all.filter { $0 == home || (!selection.isWholeCountry && selection.states.contains($0)) }
      .sorted { ($0 == home ? 0 : 1, $0) < ($1 == home ? 0 : 1, $1) }

    List {
      Group {
        WeatherMapAsk(screen: screen, selection: selection)
        HStack(spacing: 8) {
          Image(systemName: "magnifyingglass")
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
          TextField(L10n.Weather.Weather.AreaMap.pickerSearch, text: $search)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .accessibilityIdentifier("weather.map.states.search")
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(.quaternary.opacity(0.6), in: .capsule)
        .listRowSeparator(.hidden)
        ForEach(first, id: \.self) { stateRow($0, selection: selection, picture: picture) }
        if search.isEmpty {
          row(
            L10n.Weather.Weather.AreaMap.pickerWholeCountry, detail: detail(picture.parts.first { !$0.isScoped }),
            isOn: selection.isWholeCountry, id: "wholeCountry"
          ) {
            var updated = selection
            updated.isWholeCountry = true
            model.setAreaSelection(updated, forPageID: screen.pageID)
          }
        }
        ForEach(all.filter { !first.contains($0) }, id: \.self) { stateRow($0, selection: selection, picture: picture) }
        if all.isEmpty {
          Text(L10n.Weather.Weather.AreaMap.pickerNoMatches)
            .foregroundStyle(.secondary)
        }
      }
      .weatherPanelRow()
    }
    .scrollDismissesKeyboard(.immediately)
  }

  private func stateRow(
    _ code: String, selection: WeatherAreaSelection, picture: WeatherAlertMapPicture
  ) -> some View {
    let isOn = !selection.isWholeCountry && selection.states.contains(code)
    let part = picture.parts.first { $0.stateCodes.contains(code) } ?? picture.parts.first { !$0.isScoped }
    return row(WeatherReferenceNames.stateName(code), detail: detail(part), isOn: isOn, id: code) {
      var states = Set(selection.isWholeCountry ? [] : selection.states)
      if isOn { states.remove(code) } else { states.insert(code) }
      model.setAreaSelection(
        WeatherAreaSelection(isWholeCountry: false, states: Array(states)), forPageID: screen.pageID
      )
    }
  }

  private func detail(_ part: WeatherAlertMapPicture.Part?) -> String {
    part.map {
      L10n.Weather.Weather.AreaMap.asOf(WeatherFormatting.clockTime(
        $0.builtAt, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
      ))
    } ?? L10n.Weather.Weather.Map.noMap
  }

  private func row(
    _ title: String, detail: String, isOn: Bool, id: String, action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      HStack {
        VStack(alignment: .leading, spacing: 1) {
          Text(title)
          Text(detail)
            .font(.footnote)
            .foregroundStyle(.secondary)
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
    .accessibilityIdentifier("weather.map.state.\(id)")
  }
}

enum WeatherStateSearch {
  /// A state code matches its own letters or its name, so "tex", "TX" and "Texas" all find Texas.
  static func matches(_ code: String, search: String) -> Bool {
    let query = search.trimmingCharacters(in: .whitespaces)
    guard !query.isEmpty else { return true }
    if code.localizedCaseInsensitiveContains(query) { return true }
    return WeatherReferenceNames.stateName(code).localizedCaseInsensitiveContains(query)
  }
}
