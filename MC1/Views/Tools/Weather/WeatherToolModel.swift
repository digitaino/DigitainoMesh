import CoreLocation
import Foundation
import MC1Services
import MeshWX
import OSLog
import SwiftUI
import UserNotifications

/// Long-lived tasks the model owns. Cancelled when the model goes, which is when the visit to the
/// tool ends (`WeatherModelStore`).
final class WeatherTaskHolder {
  private var tasks: [String: Task<Void, Never>] = [:]

  func replace(_ key: String, with task: Task<Void, Never>) {
    tasks[key]?.cancel()
    tasks[key] = task
  }

  func cancel(_ key: String) {
    tasks[key]?.cancel()
    tasks[key] = nil
  }

  deinit {
    for task in tasks.values {
      task.cancel()
    }
  }
}

/// What Places asked for, applied once its sheet has gone.
enum WeatherPlacePickerAction: Equatable {
  case place(WeatherSavedPlace)
  case currentLocation
  /// A weather station found by its airport code: it opens **that station's screen and nothing
  /// else** (docs/MESHWX_UI.md §12, §3.1 U-3).
  ///
  /// It used to do three things at once — push the station, save a place, and make that place a
  /// page — so typing KAUS produced a second page called "Austin" beside the one already there,
  /// and TJSJ produced a page called "Eleanor Roosevelt". An airport code is a question about a
  /// station, not a place someone wants to keep.
  case station(index: UInt16)
}

/// A station screen to push, **and the page it was asked for from** (docs/MESHWX_UI.md §13).
///
/// The page travels with the request. Without it the pager pushed whatever page it happened to be
/// on by the time the destination was built, which for a notification tap is the page being
/// switched *away* from: the tap selects the alert's own page and sets the alert in the same
/// turn, so a destination that reads "the page the pager is on" can be one page behind.
struct WeatherStationTarget: Equatable {
  let pageID: String
  let index: UInt16
}

/// An alert to push, and the page it is to be judged against — "Covers Austin" is a sentence
/// about one place, and the map is framed on it.
struct WeatherAlertTarget: Equatable {
  let pageID: String
  let identity: MeshWXWarningIdentity
}

/// One page's own screen: the build made for that page, and the model behind it
/// (docs/MESHWX_UI.md §13).
///
/// Every screen reached from a page is handed one of these rather than the model, so what it
/// shows is the place it was opened from and never whichever page the pager has since landed on.
/// The build is read back by page id while the model still holds it, so an answer that arrives
/// with a detail screen open shows on it.
@MainActor
struct WeatherPageScreen {
  let model: WeatherToolModel
  /// The build this screen was opened with, and what it falls back to if the page's build is
  /// evicted from under a pushed screen.
  let opened: WeatherPageBuild

  var pageID: String { opened.pageID }
  var build: WeatherPageBuild { model.build(for: pageID) ?? opened }
  var snapshot: WeatherScreenSnapshot { build.snapshot }
  var context: WeatherScreenContext { build.context }
  var place: WeatherPlace? { snapshot.place }
  var now: Date { model.now }

  /// The place's name, "Austin, TX" — the one label every screen uses (§3.1 U-12).
  var placeName: String? {
    snapshot.place.map { WeatherFormatting.placeName($0.label) }
  }

  /// The bot **this page** would ask. What a screen shows may have come from another one, and
  /// then it is named from the item (`WeatherToolModel.botName`), not from here.
  var sourceName: String {
    guard let source = snapshot.source else { return L10n.Weather.Weather.Bot.generic }
    return WeatherFormatting.botName(botID: source.botID, bot: source.bot)
  }

  // MARK: - Update (§11), per page

  var plan: WeatherUpdatePlan { model.plan(for: pageID) }
  var isUpdating: Bool { model.isUpdating(pageID: pageID) }
  var updateRequests: Set<WeatherRequest> { model.updateRequests(pageID: pageID) }
  var updateStatusText: String? { model.updateStatusText(pageID: pageID) }

  // MARK: - Requests derived from this page's place

  /// The state storm reports and rainfall ask for on this page.
  var reportState: String? { model.reportState(for: pageID) }

  func alertsRequest(for status: WeatherAlertStatus) -> WeatherRequest {
    model.alertsRequest(for: status, in: context)
  }

  /// "Ask for alerts" on the Weather radio page, whose sentence is about the page's own source:
  /// chosen from the source's state and sent to it, whichever bot the alert status names.
  func radioAlertsRequest(for status: WeatherRadioStatus) -> WeatherRequest {
    guard case let .mayMiss(gap) = status, let source = context.sourceState else { return .digest }
    return switch gap {
    case let .listedAlert(identity): model.listedAlertRequest(identity, from: source, in: context)
    case .missedSomething, .unfinished: model.missedMessagesRequest(from: source, in: context)
    case .lostAlert, .listOld, .noList: .digest
    }
  }

  /// The bot "Ask for alerts" goes to: the bot the status names when that is not the page's
  /// source (phase 2), else nil for the source.
  func alertsBotID(for status: WeatherAlertStatus) -> UInt16? {
    guard let botID = status.namedBotID, botID != snapshot.source?.botID,
      context.gapState != nil else { return nil }
    return botID
  }

  /// "WX-SAT 2B11" for the bot whose cancel ended an `.ended` alert (phase 2), else nil.
  func endedByLabel(_ item: WeatherAlertItem) -> String? {
    guard case let .ended(_, botID) = item.kind else { return nil }
    return model.botLabel(botID)
  }

  var missingWarnings: [MeshWXWarningIdentity] { context.sourceState?.missingWarnings(at: now) ?? [] }
  var missingWarningsRequest: WeatherRequest? { model.missingWarningsRequest(in: context) }
  var missingNotAvailable: Set<MeshWXWarningIdentity> { model.missingNotAvailable(in: context) }

  // MARK: - Radar (docs/MESHWX_UI.md §18)

  /// The forecaster's key points for this place, or nil: not asked for, not his to say, or old
  /// (docs/MESHWX_UI.md §19).
  var keyPoints: WeatherKeyPoints? {
    WeatherKeyPoints.make(
      choice: WeatherReportSelection.choose(
        texts: snapshot.texts, subject: .forecastDiscussion,
        request: WeatherReportProduct.discussion.request(screen: self), isByArea: true
      ),
      now: now
    )
  }

  /// The radar section of this page, built with the rest of the snapshot.
  var radar: WeatherRadarCard { snapshot.radar }

  /// What the Map's radar page says of the ground on screen. Nil with the page closed, for a place with no coordinate,
  /// and until the page of the place is built.
  var radarPage: WeatherRadarPage? { model.radarPage(forPageID: pageID) }

  /// What the radar page says of its asks. The button, its line and the refresh button go by this. While the person
  /// moves the map it stays as it was, but for what a tap of theirs brings.
  var radarAskLine: WeatherRadarAskLine? { model.radarSaid?.line ?? liveRadarAskLine }

  /// `radarAskLine` as it is at this moment. Nil without a radar page.
  var liveRadarAskLine: WeatherRadarAskLine? {
    guard let page = radarPage, let mosaic = model.radarMosaic else { return nil }
    // What came of a tap while the map moves is about the ground that was tapped.
    let ground = model.radarTapGround ?? page.ground
    let asked = model.leadingRadarAsk(on: ground)
    let status = asked.map { model.radarStatus(of: $0, on: ground) }
    let arriving = arrivingRadarLoop?.square
    let tooSoon = switch model.rateLimitedRequest {
    case .radar?, .radarLoop?: true
    default: false
    }
    return .make(
      asked: asked, askedStatus: status, isOnScreen: asked?.isOnScreen(ground) ?? false, title: page.spot?.name,
      arriving: arriving, isArrivingOnScreen: arriving.map { WeatherRadarAsked.isOnScreen($0, ground) } ?? false,
      block: snapshot.requestBlock, isOtherPending: model.isOtherThanRadarPending, isTooSoon: tooSoon,
      brought: brought(by: asked, status, mosaic, on: ground),
      quietSince: snapshot.sourceQuietSince, isRunning: model.radarPlayer.run != nil,
      isMiddleGray: page.middle == .gray && !page.isTooWide,
      isWiderNews: WeatherRadarAskLine.isWiderNews(
        model.radarWider, shown: page.picture?.stored, aim: page.aim, now: now),
      isPartlyOld: page.isPartlyOld
    )
  }

  private func brought(
    by asked: WeatherRadarAsked?, _ status: WeatherRequestStatus?, _ mosaic: WeatherRadarMosaic, on ground: WeatherRadarGround
  ) -> WeatherRadarAskLine.Brought? {
    let isUnchanged = if let asked, case .unchanged? = model.answerNotes[asked.request] { true } else { false }
    return WeatherRadarAskLine.brought(
      by: asked, status: status, isUnchanged: isUnchanged, tiles: model.radarTiles, mosaic: mosaic, on: ground)
  }

  /// The longer sentences that stand under the Get button over one ground or another: why nothing can be asked, and
  /// what became of each ask over its own ground. The panel keeps their room over any ground, so that a pan away from
  /// the ground of an ask and back changes no height. While the person moves the map the room stays as it was.
  var radarLineRoom: [String] { model.radarSaid?.room ?? liveRadarLineRoom }

  var liveRadarLineRoom: [String] {
    guard let page = radarPage, let mosaic = model.radarMosaic else { return [] }
    var lines: [(line: WeatherRadarAskLine, asked: WeatherRadarAsked?)] = []
    if let block = snapshot.requestBlock { lines.append((.blocked(block), nil)) }
    if let since = snapshot.sourceQuietSince { lines.append((.quiet(since), nil)) }
    for asked in model.radarAsks {
      let size = page.ground.size
      let own = WeatherRadarGround.flat(
        asked.spot ?? .home(for: asked.home ?? WeatherRadarSquare.middle(asked.tile), size: size), size: size)
      let status = model.radarStatus(of: asked, on: own)
      let line = WeatherRadarAskLine.make(
        asked: asked, askedStatus: status, isOnScreen: true, title: nil, arriving: nil, isArrivingOnScreen: false, block: nil,
        isOtherPending: false, isTooSoon: false, brought: brought(by: asked, status, mosaic, on: own), quietSince: nil,
        isRunning: false, isMiddleGray: false, isWiderNews: false, isPartlyOld: false)
      if line.mayGrow { lines.append((line, asked)) }
    }
    return lines.map { words(of: $0.line, asked: $0.asked, on: page).text }
  }

  /// The Get button takes a tap: there is something to get, and nothing else is on the air.
  var canGetRadar: Bool { radarPage?.aim.tile != nil && radarAskLine?.canAsk == true }

  /// The Map's refresh button spins: on the radar page while any radar ask of this phone is on the air.
  var isMapRefreshBusy: Bool {
    guard model.mapFocus == .radar else {
      if case .pending = model.status(for: mapRefresh.request) { return true }
      return false
    }
    return !model.radarOnAir.isEmpty || arrivingRadarLoop != nil
  }

  /// The Map's refresh button takes a tap, if only to say why nothing is asked. On the radar page it is off where the
  /// Get button has nothing to get, and while the page of the place is not built.
  var isMapRefreshEnabled: Bool {
    if model.mapFocus == .radar, place != nil || model.build(for: pageID) == nil, radarPage?.aim.tile == nil { return false }
    return !isMapRefreshBusy
  }

  /// `radarAskLine` in words, and whether they are a caution. While the details are folded the line has room for what
  /// the pictures say, since nothing else says it.
  var radarAskLineText: (text: String, isCaution: Bool)? {
    if let said = model.radarSaid { return (said.text, said.isCaution) }
    guard let page = radarPage, let line = liveRadarAskLine else { return nil }
    return words(of: line, asked: model.leadingRadarAsk(on: model.radarTapGround ?? page.ground), on: page)
  }

