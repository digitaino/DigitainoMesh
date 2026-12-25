import MC1Services
import MeshWX
import SwiftUI
import UIKit

/// The Weather tool: one page per place, swiped sideways with dots, and what the weather radios on
/// `#meshwx` say about the one on screen (docs/MESHWX_UI.md §4).
///
/// This view only connects to the visit's model in `WeatherModelStore`, so rotating an iPhone
/// between the tab and sidebar shells does not start the screen over.
struct WeatherToolView: View {
  @Environment(\.appState) private var appState

  private var store: WeatherModelStore { .shared }

  var body: some View {
    Group {
      if let model = store.model {
        WeatherToolScreen(model: model)
      } else {
        Color.clear
      }
    }
    .onAppear {
      store.rootAppeared { [appState] in appState.navigation.selectedTool == .weather }
    }
    .onDisappear {
      store.rootDisappeared()
    }
  }
}

/// The tool's two views (docs/MESHWX_UI.md §3.3, §23): what it is like here, and one map with one list
/// of what is in force.
enum WeatherToolSection: CaseIterable {
  case now, map

  var title: String {
    switch self {
    case .now: L10n.Weather.Weather.Section.now
    case .map: L10n.Weather.Weather.Section.map
    }
  }
}

/// The pager and the tool's chrome. Each page is its own scrolling list, top to bottom, with no
/// cards that open pages: the only drill-ins are detail screens — a station, an alert, a text
/// report, the radio page.
///
/// **The chrome** (docs/MESHWX_UI.md §21): the place's name with the pager's dots under it is the
/// title, and a menu of the places; one refresh button is at the top right; Now and Map are
/// at the bottom, where the app's tab bar was. The tab bar is off the screen while the tool is up,
/// the way it is inside a conversation.
private struct WeatherToolScreen: View {
  @Environment(\.appState) private var appState
  @Environment(\.appTheme) private var theme
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.openURL) private var openURL

  let model: WeatherToolModel

  @State private var scroll = WeatherHeroScroll()
  @State private var isShowingPlaces = false
  @State private var isConfirmingChannel = false
  @State private var addsChannelAfterAlert = false
  /// What the pager pushed: a station Places asked for by airport code or the source line named,
  /// the alert a tapped notification asked for (docs/MESHWX_UI.md §16), or the radio page. One
  /// destination, not three `isPresented` flags that could all be true at once.
  @State private var pushed: Push?
  /// An alert that was asked for while Places was up, opened once the sheet has gone.
  @State private var alertAfterPlaces: WeatherAlertTarget?

  /// A screen pushed over the pager, from the page it was opened on.
  ///
  /// **Everything reachable from a place page pushes** (docs/MESHWX_UI.md §3.1 U-11). The radio
  /// row used to open a sheet while every other row on the same page pushed, so one list of rows
  /// had two navigation grammars and the way back was "Done" on one row and "‹ Austin" on the
  /// next. Places is the only sheet in the tool, because it is the one screen that is about the
  /// tool rather than about the place.
  ///
  /// Every case carries **the page it was opened from**, and the destination is built from that
  /// page's own build (§3.1 U-18). Reading `model.screen` here — "the page the pager is on" — was
  /// the last of the one-snapshot bugs §3.1 P-1 set out to remove: a tapped notification selects
  /// its page and names its alert in the same turn, so the destination could be built against the
  /// page being left, and "Covers Austin" would then be about Round Rock.
  private enum Push: Hashable {
    case station(pageID: String, index: UInt16)
    case radio(pageID: String)
    /// The stations and the notifications, reached from the title menu as well as from the radio
    /// page (docs/MESHWX_UI.md §3.1 U-52). The alerts and the map are views of their own.
    case stations(pageID: String)
    case notifications(pageID: String)

    var pageID: String {
      switch self {
      case let .station(pageID, _), let .radio(pageID),
           let .stations(pageID), let .notifications(pageID): pageID
      }
    }
  }

  var body: some View {
    sectionContent
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .overlay(alignment: .bottom) { bottomEdge }
      .background {
        if model.section == .now {
          WeatherHeroGround(screen: screen, pageID: model.selectedPageID, scroll: scroll)
        }
      }
      .modifier(WeatherHeroBar(pageID: model.selectedPageID, scroll: scroll, isActive: model.section == .now))
      .weatherToolChrome()
      .navigationDestination(item: $pushed, destination: destination)
      .background {
        WeatherAppObserver(model: model)
      }
      .navigationTitle(title)
      .navigationBarTitleDisplayMode(.inline)
      // The title is where places are switched and added (docs/MESHWX_UI.md §4, §21): the place on
      // screen is picked in the list, and the last item opens Places for adding, removing and
      // reordering. The dots under it say there are more to swipe to.
      .toolbar {
        ToolbarItem(placement: .principal) {
          WeatherTitle(title: title, pages: model.pages, selectedID: model.selectedPageID, onSelect: model.showPage) {
            titleMenu
          }
        }
        // The map puts its own refresh in the same place.
        if model.section == .now {
          ToolbarItem(placement: .topBarTrailing) {
            WeatherRefreshButton(screen: screen, plan: model.plan(for: model.selectedPageID))
          }
        }
      }
      // Opened before location permission was ever granted: the list is where a place comes from,
      // and nothing is asked of the phone until the user taps My location or adds one (§5).
      .task {
        guard appState.locationService.authorizationStatus == .notDetermined,
              model.savedPlaces.isEmpty
        else { return }
        isShowingPlaces = true
      }
      .sheet(isPresented: $isShowingPlaces, onDismiss: applyPlaceAction) {
        WeatherPlacePickerView(model: model)
      }
      .alert(L10n.Weather.Weather.Channel.Alert.title, isPresented: $isConfirmingChannel) {
        Button(L10n.Weather.Weather.Channel.Alert.add) {
          addsChannelAfterAlert = true
        }
        Button(L10n.Weather.Weather.Common.cancel, role: .cancel) {}
      } message: {
        Text(L10n.Weather.Weather.Channel.Alert.message)
      }
      .onChange(of: isConfirmingChannel) { _, isShowing in
        // The write waits for the alert to be gone: the banner it came from disappears with it.
        guard !isShowing, addsChannelAfterAlert else { return }
        addsChannelAfterAlert = false
        Task { await model.addChannel() }
      }
      .errorAlert(Binding(get: { model.errorMessage }, set: { model.errorMessage = $0 }))
      .task(id: appState.servicesVersion) {
        await model.attach(appState: appState)
      }
      .onAppear {
        model.appear(appState: appState)
        // A pick made in a sheet the shell swap tore down: apply it, but never start a
        // permission prompt from here.
        if !isShowingPlaces, model.pendingPlaceAction != nil {
          _ = model.applyPendingPlaceAction(isLocationAuthorized: appState.locationService.isAuthorized)
        }
      }
      .onChange(of: appState.contactsVersion) {
        model.contactsChanged()
      }
      .onChange(of: scenePhase, initial: true) { _, phase in
        model.scenePhaseChanged(phase)
      }
      // An airport code names a station, and so does the line under the temperature. Both carry
      // the page they came from.
      .onChange(of: model.stationToOpen) { _, target in
        guard let target else { return }
        model.stationToOpen = nil
        pushed = .station(pageID: target.pageID, index: target.index)
      }
      // A tapped alert notification: the tool opens the alert it named as soon as it is on
      // screen, against the page the notification was raised for — which the target names, rather
      // than the pager being asked what page it is on mid-switch.
      .onChange(of: model.alertToOpen, initial: true) { _, target in
        guard let target else { return }
        model.alertToOpen = nil
        // A push under a sheet is a warning nobody sees: the tap opened it behind Places, which
        // went on reading "48° Clear" (docs/MESHWX_UI.md §3.3). The sheet goes first.
        if isShowingPlaces {
          alertAfterPlaces = target
          isShowingPlaces = false
        } else {
          open(target)
        }
      }
      // A warning tapped while the tool is already in front: nothing appears or comes to the
      // foreground, so nothing else would pick it up. Only while it *is* in front: otherwise the
      // app's router has the tab to change (`WeatherAlertNotificationRouting`), or `ToolsView` has
      // a detail screen to take away, and this root picks the alert up as it appears.
      .onChange(of: WeatherAlertNotificationTap.shared.pending) { _, tapped in
        guard tapped != nil, appState.isShowingWeatherTool, WeatherModelStore.shared.isRootOnScreen else { return }
        model.takeTappedAlert()
      }
  }

  // MARK: - Now, Map, Alerts

  @ViewBuilder
  private var sectionContent: some View {
    switch model.section {
    case .now:
      pager
    case .map:
      if let screen = model.screen ?? model.waitingRadarScreen {
        WeatherMapView(screen: screen) { pushed = .notifications(pageID: screen.pageID) }
      } else {
        waiting
      }
    }
  }

  private var waiting: some View {
    ProgressView()
      .controlSize(.large)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .themedCanvas(theme)
  }

  /// The page the pager is on, as its own screen. Nil only until its first build lands.
  private var screen: WeatherPageScreen? { model.screen }

  /// The place on screen names the screen, by the one label function every other screen uses
  /// (`WeatherFormatting.placeName`). The pages carry no headline of their own: the title bar
  /// says where you are, and the page gets on with the weather.
  private var title: String {
    guard let page = model.pages.first(where: { $0.id == model.selectedPageID }) else {
      return L10n.Weather.Weather.title
    }
    if let label = page.label { return WeatherFormatting.placeName(label) }
    guard let place = screen?.place else { return L10n.Weather.Weather.Picker.yourLocation }
    return WeatherFormatting.placeName(place.label)
  }

  private var selection: Binding<String> {
    Binding(
      get: { WeatherPages.selection(model.selectedPageID, in: model.pages) },
      set: { model.showPage($0) })
  }

  /// The same for the title's menu, where the page on screen can be picked again.
  private var menuSelection: Binding<String> {
    Binding(get: { selection.wrappedValue }, set: { model.pickPage($0) })
  }

  /// The title's menu: every page, the one on screen ticked, the way into Places, and then the
  /// stations and what the phone will tell you about without the tool open.
  @ViewBuilder
  private var titleMenu: some View {
    Picker(L10n.Weather.Weather.Place.places, selection: menuSelection) {
      ForEach(model.pages) { page in
        if page.id == WeatherPage.myLocationID {
          Label(L10n.Weather.Weather.Picker.yourLocation, systemImage: "location.fill")
            .tag(page.id)
        } else {
          Text(WeatherFormatting.placeName(page.label ?? ""))
            .tag(page.id)
        }
      }
    }
    .pickerStyle(.inline)
    Divider()
    Button(L10n.Weather.Weather.Place.manage, systemImage: "list.bullet") {
      isShowingPlaces = true
    }
    .accessibilityIdentifier("weather.places.button")
    Section {
      Button(L10n.Weather.Weather.Stations.title, systemImage: "thermometer.medium") {
        pushed = .stations(pageID: model.selectedPageID)
      }
      Button(L10n.Weather.Weather.Notifications.title, systemImage: "bell") {
        pushed = .notifications(pageID: model.selectedPageID)
      }
    }
  }

  private var pager: some View {
    TabView(selection: selection) {
      ForEach(model.pages) { page in
        WeatherPlacePageView(
          model: model,
          page: page,
          scroll: scroll,
          onOpenRadio: { pushed = .radio(pageID: page.id) },
          onOpenAlerts: { model.openMap() },
          onOpenAlert: { model.openMap(.alert($0)) },
          onOpenRadar: { model.openMap(.radar) },
          onAddChannel: { isConfirmingChannel = true },
          onOpenSettings: openSettings,
          onUseMyLocation: useMyLocation)
          .tag(page.id)
      }
    }
    // The dots are drawn under the title.
    .tabViewStyle(.page(indexDisplayMode: .never))
    // The pager itself, named for the UI tests that swipe it (docs/Testing.md).
    .accessibilityIdentifier("weather.pager")
    // The pager takes every point it is given. In a regular-width shell it used to size itself to
    // its content and leave half the column blank with the dots floating in the gap (landscape
    // iPhone, iPad).
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .ignoresSafeArea(.container, edges: .bottom)
  }

  /// What floats over the end of the page: a few seconds of notice, a request whose button is not
  /// on screen, and the switch.
  private var bottomEdge: some View {
    VStack(spacing: 4) {
      // A pull or a tap the radio cannot answer says so here rather than doing nothing at all
      // (docs/MESHWX_UI.md §3.1 U-6). Over the list, which must not jump for four seconds of notice.
      if let notice = model.blockedPullNotice {
        Text(notice)
          .font(.footnote)
          .multilineTextAlignment(.center)
          .padding(.horizontal, 14)
          .padding(.vertical, 8)
          .liquidGlass(in: .capsule)
          .padding(.horizontal, 24)
          .transition(.move(edge: .bottom).combined(with: .opacity))
          .accessibilityAddTraits(.updatesFrequently)
      }
      if model.section == .now {
        WeatherPendingBar(model: model, requestsOnScreen: requestsOnScreen)
      }
      WeatherSectionSwitch(selection: Binding(get: { model.section }, set: { model.section = $0 }))
    }
    .frame(maxWidth: .infinity)
    // The page fades out under the switch, so its words are never read through the glass.
    .background {
      let canvas = model.section == .map
        ? WeatherMapView.panelColor(theme) : theme.surfaces?.canvas ?? Color(.systemGroupedBackground)
      LinearGradient(colors: [canvas.opacity(0), canvas.opacity(0.94)], startPoint: .top, endPoint: .center)
        .ignoresSafeArea(edges: .bottom)
        .allowsHitTesting(false)
    }
    .animation(.default, value: model.blockedPullNotice)
    .sensoryFeedback(.warning, trigger: model.blockedPullCount)
  }

  /// One destination, driven by what was pushed: two `isPresented` destinations on one view can
  /// both be true, and then the stack has two ideas about what is on top of it.
  @ViewBuilder
  private func destination(_ push: Push) -> some View {
    // The page the push came from, never the page the pager has since landed on.
    if let screen = model.screen(for: push.pageID) {
      switch push {
      case let .station(_, index):
        WeatherStationDetailView(screen: screen, index: index)
      case .radio:
        WeatherRadioView(screen: screen)
      case .stations:
        WeatherStationsView(screen: screen)
      case .notifications:
        WeatherAlertNotificationsView(model: model) {
          pushed = nil
          isShowingPlaces = true
        }
      }
    } else {
      // A tapped notification can open the tool straight onto its alert, before the page it
      // was raised for has a build. Waiting is the honest screen; "this alert is no longer
      // active" would not be.
      waiting
        .weatherToolChrome()
    }
  }

  /// What the Update control on this screen speaks for: what it would send, and what the last
  /// tap or pull did send. The bottom bar is for a request neither of them shows.
  private var requestsOnScreen: Set<WeatherRequest> {
    guard let screen else { return [] }
    return Set(screen.plan.requests).union(screen.updateRequests)
  }

  // MARK: - Actions

  /// A tapped warning, on the map with its details, over nothing: whatever was pushed goes first.
  private func open(_ target: WeatherAlertTarget) {
    pushed = nil
    model.openMap(.alert(target.identity))
  }

  private func useMyLocation() {
    if appState.locationService.isLocationDenied {
      openSettings()
    } else {
      Task { await model.useMyLocation() }
    }
  }

  private func openSettings() {
    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
    openURL(url)
  }

  /// Runs after Places is gone, so a permission prompt never lands on a sheet that is dismissing —
  /// and only for the visit's live model.
  private func applyPlaceAction() {
    guard WeatherModelStore.shared.isCurrent(model) else {
      model.pendingPlaceAction = nil
      return
    }
    if model.applyPendingPlaceAction(isLocationAuthorized: appState.locationService.isAuthorized) {
      useMyLocation()
    }
    if let target = alertAfterPlaces {
      alertAfterPlaces = nil
      open(target)
    }
  }
}

