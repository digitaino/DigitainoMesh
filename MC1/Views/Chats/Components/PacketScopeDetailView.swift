import CoreLocation
import MC1Services
import SwiftUI
import UIKit

/// Network View: where a message got to, as the observer network reported it (docs/PACKET_SCOPE.md).
///
/// It answers "did it get out, and how far" first, in towns, and explains rather than prompts.
/// Tapping an area shows the path that got there and the other paths to it.
struct PacketScopeDetailView: View {
  private enum Metrics {
    static let panelFraction: CGFloat = 0.5
    static let minimumListHeight: CGFloat = 132
    static let panelCornerRadius: CGFloat = 20
    static let margin: CGFloat = 12
    static let padding: CGFloat = 16
    static let minimumRowHeight: CGFloat = 44
    static let pathsBeforeShowAll = 5
    static let namesPerRow = 2
  }

  /// A message this new is still being reported, so the screen keeps asking.
  private static let livePollWindow: TimeInterval = 180
  private static let pollInterval: Duration = .seconds(6)
  private static let quietPollsBeforeStopping = 3
  private static let failuresBeforeStopping = 3

  private static let mainRoutePaint = MapOverlay.Paint.weightedLine(MapOverlay.WeightedLine(
    color: .systemBlue, width: 3...6, opacity: 0.6...0.95, casing: MapOverlay.Casing(extraWidth: 2.5)
  ))

  @Environment(\.appTheme) private var theme
  @Environment(\.appState) private var appState
  @Environment(\.dismiss) private var dismiss
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @AppStorage(AppStorageKey.packetScopeBaseURL.rawValue)
  private var baseURL = AppStorageKey.defaultPacketScopeBaseURL

  let message: MessageDTO
  let pathViewModel: MessagePathViewModel
  let userLocation: CLLocation?
  private let townNames: PacketScopeTownNames

  /// Held as state so one service, and its one network session, lasts as long as the screen.
  @State private var service: any PacketScopeServicing
  @State private var receptions: [PacketScopeReception]?
  @State private var observers: [PacketScopeObserver] = []
  @State private var errorText: String?
  @State private var isRefreshing = false
  @State private var isManualRefresh = false
  @State private var consecutiveFailures = 0
  @State private var isLive = false
  @State private var isSceneActive = true

  @State private var reach: PacketScopeReach?
  @State private var digest: PacketScopeDigest?
  /// The first round of town lookups, as done and total. The list waits for it.
  @State private var lookup: (done: Int, total: Int)?
  @State private var isLookingUpTowns = false
  @State private var hasNamedAreas = false

  @State private var selectedArea: String?
  @State private var selectedPath: String?
  @State private var showsAllPaths = false
  @State private var headerHeight: CGFloat = 0
  @State private var listHeight: CGFloat = 0
  @State private var panelHeight: CGFloat = 0
  @State private var copyTick = 0

  init(
    message: MessageDTO,
    pathViewModel: MessagePathViewModel,
    userLocation: CLLocation?,
    service: any PacketScopeServicing = PacketScopeService(),
    townNames: PacketScopeTownNames = .shared
  ) {
    self.message = message
    self.pathViewModel = pathViewModel
    self.userLocation = userLocation
    self.townNames = townNames
    _service = State(initialValue: service)
  }