  private func words(
    of line: WeatherRadarAskLine, asked: WeatherRadarAsked?, on page: WeatherRadarPage
  ) -> (text: String, isCaution: Bool) {
    let request = asked?.request ?? page.aim.request
    return WeatherCopy.radarAskLine(
      line, source: sourceName, request: request, answer: request.flatMap { model.answerNotes[$0] },
      holdsPicture: asked.map(holdsRadar) ?? true, reading: WeatherCopy.radarReading(page, isFull: false),
      showsDetails: model.areRadarDetailsShown, now: now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }

  /// What VoiceOver reads for the radar page: the title, the one time and what the pictures say. During a run the time
  /// is that of the mark on the map, and what the newest pictures say is left out.
  func radarSpoken(namesButton: Bool = false) -> String {
    WeatherCopy.radarSpoken(
      page: radarPage, run: model.radarPlayer.run, mark: model.radarPlayer.mark, namesButton: namesButton, now: now,
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }

  /// A picture of the very patch asked for is on the phone, drawn or not, or the one the weather radio sent in its
  /// place and has refused to send again so soon.
  func holdsRadar(of asked: WeatherRadarAsked) -> Bool {
    WeatherRadarPick.held(asked.patchInForce, tiles: model.heldRadar, now: now) != nil || model.isFallbackRefused(asked)
  }

  /// How many packets the rest of an hour is likely to cost, from what this page's own radio sent.
  func radarLoopCost(_ tile: MeshWXRadarTile, _ loop: WeatherRadarLoop) -> Int {
    loop.packetCost(square: tile, sourceTiles: context.sourceState?.radarTiles ?? [], now: now)
  }

  /// The last hour this phone asked for, while its pictures are still arriving: every other radar ask
  /// waits for it.
  var arrivingRadarLoop: WeatherRadarLoopAsk? {
    guard let ask = model.radarLoopAsk else { return nil }
    let loop = WeatherRadarLoop.make(tile: ask.square, tiles: model.heldRadar, now: now)
    return ask.isArriving(loop: loop, now: now) ? ask : nil
  }

  /// The warning the radar page's details lead with: one in force over the place, never a watch or an
  /// advisory. With the radar page open the place has to be on screen too.
  var radarWarning: WeatherAlertItem? {
    guard isUnderWarning else { return nil }
    if model.mapFocus == .radar, radarPage?.isPlaceInView != true { return nil }
    return context.banner?.item
  }
}

/// A move of the radar page's map that somebody asked for. The view turns it into a spot, since the way home needs the
/// size of the view. This is the only way the model moves the map.
struct WeatherMapTrip: Equatable {
  enum Destination: Equatable {
    /// The home view of a page's place.
    case home(pageID: String)
    /// The home view of a place whose page need not be the one in front, nor be built.
    case homeAt(MeshWXCoordinate)
    case spot(WeatherRadarGround.Spot)
  }

  /// Another one for every trip, so that the same way can be asked for again.
  var id: Int
  var destination: Destination
}

/// What a search through the towns found for one view.
struct WeatherRadarSearch: Sendable {
  var box: WeatherRadarRectangle
  var spot: WeatherRadarSpot?
  var hasUSPlace: Bool
}

/// Everything the radar page's words are made from but the mosaic. Making them is work for a background task: it can
/// go through all the towns.
struct WeatherRadarWording: Sendable {
  var ground: WeatherRadarGround
  var tiles: [WeatherStoredRadarTile]
  var place: WeatherPlace
  var kept: WeatherRadarSpot.Kept
  /// The scale the name shown was chosen at.
  var scale: Double?
  /// The last search, good for its own box.
  var search: WeatherRadarSearch?
  var places: [MeshWXPlace]
  var pending: [MeshWXRadarTile]
  var answers: [WeatherRadarAim.Answer]
  var offersFine: Bool

  typealias Said = (page: WeatherRadarPage, name: (spot: WeatherRadarSpot, scale: Double)?, search: WeatherRadarSearch?)

  func make(mosaic: WeatherRadarMosaic, now: Date) -> Said {
    var found: WeatherRadarSearch?
    let name: (spot: WeatherRadarSpot, scale: Double)?
    switch kept {
    case .tooWide: name = nil
    case let .place(spot): name = (spot, ground.pointsPerDegree)
    case let .shown(spot): name = (spot, scale ?? ground.pointsPerDegree)
    case .search:
      if let search, search.box == ground.box {
        found = search
      } else {
        let answer = WeatherRadarSpot.search(ground.box, places: places)
        found = WeatherRadarSearch(box: ground.box, spot: answer.spot, hasUSPlace: answer.hasUSPlace)
      }
      name = found?.spot.map { ($0, ground.pointsPerDegree) }
    }
    let page = WeatherRadarPage.make(
      ground: ground, mosaic: mosaic, tiles: tiles, place: place, spot: name?.spot, hasUSPlace: found?.hasUSPlace,
      pending: pending, answers: answers, offersFine: offersFine, now: now)
    return (page, name, found)
  }
}

extension WeatherRadarAsked {
  /// The patch its request names: the one tapped for, or the closest one, which a second weather radio is asked for
  /// when it has not said that it can send the finest.
  var patchInForce: MeshWXRadarTile { request.asksFineRadar ? tile : fallback ?? tile }
}

/// The Weather tool's model: gathers the inputs, builds one `WeatherScreenSnapshot` **per page**
/// off the main actor on defined triggers, and holds what the service does not — the place,
/// request outcomes, and the transient notices.
///
/// Owned by `WeatherModelStore` for the visit. `init` allocates nothing; `attach` and `appear`
/// start the work, idempotently.
@Observable
@MainActor
final class WeatherToolModel {
  // MARK: - Published

  /// One build per page, keyed by page id: the page the pager is on and the two it can be swiped
  /// to next (docs/MESHWX_UI.md §13). Nothing beyond those is kept — a page further away cannot
  /// be reached without passing one of them, and it is rebuilt by the time it is.
  private(set) var builds: [String: WeatherPageBuild] = [:]
  private(set) var placeState: WeatherPlaceState = .needsPermission
  private(set) var searchedPlace: WeatherPlace?
  /// The places kept in Places, in the order Places holds them. Held on the phone, not for the
  /// visit (docs/MESHWX_UI.md §5); each is a page of the pager, after My location.
  private(set) var savedPlaces: [WeatherSavedPlace] = []
  /// The page the pager is on. Kept for the visit, so a pushed screen, a rotation and the
  /// compact/regular shell swap all come back to the place the user was looking at.
  private(set) var selectedPageID = WeatherPage.myLocationID
  /// What the map's panel is about, how far up it is and what the map draws (docs/MESHWX_UI.md §23).
  /// Here and not in the view, so a warning tapped on Now or in a notification can open it.
  var mapFocus: WeatherMapFocus = .list {
    didSet {
      guard oldValue == .radar, mapFocus != .radar else { return }
      leaveRadar()
    }
  }
  /// The panel's height on every page but the radar page, which has two of its own (`isRadarOpen`).
  var mapDetent: WeatherMapDetent = .half
  var mapShowsAlerts = true
  /// The radar page's details are pulled up. The page opens with them folded, and they never fold by themselves.
  var isRadarOpen = false
  /// The details are on screen: pulled up, or in a panel at the side. Written by the map.
  var areRadarDetailsShown = false

  // The radar page (docs/MESHWX_UI.md §18). What it draws and says is stored and not worked out when it is read:
  // `refreshRadar()` makes it off the main thread.

  /// The pictures this phone holds, from every weather radio. One set for all pages, from the newest build: a page
  /// built before a picture came does not take it off the map again.
  private(set) var heldRadar: [WeatherStoredRadarTile] = []
  /// When the build that `heldRadar` is from was asked for.
  @ObservationIgnored private var heldRadarAt = Date.distantPast
  /// Every held picture merged into one: what is on the map, and what everything on the page asks.
  private(set) var radarMosaic: WeatherRadarMosaic?
  /// The same as the map takes it.
  private(set) var radarShapes: WeatherRadarShapes?
  /// The pictures the mosaic is made of.
  @ObservationIgnored private(set) var radarTiles: [WeatherStoredRadarTile] = []
  /// What the panel says, of the last view at rest or of the destination of a trip.
  private(set) var radarPage: WeatherRadarPage?
  /// The page is about other ground than the one before it, so what is different in it came with a move of the map.
  @ObservationIgnored private(set) var isRadarGroundNew = false
  /// Raised each time that is said anew.
  private(set) var radarWordings = 0
  /// The ground the page is about.
  @ObservationIgnored private(set) var radarGround: WeatherRadarGround?
  /// The person moves the map, or it has not rested for long enough: the words stay as they are.
  private(set) var isRadarMoving = false
  /// The line under the Get button as it stands while the map moves, until the words are about its new ground.
  private(set) var radarSaid: (line: WeatherRadarAskLine, text: String, isCaution: Bool, room: [String])?
  /// The ground of a tap made while the map moves, until the words are about where it has come to rest.
  @ObservationIgnored private(set) var radarTapGround: WeatherRadarGround?
  /// The trip the map has not taken up yet.
  private(set) var mapTrip: WeatherMapTrip?
  /// Where the map last stood with radar open, for Now / Map and back.
  @ObservationIgnored private(set) var radarSpot: WeatherRadarGround.Spot?
  /// The ground on screen at this moment, read from the map itself. Written by the map.
  @ObservationIgnored var readRadarGround: (@MainActor () -> WeatherRadarGround?)?
  /// The last picture of somebody else's that took the middle from one with smaller cells.
  private(set) var radarWider: WeatherStoredRadarTile?
  /// The weather radio has answered this ask, and its picture is not on the map yet: the page is built a moment after
  /// the answer. Until then the ask counts as on the air, so that one answer changes the words once.
  private(set) var radarAwaited: WeatherRadarAsked?
  @ObservationIgnored private var radarAwaitedEnd: Task<Void, Never>?
  /// How long a picture is waited for after its answer. After that the answer is told as an answer.
  @ObservationIgnored var radarPictureWait: Duration = .seconds(5)
  /// What became of this phone's asks for one picture in the last quarter of an hour.
  @ObservationIgnored private(set) var radarAnswers: [WeatherRadarAim.Answer] = []
  /// When a weather radio last refused the finest patch as something it does not know.
  @ObservationIgnored private var fineRefusedAt: [UInt16: Date] = [:]

  /// Where the app takes the map, until that comes to rest.
  @ObservationIgnored private var radarDestination: WeatherRadarGround?
  /// The view at rest whose words are waited for.
  @ObservationIgnored private var radarRest: WeatherRadarGround?
  /// The town in the title and the scale it was chosen at.
  @ObservationIgnored private var radarName: (spot: WeatherRadarSpot, scale: Double)?
  /// What the last search through the towns found.
  @ObservationIgnored private var radarSearch: WeatherRadarSearch?
  /// The ask whose picture has yet to be told to VoiceOver, once the page is about it.
  @ObservationIgnored private var untoldRadarAnswer: WeatherRadarAsked?
  @ObservationIgnored private var radarRequests = 0
  @ObservationIgnored private var radarJob: Task<Void, Never>?
  @ObservationIgnored private var radarWait: Task<Void, Never>?
  @ObservationIgnored private var tripCount = 0
  /// How long the map has to rest before the words are about its new ground.
  static let radarWordsWait: Duration = .milliseconds(300)
  @ObservationIgnored var radarWordsWait = WeatherToolModel.radarWordsWait

  /// The last radar ask of this phone, one picture or a last hour, on the Map or on Now, wherever the map has gone
  /// since.
  private(set) var radarAsked: WeatherRadarAsked?
  /// The asks before that one, while their outcomes are still said: a picture that comes after all is an answer
  /// to them too.
  @ObservationIgnored private var earlierRadarAsks: [WeatherRequest: WeatherRadarAsked] = [:]
  /// The radar ask that went out as this request, while its outcome can still be said.
  func radarAsk(for request: WeatherRequest) -> WeatherRadarAsked? {
    radarAsked?.request == request ? radarAsked : earlierRadarAsks[request]
  }

  /// Which mark of the last hour the Map shows. Now always shows the newest and never reads it.
  let radarPlayer = WeatherRadarPlayer()
  /// The last hour asked for, until its pictures have had time to arrive (`WeatherRadarLoopAsk`).
  private(set) var radarLoopAsk: WeatherRadarLoopAsk?
  /// Raised by every `openMap(_:)`, so that opening what is already open frames it again.
  private(set) var mapOpenings = 0
  /// Which of the tool's two views is up. Kept with the page, for the same reason.
  var section: WeatherToolSection = .now
  /// Whose Update run is on the air and what each page's last one asked for. One run at a time,
  /// and the spinner and the caption belong to the page that started it.
  private(set) var updateRuns = WeatherUpdateRuns()
  /// A station screen Places asked to open, pushed once the sheet has gone. Set by picking an
  /// airport code, which names a station rather than a town (docs/MESHWX_UI.md §12).
  var stationToOpen: WeatherStationTarget?
  /// An alert screen a tapped notification asked for, pushed the same way (docs/MESHWX_UI.md
  /// §16).
  var alertToOpen: WeatherAlertTarget?
  /// Which warnings the phone is to be told about, and whether its own position is watched.
  /// Nothing is on until the user turns a bell on.
  private(set) var subscriptions = WeatherAlertSubscriptions()
  /// Set by a bell tapped while iOS has notifications turned off for the app, so the screen can
  /// say so and offer Settings rather than turning on a bell that would never ring.
  var showsNotificationsDenied = false
  /// When this visit saw the radio go: the notifications screen says since when nothing can
  /// arrive, and only when it actually knows.
  private(set) var radioDisconnectedAt: Date?
  /// The label last resolved for the phone's own place. Kept while a searched place is on screen,
  /// so the picker's "Your location" row can name it instead of saying the phone is locating when
  /// nothing is (docs/MESHWX_UI.md §12).
  private(set) var currentLocationLabel: String?
  /// Requests on the air, as the service's events report them. Builds never write this.
  private(set) var pending: [WeatherPendingRequest] = []
  /// Requests between the tap and the service's answer to `send`, so a second tap in that window
  /// finds the button already disabled.
  private(set) var inFlight: Set<WeatherRequest> = []
  private(set) var outcomes: [WeatherRequest: WeatherSettledOutcome] = [:]
  private(set) var answerNotes: [WeatherRequest: WeatherAnswerNote] = [:]
  /// What this phone has put on the air, newest first, and how each request ended
  /// (docs/MESHWX_UI.md §12). Kept on the phone across visits: the answers were broadcast to
  /// everyone, so only the asking is this app's to remember.
  private(set) var requestLog: [WeatherRequestLogEntry] = []
  /// The request refused inside the five-second spacing, while its notice shows.
  private(set) var rateLimitedRequest: WeatherRequest?
  /// The user's choice of weather radio, scoped to where it was made and lapsing six hours
  /// unheard (`WeatherBotPick`, phase 2). Nil: the app chooses.
  private(set) var botPick: WeatherBotPick?
  /// When a request to each bot last went unanswered this visit. A bot silent since then is not
  /// counted as in range (`WeatherBotChoice.isLive`), so a page asking a bot across a bridge that
  /// dropped moves on to the bot it can still hear.
  @ObservationIgnored private var unansweredAt: [UInt16: Date] = [:]
  /// The pending ids of requests sent again to another bot after going unanswered.
  @ObservationIgnored private var reaskIDs: Set<UUID> = []

  /// The bot the user's pick chose for the page the pager is on, or nil when the app is choosing
  /// there — no pick, a pick made elsewhere, or one whose bot has gone six hours unheard.
  var preferredBotID: UInt16? {
    guard let source = snapshot?.source, source.isPicked else { return nil }
    return source.botID
  }
  /// The link the weather transport provides of its own, when it has one. Only the DEBUG bridge
  /// to a real bot does (`WeatherTransportLink`): it is a live connection to that one bot with
  /// no radio in it at all, so while it is there the radio reads as connected and the bot it
  /// names is announced, though no contact carries its advert. Nil over a radio, always.
  @ObservationIgnored private(set) var transportLink: WeatherTransportLink?
  private(set) var isAddingChannel = false
  /// The connect-time channel sync has finished for the connected radio. Until then the app's
  /// channel table may be empty, and "#meshwx isn't set up" would be a guess.
  private(set) var isChannelSyncDone = false
  private(set) var now = Date(timeIntervalSince1970: 0)
  var errorMessage: String?
  /// The state storm reports and rainfall ask for, per page, when the user changed it this visit.
  /// Picking Texas on one page never sends `>storm TX` for another place's page.
  private(set) var reportStateOverrides: [String: String] = [:]
  /// A pick from the place picker, applied when its sheet has closed.
  var pendingPlaceAction: WeatherPlacePickerAction?
  /// Where the saved list lives. One store, read and written through
  /// `WeatherSavedPlacesStore.apply`, so every edit lands on the list the phone actually holds
  /// (docs/MESHWX_UI.md §3.1 U-1). Injectable so a test gets its own defaults suite rather than
  /// the user's.
  @ObservationIgnored let savedPlacesStore: WeatherSavedPlacesStore
  /// Which states the next alert map should cover, kept on the phone (`weather.areaSelection`).
  /// Injectable for the same reason.
  @ObservationIgnored let areaSelectionStore: WeatherAreaSelectionStore
  /// What this phone heard and sent on the weather slot, oldest first — the channel traffic
  /// timeline's rows (docs/MESHWX_UI.md §12). Empty until that screen asks for them.
  private(set) var traffic: [WeatherTrafficEntry] = []
  /// The choice made on this phone, or nil while nobody has made one. Nil is not the whole
  /// country: the default depends on the page's own place, which the store knows nothing about.
  /// The states chosen for each page's map. A page nobody chose for shows its own state: Texas,
  /// chosen on Austin's, is not what New York's map is about. My location's is kept on this phone.
  private(set) var chosenAreas: [String: WeatherAreaSelection] = [:]

  init(
    savedPlacesStore: WeatherSavedPlacesStore = WeatherSavedPlacesStore(),
    areaSelectionStore: WeatherAreaSelectionStore = WeatherAreaSelectionStore()
  ) {
    self.savedPlacesStore = savedPlacesStore
    self.areaSelectionStore = areaSelectionStore
  }
  /// Why the pull that just happened sent nothing, while it is worth saying
  /// (docs/MESHWX_UI.md §3.1 U-6). A gesture that silently does nothing reads as broken.
  private(set) var blockedPullNotice: String?
  /// Bumped with every blocked pull, so the haptic fires again on a second one.
  private(set) var blockedPullCount = 0

  // MARK: - Private

  struct Fingerprint {
    let token: UUID
    let value: Int?
    let kind: WeatherAnswerNote.Kind
  }

  /// Called with every request handed to `send`, before anything can refuse it. Nil in the app: a test
  /// counts here what a tap would have sent.
  @ObservationIgnored var sendProbe: (@MainActor (WeatherRequest) async -> Void)?
  /// Stands in for the weather service's `send`. Nil in the app: a test answers here without a radio.
  @ObservationIgnored var sendStandIn: (@MainActor (WeatherRequest, WeatherBot) async throws -> WeatherPendingRequest?)?
  /// Called with everything VoiceOver is told about a request. Nil in the app.
  @ObservationIgnored var announceProbe: (@MainActor (String) -> Void)?
  @ObservationIgnored var clock: @MainActor () -> Date = { Date() }
  /// The towns the radar page's ground is named from. Going through them takes a moment, so it is done in the
  /// background and only for a view that nothing else names.
  @ObservationIgnored var radarPlaces: @MainActor () -> [MeshWXPlace] = { MeshWXTables.shared.places }
  @ObservationIgnored private weak var appState: AppState?
  @ObservationIgnored private var holder: WeatherTaskHolder?
  @ObservationIgnored private var hasSubscribed = false
  @ObservationIgnored private var subscribedServices: ObjectIdentifier?
  @ObservationIgnored private var placeSample: WeatherLocationSample?
  /// The phone's own newest fix, whatever place is on screen: Places names it and shows what is
  /// held for it even while a saved place is showing.
  @ObservationIgnored private(set) var latestSample: WeatherLocationSample?
  @ObservationIgnored private var locatingUntil: Date?
  @ObservationIgnored private var isSceneActive = true
  @ObservationIgnored private var isRebuildScheduled = false
  @ObservationIgnored private var isBuilding = false
  @ObservationIgnored private var isBuildingNeighbours = false
  @ObservationIgnored private var needsAnotherBuild = false
  @ObservationIgnored private var hasRequestedGeometry = false
  @ObservationIgnored private(set) var fingerprints: [WeatherRequest: Fingerprint] = [:]

  // Caches, so the 30-second rebuild reads no database, no disk and no 35,000-place table.
  @ObservationIgnored private var cachedContacts: [ContactDTO]?
  @ObservationIgnored private var cachedChannels: [ChannelDTO]?
  @ObservationIgnored private var cachedOfflineStates: [UInt16: WeatherBotState]?
  @ObservationIgnored private var cachedRadioID: UUID?
  /// Per page, so swiping back does not repeat the 35,000-place label lookup, the area codes,
  /// the nearest station and the state code for a place that has not moved.
  @ObservationIgnored private var placeFacts: [String: WeatherPlaceFacts] = [:]
  @ObservationIgnored private var stationTowns: [UInt16: String] = [:]

  private static let logger = Logger(subsystem: "com.mc1", category: "WeatherToolModel")
  static let debounce: Duration = .milliseconds(150)
  static let tick: Duration = .seconds(30)
  /// How old a neighbour's build may be before the next build of the page on screen refreshes it
  /// too. Short enough that a swipe lands on current ages, long enough that a busy channel does
  /// not rebuild three pages a second.
  static let neighbourFreshFor: TimeInterval = 15
  static let locatingWindow: TimeInterval = 5
  /// A fix older than this is refreshed on "Back to my location".
  static let staleFixAge: TimeInterval = 5 * 60
  /// How many of this phone's own requests the radio page lists before it stops and offers the
  /// rest behind a row (docs/MESHWX_UI.md §3.1 U-39).
  nonisolated static let newestRequestCount = 3

  // MARK: - Derived

  /// One page's build, while it is held.
  func build(for pageID: String) -> WeatherPageBuild? { builds[pageID] }

  /// One page as a screen: what every drill-in is handed. Nil until that page's first build lands.
  func screen(for pageID: String) -> WeatherPageScreen? {
    builds[pageID].map { WeatherPageScreen(model: self, opened: $0) }
  }

  /// Starts a visit on a page the card in Tools has already read (`WeatherModelStore.openingBuild`).
  func open(on build: WeatherPageBuild) {
    guard builds.isEmpty, build.pageID == selectedPageID else { return }
    builds[build.pageID] = build
    holdRadar(of: build, isSelected: true)
    now = build.snapshot.now
  }

  /// The page the pager is on, as a screen.
  var screen: WeatherPageScreen? { screen(for: selectedPageID) }

  /// The Map's radar page of a place that was just picked and has no build yet: the map stays up, where it is,
  /// and the panel has nothing to say of the place. Nil in every other case.
  var waitingRadarScreen: WeatherPageScreen? {
    guard section == .map, mapFocus == .radar, builds[selectedPageID] == nil else { return nil }
    let snapshot = WeatherScreenSnapshot.make(
      WeatherScreenSnapshot.Inputs(
        states: [:], bots: [], pick: nil, place: nil, pageID: selectedPageID, isRadioConnected: isRadioConnected,
        firmwareSupportsWeather: nil, firmwareVersion: "", hasWeatherChannel: true, session: WeatherSessionInfo(),
        now: now, calendar: .autoupdatingCurrent
      ),
      geometry: MeshWXGeometry.shared, tables: .shared
    )
    return WeatherPageScreen(model: self, opened: WeatherPageBuild(snapshot: snapshot, context: WeatherScreenContext()))
  }

  /// The page the pager is on. For the screens that are about the *visit* rather than about a
  /// page — Places and the notifications screen — and for the pending bar, which speaks for the
  /// one radio. A screen reached from a page reads its own `WeatherPageScreen` instead.
  var snapshot: WeatherScreenSnapshot? { builds[selectedPageID]?.snapshot }
  var context: WeatherScreenContext { builds[selectedPageID]?.context ?? WeatherScreenContext() }

  /// The bot the page the pager is on would ask.
  var sourceName: String {
    guard let source = snapshot?.source else { return L10n.Weather.Weather.Bot.generic }
    return WeatherFormatting.botName(botID: source.botID, bot: source.bot)
  }

  /// The name of the bot something actually came from: an item carries its own `botID`, and a
  /// screen that shows somebody's item names that bot rather than the one this page would ask.
  func botName(_ botID: UInt16) -> String {
    WeatherFormatting.botName(botID: botID, bot: knownBots.first { $0.botID == botID })
  }

  /// "WX-AUS 1D04": a bot identified rather than spoken of (phase 2). `publicKey` picks one of two
  /// radios answering to one id.
  func botLabel(_ botID: UInt16, publicKey: Data? = nil) -> String {
    let bot = publicKey.flatMap { key in knownBots.first { $0.publicKey == key } }
      ?? knownBots.first { $0.botID == botID }
    return WeatherFormatting.botLabel(botID: botID, bot: bot)
  }

  /// The bots the pages know, from the page on screen or any build held.
  private var knownBots: [WeatherBot] {
    builds[selectedPageID]?.context.bots ?? builds.values.first?.context.bots ?? []
  }

  /// The place's short name, "Austin", for the page the pager is on.
  var placeName: String? {
    snapshot?.place.map { WeatherFormatting.placeName($0.label) }
  }

  var isRadioConnected: Bool { appState?.services != nil }

  /// The request the pending bar speaks for: one on the air, else one being sent.
  var activeRequest: WeatherRequest? {
    pending.first?.request ?? inFlight.first
  }

  /// The last time any weather radio was heard live, not drained from your radio's queue.
  var liveHeardAt: Date? {
    context.botRows.compactMap(\.lastLiveHeardAt).max()
  }

  /// A complete reply to this very request, owned by this phone and under five minutes old: asking
  /// again would have the bot rebuild the same reply on everyone's airtime (spec §19), so the
  /// answer stands in for the button.
  func freshOwnedReply(for request: WeatherRequest) -> WeatherTextItem? {
    guard case .text = request.expectedReply else { return nil }
    return snapshot?.texts.first { Self.isFreshOwnedReply($0.assembly, for: request, now: now) }
  }

  nonisolated static func isFreshOwnedReply(_ assembly: WeatherTextAssembly, for request: WeatherRequest, now: Date) -> Bool {
    assembly.request == request && assembly.isComplete
      && now.timeIntervalSince(assembly.lastReceivedAt) < WeatherService.recentAnswerWindow
  }

  // MARK: - Lifecycle

  /// Binds to the current services. Called from `.task(id: servicesVersion)`: safe to repeat,
  /// and never undone by a disappearance.
  func attach(appState: AppState) async {
    start(appState)
    let services = appState.services
    // Only a disconnection this visit is dated: with the tool opened after one, the phone does
    // not know when the radio went, and the row says so without inventing a time.
    if services == nil, hasSubscribed, radioDisconnectedAt == nil {
      radioDisconnectedAt = Date()
    } else if services != nil {
      radioDisconnectedAt = nil
    }
    let identity = services.map(ObjectIdentifier.init)
    if !hasSubscribed || identity != subscribedServices {
      hasSubscribed = true
      subscribedServices = identity
      cachedContacts = nil
      cachedChannels = nil
      cachedOfflineStates = nil
      subscribe(to: services?.weatherService)
      pending = await services?.weatherService.pendingRequests() ?? []
      // Asked once per set of services, before the first build: a transport that is its own
      // link says so from the start, so the tool is never briefly "connect your radio" over a
      // bridge that is up.
      transportLink = await services?.weatherService.transportLink()
    }
    scheduleRebuild()
  }

  /// The place is decided on arrival: a searched place stays; otherwise the phone's fix, or up to
  /// five seconds of "Locating…" when authorized with no fix yet. Coming back from a pushed screen
  /// keeps the place unless the phone has a meaningfully newer fix.
  func appear(appState: AppState) {
    start(appState)
    let location = appState.locationService
    latestSample = Self.sample(location.currentLocation)
    if searchedPlace == nil {
      if let latest = latestSample, placeSample.map({ Self.isMeaningfulChange(from: $0, to: latest) }) ?? true {
        placeSample = latest
      }
      if placeSample == nil { placeSample = Self.openingSample(fix: nil) }
      if location.isAuthorized {
        appState.requestPhoneFixIfStale()
        if placeSample == nil { startLocating(for: Self.locatingWindow) }
      }
    }
    takeTappedAlert()
    updatePlaceState()
    scheduleRebuild()
  }

  /// The alert a tapped notification asked for, if the tap is recent and this is the screen it
  /// was waiting for (docs/MESHWX_UI.md §16).
  ///
  /// The notification was raised for one watched place, and it says so: the pager goes to that
  /// place's page first, so "Covers Austin" and the map's framing are computed for the place the
  /// warning was matched against rather than for whatever page happened to be open.
  func takeTappedAlert() {
    guard let target = WeatherAlertNotificationTap.shared.take() else { return }
    let wanted = WeatherPages.pageID(forWatchedPlaceID: target.placeID)
    let pageID = pages.contains { $0.id == wanted } ? wanted : selectedPageID
    if pageID != selectedPageID { showPage(pageID) }
    // The page goes with the alert. Selecting the page and naming the alert happen in one turn,
    // so a destination that read "the page the pager is on" could be built against the page being
    // left (docs/MESHWX_UI.md §3.1 U-18).
    alertToOpen = WeatherAlertTarget(pageID: pageID, identity: target.identity)
  }

  private func start(_ appState: AppState) {
    self.appState = appState
    guard holder == nil else { return }
    holder = WeatherTaskHolder()
    botPick = WeatherPreferenceStore().botPick
    adopt(savedPlacesStore.places)
    subscriptions = DefaultsWeatherAlertWatchStore().subscriptions
    requestLog = WeatherRequestLogStore().entries
    chosenAreas[WeatherPage.myLocationID] = areaSelectionStore.selection
    now = Date()
    // Warm the tables where the first-touch cost is invisible.
    Task.detached(priority: .utility) { _ = MeshWXTables.shared }
    startTicking()
  }

  private func startTicking() {
    holder?.replace("tick", with: Task { [weak self] in
      while !Task.isCancelled {
        try? await Task.sleep(for: Self.tick)
        guard !Task.isCancelled else { return }
        self?.tickFired()
      }
    })
  }

  private func tickFired() {
    now = Date()
    scheduleRebuild()
    refreshTransportLinkIfNeeded()
  }

  /// Builds the page again when what a radio is missing has been missing long enough to be said
  /// (`WeatherScreenSnapshot.cautionDueAt`). The tick alone could say it a minute after the loss.
  func scheduleCaution(at dueAt: Date?) {
    guard isSceneActive, let dueAt else {
      holder?.cancel("caution")
      return
    }
    holder?.replace("caution", with: Task { [weak self] in
      try? await Task.sleep(for: .seconds(max(0, dueAt.timeIntervalSinceNow)))
      guard !Task.isCancelled, let self else { return }
      now = Date()
      scheduleRebuild()
    })
  }

  /// Asks again for the transport's own link while there is none: the DEBUG bridge may have
  /// come up after this visit started, and its bot is what the tool would then ask. Over a
  /// radio the answer is nil every time and costs one hop to the service.
  private func refreshTransportLinkIfNeeded() {
    guard transportLink == nil, let service = appState?.services?.weatherService else { return }
    holder?.replace("transportLink", with: Task { [weak self] in
      let link = await service.transportLink()
      guard !Task.isCancelled, let self, link != nil else { return }
      transportLink = link
      scheduleRebuild()
    })
  }

  /// No tick while the scene is inactive; a refresh as soon as it is active again.
  func scenePhaseChanged(_ phase: ScenePhase) {
    if phase != .active { radarPlayer.pause() }
    guard holder != nil else { return }
    let active = phase == .active
    guard active != isSceneActive else { return }
    isSceneActive = active
    if active {
      now = Date()
      // A notification tapped while the tool was already open foregrounds the app without
      // bringing this root back.
      takeTappedAlert()
      startTicking()
      scheduleRebuild()
    } else {
      holder?.cancel("tick")
      holder?.cancel("caution")
    }
  }

  func contactsChanged() {
    cachedContacts = nil
    scheduleRebuild()
  }

  func channelSyncChanged(isDone: Bool) {
    guard isDone != isChannelSyncDone else { return }
    isChannelSyncDone = isDone
    cachedChannels = nil
    scheduleRebuild()
  }

  // MARK: - Events

  private func subscribe(to service: WeatherService?) {
    guard let holder else { return }
    guard let service else {
      holder.cancel("events")
      return
    }
    let events = service.events()
    holder.replace("events", with: Task { [weak self] in
      for await event in events {
        guard let model = self else { return }
        await model.handle(event, from: service)
      }
    })
  }

  private func handle(_ event: WeatherEvent, from service: WeatherService) async {
    // The channel traffic timeline follows the wire, so it is refreshed by every event that
    // could have put a row in the log — but only while somebody is looking at it, because a
    // busy channel would otherwise copy three hundred rows out of the actor per datagram.
    if isShowingTraffic { await refreshTraffic(from: service) }
    switch event {
    case .stateLoaded, .received:
      scheduleRebuild()
    case let .requestSent(entry), let .requestReceivedByBotRadio(entry):
      pending.removeAll { $0.id == entry.id }
      pending.append(entry)
      pending = await service.pendingRequests()
    case let .requestSettled(request, outcome):
      await settle(
        request, outcome: outcome, states: { await service.allStates() },
        pending: { await service.pendingRequests() }
      )
    }
  }

  /// A request has come to its end.
  ///
  /// - Parameters:
  ///   - states: what is held of every weather radio.
  ///   - stillPending: the requests left on the air.
  func settle(
    _ request: WeatherPendingRequest, outcome: WeatherRequestOutcome,
    states: @MainActor () async -> [UInt16: WeatherBotState],
    pending stillPending: @MainActor () async -> [WeatherPendingRequest]
  ) async {
    // Read before anything is written, so that no screen says "No answer" of a request that goes to a second
    // weather radio in the same turn, nor that a picture did not arrive which is on the phone.
    var held: [UInt16: WeatherBotState] = [:]
    switch outcome {
    case .timedOut: held = await states()
    case .notAvailable(.rateLimited) where request.request.asksFineRadar: held = await states()
    default: break
    }
    now = clock()
    pending.removeAll { $0.id == request.id }
    outcomes[request.request] = WeatherSettledOutcome(outcome: outcome, at: now)
    settleRequestLog(id: request.id, outcome: outcome)
    // Phase 2: an unanswered bot is not counted as in range until it is heard again, and the
    // request goes once to another bot heard live that covers the place.
    let wasReask = reaskIDs.remove(request.id) != nil
    var reaskedAt: Date?
    // What the ask goes on as: the request itself, or the one a second weather radio gets in its place.
    var current = request.request
    switch outcome {
    case .timedOut:
      unansweredAt[request.botID] = now
      if !wasReask, let passedOn = reaskElsewhere(request, states: held) {
        reaskedAt = clock()
        current = passedOn
      }
    case .answered:
      unansweredAt[request.botID] = nil
    case .notAvailable(.unknownLocation) where request.request.asksFineRadar:
      fineRefusedAt[request.botID] = now
    default:
      break
    }
    if let ask = radarLoopAsk, ask.request == request.request {
      holdRadarLoop(ask.settled(outcome, reaskedAt: reaskedAt))
    }
    if radarAsked?.request == current { radarAsked?.reaskedAt = reaskedAt }
    noteRadarAnswer(to: current, outcome: outcome, from: held[request.botID])
    if case .answered = outcome { awaitRadarPicture(of: request.request) }
    if radarAsked?.request == current {
      answerLateRadar()
      noteRadarAnswerSeen()
    }
    if case .answered = outcome, let before = fingerprints.removeValue(forKey: request.request) {
      let after = Self.fingerprint(request.request, sourceBotID: request.botID, states: await states())
      let isUnchanged = after?.value == before.value
      answerNotes[request.request] = isUnchanged ? .unchanged(before.kind) : .changed
      // There is no picture to wait for.
      if isUnchanged, radarAwaited?.request == request.request { radarAwaited = nil }
    }
    pending = await stillPending()
    announce(current)
    refreshRadar()
    scheduleRebuild()
  }

  /// After a request to a page's source went unanswered: the same request, once, to another bot
  /// heard live in the last two hours whose area covers the place (`WeatherBotChoice.fallback`,
  /// phase 2). A phone hearing WX-SAT over a bridge that has just dropped gets its answer from the
  /// WX-AUS it can still hear, instead of an "unanswered" and a page still pointed at WX-SAT.
  /// Never a third bot: the second request settles however it settles.
  ///
  /// The finest radar patch is asked for only of a bot that has announced it. Any other gets the ask for the closest
  /// patch in its place, and is not asked for a last hour.
  ///
  /// - Returns: what another bot is being asked, or nil when none is.
  private func reaskElsewhere(_ request: WeatherPendingRequest, states: [UInt16: WeatherBotState]) -> WeatherRequest? {
    let candidates = [builds[selectedPageID]].compactMap { $0 } + Array(builds.values)
    guard let build = candidates.first(where: { $0.snapshot.source?.botID == request.botID }),
      let to = WeatherBotChoice.fallback(
        from: request.botID, states: states, bots: build.context.bots, place: build.snapshot.place,
        coverage: build.snapshot.coverage, conflicts: build.snapshot.conflicts, unansweredAt: unansweredAt,
        now: clock()),
      let holder
    else { return nil }
    var passedOn = request.request
    if passedOn.asksFineRadar, states[to]?.offersFineRadar != true {
      guard case .radar = passedOn, let asked = radarAsked, asked.request == passedOn, let fallback = asked.fallback
      else { return nil }
      passedOn = WeatherRadarCard.ask(square: fallback)
      radarAsked?.request = passedOn
      earlierRadarAsks[passedOn] = nil
      fingerprints[request.request] = nil
      // Until it is sent, the ask is on the air like any other that is passed on.
      outcomes[passedOn] = outcomes[request.request]
      answerNotes[passedOn] = nil
    }
    holder.replace("reask", with: Task { [weak self, passedOn] in
      guard let self, await !sendPlanned(passedOn, to: to, reask: true) else { return }
      if radarLoopAsk?.request == passedOn { holdRadarLoop(nil) }
      // It never went out, so the first weather radio's silence is the outcome after all.
      if radarAsked?.request == passedOn, radarAsked?.reaskedAt != nil {
        radarAsked?.reaskedAt = nil
        noteRadarAnswerSeen()
        announce(passedOn)
      }
    })
    return passedOn
  }

  private func announce(_ request: WeatherRequest) {
    if isRadarPictureComing(for: request) {
      untoldRadarAnswer = radarAsked
      tellRadarAnswer()
      // An answer whose picture never gets here is told as an answer.
      holder?.replace("radarAnswer", with: Task { [weak self] in
        guard let wait = self?.radarPictureWait else { return }
        try? await Task.sleep(for: wait)
        guard !Task.isCancelled, let self, !isRadarMoving, radarPlayer.run == nil, untoldRadarAnswer?.request == request else { return }
        untoldRadarAnswer = nil
        if let text = announcement(for: request) { announce(text) }
      })
      return
    }
    guard let text = announcement(for: request) else { return }
    announce(text)
  }

  private func announce(_ text: String) {
    announceProbe?(text)
    AccessibilityNotification.Announcement(text).post()
  }

  /// The weather radio has answered the Map's ask for one picture, and the page can tell of the picture itself: what
  /// it says is announced in place of that an answer came.
  private func isRadarPictureComing(for request: WeatherRequest) -> Bool {
    guard case .radar = request, section == .map, mapFocus == .radar, radarPage != nil, let asked = radarAsked,
          asked.request == request, case .answered? = radarAskedOutcome()?.outcome, let ground = radarGround else { return false }
    if case .unchanged? = answerNotes[request] { return false }
    return asked.isOnScreen(ground)
  }

  /// Tells VoiceOver of a picture asked for, once it is in what the page says: by the line under the Get button when
  /// that has words for it, else by when it was taken and what the pictures say. On ground the map has left meanwhile
  /// it is told like any other. During a run nothing is: the picture is not on the map before that ends.
  private func tellRadarAnswer() {
    guard let untold = untoldRadarAnswer else { return }
    guard let asked = radarAsked, asked.request == untold.request, asked.sentAt == untold.sentAt, let screen,
          let page = radarPage else {
      untoldRadarAnswer = nil
      return
    }
    guard asked.hasCome(in: radarTiles), !isRadarMoving else { return }
    untoldRadarAnswer = nil
    guard radarPlayer.run == nil else { return }
    guard asked.isOnScreen(page.ground) else {
      if let text = announcement(for: asked.request) { announce(text) }
      return
    }
    switch screen.liveRadarAskLine {
    case .newest, .behind: if let text = screen.radarAskLineText?.text { announce(text) }
    default:
      announce(WeatherCopy.radarSpoken(
        page: page, namesGround: false, now: now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent))
    }
  }

  /// What VoiceOver is told of a request that has ended. For the radar page's last ask it is nothing while a
  /// second weather radio is being asked, and which ground it was for once the map is somewhere else. Nothing either
  /// where the weather radio does not know the finest patch: it knows the place, and the button already asks for
  /// another size.
  private func announcement(for request: WeatherRequest) -> String? {
    guard let asked = radarAsked, asked.request == request, let settled = outcomes[request] else {
      return statusText(for: request)
    }
    guard let settled = radarAskedOutcome(settled) else { return nil }
    // Of an ask made on Now it is said there what became of it, as of any other, also with the radar page left open on
    // the Map.
    let isOnMap = asked.spot != nil || section == .map && mapFocus == .radar
    guard isOnMap, let ground = radarGround, !asked.isOnScreen(ground) else {
      if request.asksFineRadar, case .notAvailable(.unknownLocation) = settled.outcome { return nil }
      return statusText(for: request, holdsPicture: isOnMap ? screen?.holdsRadar(of: asked) ?? true : true)
    }
    let isArrived = switch settled.outcome {
    case .answered, .alreadyReceived: true
    case .notAvailable, .timedOut, .failed: false
    }
    return WeatherCopy.radarElsewhere(
      isArrived: isArrived, name: asked.name == radarPage?.spot?.name ? nil : asked.name)
  }

  // MARK: - Rebuild

  /// Coalesces a burst of triggers into one build 150 ms later; a trigger during a build runs
  /// one more build after it.
  func scheduleRebuild() {
    guard let holder else { return }
    if isBuilding {
      needsAnotherBuild = true
      return
    }
    guard !isRebuildScheduled else { return }
    isRebuildScheduled = true
    holder.replace("rebuild", with: Task { [weak self] in
      try? await Task.sleep(for: Self.debounce)
      guard !Task.isCancelled else { return }
      await self?.rebuild()
    })
  }

  /// Builds the page the pager is on, then its neighbours. Drains a trigger that arrived during
  /// the build on **every** exit, including the ones that build nothing: a rebuild asked for
  /// while the model had no `appState` would otherwise never happen.
  private func rebuild() async {
    isRebuildScheduled = false
    defer {
      isBuilding = false
      if needsAnotherBuild {
        needsAnotherBuild = false
        scheduleRebuild()
      }
    }
    guard let appState else { return }
    isBuilding = true
    // The page as it is now: the user can swipe while the build runs, and the snapshot that comes
    // back belongs to the page it was asked about, not to wherever the pager has since landed.
    let pageID = selectedPageID
    let request = buildRequest(appState, pageID: pageID)
    let result = await Task.detached(priority: .userInitiated) {
      await WeatherScreenBuilder.build(request)
    }.value
    apply(result, for: request, isSelected: pageID == selectedPageID)
    buildNeighbours(appState)
  }

  /// The two pages a swipe can reach next, built at idle priority so the page they are swiped to
  /// is already there. This is what closes the window in which the title named one place and the
  /// screen still held another's (docs/MESHWX_UI.md §13).
  private func buildNeighbours(_ appState: AppState) {
    // One neighbour run at a time, never cancelled and restarted: a busy channel rebuilds the
    // page on screen several times a second, and a pre-build that was started over every time
    // would never finish. What it misses, the next rebuild picks up.
    guard !isBuildingNeighbours else { return }
    let wanted = WeatherPages.neighbours(of: selectedPageID, in: pages).filter { pageID in
      guard let built = builds[pageID] else { return true }
      // Kept fresh as well as warm: a neighbour built ten minutes ago and swiped to would show
      // ten-minute-old ages for as long as its rebuild takes.
      return now.timeIntervalSince(built.snapshot.now) >= Self.neighbourFreshFor
    }
    guard !wanted.isEmpty else { return }
    let requests = wanted.map { buildRequest(appState, pageID: $0) }
    isBuildingNeighbours = true
    holder?.replace("neighbours", with: Task { [weak self] in
      defer { self?.isBuildingNeighbours = false }
      for request in requests {
        guard !Task.isCancelled else { return }
        let result = await Task.detached(priority: .utility) {
          await WeatherScreenBuilder.build(request)
        }.value
        guard !Task.isCancelled, let self else { return }
        apply(result, for: request, isSelected: false)
      }
    })
  }

  /// What one page is built from. Everything but the place is the visit's; the place is the
  /// page's own, which is why a build can be asked for a page the pager is not on.
  private func buildRequest(_ appState: AppState, pageID: String) -> WeatherBuildRequest {
    let services = appState.services
    let device = appState.connectedDevice
    let radioID = device?.radioID ?? appState.currentRadioID
    if radioID != cachedRadioID {
      cachedRadioID = radioID
      cachedContacts = nil
      cachedChannels = nil
    }
    return WeatherBuildRequest(
      weatherService: services?.weatherService,
      contactService: services?.contactService,
      dataStore: services?.dataStore ?? appState.offlineDataStore,
      radioID: radioID,
      pick: botPick,
      unansweredAt: unansweredAt,
      pageID: pageID,
      place: placeInput(for: pageID),
      isRadioConnected: services != nil,
      // With a link of its own the transport is the connection, whatever Bluetooth is doing:
      // the build treats the radio as connected and the link's bot as announced.
      transportLink: transportLink,
      isChannelSyncDone: isChannelSyncDone,
      firmwareSupportsWeather: device?.supportsChannelDatagrams,
      firmwareVersion: device?.firmwareVersionString ?? "",
      now: Date(),
      calendar: .autoupdatingCurrent,
      contacts: cachedContacts,
      channels: cachedChannels,
      offlineStates: services == nil ? cachedOfflineStates : nil,
      placeFacts: placeFacts[pageID],
      stationTowns: stationTowns)
  }

  /// The place a page answers for: the saved place it *is*, or the phone's own fix for My
  /// location. Read from the pages rather than from `searchedPlace`, so a page the pager is not
  /// on can be built.
  private func placeInput(for pageID: String) -> WeatherBuildRequest.PlaceInput {
    if let saved = savedPlaces.first(where: { $0.id == pageID }) { return .searched(saved.place) }
    if pageID == WeatherPage.myLocationID, let placeSample { return .location(placeSample) }
    if pageID == selectedPageID, let searchedPlace { return .searched(searchedPlace) }
    return .none
  }

  /// - Parameter isSelected: this build is the page the pager is on. Only that one moves the
  ///   clock, the place state and the label Places shows for the phone's own position; a
  ///   neighbour built in the background changes nothing the user is looking at.
  private func apply(_ result: WeatherBuildResult, for request: WeatherBuildRequest, isSelected: Bool) {
    land(result.page, isSelected: isSelected)
    evictDistantBuilds()
    // A pick whose bot has gone six hours unheard has lapsed for good (phase 2): forgotten, so the
    // next time that bot is heard it is the app's choice again, not the user's of yesterday.
    if let pick = botPick {
      let heard = result.page.context.botRows.first { $0.botID == pick.botID }?.lastLiveHeardAt
      if pick.isLapsed(lastLiveHeardAt: heard, now: result.page.snapshot.now) {
        botPick = nil
        WeatherPreferenceStore().botPick = nil
        scheduleRebuild()
      }
    }
    // The bots the pages ask, which the service's cap on states never evicts (phase 2).
    if let service = request.weatherService {
      let sources = Set(builds.values.compactMap(\.snapshot.source?.botID))
      Task { await service.useSources(sources) }
    }
    if isSelected { scheduleCaution(at: result.page.snapshot.cautionDueAt) }
    if request.radioID == cachedRadioID {
      cachedContacts = result.contacts
      cachedChannels = result.channels
    }
    if request.weatherService == nil, appState?.services == nil {
      cachedOfflineStates = result.offlineStates
    }
    placeFacts[request.pageID] = result.placeFacts
    if case .location = request.place, let label = result.placeFacts.label {
      currentLocationLabel = label
    }
    stationTowns = result.stationTowns
    if isSelected { updatePlaceState() }

    if result.page.context.needsGeometry, !hasRequestedGeometry {
      hasRequestedGeometry = true
      holder?.replace("geometry", with: Task { [weak self] in
        await Task.detached(priority: .utility) {
          await MeshWXGeometry.shared.preload()
        }.value
        guard !Task.isCancelled else { return }
        self?.scheduleRebuild()
      })
    }
  }

  /// Takes a finished build in, and settles what the radar page was waiting for from it.
  func land(_ build: WeatherPageBuild, isSelected: Bool) {
    builds[build.pageID] = build
    holdRadar(of: build, isSelected: isSelected)
    if isSelected {
      now = build.snapshot.now
      // The place picked with the radar page open turns out to have no coordinate.
      if mapFocus == .radar, build.snapshot.place == nil { mapFocus = .list }
      if radarPlayer.run?.isOver(now: now) == true { radarPlayer.reset() }
    }
    // Only the page in front: a neighbor's weather radio can hold none of these pictures, and its build would
    // set the end back to the whole minute.
    if isSelected, let ask = radarLoopAsk {
      let loop = WeatherRadarLoop.make(tile: ask.square, tiles: heldRadar, now: clock())
      if ask.isArriving(loop: loop, now: clock()) { endRadarLoop(ask, at: ask.end(loop: loop)) } else { holdRadarLoop(nil) }
    }
    let isAnsweredLate = answerLateRadar()
    noteRadarFallbacks()
    if isAnsweredLate, let asked = radarAsked { announce(asked.request) }
    if isSelected { refreshRadar() }
  }

  /// Takes over what a build has read of the held pictures. The build of the page in front is always the newest there
  /// is; one of a neighbor is made slowly and can come after one that was asked for later.
  private func holdRadar(of build: WeatherPageBuild, isSelected: Bool) {
    guard isSelected || build.snapshot.now >= heldRadarAt else { return }
    heldRadar = build.context.radarTiles
    heldRadarAt = build.snapshot.now
  }

  /// Three builds are kept: the page on screen and the two a swipe can reach. The place facts are
  /// kept for every page — they are small, they are what makes swiping back free, and they are
  /// keyed by the place they were computed for, so a place that moves recomputes them anyway.
  private func evictDistantBuilds() {
    var keep = Set(WeatherPages.neighbours(of: selectedPageID, in: pages))
    keep.insert(selectedPageID)
    builds = builds.filter { keep.contains($0.key) }
  }

  // MARK: - Place

  func locationSampleChanged(_ sample: WeatherLocationSample?) {
    guard holder != nil else { return }
    latestSample = sample
    guard searchedPlace == nil, let sample else { return }
    if let current = placeSample, !Self.isMeaningfulChange(from: current, to: sample) { return }
    placeSample = sample
    endLocating()
    scheduleRebuild()
  }

  func authorizationChanged() {
    guard let appState, holder != nil else { return }
    if appState.locationService.isAuthorized, searchedPlace == nil, placeSample == nil {
      appState.requestPhoneFixIfStale()
      startLocating(for: Self.locatingWindow)
    }
    updatePlaceState()
  }

  // MARK: - Pages (§4)

  /// The pages the pager swipes through: My location, then the saved places in Places' order.
  var pages: [WeatherPage] { WeatherPages.make(saved: savedPlaces) }

  /// The page on screen, swiped to or picked in Places.
  ///
  /// It never reorders the list: pages moving under a swiping finger is exactly what a "newest
  /// first" sort would do. Changing page sends nothing — Update and the pull say what they would
  /// ask for (docs/MESHWX_UI.md §3.1 O-1, overturned).
  func showPage(_ id: String) {
    let pages = pages
    let resolved = WeatherPages.selection(id, in: pages)
    let page = pages.first { $0.id == resolved } ?? .myLocation
    let wasOn = selectedPageID
    selectPage(resolved)
    if let saved = page.savedPlace {
      guard wasOn != resolved || searchedPlace != saved.place else { return }
      searchedPlace = saved.place
      endLocating()
    } else {
      guard wasOn != resolved || searchedPlace != nil else { return }
      searchedPlace = nil
      if let latestSample { placeSample = latestSample }
      // Swiping back to My location never asks for permission: only a tap does (§16).
      if let appState, appState.locationService.isAuthorized {
        appState.requestPhoneFixIfStale()
        if placeSample == nil { startLocating(for: Self.locatingWindow) }
      }
      updatePlaceState()
    }
    scheduleRebuild()
  }

  /// A page picked by name in the title's menu. The one that is on screen already is picked to come back to
  /// it (`showRadarHomeAgain`).
  func pickPage(_ id: String) {
    let isAgain = id == selectedPageID
    showPage(id)
    if isAgain { showRadarHomeAgain() }
  }

  /// The one way the page changes. The map's panel goes back to its list: it is about the place
  /// being left. The radar page stays open and goes to the new place's home view, once that place's page is built.
  private func selectPage(_ id: String) {
    guard id != selectedPageID else { return }
    selectedPageID = id
    let hasNoPlace = builds[id].map { $0.snapshot.place == nil } ?? false
    radarPlayer.reset()
    if mapFocus == .radar, !hasNoPlace {
      (radarPage, radarSaid, radarTapGround) = (nil, nil, nil)
      isRadarOpen = false
      travel(to: .home(pageID: id))
      refreshRadar()
    } else {
      mapFocus = .list
    }
  }

  /// A place from Places: kept on the phone, and shown.
  ///
  /// A place already on the list **keeps its position** (`WeatherSavedPlaces.remember`). Tapping
  /// Round Rock to look at it is not a request to reorder the pager, and moving it to the front
  /// silently overwrote an order the user had dragged into place (docs/MESHWX_UI.md §3.1 U-4).
  func pick(_ saved: WeatherSavedPlace) {
    var chosen = saved
    chosen.chosenAt = Date()
    let isAgain = chosen.id == selectedPageID
    write(.remember(chosen))
    showPage(chosen.id)
    if isAgain { showRadarHomeAgain() }
  }

  /// Swiped away in Places. Its page goes with it — and its bell: they are one row.
  func removeSavedPlace(id: String) {
    write(.remove(id: id))
    if selectedPageID == id { showPage(WeatherPage.myLocationID) }
  }

  /// Dragged in Places. The pages follow the list, so the dots and the sheet always agree.
  ///
  /// The drag is turned into the order it produced, **by id**: the list on the phone may hold a
  /// place this sheet was never shown, and an index would then move somebody else's row.
  func moveSavedPlaces(fromOffsets source: IndexSet, toOffset destination: Int) {
    let moved = WeatherSavedPlaces.moving(
      fromOffsets: source, toOffset: destination, in: savedPlaces)
    write(.reorder(ids: moved.map(\.id)))
  }

  /// The one way the saved list changes (docs/MESHWX_UI.md §3.1 U-1).
  ///
  /// The edit is **applied to the list the store holds**, never to this model's copy. The model's
  /// copy is empty until `start` has read the store, and a pick in that window used to persist a
  /// one-place list over everything saved: on a real phone four places became one, renamed and
  /// moved to an airport's coordinates. `WeatherSavedPlacesStore.apply` also refuses any write
  /// that would drop a place nobody asked to drop.
  private func write(_ edit: WeatherSavedPlaces.Edit) {
    adopt(savedPlacesStore.apply(edit))
  }

  /// The saved list as the pages now stand.
  ///
  /// Every path that changes it comes through here — a bell, a removal, a drag, a pick, and the
  /// re-read the notifications screen does on every appearance. A selection left pointing at a
  /// page that is gone is a page that can never be built, which is a spinner that never ends on
  /// *every* page until the next swipe.
  private func adopt(_ places: [WeatherSavedPlace]) {
    guard places != savedPlaces else { return }
    savedPlaces = places
    healSelection()
  }

  /// Resolves the selection through the pages and writes it back. Nothing else ever leaves
  /// `selectedPageID` naming a page that is not there.
  private func healSelection() {
    let resolved = WeatherPages.selection(selectedPageID, in: pages)
    guard resolved != selectedPageID else { return }
    showPage(resolved)
  }

  // MARK: - Alert notifications (§16)

  /// The phone's own position is watched. The position itself is whatever fix the app last took,
  /// which can be hours old; every row that shows it shows its age.
  var isMyLocationWatched: Bool { subscriptions.watchesMyLocation }
  /// The saved places with their bell on, newest choice first.
  var watchedPlaces: [WeatherSavedPlace] { savedPlaces.filter(\.isWatched) }
  var isWatchingAnything: Bool { isMyLocationWatched || !watchedPlaces.isEmpty }
  /// The last position the app knows, read back from where the notifier reads it.
  private(set) var myLocationPosition: WeatherLastPosition?
  private(set) var notificationsAuthorization: UNAuthorizationStatus = .notDetermined

  func isWatched(placeID id: String) -> Bool {
    savedPlaces.first { $0.id == id }?.isWatched ?? false
  }

  /// Turns one saved place's bell on or off. It adds and removes no row: the pages are exactly
  /// what they were before the tap.
  func setWatch(_ isOn: Bool, forPlaceID id: String) async {
    if isOn, await !ensureNotificationPermission() { return }
    write(.watch(isOn, id: id))
  }

  /// Turns the bell on My location on or off. The fix the tool already holds is written as the
  /// starting position: the store keeps one only while this is on, so there is none to read.
  func setMyLocationWatch(_ isOn: Bool) async {
    if isOn, await !ensureNotificationPermission() { return }
    var updated = subscriptions
    updated.watchesMyLocation = isOn
    apply(updated)
    if isOn, let sample = latestSample ?? placeSample {
      WeatherLastPositionStore().record(
        latitude: sample.latitude, longitude: sample.longitude,
        horizontalAccuracy: sample.horizontalAccuracy, timestamp: sample.timestamp)
    }
    myLocationPosition = isOn ? WeatherLastPositionStore().position : nil
  }

  func setOtherWarnings(_ isOn: Bool) {
    var updated = subscriptions
    updated.notifiesOtherWarnings = isOn
    apply(updated)
  }

  func setTornadoNearby(_ isOn: Bool) {
    var updated = subscriptions
    updated.notifiesTornadoNearby = isOn
    apply(updated)
  }

  private func apply(_ updated: WeatherAlertSubscriptions) {
    subscriptions = updated
    DefaultsWeatherAlertWatchStore().subscriptions = updated
  }

  /// Re-reads what is watched and what iOS allows: the screens that show it are opened and left,
  /// and permission can change in Settings while the app is away.
  func refreshWatchState() async {
    subscriptions = DefaultsWeatherAlertWatchStore().subscriptions
    // Through the same door as every other change: the re-read can bring back a list this visit
    // has already changed, and the page on screen must survive it.
    adopt(savedPlacesStore.places)
    myLocationPosition = subscriptions.watchesMyLocation ? WeatherLastPositionStore().position : nil
    notificationsAuthorization = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    if notificationsAuthorization != .denied { showsNotificationsDenied = false }
  }

  /// The one moment notification permission is asked for: the user turning on their first bell
  /// (docs/MESHWX_UI.md §16). Never on opening the tool, and a bell that iOS would silence is
  /// not turned on — the screen says so and offers Settings instead.
  private func ensureNotificationPermission() async -> Bool {
    let center = UNUserNotificationCenter.current()
    let status = await center.notificationSettings().authorizationStatus
    notificationsAuthorization = status
    switch status {
    case .authorized, .provisional, .ephemeral:
      return true
    case .notDetermined:
      let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
      notificationsAuthorization = granted ? .authorized : .denied
      showsNotificationsDenied = !granted
      return granted
    default:
      showsNotificationsDenied = true
      return false
    }
  }

  /// Back to the phone's location; a stale fix is refreshed, with "Locating…" meanwhile.
  func backToMyLocation() {
    guard let appState else { return }
    if selectedPageID == WeatherPage.myLocationID { showRadarHomeAgain() }
    selectPage(WeatherPage.myLocationID)
    searchedPlace = nil
    if let latestSample { placeSample = latestSample }
    let location = appState.locationService
    if location.isAuthorized {
      let isStale = placeSample.map { Date().timeIntervalSince($0.timestamp) > Self.staleFixAge } ?? true
      if isStale {
        appState.requestPhoneFixIfStale()
        startLocating(for: Self.locatingWindow)
      }
    }
    updatePlaceState()
    scheduleRebuild()
  }

  /// Applies the picker's pick. Returns true when it needs "Use my location", which may ask for
  /// permission: the caller decides whether that is safe now.
  func applyPendingPlaceAction(isLocationAuthorized: Bool) -> Bool {
    guard let action = pendingPlaceAction else { return false }
    pendingPlaceAction = nil
    switch action {
    case let .place(saved):
      pick(saved)
      return false
    case .currentLocation:
      guard isLocationAuthorized else { return true }
      backToMyLocation()
      return false
    case let .station(index):
      // The station's screen, over the page the user was already on. No page is added, the pager
      // does not move, and nothing is saved (docs/MESHWX_UI.md §3.1 U-3).
      stationToOpen = WeatherStationTarget(pageID: selectedPageID, index: index)
      return false
    }
  }

  /// A pull the radio cannot answer: the reason, in the bar at the bottom, for a few seconds.
  ///
  /// Long enough to read and short enough not to become furniture — the reason is already in the
  /// caption at the top of the list, and this is only the gesture admitting it did nothing.
  func noteBlockedPull(_ reason: String) {
    blockedPullNotice = reason
    blockedPullCount += 1
    let count = blockedPullCount
    holder?.replace("blockedPull", with: Task { [weak self] in
      try? await Task.sleep(for: .seconds(4))
      guard !Task.isCancelled, let self, blockedPullCount == count else { return }
      blockedPullNotice = nil
    })
  }

  /// The one path that may ask for location permission: the user's tap.
  func useMyLocation() async {
    guard let appState else { return }
    let location = appState.locationService
    if selectedPageID == WeatherPage.myLocationID { showRadarHomeAgain() }
    selectPage(WeatherPage.myLocationID)
    searchedPlace = nil
    if let latestSample { placeSample = latestSample }
    startLocating(for: 45)
    scheduleRebuild()
    do {
      let fix = try await location.requestCurrentLocation(timeout: .seconds(10))
      if let sample = Self.sample(fix) {
        latestSample = sample
        if searchedPlace == nil { placeSample = sample }
      }
    } catch {
      Self.logger.info("Weather location request ended: \(error.localizedDescription)")
    }
    endLocating()
    scheduleRebuild()
  }

  /// "Update location" for a last-known place.
  func updateLocation() {
    guard let appState, appState.locationService.isAuthorized else { return }
    appState.locationService.requestLocation()
    startLocating(for: Self.locatingWindow)
  }

  private func startLocating(for seconds: TimeInterval) {
    locatingUntil = Date().addingTimeInterval(seconds)
    updatePlaceState()
    holder?.replace("locating", with: Task { [weak self] in
      try? await Task.sleep(for: .seconds(seconds))
      guard !Task.isCancelled else { return }
      self?.endLocating()
    })
  }

  private func endLocating() {
    locatingUntil = nil
    holder?.cancel("locating")
    updatePlaceState()
  }

  private func updatePlaceState() {
    guard let location = appState?.locationService else { return }
    if searchedPlace != nil {
      placeState = .resolved
    } else if let locatingUntil, locatingUntil > Date() {
      placeState = .locating
    } else if placeSample != nil {
      placeState = snapshot?.place != nil ? .resolved : .locating
    } else if location.isLocationDenied {
      placeState = .denied
    } else if location.authorizationStatus == .notDetermined {
      placeState = .needsPermission
    } else {
      placeState = .unavailable
    }
  }

  /// Where a visit starts: the phone's fix, or where it last was until there is one. The card in
  /// Tools and the page it opens both ask this, so the card cannot name a town and open on nothing.
  nonisolated static func openingSample(
    fix: WeatherLocationSample?, store: WeatherLastPositionStore = WeatherLastPositionStore()
  ) -> WeatherLocationSample? {
    fix ?? store.position?.sample
  }

  nonisolated static func sample(_ location: CLLocation?) -> WeatherLocationSample? {
    guard let location, CLLocationCoordinate2DIsValid(location.coordinate) else { return nil }
    return WeatherLocationSample(
      latitude: location.coordinate.latitude,
      longitude: location.coordinate.longitude,
      horizontalAccuracy: location.horizontalAccuracy,
      timestamp: location.timestamp)
  }

  /// A new fix replaces the place's only when it says something new: a minute newer, half a
  /// kilometre away, or far more accurate. A survey stream delivering a fix a second would
  /// otherwise rebuild the screen every second.
  nonisolated static func isMeaningfulChange(from old: WeatherLocationSample, to new: WeatherLocationSample) -> Bool {
    if new.timestamp.timeIntervalSince(old.timestamp) >= 60 { return true }
    let moved = MeshWXGeo.distanceKilometres(
      fromLat: old.latitude, lon: old.longitude, toLat: new.latitude, lon: new.longitude)
    if moved >= 0.5 { return true }
    return new.horizontalAccuracy >= 0 && (old.horizontalAccuracy < 0 || new.horizontalAccuracy < old.horizontalAccuracy / 2)
  }

  // MARK: - Requests

  func status(for request: WeatherRequest) -> WeatherRequestStatus {
    Self.status(for: request, snapshot: snapshot, pending: pending, inFlight: inFlight, outcomes: outcomes, now: now)
  }

  /// A request's status from the model's parts. Only a missing snapshot means no bot is known yet:
  /// a snapshot whose `requestBlock` is nil can be asked.
  nonisolated static func status(
    for request: WeatherRequest,
    snapshot: WeatherScreenSnapshot?,
    pending: [WeatherPendingRequest],
    inFlight: Set<WeatherRequest>,
    outcomes: [WeatherRequest: WeatherSettledOutcome],
    now: Date
  ) -> WeatherRequestStatus {
    var effective = pending
    for sending in inFlight where !pending.contains(where: { $0.request == sending }) {
      effective.append(WeatherPendingRequest(request: sending, botID: 0, botPublicKey: Data(), sentAt: now))
    }
    let block: WeatherRequestBlock? = snapshot == nil ? .noBot : snapshot?.requestBlock
    return WeatherRequestStatus.resolve(request: request, block: block, pending: effective, outcomes: outcomes, now: now)
  }

  /// - Parameters:
  ///   - source: the bot the screen asking is talking to. The page the pager is on by
  ///     default, which is what the pending bar speaks for; a screen with a page of its own names
  ///     that page's bot.
  ///   - holdsPicture: as in `WeatherCopy.radarRefusal`.
  func statusText(for request: WeatherRequest, source: String? = nil, holdsPicture: Bool = true) -> String? {
    if rateLimitedRequest == request { return L10n.Weather.Weather.Request.rateLimited }
    return WeatherCopy.requestStatus(
      status(for: request), source: source ?? sourceName, request: request, answer: answerNotes[request],
      holdsPicture: holdsPicture, now: now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }

  /// - Parameter queued: part of an Update run. The one-at-a-time rule is for buttons a user
  ///   taps; a planned run keeps its own five-second spacing and would otherwise refuse every
  ///   step after the first while the first is still on the air.
  ///   - to: a bot id when the request goes to another bot than the page's source: the bot whose
  ///     missed messages the alert status names, or the one an unanswered request is asked again
  ///     of (phase 2).
  ///   - reask: this is the one ask of another bot after a request went unanswered.
  /// - Returns: whether the request went on the air. An answer can come before this returns, so `pending`
  ///   does not say.
  @discardableResult
  func send(_ request: WeatherRequest, queued: Bool = false, to: UInt16? = nil, reask: Bool = false) async -> Bool {
    await sendProbe?(request)
    let service = appState?.services?.weatherService
    guard service != nil || sendStandIn != nil else { return false }
    // The announced bot, or a stand-in carrying the two bytes a Request datagram names it by, for
    // one only ever heard on the channel (`WeatherBot.heardOnly`).
    let bot: WeatherBot
    if let to, to != snapshot?.source?.botID {
      bot = knownBots.first { $0.botID == to } ?? .heardOnly(botID: to)
    } else if let source = snapshot?.source {
      bot = source.requestBot
    } else {
      return false
    }
    switch status(for: request) {
    case .idle, .settled: break
    case .waitingForOther where queued: break
    case .pending, .waitingForOther, .blocked: return false
    }
    beginRequest(request)
    var isSent = false
    let token = UUID()
    if keepsFingerprint(of: request), let before = Self.fingerprint(request, sourceBotID: bot.botID, states: await service?.allStates() ?? [:]) {
      recordFingerprint(Fingerprint(token: token, value: before.value, kind: before.kind), for: request)
    }
    do {
      let sent = if let sendStandIn {
        try await sendStandIn(request, bot)
      } else {
        try await service?.send(request, to: bot)
      }
      if let entry = sent {
        isSent = true
        if reask { reaskIDs.insert(entry.id) }
        if !pending.contains(where: { $0.id == entry.id }) { pending.append(entry) }
        recordRequest(id: entry.id, request: request, botID: bot.botID, at: entry.sentAt)
      } else {
        clearFingerprint(for: request, token: token)
      }
    } catch let error as WeatherRequestError {
      clearFingerprint(for: request, token: token)
      switch error {
      case .rateLimited:
        rateLimitedRequest = request
        holder?.replace("rateLimit", with: Task { [weak self] in
          try? await Task.sleep(for: .seconds(5))
          guard !Task.isCancelled, self?.rateLimitedRequest == request else { return }
          self?.rateLimitedRequest = nil
        })
      case let .transport(message):
        Self.logger.error("Weather request failed: \(message)")
        now = clock()
        outcomes[request] = WeatherSettledOutcome(outcome: .failed(message), at: now)
        // Nothing reached the air, but the user did ask: the log says the radio would not send it.
        recordRequest(id: UUID(), request: request, botID: bot.botID, at: now, outcome: .refused)
      case .notOffered:
        // The announcement went after the page was built. Nothing failed, and the next page asks for another size.
        refreshRadar()
        scheduleRebuild()
      }
    } catch {
      clearFingerprint(for: request, token: token)
      now = clock()
      outcomes[request] = WeatherSettledOutcome(outcome: .failed(error.localizedDescription), at: now)
    }
    endRequest(request)
    return isSent
  }

  /// The weather radio of the page in front, which is the one `send` asks, says that it can send the finest radar patch.
  /// A refusal later than the build counts at once: the build is of before it.
  var offersFineRadar: Bool {
    guard let build = builds[selectedPageID], let state = build.context.sourceState, state.offersFineRadar else {
      return false
    }
    return fineRefusedAt[state.botID].map { $0 < build.snapshot.now } ?? true
  }

  /// The radar page's one ask for a picture, for the Get button and the refresh button: worked out once more from the
  /// map as it is at the tap, also in the middle of a drag. A button that is off, and a map with nothing to get, send
  /// nothing.
  func askRadar(on screen: WeatherPageScreen) async {
    guard mapFocus == .radar, screen.radarPage?.aim.tile != nil, screen.liveRadarAskLine?.canAsk == true,
          let ground = radarGroundAtTap, let mosaic = radarMosaic else { return }
    let aim = WeatherRadarAim.make(
      ground: ground, mosaic: mosaic, tiles: heldRadar, pending: radarOnAir, answers: radarAnswers,
      offersFine: offersFineRadar, now: now)
    guard let tile = aim.tile, let request = aim.request, status(for: request).isAskable else { return }
    radarPlayer.reset()
    await sendRadar(request, tile: tile, ground: ground, name: askedName(on: ground))
  }

  /// Asks for the last hour of the patch its row was shown for, and holds back the other radar asks while it arrives.
  /// Where the map as it is at the tap would bring another patch's, or cost more, nothing is sent and the row is put
  /// right.
  ///
  /// - Parameters:
  ///   - shown: the patch of the row.
  ///   - cost: what the row said.
  func askRadarLoop(on screen: WeatherPageScreen, shown: MeshWXRadarTile, cost: Int) async {
    // A second tap before the button is redrawn must not touch the hold of the first.
    guard mapFocus == .radar, radarPage != nil, screen.liveRadarAskLine?.canAsk == true, let ground = radarGroundAtTap,
          let mosaic = radarMosaic else { return }
    let hour = WeatherRadarPage.hour(
      on: ground, mosaic: mosaic, tiles: heldRadar, answers: radarAnswers, offersFine: offersFineRadar, now: now)
    guard let hour, hour.tile == shown, screen.radarLoopCost(hour.tile, hour.loop) <= cost else {
      radarPage?.hourTile = hour?.tile
      radarPage?.hour = hour?.loop ?? .empty
      return
    }
    let request = hour.loop.ask(square: hour.tile)
    guard status(for: request).isAskable else { return }
    radarPlayer.reset()
    let ask = WeatherRadarLoopAsk(square: hour.tile, request: request, sentAt: clock())
    holdRadarLoop(ask)
    // Sent, it is left alone: a refusal may already have ended it.
    let isSent = await sendRadar(request, tile: hour.tile, ground: ground, name: askedName(on: ground))
    if !isSent, radarLoopAsk == ask { holdRadarLoop(nil) }
  }

  /// Now's ask for one picture. The Map says what became of it like of one of its own.
  ///
  /// - Parameter home: the place it is for, where Show goes.
  func askRadarOnNow(_ request: WeatherRequest, square: MeshWXRadarTile, name: String?, home: MeshWXCoordinate?) async {
    await sendRadar(request, tile: square, ground: nil, home: home, name: name)
  }

  /// What an ask for this ground is called by: the title. While the map moves the title is about the ground it left,
  /// and a town that is not on screen any more names nothing.
  private func askedName(on ground: WeatherRadarGround) -> String? {
    guard let spot = radarPage?.spot, !isRadarMoving || ground.contains(spot.coordinate) else { return nil }
    return spot.name
  }

  /// Sends a radar ask and remembers what it was for. One that did not go out, and did not fail either, leaves
  /// the last one remembered, and what the same request came to before.
  ///
  /// - Parameters:
  ///   - ground: what the map showed; nil for an ask made on Now.
  ///   - home: the place of an ask made on Now.
  ///   - name: what that ground is called by.
  @discardableResult
  private func sendRadar(
    _ request: WeatherRequest, tile: MeshWXRadarTile, ground: WeatherRadarGround?, home: MeshWXCoordinate? = nil,
    name: String?
  ) async -> Bool {
    let last = radarAsked
    let (lastOutcome, lastNote) = (outcomes[request], answerNotes[request])
    let sentAt = clock()
    let earlier = earlierRadarAsks[request]
    if let last { earlierRadarAsks[last.request] = last }
    earlierRadarAsks[request] = nil
    earlierRadarAsks = earlierRadarAsks.filter { request, _ in
      outcomes[request].map { sentAt.timeIntervalSince($0.at) < WeatherRequestStatus.outcomeLifetime } ?? false
    }
    radarAsked = WeatherRadarAsked(
      tile: tile, request: request, spot: ground?.spot, home: home, name: name, sentAt: sentAt)
    // What a tap comes to is said also while the map moves.
    radarSaid = nil
    radarTapGround = isRadarMoving ? ground : nil
    let isSent = await send(request)
    defer {
      if isRadarMoving { holdRadarLine() }
      refreshRadar()
    }
    if isSent { return true }
    guard radarAsked?.request == request, radarAsked?.sentAt == sentAt else { return false }
    if let settled = outcomes[request], case .failed = settled.outcome, settled.at >= sentAt {
      // Read where it was tapped.
      if ground != nil { radarAsked?.isSeen = true }
    } else {
      radarAsked = last
      // `beginRequest` has cleared them, and a tap that came too soon must not lose the reason of a refusal.
      if outcomes[request] == nil, let lastOutcome {
        outcomes[request] = lastOutcome
        answerNotes[request] = lastNote
        earlierRadarAsks[request] = earlier
      }
    }
    return false
  }

  /// This phone's radar asks that are remembered, the last one first.
  var radarAsks: [WeatherRadarAsked] {
    [radarAsked].compactMap(\.self)
      + earlierRadarAsks.values.filter { $0.request != radarAsked?.request }.sorted { $0.sentAt > $1.sentAt }
  }

  /// The patches this phone's radar asks are on the air for.
  var radarOnAir: [MeshWXRadarTile] { radarAsks.filter(isOnAir).map(\.tile) }

  /// The status of a radar ask over a ground. One that is answered is still on the air there while its picture is not on
  /// the map yet. Over other ground nobody waits to see it, and the answer is told at once.
  func radarStatus(of asked: WeatherRadarAsked, on ground: WeatherRadarGround) -> WeatherRequestStatus {
    guard radarAwaited?.request == asked.request, radarAwaited?.sentAt == asked.sentAt, asked.isOnScreen(ground)
    else { return status(for: asked.request) }
    return .pending(attempt: 0, sentAt: asked.sentAt)
  }

  /// The answer to an ask of the radar page is here, and its picture is a moment behind.
  private func awaitRadarPicture(of request: WeatherRequest) {
    guard case .radar = request, mapFocus == .radar, let asked = radarAsk(for: request), !asked.hasCome(in: radarTiles)
    else { return }
    radarAwaited = asked
    radarAwaitedEnd?.cancel()
    let wait = radarPictureWait
    radarAwaitedEnd = Task { [weak self] in
      try? await Task.sleep(for: wait)
      guard !Task.isCancelled, let self, radarAwaited != nil else { return }
      radarAwaited = nil
      refreshRadar()
    }
  }

  private func isOnAir(_ asked: WeatherRadarAsked) -> Bool {
    let status = radarGround.map { radarStatus(of: asked, on: $0) } ?? status(for: asked.request)
    return switch status {
    case .pending: true
    case let .settled(_, at): asked.reaskedAt.map { at <= $0 } ?? false
    case .idle, .blocked, .waitingForOther: false
    }
  }

  /// A request is on the air that is none of the radar asks remembered.
  var isOtherThanRadarPending: Bool {
    let radar = Set([radarAsked?.request].compactMap(\.self) + earlierRadarAsks.keys)
    return pending.contains { !radar.contains($0.request) } || inFlight.contains { !radar.contains($0) }
  }

  /// Of this phone's radar asks the one to speak of over this ground.
  func leadingRadarAsk(on ground: WeatherRadarGround) -> WeatherRadarAsked? {
    WeatherRadarAsked.leading(radarAsks.map { ($0, radarStatus(of: $0, on: ground)) }, on: ground)
  }

  /// Keeps what the weather radio said to an ask for one picture. A silence says nothing, and a last hour is not for
  /// its newest picture alone.
  ///
  /// - Parameter state: what is held of the weather radio asked, for a refusal of the finest patch as sent recently.
  private func noteRadarAnswer(to request: WeatherRequest, outcome: WeatherRequestOutcome, from state: WeatherBotState?) {
    guard case .radar = request, let asked = radarAsk(for: request) else { return }
    let isNoPicture: Bool
    switch outcome {
    case .answered, .alreadyReceived: isNoPicture = false
    case .notAvailable(.rateLimited) where wasFallbackSent(for: asked, from: state): isNoPicture = true
    case let .notAvailable(reason): isNoPicture = WeatherRadarRefusal(reason: reason) == .noPicture
    case .timedOut, .failed: return
    }
    noteRadarAnswer(WeatherRadarAim.Answer(tile: asked.patchInForce, at: now, isNoPicture: isNoPicture))
  }

  /// A refusal of the finest patch as sent recently speaks of the closest one, which went out in its place. The refusal
  /// does not say so. It was that one when the phone has it from that weather radio, from just before, and has none of
  /// the patch itself, and when it is partial or cut from a mosaic too coarse for the finest: had a finer mosaic held
  /// the whole of it, there would have been a finest patch too.
  private func wasFallbackSent(for asked: WeatherRadarAsked, from state: WeatherBotState?) -> Bool {
    guard asked.request.asksFineRadar, let fallback = asked.fallback, let state,
          WeatherRadarPick.held(asked.tile, tiles: heldRadar + state.radarTiles, now: now) == nil else { return false }
    let since = now.addingTimeInterval(-Double(WeatherRadarAsked.fallbackHeardMinutes) * 60)
    return state.radarTiles.contains {
      $0.tile == fallback && $0.receivedAt >= since
        && ($0.radar.bounds != nil || WeatherRadarSquare.coarseProducts.contains($0.radar.product))
    }
  }

  /// The ask was refused because what the weather radio sends in place of the finest patch went out shortly before, and
  /// that is on the phone.
  func isFallbackRefused(_ asked: WeatherRadarAsked) -> Bool {
    guard asked.request.asksFineRadar, case .notAvailable(.rateLimited)? = outcomes[asked.request]?.outcome
    else { return false }
    return radarAnswers.contains { $0.tile == asked.tile && $0.isNoPicture && $0.at >= asked.sentAt }
  }

  /// Notes each ask for the finest patch that was answered with the closest one, so that neither the patch nor its last
  /// hour is asked for again for a while. It is known only with the build that has the pictures, which comes a moment
  /// after the answer. A build asked for before the answer can have the closest one and not yet the patch itself, so
  /// it says nothing. A last hour that ends so is over: that one picture is all that comes.
  private func noteRadarFallbacks() {
    // The patch itself has come after all.
    for answer in radarAnswers where answer.isNoPicture && answer.tile.zoom == WeatherRadarSquare.finest {
      let came = heldRadar.filter { $0.tile == answer.tile && $0.receivedAt >= answer.at }.map(\.receivedAt).max()
      if let came { noteRadarAnswer(WeatherRadarAim.Answer(tile: answer.tile, at: came, isNoPicture: false)) }
    }
    for asked in radarAsks where asked.request.asksFineRadar {
      guard let settled = outcomes[asked.request], case .answered = settled.outcome, heldRadarAt >= settled.at
      else { continue }
      // A picture the store did not take, such as a coarse copy of one it has, shows only in that nothing changed.
      let isUnchanged = if case .unchanged? = answerNotes[asked.request] { true } else { false }
      let isAnswerSeen = heldRadar.contains { $0.tile == asked.tile && $0.receivedAt >= asked.sentAt }
      guard asked.fellBack(in: heldRadar) || (isUnchanged && !isAnswerSeen) else { continue }
      if radarLoopAsk?.request == asked.request { holdRadarLoop(nil) }
      let note = WeatherRadarAim.Answer(tile: asked.tile, at: settled.at, isNoPicture: true)
      // Once, and not over what a later ask came to.
      if !radarAnswers.contains(where: { $0 == note || ($0.tile == note.tile && $0.at > note.at) }) { noteRadarAnswer(note) }
    }
  }

  private func noteRadarAnswer(_ answer: WeatherRadarAim.Answer) {
    let kept = Double(WeatherRadarAim.refusedForMinutes) * 60
    radarAnswers = radarAnswers.filter { answer.at.timeIntervalSince($0.at) < kept && $0.tile != answer.tile } + [answer]
  }

  /// The one place `radarLoopAsk` is written, with the timer that ends it.
  private func holdRadarLoop(_ ask: WeatherRadarLoopAsk?) {
    guard radarLoopAsk != ask else { return }
    radarLoopAsk = ask
    guard let ask else {
      holder?.cancel("radarLoop")
      return
    }
    let loop = WeatherRadarLoop.make(
      tile: ask.square, tiles: heldRadar, now: clock())
    endRadarLoop(ask, at: ask.end(loop: loop))
  }

  /// Lets go of a last hour once nothing more of it is expected. Set again with each picture that comes.
  private func endRadarLoop(_ ask: WeatherRadarLoopAsk, at end: Date) {
    let wait = max(0, end.timeIntervalSince(clock()))
    holder?.replace("radarLoop", with: Task { [weak self] in
      try? await Task.sleep(for: .seconds(wait))
      guard !Task.isCancelled, let self, radarLoopAsk == ask else { return }
      radarLoopAsk = nil
    })
  }

  /// The outcome of the radar page's last ask, or nil while a second weather radio is being asked: until that
  /// one has ended, the first one's silence is not the outcome.
  private func radarAskedOutcome(_ settled: WeatherSettledOutcome? = nil) -> WeatherSettledOutcome? {
    guard let asked = radarAsked, let settled = settled ?? outcomes[asked.request] else { return nil }
    if let reaskedAt = asked.reaskedAt, settled.at <= reaskedAt { return nil }
    return settled
  }

  /// The person sees the outcome under the button over the ground it is about, so moving on from it raises no notice
  /// of what they have read. While the map moves, or the picture is still waited for, nothing has been read.
  private func noteRadarAnswerSeen() {
    guard section == .map, mapFocus == .radar, !isRadarMoving, radarAwaited == nil, radarPage != nil, radarAskedOutcome() != nil,
          let ground = radarGround, radarAsked?.isOnScreen(ground) == true else { return }
    radarAsked?.isSeen = true
  }

  /// A picture beats a bad outcome: once one of the patch asked for has come after the ask went out, a
  /// time-out, a refusal or a failure of that ask turns into an answer, at the time the picture came. An
  /// answer can come after the app gave up, and a refusal names no patch and can be somebody else's. What is sent in
  /// place of the finest patch beats a time-out alone: a refusal can be about that very picture. The asks
  /// before the last one are put right too, for when the map comes back to their ground.
  ///
  /// - Returns: Whether the outcome of the last ask was replaced.
  @discardableResult
  private func answerLateRadar() -> Bool {
    func replace(_ settled: WeatherSettledOutcome?, of asked: WeatherRadarAsked) -> Bool {
      switch settled?.outcome {
      case nil, .answered, .alreadyReceived: return false
      case .notAvailable, .timedOut, .failed: break
      }
      let isTimeOut = if case .timedOut? = settled?.outcome { true } else { false }
      let came = heldRadar
        .filter { $0.receivedAt > asked.sentAt }
        .filter { $0.tile == asked.tile || $0.tile == asked.patchInForce || (isTimeOut && $0.tile == asked.fallback) }
        .max { $0.receivedAt < $1.receivedAt }
      guard let came else { return false }
      outcomes[asked.request] = WeatherSettledOutcome(outcome: .answered, at: came.receivedAt)
      if case .radar = asked.request {
        let patch = asked.request.asksFineRadar ? asked.tile : came.tile
        noteRadarAnswer(WeatherRadarAim.Answer(tile: patch, at: came.receivedAt, isNoPicture: false))
      }
      return true
    }
    for (request, asked) in earlierRadarAsks where request != radarAsked?.request {
      _ = replace(outcomes[request], of: asked)
    }
    guard let asked = radarAsked, replace(radarAskedOutcome(), of: asked) else { return false }
    // News, also to somebody who has read the bad outcome.
    radarAsked?.isSeen = false
    noteRadarAnswerSeen()
    return true
  }

  /// Marks a request as being sent, before the first suspension, and clears what its button last
  /// said.
  func beginRequest(_ request: WeatherRequest) {
    inFlight.insert(request)
    outcomes[request] = nil
    answerNotes[request] = nil
    rateLimitedRequest = nil
  }

  func endRequest(_ request: WeatherRequest) {
    inFlight.remove(request)
  }

  // MARK: - Request log (§12)

  /// Records a request this phone has just put on the air. Only what actually went out: an answer
  /// the five-minute rule served from the channel spent no airtime and was nobody's request.
  private func recordRequest(
    id: UUID,
    request: WeatherRequest,
    botID: UInt16,
    at sentAt: Date,
    outcome: WeatherRequestLogEntry.Outcome? = nil
  ) {
    requestLog = WeatherRequestLog.recording(
      WeatherRequestLogEntry(id: id, request: request, botID: botID, sentAt: sentAt, outcome: outcome),
      in: requestLog, now: Date())
    WeatherRequestLogStore().entries = requestLog
  }

  /// Fills in how a request ended. `alreadyReceived` never gets here with a logged id: nothing
  /// was sent, so nothing was recorded.
  private func settleRequestLog(id: UUID, outcome: WeatherRequestOutcome) {
    let settled: WeatherRequestLogEntry.Outcome
    switch outcome {
    case .answered: settled = .answered
    case .timedOut: settled = .noAnswer
    case .notAvailable: settled = .notAvailable
    case .failed: settled = .refused
    case .alreadyReceived: return
    }
    let updated = WeatherRequestLog.settling(id: id, outcome: settled, in: requestLog)
    guard updated != requestLog else { return }
    requestLog = updated
    WeatherRequestLogStore().entries = updated
  }

  /// The newest few requests and how many there are in all, for the radio page's *Your requests*
  /// (docs/MESHWX_UI.md §12, §3.1 U-39).
  ///
  /// The owner's fifth ask: *Your requests is way too long of a list.* Forty rows of a ledger on
  /// a page whose other nine sections are one row each. It is three rows and a way in now, and
  /// the log itself is untouched — what was wrong was the page, not the record.
  var requestLogSplit: (newest: [WeatherRequestLogEntry], total: Int) {
    Self.requestLogSplit(requestLog)
  }

  nonisolated static func requestLogSplit(
    _ log: [WeatherRequestLogEntry], newest: Int = newestRequestCount
  ) -> (newest: [WeatherRequestLogEntry], total: Int) {
    (Array(log.prefix(newest)), log.count)
  }

  /// Whether an answer that changes nothing is told from one that does. For a picture only on the Map, where the line
  /// under the Get button has words for it: Now says of its own ask that it was answered.
  private func keepsFingerprint(of request: WeatherRequest) -> Bool {
    guard case .radar = request else { return true }
    return radarAsk(for: request)?.spot != nil
  }

  func recordFingerprint(_ fingerprint: Fingerprint, for request: WeatherRequest) {
    fingerprints[request] = fingerprint
  }

  /// Clears a fingerprint only if it is the one this call recorded.
  func clearFingerprint(for request: WeatherRequest, token: UUID) {
    guard fingerprints[request]?.token == token else { return }
    fingerprints[request] = nil
  }

  /// What an answer to a request would replace, to tell an answer that changed nothing from one
  /// that did. Nil for a request whose answer the phone does not keep in a comparable form.
  nonisolated static func fingerprint(
    _ request: WeatherRequest,
    sourceBotID: UInt16,
    states: [UInt16: WeatherBotState]
  ) -> (value: Int?, kind: WeatherAnswerNote.Kind)? {
    func hash(_ build: (inout Hasher) -> Bool) -> Int? {
      var hasher = Hasher()
      return build(&hasher) ? hasher.finalize() : nil
    }
    switch request {
    case let .forecast(point):
      return (states.values.compactMap { $0.forecasts[point]?.forecast.issuedMinutes }.max().map(Int.init), .forecast)
    case .observations:
      // What a batch would replace: the newest scheduled batch held, whatever single-station
      // answers have since landed on top of individual stations.
      let newest = states.values.flatMap { $0.observations.values.compactMap(\.lastBatchMinutes) }.max()
      return (newest.map(Int.init), .readings)
    case let .observation(station):
      guard let index = MeshWXTables.shared.stationIndex(forICAO: station) else { return nil }
      return (states.values.compactMap { $0.observations[index]?.timestampMinutes }.max().map(Int.init), .readings)
    case let .radar(latitude, longitude, zoom):
      // The pictures held of the patch asked for, and for the finest one of what may be sent in its place: the same
      // ones after the answer mean that it brought nothing new.
      let fallback = request.asksFineRadar
        ? MeshWXRadarTile.containing(latitude: latitude, longitude: longitude, zoom: WeatherRadarSquare.closest) : nil
      let held = Set(states.values.flatMap(\.radarTiles).filter {
        $0.tile == fallback
          || WeatherRadarCard.ask(square: $0.tile) == .radar(latitude: latitude, longitude: longitude, zoom: zoom)
      }.map { [$0.tile.zoom, Int($0.takenMinutes), $0.radar.isCoarse ? 1 : 0] })
      return held.isEmpty ? nil : (held.hashValue, .other)
    case .digest:
      return (states[sourceBotID]?.digest.map { Int($0.digest.nowMinutes) }, .other)
    case .activeWarnings, .warning, .warningsTouching:
      let value = hash { hasher in
        let held = states.values.flatMap(\.warnings.values)
          .sorted { ($0.identity.event, $0.identity.office, $0.identity.etn) < ($1.identity.event, $1.identity.office, $1.identity.etn) }
        for stored in held {
          hasher.combine(stored.identity)
          hasher.combine(stored.warning.expiresMinutes)
          hasher.combine(stored.updateCount)
        }
        hasher.combine(states.values.map(\.pendingUpgrades.count).reduce(0, +))
        return true
      }
      return (value, .other)
    default:
      guard case .text = request.expectedReply else { return nil }
      // Only replies that answered this request: somebody else's reply on the same subject is
      // not an answer to this phone.
      let texts = states.flatMap { botID, state in
        state.texts.values.filter { $0.request == request }.map { (botID, $0) }
      }.sorted { ($0.0, $0.1.group) < ($1.0, $1.1.group) }
      let value = texts.isEmpty ? nil : hash { hasher in
        for (botID, assembly) in texts {
          hasher.combine(botID)
          hasher.combine(assembly.group)
          hasher.combine(assembly.chunks.count)
          hasher.combine(assembly.total)
        }
        return true
      }
      return (value, .other)
    }
  }

  // MARK: - Request arguments (derived from the place, never from held data)

  /// "Ask for alerts" for the status the card shows, chosen from the state of the bot it is about:
  /// the source's, or, for something missed from another bot (phase 2), that bot's
  /// (`context.gapState`), which is also the bot the ask goes to (`WeatherPageScreen.alertsBotID`).
  ///
  /// Every one of these takes the page's own context: a `>w <county>` for the county the *page*
  /// is in, never for the county of whatever page the pager last built.
  func alertsRequest(for status: WeatherAlertStatus, in context: WeatherScreenContext) -> WeatherRequest {
    guard let source = context.gapState ?? context.sourceState else { return .digest }
    return switch status {
    case let .listedAlert(_, identity): listedAlertRequest(identity, from: source, in: context)
    case .missedSomething: missedMessagesRequest(from: source, in: context)
    default: .digest
    }
  }

  /// The request for the alert a sentence names: that one, unless the bundle cannot spell it or the bot
  /// has said it does not have it. Then the next one its list names, or the list.
  func listedAlertRequest(
    _ identity: MeshWXWarningIdentity, from state: WeatherBotState, in context: WeatherScreenContext
  ) -> WeatherRequest {
    let notAvailable = Self.notAvailableIdentities(outcomes: outcomes, since: state.digest?.receivedAt)
    if !notAvailable.contains(identity),
       let text = WeatherAlertRequests.identityString(identity, tables: .shared) {
      return .warning(identity: text)
    }
    return WeatherAlertRequests.missingWarnings(
      source: state, placeOffice: context.placeOffice, notAvailable: notAvailable, tables: .shared, now: now)
      ?? .digest
  }

  /// The request that repairs what one bot's state has outstanding. What the bot has said it does
  /// not have is counted from the arrival of that bot's own list.
  func missedMessagesRequest(from state: WeatherBotState, in context: WeatherScreenContext) -> WeatherRequest {
    WeatherAlertRequests.missedMessages(
      source: state, placeCountyUGC: context.placeCounty?.ugc, placeOffice: context.placeOffice,
      notAvailable: Self.notAvailableIdentities(outcomes: outcomes, since: state.digest?.receivedAt),
      tables: .shared, now: now)
  }

  /// The request for the warnings the list named that never arrived ("Listed, not received ·
  /// Ask"): one warning per tap, the most important the bot has not already said it lacks.
  func missingWarningsRequest(in context: WeatherScreenContext) -> WeatherRequest? {
    context.sourceState.flatMap {
      WeatherAlertRequests.missingWarnings(
        source: $0, placeOffice: context.placeOffice, notAvailable: missingNotAvailable(in: context),
        tables: .shared, now: now)
    }
  }

  /// Missing warnings the source bot answered "not available" for since its current list arrived.
  func missingNotAvailable(in context: WeatherScreenContext) -> Set<MeshWXWarningIdentity> {
    Self.notAvailableIdentities(outcomes: outcomes, since: context.sourceState?.digest?.receivedAt)
  }

  /// The identities of `>w <identity>` requests refused as not available at or after `since`, the
  /// arrival of the list that named them: a newer list can name one again, and then it is asked
  /// for again.
  nonisolated static func notAvailableIdentities(
    outcomes: [WeatherRequest: WeatherSettledOutcome],
    since listedAt: Date?
  ) -> Set<MeshWXWarningIdentity> {
    Set(outcomes.compactMap { request, settled in
      guard case let .warning(identity) = request, case .notAvailable = settled.outcome,
            settled.at >= (listedAt ?? .distantPast)
      else { return nil }
      return WeatherAlertRequests.identity(from: identity, tables: .shared)
    })
  }

  // MARK: - Update (§11)

  /// What one tap on Update on **that page** would ask for, from what the phone is actually
  /// missing for that place.
  ///
  /// Empty until the page has a build, which is what disables the button in the swipe window: a
  /// tap there would otherwise send the previous place's requests under the new place's name.
  func plan(for pageID: String) -> WeatherUpdatePlan {
    guard let build = builds[pageID] else { return .empty }
    let context = build.context
    return WeatherUpdatePlan.make(
      snapshot: build.snapshot,
      sourceState: context.sourceState,
      placeCountyUGC: context.placeCounty?.ugc,
      placeZoneUGC: context.placeZoneUGC,
      placeOffice: context.placeOffice,
      nearbyStation: context.nearbyStation,
      notAvailable: missingNotAvailable(in: context),
      coverageAlreadyAsked: hasAskedCoverage,
      tables: .shared,
      now: now)
  }

  /// Whether this phone has already asked what the bot covers on this visit, however that ended.
  /// One packet: a statement never goes stale, and a bot that did not answer must not be asked
  /// again on every tap (docs/MESHWX_UI.md §11.1).
  var hasAskedCoverage: Bool {
    outcomes[.coverage] != nil || inFlight.contains(.coverage)
      || pending.contains { $0.request == .coverage }
  }

  /// The same, for one station's own screen, from the page that screen was opened from.
  func updatePlan(forStation index: UInt16, in snapshot: WeatherScreenSnapshot) -> WeatherUpdatePlan {
    WeatherUpdatePlan.make(
      stationReading: snapshot.readings.first { $0.index == index },
      icao: MeshWXTables.shared.station(at: index)?.icao,
      now: now)
  }

  /// The requests one page's last run put on the air, and whether that run is still going. Both
  /// are per page: one place's requests never narrate another place's caption, and a page being
  /// swiped past does not spin because its neighbour is asking for something.
  func updateRequests(pageID: String) -> Set<WeatherRequest> {
    updateRuns.requests(pageID: pageID)
  }

  func isUpdating(pageID: String) -> Bool { updateRuns.isRunning(pageID: pageID) }

  /// What that page's Update control says about the run it started: the request on the air, else
  /// the last of that run's requests to settle. Nil once every outcome has aged out.
  func updateStatusText(pageID: String) -> String? {
    let requests = updateRequests(pageID: pageID)
    guard !requests.isEmpty else { return nil }
    if let limited = rateLimitedRequest, requests.contains(limited) { return statusText(for: limited) }
    let live = pending.first { requests.contains($0.request) }?.request
      ?? inFlight.first { requests.contains($0) }
    if let live { return statusText(for: live) }
    let settled = requests
      .compactMap { request in outcomes[request].map { (request: request, at: $0.at) } }
      .max { $0.at < $1.at }
    guard let settled, now.timeIntervalSince(settled.at) < WeatherRequestStatus.outcomeLifetime else { return nil }
    return statusText(for: settled.request)
  }

  /// One tap sends that page's plan, five seconds apart.
  func update(_ plan: WeatherUpdatePlan, pageID: String) {
    startUpdate(plan, pageID: pageID)
  }

  /// Pull-to-refresh: the same planner as the button, awaited so the pull's own spinner lasts as
  /// long as the run (docs/MESHWX_UI.md §11.1). With nothing to ask for it sends nothing, and the
  /// caption above the list says so.
  func refresh(pageID: String) async {
    await startUpdate(plan(for: pageID), pageID: pageID)?.value
  }

  /// The one Update run there is. A pull and a tap go through the same tracked task, so they can
  /// never run at once — and a run already going is never cancelled by the second one, whose
  /// `defer` would otherwise clear the live run's spinner.
  @discardableResult
  private func startUpdate(_ plan: WeatherUpdatePlan, pageID: String) -> Task<Void, Never>? {
    guard let holder, updateRuns.begin(pageID: pageID, requests: plan.requests) else { return nil }
    let task = Task { [weak self] in
      guard let self else { return }
      await runUpdate(plan, pageID: pageID)
    }
    holder.replace("update", with: task)
    return task
  }

  private func runUpdate(_ plan: WeatherUpdatePlan, pageID: String) async {
    defer { updateRuns.end(pageID: pageID) }
    for (offset, request) in plan.requests.enumerated() {
      if offset > 0 {
        // The service refuses a second request inside the window (spec §14, §19): the steps are
        // queued rather than fired together.
        try? await Task.sleep(for: .seconds(WeatherService.requestSpacing))
        guard !Task.isCancelled else { return }
      }
      await sendPlanned(request)
    }
  }

  /// A step refused inside the spacing waits it out once rather than being dropped: another
  /// request of the user's own can land between two steps.
  @discardableResult
  private func sendPlanned(_ request: WeatherRequest, to: UInt16? = nil, reask: Bool = false) async -> Bool {
    if await send(request, queued: true, to: to, reask: reask) { return true }
    guard rateLimitedRequest == request else { return false }
    try? await Task.sleep(for: .seconds(WeatherService.requestSpacing))
    guard !Task.isCancelled, rateLimitedRequest == request else { return false }
    return await send(request, queued: true, to: to, reask: reask)
  }

  /// The state storm reports and rainfall ask for on one page: the page's own state, or the one
  /// the user picked **on that page**. An override is one place's answer to "which state", and
  /// carrying it across the pager sent `>storm TX` for a page in Puerto Rico.
  func reportState(for pageID: String) -> String? {
    reportStateOverrides[pageID] ?? builds[pageID]?.context.placeStateCode
  }

  func setReportState(_ code: String, forPageID pageID: String) {
    reportStateOverrides[pageID] = code
  }

  // MARK: - The alert map (§17), per page

  /// Every sweep the **page's own** radio has sent, resolved into one map
  /// (`WeatherAlertMapPicture`): for each state the newest sweep that covers it wins, and only
  /// that sweep's entries for that state are drawn.
  ///
  /// Per page id, like every other drill-in in this tool: a pushed screen reads the page it was
  /// opened from and never the model's current page (docs/MESHWX_UI.md §13, §3.1 U-18).
  ///
  /// Computed rather than cached. It is a sort and one pass over at most eight sweeps' entries —
  /// a few hundred runs — and a cache keyed on the sweeps would have to be written from `body`,
  /// which is the one place this model never mutates itself from.
  func areaPicture(forPageID pageID: String) -> WeatherAlertMapPicture {
    guard let build = builds[pageID], let state = build.context.sourceState else {
      return .empty
    }
    return WeatherAlertMapPicture.make(
      sweeps: state.areaSweeps, states: MeshWXTables.shared.states, now: now)
  }

  /// What the next map should cover, for the page asking: the choice this phone last made, else
  /// that page's own state, else the whole country.
  func areaSelection(forPageID pageID: String) -> WeatherAreaSelection {
    chosenAreas[pageID] ?? .default(placeState: builds[pageID]?.context.placeStateCode)
  }

  /// Saved as it changes — there is nothing to commit, and the picker has no Done
  /// (docs/MESHWX_UI.md §3.1 U-37). Device-local: which states somebody looks at is a fact about
  /// this phone, not about a radio.
  func setAreaSelection(_ selection: WeatherAreaSelection, forPageID pageID: String = WeatherPage.myLocationID) {
    chosenAreas[pageID] = selection
    if pageID == WeatherPage.myLocationID { areaSelectionStore.selection = selection }
  }

  /// Brings up the map with its panel on one thing: how an alert is opened from anywhere in the tool. Radar opens on
  /// the home view.
  func openMap(_ focus: WeatherMapFocus = .list) {
    if focus == .radar {
      openRadar()
      (radarSpot, radarPage) = (nil, nil)
      travel(to: .home(pageID: selectedPageID))
    } else {
      mapFocus = focus
      mapDetent = .half
    }
    mapOpenings += 1
    if case .alert = focus { mapShowsAlerts = true }
    section = .map
  }

  /// The same from inside the map: the panel turns to one thing and comes up if it is folded. The
  /// animation is the caller's. The other pages come back from the radar page at the height they were left at.
  func showInPanel(_ focus: WeatherMapFocus) {
    if focus == .radar { return openRadar() }
    let wasRadar = mapFocus == .radar
    mapFocus = focus
    if !wasRadar, mapDetent == .peek { mapDetent = .half }
  }

  // MARK: - The Map's radar page (§18)

  /// The Radar button over the map: opens the page and closes it. Sends nothing.
  ///
  /// - Parameter isMapUntouched: the map stands where the app put it and no alert is open. It then goes to the home
  ///   view; else it stays, at any scale.
  func tapRadarButton(isMapUntouched: Bool = true) {
    guard mapFocus != .radar else { return closeRadar() }
    openRadar()
    if isMapUntouched { travel(to: .home(pageID: selectedPageID)) }
  }

  /// The handle and the last-hour button: pulls the details up, or folds them. Sends nothing.
  func toggleRadarDetails() {
    isRadarOpen = !isRadarOpen && radarPage != nil
  }

  /// The panel goes back to the list, and the radar off the map. The pictures are kept. Sends nothing.
  func closeRadar() {
    showInPanel(.list)
  }

  private func openRadar() {
    radarPlayer.reset()
    isRadarOpen = false
    mapFocus = .radar
    // What was on the map when the page was closed is not what it would be now.
    if let mosaic = radarMosaic, WeatherRadarMosaic.key(tiles: heldRadar, now: now) != mosaic.key {
      radarShapes = nil
    }
    refreshRadar()
  }

  /// The radar page is closed. The ground it was about stays known for an answer that is still to come.
  private func leaveRadar() {
    radarPlayer.reset()
    radarWait?.cancel()
    (mapTrip, radarSpot, radarDestination, radarRest, radarName) = (nil, nil, nil, nil, nil)
    (radarPage, radarSaid, radarTapGround, untoldRadarAnswer) = (nil, nil, nil, nil)
    (radarWider, radarAwaited) = (nil, nil)
    radarAwaitedEnd?.cancel()
    isRadarMoving = false
  }

  /// The place of a page, as the radar page names it. Nil for a page with no coordinate, and for one not built.
  private func radarPlace(_ pageID: String) -> WeatherPlace? {
    guard var place = builds[pageID]?.snapshot.place else { return nil }
    // "This location" is no name: "Radar near This location" would say nothing.
    if place.label == L10n.Weather.Weather.Place.thisLocation { place.label = "" }
    return place
  }

  func radarPage(forPageID pageID: String) -> WeatherRadarPage? {
    pageID == selectedPageID ? radarPage : nil
  }

  // MARK: Where the map goes

  private func travel(to destination: WeatherMapTrip.Destination) {
    tripCount += 1
    mapTrip = WeatherMapTrip(id: tripCount, destination: destination)
  }

  /// Where a trip ends, for the map. Nil for the home view of a place whose page is still being built: the map then
  /// waits for it.
  func destination(of trip: WeatherMapTrip) -> WeatherMapCamera.Destination? {
    switch trip.destination {
    case let .home(pageID): radarPlace(pageID).map { .home($0.coordinate) }
    case let .homeAt(coordinate): .home(coordinate)
    case let .spot(spot): .spot(spot)
    }
  }

  /// The Map is made anew with radar open: it shows what it showed when it was left. Never for a map that is still there,
  /// which stands as the person left it.
  func resumeRadarMap() {
    guard mapFocus == .radar, mapTrip == nil else { return }
    travel(to: radarSpot.map { .spot($0) } ?? .home(pageID: selectedPageID))
  }

  /// The map takes up a trip. The words are those of its destination from here on.
  func radarSetsOut(for ground: WeatherRadarGround) {
    guard mapFocus == .radar else { return }
    radarWait?.cancel()
    mapTrip = nil
    radarName = nil
    radarDestination = ground
    say(of: ground)
  }

  /// A gesture of the person's has begun, or catches the drift of the last. It ends a trip that has not set out.
  func radarMoveBegan() {
    guard mapFocus == .radar else { return }
    radarWait?.cancel()
    mapTrip = nil
    radarDestination = nil
    guard !isRadarMoving else { return }
    holdRadarLine()
    isRadarMoving = true
  }

  /// The map came to rest, whoever moved it: the words are about this ground once it has rested for long enough.
  ///
  /// - Parameter atOnce: the page has just been opened on a map that stays, or the view has another size.
  func radarCameToRest(on ground: WeatherRadarGround, atOnce: Bool = false) {
    guard mapFocus == .radar else { return }
    radarWait?.cancel()
    radarDestination = nil
    radarRest = ground
    radarSpot = ground.spot
    if atOnce { return say(of: ground) }
    let wait = radarWordsWait
    radarWait = Task { [weak self] in
      try? await Task.sleep(for: wait)
      guard !Task.isCancelled, let self, let rest = radarRest else { return }
      say(of: rest)
    }
  }

  private func say(of ground: WeatherRadarGround) {
    radarGround = ground
    radarSpot = ground.spot
    radarRest = nil
    isRadarMoving = false
    // The line stays as it is until the page about this ground is made, or it would be about the old one for a moment.
    refreshRadar()
  }

  /// Keeps the line under the Get button as it stands while the map moves.
  private func holdRadarLine() {
    guard radarSaid == nil, let screen, let line = screen.liveRadarAskLine, let words = screen.radarAskLineText
    else { return }
    radarSaid = (line, words.text, words.isCaution, screen.liveRadarLineRoom)
  }

  /// The ground a tap is for: what the map shows at that moment, or where the app is taking it.
  var radarGroundAtTap: WeatherRadarGround? {
    radarDestination ?? readRadarGround?() ?? radarRest ?? radarGround
  }

  /// "Back to Austin": the home view, with the details folded.
  func showRadarHome() {
    guard mapFocus == .radar, radarPlace(selectedPageID) != nil else { return }
    isRadarOpen = false
    radarPlayer.reset()
    travel(to: .home(pageID: selectedPageID))
  }

  /// The place on screen was picked again while its radar page is open on the Map: the same as "Back to Austin".
  private func showRadarHomeAgain() {
    if section == .map { showRadarHome() }
  }

  /// Show, under the button: the map as it was when the ask was tapped, and the home view of its place for one made on
  /// Now.
  func showAskedRadar() {
    guard mapFocus == .radar, let ground = radarGround, let asked = leadingRadarAsk(on: ground) else { return }
    radarPlayer.reset()
    travel(to: asked.spot.map { .spot($0) } ?? asked.home.map { .homeAt($0) } ?? .home(pageID: selectedPageID))
    if radarAsked?.request == asked.request { radarAsked?.isSeen = true }
    earlierRadarAsks[asked.request]?.isSeen = true
  }

  /// VoiceOver's moves, half the view each. False past the end of the map.
  @discardableResult
  func moveRadar(_ direction: WeatherRadarGround.Direction) -> Bool {
    go(to: radarPage?.ground.moved(direction))
  }

  /// VoiceOver's "See closer" with a factor of 2, and "See further out" with a half. False past the last scale.
  @discardableResult
  func zoomRadar(by factor: Double) -> Bool {
    go(to: radarPage?.ground.zoomed(by: factor))
  }

  private func go(to spot: WeatherRadarGround.Spot?) -> Bool {
    guard mapFocus == .radar, let spot else { return false }
    travel(to: .spot(spot))
    return true
  }

  /// Play and Pause in the panel's header. Sends nothing.
  func tapRadarPlay() {
    radarPlayer.toggle(radarPage?.run)
  }

  // MARK: What it draws and says

  /// Makes what the radar page draws and says anew, in the background.
  ///
  /// One job at a time, which takes everything as it is when it begins and begins again when something has changed
  /// meanwhile: no arrival is lost, and nothing older comes after something newer. The mosaic is made again only when
  /// its key changes, and goes on the map at once; the words wait for the map to rest.
  func refreshRadar() {
    guard mapFocus == .radar else { return }
    radarRequests += 1
    guard radarJob == nil else { return }
    radarJob = Task { [weak self] in await self?.makeRadar() }
  }

  /// Waits until everything asked for so far is on the page.
  func radarRefreshed() async {
    while true {
      if let radarWait, !radarWait.isCancelled, radarRest != nil {
        await radarWait.value
      } else if let radarJob {
        await radarJob.value
      } else {
        return
      }
    }
  }

  private func makeRadar() async {
    var held = radarMosaic.flatMap { mosaic in radarShapes.map { (mosaic: mosaic, shapes: $0) } }
    var done = -1
    while done != radarRequests {
      done = radarRequests
      // Until the page of another place is built, the map keeps what it has.
      guard mapFocus == .radar, let build = builds[selectedPageID] else { continue }
      let tiles = heldRadar
      let now = now
      let wording = radarWording(tiles: tiles)
      let base = held
      let made = await Task.detached(priority: .userInitiated) {
        let key = WeatherRadarMosaic.key(tiles: tiles, now: now)
        let drawn: (mosaic: WeatherRadarMosaic, shapes: WeatherRadarShapes)
        if let base, base.mosaic.key == key {
          drawn = base
        } else {
          let mosaic = WeatherRadarMosaic.make(tiles: tiles, now: now)
          drawn = (mosaic, WeatherRadarShapes(mosaic))
        }
        return (drawn: drawn, said: wording?.make(mosaic: drawn.mosaic, now: now))
      }.value
      held = made.drawn
      guard mapFocus == .radar else { continue }
      // With the map at rest the map and the words change together, so a job that is out of date changes neither.
      guard isRadarMoving || done == radarRequests else { continue }
      if radarMosaic?.key != made.drawn.mosaic.key || radarShapes == nil { draw(made.drawn) }
      // Also when a new one changes nothing on the map: the line under the button can speak of it.
      radarTiles = tiles
      if radarAwaited?.hasCome(in: tiles) == true { radarAwaited = nil }
      if let said = made.said, build.pageID == selectedPageID, mapTrip == nil, !isRadarMoving || radarPage == nil {
        radarName = said.name
        radarSearch = said.search ?? radarSearch
        isRadarGroundNew = radarPage.map { $0.ground != said.page.ground } ?? false
        radarPage = said.page
        if !isRadarMoving { (radarSaid, radarTapGround) = (nil, nil) }
        radarWordings += 1
        noteRadarAnswerSeen()
        tellRadarAnswer()
      }
    }
    // Nothing is awaited between here and the last look at `radarRequests`.
    radarJob = nil
  }

  private func draw(_ drawn: (mosaic: WeatherRadarMosaic, shapes: WeatherRadarShapes)) {
    // On a page that has just been opened nothing has changed under anybody's eyes.
    if radarPage != nil, let before = radarMosaic, let ground = radarGround, let shown = drawn.mosaic.picture(at: ground.middle),
       !radarTiles.contains(shown) {
      let asks = [radarAsked].compactMap(\.self) + earlierRadarAsks.values
      let isAnswer = asks.contains { $0.isAnswered(by: shown.tile) && shown.receivedAt >= $0.sentAt }
      if WeatherRadarAskLine.isWider(drawn.mosaic, than: before, at: ground.middle, isAnswer: isAnswer) {
        radarWider = shown
      }
    }
    radarMosaic = drawn.mosaic
    radarShapes = drawn.shapes
  }

  /// What the words are made from, or nil while they are not to change.
  private func radarWording(tiles: [WeatherStoredRadarTile]) -> WeatherRadarWording? {
    guard mapTrip == nil, !isRadarMoving || radarPage == nil, let ground = radarGround,
          let place = radarPlace(selectedPageID) else { return nil }
    let kept = WeatherRadarSpot.keep(radarName?.spot, in: ground, scale: radarName?.scale, place: place)
    var places: [MeshWXPlace] = []
    if case .search = kept, radarSearch?.box != ground.box { places = radarPlaces() }
    var onAir = radarOnAir
    // An ask for the finest patch ends with what came in its place too, and these words are about that picture. The
    // patch itself can then be asked for again.
    if let awaited = radarAwaited, awaited.fallback != nil, awaited.hasCome(in: tiles) {
      onAir.removeAll { $0 == awaited.tile }
    }
    return WeatherRadarWording(
      ground: ground, tiles: tiles, place: place, kept: kept, scale: radarName?.scale, search: radarSearch, places: places,
      pending: onAir + [radarLoopAsk?.square].compactMap(\.self), answers: radarAnswers,
      offersFine: offersFineRadar)
  }

  /// The round refresh button on the Map (`WeatherMapRefreshTap`): on the radar page the same as the Get button. It
  /// always answers a tap, with a request or with why nothing was asked, but where it is off.
  func tapMapRefresh(on screen: WeatherPageScreen) async {
    switch WeatherMapRefreshTap.make(isRadarPage: mapFocus == .radar, hasPlace: radarPlace(screen.pageID) != nil) {
    case .sayNoPlace:
      noteBlockedPull(noPlaceReason)
    case .askRadar:
      guard let request = screen.radarPage?.aim.request ?? radarAsked?.request else { return }
      if screen.liveRadarAskLine?.canAsk == true {
        await askRadar(on: screen)
      } else {
        // Something is on the air, or a last hour is still arriving, or a second weather radio is about to be asked.
        let isWaiting = status(for: request).isAskable
        noteBlockedPull(isWaiting
          ? L10n.Weather.Weather.Request.waiting
          : statusText(for: request, source: screen.sourceName) ?? L10n.Weather.Weather.Request.waiting)
      }
    case .asToday:
      let refresh = screen.mapRefresh
      await askOrSayWhy(refresh.request, to: refresh.botID, on: screen)
    }
  }

  private func askOrSayWhy(_ request: WeatherRequest, to botID: UInt16? = nil, on screen: WeatherPageScreen) async {
    if status(for: request).isAskable, freshOwnedReply(for: request) == nil {
      await send(request, to: botID)
    } else {
      noteBlockedPull(statusText(for: request, source: screen.sourceName)
        ?? L10n.Weather.Weather.Update.justReceived(screen.sourceName))
    }
  }

  /// Why nothing can be asked for a page with no coordinate, in the words Now has for it.
  private var noPlaceReason: String {
    switch placeState {
    case .locating: L10n.Weather.Weather.Header.locating
    case .denied: L10n.Weather.Weather.Header.locationOff
    case .needsPermission, .unavailable, .resolved: L10n.Weather.Weather.Place.choosePrompt
    }
  }

  /// "Ask for the 3 missing parts" for every part of the map that is short of some.
  func areaPartsOffers(forPageID pageID: String) -> [WeatherRequest] {
    areaPicture(forPageID: pageID).parts.compactMap { areaPartsOffer(forPageID: pageID, part: $0) }
  }

  /// "Ask for the 3 missing parts" for one part of the map, or nil while it is not offered
  /// (`WeatherPartsOffer`: incomplete, settled fifteen seconds, and inside the bot's ten-minute
  /// cache).
  ///
  /// The part is matched back to the assembly it was built from by `(group, built)`: the picture
  /// carries what a screen needs to *say*, and the offer's rules need the receipt times, which
  /// only the assembly has.
  func areaPartsOffer(
    forPageID pageID: String, part: WeatherAlertMapPicture.Part
  ) -> WeatherRequest? {
    guard let state = builds[pageID]?.context.sourceState else { return nil }
    guard let assembly = state.areaSweeps.first(where: {
      $0.group == part.group && $0.builtMinutes == UInt32(part.builtAt.timeIntervalSince1970 / 60)
    }) else { return nil }
    return WeatherPartsOffer.make(assembly: assembly, kind: .areaSweep, now: now)
  }

  // MARK: - Channel traffic (§12)

  /// The traffic screen is on screen, so the log is worth keeping up with. Set by that screen on
  /// appear and cleared on disappear; the rows themselves are left alone, so pushing a bubble's
  /// detail and coming back does not blank the timeline.
  @ObservationIgnored var isShowingTraffic = false

  /// Reads the log the service keeps of every datagram on the weather slot and every request this
  /// phone sent (`WeatherService.trafficLog`). Oldest first, as the timeline reads.
  func refreshTraffic() async {
    await refreshTraffic(from: appState?.services?.weatherService)
  }

  private func refreshTraffic(from service: WeatherService?) async {
    guard let service else {
      traffic = []
      return
    }
    traffic = await service.trafficLog()
  }

  /// The screen's "Clear": what is in the log is a window on the channel and nothing else depends
  /// on it, so there is nothing to undo — and the weather the phone has stored is not touched.
  func clearTraffic() async {
    guard let service = appState?.services?.weatherService else { return }
    await service.clearTrafficLog()
    traffic = []
  }

  // MARK: - Bots

  /// The user's pick of weather radio, or nil to let the app choose (`WeatherBotPick`). It holds
  /// near the place on screen when it was made, and lapses once the bot goes six hours unheard.
  /// `publicKey`: the radio's whole key, when two radios answer to one id.
  func selectBot(_ botID: UInt16?, publicKey: Data? = nil) {
    botPick = botID.map { botID in
      let coordinate = snapshot?.place?.coordinate
      return WeatherBotPick(
        botID: botID, publicKey: publicKey, latitude: coordinate?.latitude, longitude: coordinate?.longitude,
        pickedAt: Date())
    }
    WeatherPreferenceStore().botPick = botPick
    scheduleRebuild()
  }

  // MARK: - Channel

  /// Writes `#meshwx` to the first free slot. Only from the banner's alert, after it closes, and
  /// only after the channel sync: before it, the app's table is empty and every slot looks free.
  /// The chosen slot is read back from the radio first; a slot the radio says is taken is refused.
  func addChannel() async {
    guard let appState, let services = appState.services, let device = appState.connectedDevice else { return }
    guard isChannelSyncDone else {
      errorMessage = L10n.Weather.Weather.Channel.notSynced
      return
    }
    isAddingChannel = true
    do {
      let channels = try await services.dataStore.fetchChannels(radioID: device.radioID)
      if WeatherChannel.existingSlot(in: channels) == nil {
        if let slot = WeatherChannel.freeSlot(in: channels, maxChannels: device.maxChannels) {
          if try await services.channelService.fetchChannel(index: slot) != nil {
            errorMessage = L10n.Weather.Weather.Channel.slotInUse(Int(slot))
          } else {
            try await services.channelService.setChannel(
              radioID: device.radioID, index: slot, name: WeatherChannel.name, passphrase: WeatherChannel.name)
          }
        } else {
          errorMessage = L10n.Weather.Weather.Channel.full
        }
      }
    } catch {
      errorMessage = error.userFacingMessage
    }
    isAddingChannel = false
    cachedChannels = nil
    scheduleRebuild()
  }

  // MARK: - Clear

  /// Forgets everything held for a bot, named when the confirmation was presented.
  func clearReceivedWeather(botID: UInt16) async {
    if let service = appState?.services?.weatherService {
      await service.clearState(for: botID)
    } else {
      do {
        // The one shared store, in one atomic step: the service writes the same file.
        try await FileWeatherStateStore.default().modify { states in
          _ = states.removeValue(forKey: botID)
        }
      } catch {
        Self.logger.error("Clearing weather failed: \(error.localizedDescription)")
      }
      cachedOfflineStates = nil
      // A radio that connected while the file was being written has loaded the old file.
      if let service = appState?.services?.weatherService {
        await service.clearState(for: botID)
      }
    }
    outcomes.removeAll()
    answerNotes.removeAll()
    scheduleRebuild()
  }
}