/// The place's name, which is a menu, over the pager's dots.
private struct WeatherTitle<MenuContent: View>: View {
  let title: String
  let pages: [WeatherPage]
  let selectedID: String
  let onSelect: (String) -> Void
  @ViewBuilder let menu: MenuContent

  var body: some View {
    VStack(spacing: 5) {
      Menu {
        menu
      } label: {
        HStack(spacing: 5) {
          Text(title)
            .font(.headline)
            .lineLimit(1)
          Image(systemName: "chevron.down")
            .font(.caption2.weight(.bold))
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
        }
        .foregroundStyle(Color.primary)
        // A title's height is not a target's.
        .padding(.vertical, 10)
        .contentShape(.rect)
        .padding(.vertical, -10)
      }
      .accessibilityLabel(title)
      .accessibilityHint(L10n.Weather.Weather.Place.places)
      .accessibilityIdentifier("weather.title")
      if pages.count > 1 {
        dots
      }
    }
  }

  /// One dot per page, the page on screen filled — and My location is the arrow, as it is in Apple
  /// Weather, so the first dot says what the first page is.
  private var dots: some View {
    HStack(spacing: 6) {
      ForEach(pages) { page in
        Group {
          if page.id == WeatherPage.myLocationID {
            Image(systemName: "location.fill")
              .font(.system(size: 8, weight: .bold))
          } else {
            Circle()
              .frame(width: 5, height: 5)
          }
        }
        .foregroundStyle(page.id == selectedID ? AnyShapeStyle(.primary) : AnyShapeStyle(.tertiary))
      }
    }
    .frame(height: 8)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(L10n.Weather.Weather.Place.pageOf(
      (pages.firstIndex { $0.id == selectedID } ?? 0) + 1, pages.count
    ))
    .accessibilityIdentifier("weather.pageDots")
    // The page control's own gesture: swipe up or down on it to change the page, which is how a
    // VoiceOver user turns the pager whose sideways swipe VoiceOver keeps for itself.
    .accessibilityAdjustableAction { direction in
      guard let index = pages.firstIndex(where: { $0.id == selectedID }) else { return }
      switch direction {
      case .increment where index + 1 < pages.count: onSelect(pages[index + 1].id)
      case .decrement where index > 0: onSelect(pages[index - 1].id)
      default: break
      }
    }
  }
}