  var body: some View {
    NavigationStack {
      content
        .navigationTitle(L10n.Localizable.PacketScope.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .topBarLeading) { refreshButton }
          ToolbarItemGroup(placement: .topBarTrailing) {
            copyButton
            Button(L10n.Localizable.Common.done) { dismiss() }
          }
        }
        .task { await liveRefreshLoop() }
        .task {
          // Without the roster the reports still name every observer, so a failure here is no error.
          guard let roster = try? await service.observers() else { return }
          observers = roster
          await rebuild()
        }
        .onAppear {
          // A sent message starts at its own recorded fix. Only one without it depends on the phone.
          if message.isOutgoing, message.userFixCoordinate == nil {
            appState.requestPhoneFixIfStale()
          }
        }
        .onChange(of: pathViewModel.isLoading) { _, isLoading in
          guard !isLoading else { return }
          Task { await rebuild() }
        }
        .onChange(of: scenePhase, initial: true) { _, phase in isSceneActive = phase == .active }
        .sensoryFeedback(.selection, trigger: selectedArea)
        .sensoryFeedback(.success, trigger: copyTick)
    }
  }

  // MARK: - Toolbar

  private var refreshButton: some View {
    Button {
      Task { await refresh(isManual: true) }
    } label: {
      Image(systemName: "arrow.clockwise")
        .opacity(isManualRefresh ? 0 : 1)
        .overlay { if isManualRefresh { ProgressView() } }
    }
    .disabled(isManualRefresh)
    .accessibilityLabel(L10n.Localizable.PacketScope.refresh)
  }

  private var copyButton: some View {
    Button {
      guard let reach else { return }
      UIPasteboard.general.string = PacketScopeText.summary(of: reach)
      copyTick += 1
    } label: {
      Image(systemName: "doc.on.doc")
    }
    .disabled(reach == nil)
    .accessibilityLabel(L10n.Localizable.PacketScope.copySummary)
  }

  // MARK: - Layout

  @ViewBuilder
  private var content: some View {
    if let reach, !reach.areas.isEmpty {
      GeometryReader { proxy in
        MessagePathMapCanvas(
          locatedNodes: nodes(for: reach),
          linesOverride: lines(for: reach),
          overlays: overlays(for: reach),
          cameraBottomPadding: panelHeight + proxy.safeAreaInsets.bottom,
          // Where it was not reported matters as much, so those rings are in the frame too.
          cameraCoordinates: reach.areas.map(\.coordinate) + [reach.digest.origin].compactMap(\.self)
            + reach.digest.silent.compactMap(\.coordinate),
          onPointTap: { point in
            select(reach.areas.first { PacketScopePinID.make("area:\($0.id)") == point.id }?.id)
          },
          onMapTap: { select(nil) },
          cameraFocus: cameraFocus(in: reach),
          labelPlacement: .collide,
          accessibilitySummary: lookup.map { L10n.Localizable.PacketScope.findingTowns($0.done, $0.total) }
            ?? PacketScopeText.headline(of: reach),
          showsUserPuck: false
        )
        .safeAreaInset(edge: .bottom, spacing: 0) {
          panel(for: reach, listBudget: max(Metrics.minimumListHeight, proxy.size.height * Metrics.panelFraction - headerHeight))
        }
      }
    } else {
      // Nothing to place: still loading, unheard, or heard only by stations without a location.
      List {
        if let reach, reach.digest.reportingCount > 0 {
          Section { header(for: reach) }.themedRowBackground(theme)
          Section { rows(for: reach) }.themedRowBackground(theme)
        } else {
          Section { status } footer: { statusFooter }.themedRowBackground(theme)
        }
      }
      .themedCanvas(theme)
    }
  }

  private var server: PacketScopeServer {
    PacketScopeServer(baseURL: baseURL)
  }

  private var isWaiting: Bool {
    receptions == nil || (receptions?.isEmpty == true && isLive)
  }

  @ViewBuilder
  private var status: some View {
    if let errorText {
      Label(errorText, systemImage: "exclamationmark.triangle").foregroundStyle(.secondary)
    } else if isWaiting {
      HStack(spacing: 10) {
        ProgressView()
        Text(L10n.Localizable.PacketScope.loading).foregroundStyle(.secondary)
      }
    } else {
      Label(L10n.Localizable.PacketScope.notObserved, systemImage: "waveform.slash").foregroundStyle(.secondary)
    }
  }

  @ViewBuilder
  private var statusFooter: some View {
    if errorText == nil, !isWaiting {
      // With the default server, "nobody heard it" is most often "nobody here listens where you are".
      Text(
        L10n.Localizable.PacketScope.notObservedFooter(server.host)
          + (server.isDefault ? "\n\n" + L10n.Localizable.PacketScope.defaultServerArea : "")
      )
    } else {
      Text(L10n.Localizable.PacketScope.source(server.host))
    }
  }

  private func panel(for reach: PacketScopeReach, listBudget: CGFloat) -> some View {
    VStack(spacing: 0) {
      Group {
        if let area = area(in: reach) {
          areaHeader(area)
        } else {
          header(for: reach)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, Metrics.padding)
      .padding(.vertical, 12)
      .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { headerHeight = $0 }
      Divider().padding(.horizontal, Metrics.padding)
      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          if let area = area(in: reach) {
            areaDetail(area, in: reach)
          } else {
            rows(for: reach)
          }
        }
        .padding(.horizontal, Metrics.padding)
        .padding(.bottom, 10)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { listHeight = $0 }
      }
      // A new area starts at its top, not where the list was scrolled to.
      .id(selectedArea)
      .scrollBounceBehavior(.basedOnSize)
      .frame(height: min(listHeight, listBudget))
    }
    .liquidGlass(in: .rect(cornerRadius: Metrics.panelCornerRadius))
    .padding(.horizontal, Metrics.margin)
    .padding(.bottom, Metrics.margin)
    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { panelHeight = $0 }
  }

  // MARK: - The answer

  private func header(for reach: PacketScopeReach) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      if let lookup {
        HStack(spacing: 8) {
          ProgressView().controlSize(.small)
          Text(L10n.Localizable.PacketScope.findingTowns(lookup.done, lookup.total))
        }
        .font(.headline)
      } else {
        Text(PacketScopeText.headline(of: reach)).font(.headline)
      }
      if let entry = reach.digest.entry {
        firstRepeater(entry, reportingCount: reach.digest.reportingCount)
      }
      if !reach.digest.directNames.isEmpty {
        Text(L10n.Localizable.PacketScope.heardDirectlyBy(reach.digest.directNames.formatted(.list(type: .and))))
          .font(.subheadline)
      }
      Text(PacketScopeText.facts(of: reach, isLive: isLive))
        .font(.caption)
        .foregroundStyle(.secondary)
      Label(L10n.Localizable.PacketScope.source(server.host), systemImage: "globe")
        .font(.caption)
        .foregroundStyle(.secondary)
      if message.sendCount > 1 {
        Text(L10n.Localizable.PacketScope.retriedFooter(message.sendCount))
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
    .fixedSize(horizontal: false, vertical: true)
    .accessibilityElement(children: .contain)
  }

  private func firstRepeater(_ entry: PacketScopeEntry, reportingCount: Int) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(alignment: .firstTextBaseline, spacing: 6) {
        Text(L10n.Localizable.PacketScope.firstRepeater).foregroundStyle(.secondary)
        PacketScopeHopName(hop: entry.hop)
      }
      .font(.subheadline)
      Text(L10n.Localizable.PacketScope.inReports(entry.observerCount, reportingCount))
        .font(.caption)
        .foregroundStyle(.secondary)
    }
  }

  // MARK: - Areas

  @ViewBuilder
  private func rows(for reach: PacketScopeReach) -> some View {
    if lookup == nil {
      ForEach(reach.areas) { area in
        Button { select(area.id) } label: { areaRow(area) }
          .buttonStyle(.plain)
      }
    }
    if reach.digest.usesShortIDs {
      footnote(L10n.Localizable.PacketScope.shortIDs)
    }
    if !message.isOutgoing, reach.digest.origin == nil {
      footnote(L10n.Localizable.PacketScope.unknownStart)
    }
    stationSection(L10n.Localizable.PacketScope.noLocationSection, reach.digest.unlocated)
    stationSection(L10n.Localizable.PacketScope.noReport, reach.digest.silent, footer: L10n.Localizable.PacketScope.noReportFooter)
    stationSection(L10n.Localizable.PacketScope.offline, reach.digest.offline)
    footnote(L10n.Localizable.PacketScope.coverageFooter(server.host))
  }

  private func areaRow(_ area: PacketScopeArea) -> some View {
    HStack(spacing: 8) {
      VStack(alignment: .leading, spacing: 2) {
        Text(area.name).font(.body)
        Text(PacketScopeText.subtitle(of: area, namesShown: Metrics.namesPerRow))
          .font(.caption)
          .foregroundStyle(.secondary)
          .lineLimit(2)
      }
      Spacer(minLength: 8)
      if let distance = area.distance {
        Text(PacketScopeText.distance(distance))
          .font(.subheadline.monospacedDigit())
          .foregroundStyle(.secondary)
      }
      Image(systemName: "chevron.right")
        .font(.caption.weight(.semibold))
        .foregroundStyle(.tertiary)
        .accessibilityHidden(true)
    }
    .frame(minHeight: Metrics.minimumRowHeight)
    .padding(.vertical, 4)
    .contentShape(.rect)
    .accessibilityElement(children: .combine)
  }

  @ViewBuilder
  private func stationSection(_ title: String, _ stations: [PacketScopeStation], footer: String? = nil) -> some View {
    if !stations.isEmpty {
      VStack(alignment: .leading, spacing: 6) {
        Text(title).font(.subheadline.weight(.semibold)).accessibilityAddTraits(.isHeader)
        ForEach(stations) { station in
          HStack {
            Text(station.name)
            Spacer()
            if title == L10n.Localizable.PacketScope.offline, let lastSeen = station.lastSeen {
              Text(L10n.Localizable.PacketScope.lastSeen(lastSeen.formatted(date: .abbreviated, time: .omitted)))
                .foregroundStyle(.secondary)
            }
          }
          .font(.subheadline)
        }
        if let footer {
          Text(footer).font(.caption).foregroundStyle(.secondary)
        }
      }
      .padding(.top, 14)
    }
  }

  private func footnote(_ text: String) -> some View {
    Text(text)
      .font(.caption)
      .foregroundStyle(.secondary)
      .padding(.top, 10)
  }

  // MARK: - One area

  private func area(in reach: PacketScopeReach) -> PacketScopeArea? {
    reach.areas.first { $0.id == selectedArea }
  }

  private func path(in area: PacketScopeArea) -> PacketScopePath? {
    area.paths.first { $0.id == selectedPath } ?? area.paths.first
  }

  private func areaHeader(_ area: PacketScopeArea) -> some View {
    HStack(spacing: 2) {
      Button { select(nil) } label: {
        Image(systemName: "chevron.left")
          .font(.body.weight(.semibold))
          .frame(width: Metrics.minimumRowHeight, height: Metrics.minimumRowHeight)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .padding(.leading, -12)
      .accessibilityLabel(L10n.Localizable.PacketScope.allAreas)
      VStack(alignment: .leading, spacing: 2) {
        Text(area.name).font(.headline).accessibilityAddTraits(.isHeader)
        Text(PacketScopeText.subtitle(of: area, namesShown: area.places.count))
          .font(.caption)
          .foregroundStyle(.secondary)
          .lineLimit(2)
      }
      Spacer(minLength: 0)
      if let distance = area.distance {
        Text(PacketScopeText.distance(distance)).font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
      }
    }
  }

  @ViewBuilder
  private func areaDetail(_ area: PacketScopeArea, in reach: PacketScopeReach) -> some View {
    if let shown = path(in: area) {
      Text(L10n.Localizable.PacketScope.howItGotThere)
        .font(.subheadline.weight(.semibold))
        .accessibilityAddTraits(.isHeader)
        .padding(.top, 12)
      step(L10n.Localizable.PacketScope.sentBy) {
        Text(reach.digest.originName ?? senderName)
      }
      ForEach(shown.hops) { hop in
        step("\(hop.position)", isOnMap: !isPlaceless(hop)) { PacketScopeHopName(hop: hop) }
      }
      step(shown.place.kind == .observer ? L10n.Localizable.PacketScope.heardAt : L10n.Localizable.PacketScope.relayedBy) {
        HStack {
          Text(shown.place.name)
          if let snr = shown.directSNR {
            Text(PacketScopeText.decibels(snr)).foregroundStyle(SNRQuality(snr: snr).color)
          }
        }
      }
      otherPaths(area, besides: shown)
    }
  }

  /// A known repeater that publishes no location. A guess already says why it is not drawn.
  private func isPlaceless(_ hop: PacketScopeHop) -> Bool {
    if case .certain(_, _, nil) = hop.identity { return true }
    return false
  }

  private var senderName: String {
    message.isOutgoing
      ? appState.connectedDevice?.nodeName ?? L10n.Chats.Chats.Path.Receiver.you
      : message.senderNodeName ?? L10n.Chats.Chats.Message.Sender.unknown
  }

  private func step(_ label: String, isOnMap: Bool = true, @ViewBuilder value: () -> some View) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 10) {
      Text(label)
        .font(.caption.monospacedDigit())
        .foregroundStyle(.secondary)
        .frame(minWidth: 56, alignment: .leading)
      value().font(.subheadline)
      Spacer(minLength: 0)
      if !isOnMap {
        Text(L10n.Localizable.PacketScope.hopNotOnMap).font(.caption).foregroundStyle(.secondary)
      }
    }
    .padding(.vertical, 6)
    .accessibilityElement(children: .contain)
  }

  /// The other ways it got here. Repeaters the shown path also used are quiet, so what differs
  /// stands out.
  @ViewBuilder
  private func otherPaths(_ area: PacketScopeArea, besides shown: PacketScopePath) -> some View {
    let others = area.paths.filter { $0.id != shown.id }
    if !others.isEmpty {
      let shared = Set(shown.hops.map(\.shortID))
      Text(L10n.Localizable.PacketScope.otherPaths(others.count))
        .font(.subheadline.weight(.semibold))
        .accessibilityAddTraits(.isHeader)
        .padding(.top, 14)
      ForEach(showsAllPaths ? others : Array(others.prefix(Metrics.pathsBeforeShowAll))) { path in
        Button { selectedPath = path.id } label: {
          VStack(alignment: .leading, spacing: 2) {
            PacketScopeText.comparison(of: path, shared: shared).font(.subheadline)
            Text("\(PacketScopeText.hops(path.hops.count)) · \(path.place.name)")
              .font(.caption)
              .foregroundStyle(.secondary)
          }
          .frame(maxWidth: .infinity, minHeight: Metrics.minimumRowHeight, alignment: .leading)
          .padding(.vertical, 4)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(L10n.Localizable.PacketScope.hintRoute)
      }
      if !showsAllPaths, others.count > Metrics.pathsBeforeShowAll {
        Button(L10n.Localizable.PacketScope.showAll) { showsAllPaths = true }
          .frame(minHeight: Metrics.minimumRowHeight)
      }
    }
  }

  private func select(_ area: String?) {
    guard area != selectedArea else { return }
    withAnimation(reduceMotion ? nil : .default) {
      selectedArea = area
      selectedPath = nil
      showsAllPaths = false
    }
  }

  // MARK: - Map

  private func nodes(for reach: PacketScopeReach) -> [(point: MapPoint, coordinate: CLLocationCoordinate2D)] {
    let digest = reach.digest
    let focus = area(in: reach)
    var points: [MapPoint] = []
    func pin(_ key: String, _ coordinate: CLLocationCoordinate2D, _ style: MapPoint.PinStyle, _ label: String?, priority: Int, hop: Int? = nil) {
      points.append(MapPoint(
        id: PacketScopePinID.make(key), coordinate: coordinate, pinStyle: style, label: label,
        isClusterable: false, hopIndex: hop, badgeText: nil, labelPriority: priority
      ))
    }
    if let origin = digest.origin {
      pin("origin", origin, .pointA, digest.originName ?? senderName, priority: 0)
    }
    if let focus, let path = path(in: focus) {
      for hop in path.hops {
        guard case let .certain(key, name, coordinate?) = hop.identity else { continue }
        pin("hop:\(key.hexString):\(hop.position)", coordinate, .repeaterRingWhite, name, priority: hop.position, hop: hop.position)
      }
      pin("area:\(focus.id)", path.place.coordinate, .areaReached, path.place.name, priority: 1)
      return points.map { ($0, $0.coordinate) }
    }
    if case let .certain(key, name, coordinate?) = digest.entry?.hop.identity {
      pin("hop:\(key.hexString)", coordinate, .repeaterHop, name, priority: 1)
    }
    let edges = Set(reach.edges.map(\.areaName))
    for (rank, area) in reach.areas.enumerated() {
      pin("area:\(area.id)", area.coordinate, .areaReached, lookup == nil ? area.name : nil, priority: (edges.contains(area.name) ? 2 : 10) + rank)
    }
    for station in digest.silent {
      guard let coordinate = station.coordinate else { continue }
      pin("silent:\(station.id)", coordinate, .areaSilent, nil, priority: 1000)
    }
    return points.map { ($0, $0.coordinate) }
  }

  private func lines(for reach: PacketScopeReach) -> [MapLine] {
    guard let area = area(in: reach), let path = path(in: area) else { return [] }
    return path.segments(from: reach.digest.origin).enumerated().map { index, run in
      MapLine(id: "scope-path-\(path.id)-\(index)", coordinates: run, style: .messagePath, opacity: 1)
    }
  }

  private func overlays(for reach: PacketScopeReach) -> [MapOverlay] {
    guard area(in: reach) == nil, !reach.digest.mainRoute.isEmpty else { return [] }
    return [MapOverlay(
      id: "scope-main-route",
      features: reach.digest.mainRoute.map { link in
        MapOverlay.Feature(
          id: link.id, geometry: .polyline([link.from, link.to]),
          weight: Double(link.observerCount) / Double(max(1, reach.digest.reportingCount))
        )
      },
      paint: Self.mainRoutePaint
    )]
  }

  private func cameraFocus(in reach: PacketScopeReach) -> MessagePathMapCanvas.CameraFocus? {
    guard let area = area(in: reach), let path = path(in: area) else { return nil }
    let coordinates = [reach.digest.origin].compactMap(\.self) + path.hops.compactMap(\.coordinate) + [path.place.coordinate]
    guard coordinates.count >= 2 else { return nil }
    return MessagePathMapCanvas.CameraFocus(id: path.id, coordinates: coordinates)
  }

  // MARK: - Loading

  private func refresh(isManual: Bool = false) async {
    guard let hash = message.packetContentHash, !isRefreshing else { return }
    isRefreshing = true
    isManualRefresh = isManual
    defer {
      isRefreshing = false
      isManualRefresh = false
    }
    do {
      guard let observations = try await service.observations(for: [hash])[hash] else {
        throw PacketScopeServiceError.serverStarting
      }
      receptions = PacketScopeFold.receptions(from: observations)
      errorText = nil
      consecutiveFailures = 0
      await rebuild()
    } catch {
      consecutiveFailures += 1
      // A failed refresh never blanks what is already on screen.
      if receptions == nil { errorText = error.localizedDescription }
    }
  }

  /// Works the answer out again from what is in now.
  private func rebuild() async {
    guard let receptions, !receptions.isEmpty else { return }
    let digest = PacketScopeDigest.make(
      message: message, receptions: receptions, observers: observers,
      contacts: pathViewModel.contacts, repeaters: pathViewModel.repeaters,
      discoveredRepeaters: pathViewModel.discoveredRepeaters,
      userLocation: userLocation ?? appState.bestAvailableLocation,
      localName: appState.connectedDevice?.nodeName ?? L10n.Chats.Chats.Path.Receiver.you
    )
    self.digest = digest
    let known = await townNames.known(for: digest.places)
    let needsLookup = known.count < digest.places.count
    // Areas merge as their towns come in. The first time, the list waits for that to finish, so
    // rows do not move under a finger.
    if needsLookup, !hasNamedAreas, lookup == nil { lookup = (0, digest.places.count - known.count) }
    if !needsLookup { hasNamedAreas = true }
    reach = PacketScopeReach.make(digest: digest, towns: known)
    if needsLookup { await lookUpTowns() }
  }

  /// One lookup at a time. Places that turn up meanwhile, such as when the observer list comes in
  /// after the reports, get a round of their own before the answer shows.
  private func lookUpTowns() async {
    guard !isLookingUpTowns else { return }
    isLookingUpTowns = true
    var asked: Set<String> = []
    while let places = digest?.places, !asked.isSuperset(of: places.map(\.id)) {
      asked.formUnion(places.map(\.id))
      await townNames.lookUpMissing(in: places) { @MainActor done, total in
        if !hasNamedAreas { lookup = (done, total) }
      }
    }
    isLookingUpTowns = false
    hasNamedAreas = true
    lookup = nil
    guard let digest else { return }
    reach = await PacketScopeReach.make(digest: digest, towns: townNames.known(for: digest.places))
  }

  /// One lookup always. While the message is new it keeps asking, and stops after three quiet
  /// answers or three failures. It waits while the app is in the background.
  private func liveRefreshLoop() async {
    isLive = isWithinLiveWindow
    defer { isLive = false }
    await refresh()
    var quietPolls = 0
    var lastCount = reportCount
    while isWithinLiveWindow, quietPolls < Self.quietPollsBeforeStopping, consecutiveFailures < Self.failuresBeforeStopping {
      do { try await Task.sleep(for: Self.pollInterval * (1 << consecutiveFailures)) } catch { return }
      guard isSceneActive else { continue }
      await refresh()
      quietPolls = reportCount == lastCount ? quietPolls + 1 : 0
      lastCount = reportCount
    }
  }

  private var reportCount: Int {
    receptions?.map(\.receptionCount).reduce(0, +) ?? 0
  }

  /// `createdAt` comes from backups unchecked: a time in the future must not poll forever.
  private var isWithinLiveWindow: Bool {
    let age = Date().timeIntervalSince(message.createdAt)
    return age >= 0 && age < Self.livePollWindow
  }
}