/// Now and Map, at the thumb's edge (docs/MESHWX_UI.md §21): where the app's own tab bar
/// was a moment ago, and in its shape.
private struct WeatherSectionSwitch: View {
  @Binding var selection: WeatherToolSection
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Namespace private var thumb

  var body: some View {
    HStack(spacing: 0) {
      ForEach(WeatherToolSection.allCases, id: \.self) { section in
        let isOn = section == selection
        Button {
          withAnimation(reduceMotion ? nil : .snappy(duration: 0.25)) { selection = section }
        } label: {
          Text(section.title)
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.horizontal, 6)
            .background {
              if isOn {
                Capsule()
                  .fill(.primary.opacity(0.16))
                  .matchedGeometryEffect(id: "thumb", in: thumb)
              }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.primary.opacity(isOn ? 1 : 0.7))
        .accessibilityAddTraits(isOn ? .isSelected : [])
      }
    }
    .padding(4)
    .liquidGlass(in: .capsule)
    .frame(maxWidth: 240)
    .padding(.horizontal, 24)
    .padding(.top, 6)
    .padding(.bottom, 4)
    .accessibilityElement(children: .contain)
    .accessibilityLabel(L10n.Weather.Weather.Section.label)
    .accessibilityIdentifier("weather.section")
  }
}

/// Watches the app values the screen reacts to, in a view of its own: reading the phone fix in
/// the screen's body would re-render the whole pager on every location update.
private struct WeatherAppObserver: View {
  @Environment(\.appState) private var appState

  let model: WeatherToolModel

  var body: some View {
    Color.clear
      .frame(width: 0, height: 0)
      .accessibilityHidden(true)
      .onChange(of: WeatherToolModel.sample(appState.locationService.currentLocation)) { _, sample in
        model.locationSampleChanged(sample)
      }
      .onChange(of: appState.locationService.authorizationStatus) {
        model.authorizationChanged()
      }
      // Contacts, then channels, then messages: past the channel phase the channel table is real.
      .onChange(of: appState.canRunSettingsStartupReads, initial: true) { _, isDone in
        model.channelSyncChanged(isDone: isDone)
      }
  }
}

#Preview {
  NavigationStack {
    WeatherToolView()
  }
  .environment(\.appState, AppState())
}