/// A repeater's name, as sure as we are of it. A guess says so, and a tap lists what else it could be.
private struct PacketScopeHopName: View {
  let hop: PacketScopeHop
  @State private var showsAlternatives = false

  var body: some View {
    if case let .probable(_, others) = hop.identity {
      Button { showsAlternatives = true } label: {
        HStack(spacing: 4) {
          Text(PacketScopeText.name(of: hop))
          Image(systemName: "questionmark.circle").foregroundStyle(.secondary)
        }
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .popover(isPresented: $showsAlternatives) {
        Text(PacketScopeText.explanation(of: hop, others: others))
          .font(.subheadline)
          .fixedSize(horizontal: false, vertical: true)
          .padding()
          .frame(idealWidth: 280)
          .presentationCompactAdaptation(.popover)
      }
    } else {
      Text(PacketScopeText.name(of: hop))
    }
  }
}

/// Every sentence the screen, VoiceOver and Copy share.
@MainActor
enum PacketScopeText {
  static func headline(of reach: PacketScopeReach) -> String {
    let names = reach.areas.map(\.name)
    if names.isEmpty { return L10n.Localizable.PacketScope.reportedByCount(reach.digest.reportingCount) }
    guard !reach.edges.isEmpty else {
      return names.count <= 3
        ? L10n.Localizable.PacketScope.reachedList(names.formatted(.list(type: .and)))
        : L10n.Localizable.PacketScope.reachedAreas(names.count, names.prefix(3).joined(separator: ", "))
    }
    let edges = reach.edges.map { edge in
      switch edge.direction {
      case .north: L10n.Localizable.PacketScope.north(edge.areaName)
      case .west: L10n.Localizable.PacketScope.west(edge.areaName)
      case .south: L10n.Localizable.PacketScope.south(edge.areaName)
      case .east: L10n.Localizable.PacketScope.east(edge.areaName)
      }
    }
    return L10n.Localizable.PacketScope.reachedAreas(names.count, edges.joined(separator: ", "))
  }

  static func facts(of reach: PacketScopeReach, isLive: Bool) -> String {
    let digest = reach.digest
    return [
      reach.farthest.map { L10n.Localizable.PacketScope.farthestDistance(distance($0)) },
      digest.silent.isEmpty && digest.offline.isEmpty
        ? L10n.Localizable.PacketScope.reportedByCount(digest.reportingCount)
        : L10n.Localizable.PacketScope.reportedBy(digest.reportingCount, digest.onlineCount),
      isLive ? L10n.Localizable.PacketScope.stillArriving : nil,
    ].compactMap(\.self).joined(separator: " · ")
  }

  static func subtitle(of area: PacketScopeArea, namesShown: Int) -> String {
    let names = area.places.map(\.name)
    let more = names.count - namesShown
    return "\(hops(area.hopCount)) · \(names.prefix(namesShown).joined(separator: ", "))" + (more > 0 ? " +\(more)" : "")
  }

  static func hops(_ count: Int) -> String {
    switch count {
    case 0: L10n.Localizable.PacketScope.direct
    case 1: L10n.Localizable.PacketScope.hopOne
    default: L10n.Localizable.PacketScope.hopCount(count)
    }
  }

  static func name(of hop: PacketScopeHop) -> String {
    switch hop.identity {
    case let .certain(_, name, _): name
    case let .probable(name, _): L10n.Localizable.PacketScope.probably(name)
    case .unknown: L10n.Localizable.PacketScope.unknownRepeater(hop.shortID)
    }
  }

  static func explanation(of hop: PacketScopeHop, others: [String]) -> String {
    others.isEmpty
      ? L10n.Localizable.PacketScope.guessOnlyMatch(hop.shortID)
      : L10n.Localizable.PacketScope.guessOthers(hop.shortID, others.formatted(.list(type: .or)))
  }

  /// A path on one line, with the repeaters it shares with the shown one in grey.
  static func comparison(of path: PacketScopePath, shared: Set<String>) -> Text {
    guard !path.hops.isEmpty else { return Text(L10n.Localizable.PacketScope.direct) }
    return path.hops.enumerated().reduce(Text(verbatim: "")) { text, item in
      let name = Text(verbatim: name(of: item.element))
        .foregroundStyle(shared.contains(item.element.shortID) ? HierarchicalShapeStyle.secondary : .primary)
      return item.offset == 0 ? name : Text("\(text)\(Text(verbatim: " › ").foregroundStyle(.tertiary))\(name)")
    }
  }

  static func distance(_ metres: CLLocationDistance) -> String {
    Measurement(value: metres, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated, usage: .road))
  }

  static func decibels(_ snr: Double) -> String {
    "\(snr.formatted(.number.precision(.fractionLength(0...1)))) \(L10n.RemoteNodes.RemoteNodes.Status.snrBadgeUnit)"
  }

  /// What Copy puts on the clipboard: only what the screen says, never the packet's identifier.
  static func summary(of reach: PacketScopeReach) -> String {
    var lines = [headline(of: reach)]
    if let entry = reach.digest.entry {
      lines.append("\(L10n.Localizable.PacketScope.firstRepeater): \(name(of: entry.hop))")
    }
    lines.append(facts(of: reach, isLive: false))
    lines += reach.areas.map { area in
      "• \(area.name)" + (area.distance.map { ", \(distance($0))" } ?? "") + ", \(hops(area.hopCount))"
    }
    return lines.joined(separator: "\n")
  }
}
