import MC1Services
import MeshWX
import SwiftUI
import UIKit.UIGestureRecognizerSubclass

/// The radar page's details under the header, in a scroll view of their own.
struct WeatherRadarPanel: View {
  let screen: WeatherPageScreen
  /// How large all of it is.
  let onSize: (CGSize) -> Void
  /// Room under the last row.
  let bottom: CGFloat

  var body: some View {
    ScrollView { WeatherRadarDetails(screen: screen, onSize: onSize) }
      .contentMargins(.bottom, bottom, for: .scrollContent)
      .scrollBounceBehavior(.basedOnSize)
  }
}

/// What the radar page has to pull up (docs/MESHWX_UI.md §18.3): a warning over the place, the last hour and the ask for
/// it, what the pictures say about the ground on screen, the key to the colors, and where pictures come from. Which
/// ground that is, when the picture in the middle was taken, Play and the Get button are in the header, which stays in
/// view.
struct WeatherRadarDetails: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let screen: WeatherPageScreen
  /// How large all of it is. The panel opens as far as this, so nothing blank is under it.
  let onSize: (CGSize) -> Void

  enum Row: Hashable {
    case warning, strip, lastHour, reading, key, notes
  }

  /// What there is to show, in its order: at least the key and the notes.
  ///
  /// - Parameter isRunning: a run is under way.
  static func rows(_ page: WeatherRadarPage, hasWarning: Bool, isRunning: Bool = false) -> [Row] {
    var rows: [Row] = hasWarning ? [.warning] : []
    if page.offersPlay || isRunning { rows.append(.strip) }
    if page.hourTile != nil { rows.append(.lastHour) }
    if page.reading != nil || page.hasSomeOld { rows.append(.reading) }
    return rows + [.key, .notes]
  }

  var body: some View {
    let run = screen.model.radarPlayer.run
    VStack(alignment: .leading, spacing: 0) {
      if let page = screen.radarPage {
        let warning = screen.radarWarning
        ForEach(Self.rows(page, hasWarning: warning != nil, isRunning: run != nil), id: \.self) { row in
          switch row {
          case .warning:
            if let warning { warningRow(warning) }
          case .strip:
            if let run = run ?? page.run { WeatherRadarStripView(screen: screen, run: run) }
          case .lastHour:
            if let tile = page.hourTile { lastHour(tile, page.hour) }
          case .reading:
            reading(page, isRunning: run != nil)
          case .key:
            WeatherRadarColorKey(showsGround: true)
          case .notes:
            notes(page.picture)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
      }
    }
    .frame(maxWidth: .infinity)
    // As high as it is also while the panel shows none of it.
    .fixedSize(horizontal: false, vertical: true)
    .onGeometryChange(for: CGSize.self) { $0.size } action: { onSize($0) }
  }

  /// "Get the last hour of pictures", with the ground it is for: the button goes by the picture in the middle.
  private func lastHour(_ tile: MeshWXRadarTile, _ hour: WeatherRadarLoop) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      WeatherRadarAskRow(
        screen: screen, title: L10n.Weather.Weather.Radar.Loop.ask, request: hour.ask(square: tile),
        loopSquare: tile, packets: screen.radarLoopCost(tile, hour)
      )
      Text(L10n.Weather.Weather.Radar.Loop.scope)
        .font(.footnote)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private func notes(_ picture: WeatherRadarPicture?) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      // The line under the Get button can say it while the details are shown.
      if screen.radarAskLineText?.text != L10n.Weather.Weather.Radar.Ask.footnote {
        Text(L10n.Weather.Weather.Radar.Ask.footnote)
      }
      if let origin = picture.flatMap(WeatherCopy.radarOrigin) { Text(origin) }
    }
    .font(.footnote)
    .foregroundStyle(.secondary)
    .fixedSize(horizontal: false, vertical: true)
  }

  /// "Tornado Warning covers Austin". It opens the warning in the same panel, with the alerts on.
  private func warningRow(_ item: WeatherAlertItem) -> some View {
    let tables = MeshWXTables.shared
    return Button {
      withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { screen.model.openMap(.alert(item.identity)) }
    } label: {
      HStack(spacing: 12) {
        Image(systemName: WeatherFormatting.symbol(for: item.warning.event, tables: tables))
          .foregroundStyle(WeatherFormatting.color(for: WeatherFormatting.tint(for: item.warning.event, tables: tables)))
          .accessibilityHidden(true)
        Text(L10n.Weather.Weather.Map.covers(
          WeatherFormatting.eventName(item.warning.event, tables: tables),
          screen.town ?? L10n.Weather.Weather.Place.thisLocation
        ))
        .fixedSize(horizontal: false, vertical: true)
        Spacer(minLength: 0)
        Image(systemName: "chevron.right")
          .font(.footnote.weight(.semibold))
          .foregroundStyle(.tertiary)
          .accessibilityHidden(true)
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityIdentifier("weather.radar.warning")
  }

  /// What the newest pictures say. A run shows older ones: it is not said then, and keeps its room so that nothing
  /// under it moves.
  private func reading(_ page: WeatherRadarPage, isRunning: Bool) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      if let reading = WeatherCopy.radarReading(page, isFull: true) { Text(reading) }
      if page.hasSomeOld {
        Text(L10n.Weather.Weather.Radar.someOld)
          .font(.footnote)
          .foregroundStyle(Color.weatherCaution)
      }
    }
    .fixedSize(horizontal: false, vertical: true)
    .opacity(isRunning ? 0 : 1)
    .accessibilityHidden(isRunning)
  }
}

/// The line under the title in the panel's header: when the picture in the middle was taken, or what the gray there
/// means. A view of its own, so that a step of the loop redraws it and not the panel. While the place's page is being
/// built it says nothing and keeps its room.
struct WeatherRadarHeaderLine: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let screen: WeatherPageScreen

  var body: some View {
    let player = screen.model.radarPlayer
    let line = WeatherCopy.radarHeader(
      page: screen.radarPage, run: player.run, mark: player.mark, now: screen.now, calendar: .autoupdatingCurrent,
      locale: .autoupdatingCurrent
    )
    Text(line.text)
      .font(.subheadline)
      .monospacedDigit()
      .foregroundStyle(line.isCaution ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
      // On one line, so the header has the height it was given.
      .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
      .minimumScaleFactor(0.8)
      // Also for words that had to shrink, or the button under them would move.
      .frame(minHeight: WeatherRadarPanelHeights.line(.subheadline, at: dynamicTypeSize))
  }
}

/// What VoiceOver reads for the panel's title and the line under it, with what the pictures say, and the ways to
/// move the map: half of what is on screen in four directions, twice as close and twice as far out. They are there
/// while the radar page is open, and send nothing.
struct WeatherRadarMoveActions: ViewModifier {
  let screen: WeatherPageScreen

  /// How long what came of a move is waited for before the page is read as it is.
  private static let patience: Duration = .seconds(1)

  func body(content: Content) -> some View {
    let isOpen = screen.model.mapFocus == .radar
    let page = isOpen ? screen.radarPage : nil
    // The conditions are in here and not round the title, so VoiceOver keeps its place on it.
    content
      .accessibilityLabel(isOpen ? screen.radarSpoken() : "", isEnabled: isOpen)
      .accessibilityActions {
        if let ground = page?.ground {
          ForEach(WeatherRadarGround.Direction.allCases.filter { ground.moved($0) != nil }, id: \.self) { direction in
            Button(WeatherCopy.radarMove(direction)) { act { $0.moveRadar(direction) } }
          }
          if ground.zoomed(by: 2) != nil {
            Button(L10n.Weather.Weather.Radar.closer) { act { $0.zoomRadar(by: 2) } }
          }
          if ground.zoomed(by: 0.5) != nil {
            Button(L10n.Weather.Weather.Radar.further) { act { $0.zoomRadar(by: 0.5) } }
          }
        }
      }
  }

  /// VoiceOver does not read a changed element again, so what came of it is said, once the words are about the new
  /// ground.
  private func act(_ action: (WeatherToolModel) -> Bool) {
    let model = screen.model
    let before = model.radarWordings
    guard action(model) else { return }
    Task {
      let clock = ContinuousClock()
      let end = clock.now + Self.patience
      while model.radarWordings == before, clock.now < end { try? await Task.sleep(for: .milliseconds(30)) }
      guard model.mapFocus == .radar else { return }
      AccessibilityNotification.Announcement(screen.radarSpoken(namesButton: true)).post()
    }
  }
}

/// The finger on a button that asks for radar. A drag that begins there moves the panel, scrolls or does nothing,
/// and must not ask when it ends on the button.
struct WeatherPanelTouch: Equatable {
  /// The finger has moved on since it came down.
  private(set) var isDrag = false

  mutating func began() { isDrag = false }
  mutating func moved() { if !isDrag { isDrag = true } }
  mutating func ended() { isDrag = false }
}

/// Watches the finger on a button that asks for radar, and tells `WeatherPanelTouch` when it is a drag. In a scroll
/// view with nothing to scroll, and in the panel at the side, nothing else takes the touch from the button.
///
/// A UIKit recognizer that never recognizes anything: a SwiftUI drag here would keep the touch, and the panel would
/// stop scrolling.
struct WeatherRadarTouchWatch: UIGestureRecognizerRepresentable {
  /// Points the finger may stray in a tap, as in a scroll view.
  static let slop: CGFloat = 10

  @Binding var touch: WeatherPanelTouch

  func makeUIGestureRecognizer(context _: Context) -> Recognizer {
    let recognizer = Recognizer(target: nil, action: nil)
    recognizer.cancelsTouchesInView = false
    recognizer.delaysTouchesEnded = false
    recognizer.delegate = recognizer
    update(recognizer)
    return recognizer
  }

  func updateUIGestureRecognizer(_ recognizer: Recognizer, context _: Context) { update(recognizer) }

  private func update(_ recognizer: Recognizer) {
    recognizer.onBegan = { touch.began() }
    recognizer.onMoved = { touch.moved() }
    // After the button has had its say.
    recognizer.onEnded = { DispatchQueue.main.async { touch.ended() } }
  }

  final class Recognizer: UIGestureRecognizer, UIGestureRecognizerDelegate {
    var onBegan: () -> Void = {}
    var onMoved: () -> Void = {}
    var onEnded: () -> Void = {}
    /// Where the finger came down, in the window. Nil with none on the button.
    private var start: CGPoint?

    override func touchesBegan(_ touches: Set<UITouch>, with _: UIEvent) {
      guard start == nil else { return }
      start = touches.first?.location(in: nil)
      onBegan()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with _: UIEvent) {
      guard let start, let now = touches.first?.location(in: nil),
            hypot(now.x - start.x, now.y - start.y) > WeatherRadarTouchWatch.slop else { return }
      onMoved()
    }

    override func touchesEnded(_: Set<UITouch>, with _: UIEvent) { state = .failed }
    override func touchesCancelled(_: Set<UITouch>, with _: UIEvent) { state = .failed }

    /// Also when another recognizer has taken the touch.
    override func reset() {
      super.reset()
      guard start != nil else { return }
      start = nil
      onEnded()
    }

    func gestureRecognizer(_: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith _: UIGestureRecognizer) -> Bool { true }
  }
}

/// The radar page's large button in the panel's header, and under it the only line that says what became of an
/// ask, with Show when that ask was for ground the map has left (docs/MESHWX_UI.md §18.2).
///
/// The button goes by `WeatherRadarAim`: what a tap would bring, for one packet, or why there is nothing to get. While
/// the place's page is being built nothing is there but the room for it.
struct WeatherRadarGetControl: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let screen: WeatherPageScreen
  @Binding var touch: WeatherPanelTouch
  let onShow: () -> Void

  var body: some View {
    let isLarge = dynamicTypeSize.isAccessibilitySize
    let page = screen.radarPage
    let aim = page?.aim
    let line = screen.radarAskLine
    let words = screen.radarAskLineText ?? ("", false)
    let title = WeatherCopy.radarGetTitle(aim?.button ?? .here)
    let canGet = screen.canGetRadar
    VStack(alignment: .leading, spacing: 4) {
      Button {
        guard !touch.isDrag else { return }
        Task { await screen.model.askRadar(on: screen) }
      } label: {
        WeatherValueRow(spacing: 8) {
          HStack(spacing: 8) {
            if line?.isBusy == true { ProgressView() }
            Text(title)
              .font(.body.weight(.semibold))
              .lineLimit(isLarge ? nil : 1)
              // The longest titles make room for the spinner on a narrow phone.
              .minimumScaleFactor(0.7)
          }
        } trailing: {
          // A button without a cost never sends.
          if aim?.tile != nil {
            Text(WeatherAreaMapCopy.packets(1))
              .font(.footnote)
              .opacity(0.8)
              .fixedSize()
          }
        }
      }
      .buttonStyle(WeatherRadarGetStyle(isFilled: aim?.isFilled == true && canGet, canAsk: canGet))
      .gesture(WeatherRadarTouchWatch(touch: $touch))
      .disabled(!canGet)
      .accessibilityLabel(aim.map(WeatherCopy.radarGetSpoken) ?? title)
      .accessibilityInputLabels([title])
      .accessibilityValue(words.text)
      .accessibilityIdentifier("weather.radar.ask")

      // At the accessibility sizes the button comes first, and the line about the picture after it.
      if isLarge {
        WeatherRadarHeaderLine(screen: screen)
          .fixedSize(horizontal: false, vertical: true)
          // The title is read with it.
          .accessibilityHidden(true)
      }

      ZStack(alignment: .topLeading) {
        // The rows that "Tap to ask" takes are kept, so the button stays where it is when it is tapped. Only what
        // became of an ask, and a reason why nothing can be asked, may take another, and keeps it over any ground: a
        // pan away from the ground of an ask and back moves nothing. Words that a move of the map brings keep to the
        // rows of "Tap to ask".
        if !isLarge {
          WeatherRadarTapLine(source: screen.sourceName)
            .hidden()
            .overlay(alignment: .topLeading) {
              if let line, !line.mayGrow { said(words, on: line) }
            }
          ForEach(Array(screen.radarLineRoom.enumerated()), id: \.offset) { _, text in
            WeatherRadarRoomLine(text: text).hidden()
          }
        }
        if let line, isLarge || line.mayGrow { said(words, on: line) }
      }
    }
    // The panel would otherwise press it into half of its height when folded.
    .fixedSize(horizontal: false, vertical: true)
    .opacity(page == nil ? 0 : 1)
    .accessibilityHidden(page == nil)
  }

  private func said(_ words: (text: String, isCaution: Bool), on line: WeatherRadarAskLine) -> some View {
    HStack(alignment: .top, spacing: 8) {
      Text(words.text)
        .font(.footnote)
        .foregroundStyle(words.isCaution ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 3)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: line.offersShow ? nil : .infinity, alignment: .leading)
        .accessibilityHidden(true)
        .accessibilityIdentifier("weather.radar.ask.line")
      if line.offersShow { show(line) }
    }
  }

  private func show(_ line: WeatherRadarAskLine) -> some View {
    let name: String? = switch line {
    case let .elsewhereArrived(name), let .elsewhereMissing(name): name
    default: nil
    }
    return Button(action: onShow) {
      Text(L10n.Weather.Weather.AskBar.show)
        .font(.footnote.weight(.semibold))
        .fixedSize()
        // Easier to hit than it looks.
        .padding(12)
        .contentShape(.rect)
        .padding(-12)
    }
    .buttonStyle(.borderless)
    .accessibilityLabel(name.map { L10n.Weather.Weather.Map.show($0) } ?? L10n.Weather.Weather.AskBar.show)
    .accessibilityIdentifier("weather.radar.ask.show")
  }
}

extension WeatherRadarAskLine {
  /// Its words are said in full, on more rows than "Tap to ask" takes if need be.
  var mayGrow: Bool {
    switch self {
    case .own, .blocked, .quiet, .newest, .behind: true
    case .lastHour, .elsewherePending, .waiting, .tooSoon, .elsewhereArrived, .elsewhereMissing, .wider, .lastHourShown,
         .gray, .someOld, .idle: false
    }
  }
}

/// "Tap to ask WX-AUS…", the line whose room is kept under the Get button. Nobody sees this copy.
private struct WeatherRadarTapLine: View {
  let source: String

  var body: some View {
    WeatherRadarRoomLine(text: L10n.Weather.Weather.Radar.Get.tap(source))
  }
}

/// A copy of the line under the Get button that nobody sees, for its room.
private struct WeatherRadarRoomLine: View {
  let text: String

  var body: some View {
    Text(text)
      .font(.footnote)
      // Both as the line itself has them, or the two are not laid out equally high.
      .lineLimit(3)
      .minimumScaleFactor(0.8)
      .frame(maxWidth: .infinity, alignment: .leading)
      .accessibilityHidden(true)
  }
}

/// How many rows "Tap to ask WX-AUS…" takes at this width and text size, measured with a copy nobody
/// sees. The Get button keeps their room, and the camera counts on it, also before the radar page is open.
struct WeatherRadarRowMeter: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let source: String
  /// Of the line, inside the panel's margins.
  let width: CGFloat
  let onRows: (Int) -> Void

  var body: some View {
    let row = WeatherRadarPanelHeights.line(.footnote, at: dynamicTypeSize)
    WeatherRadarTapLine(source: source)
      .fixedSize(horizontal: false, vertical: true)
      .frame(width: max(width, 0))
      .onGeometryChange(for: Int.self) { max(Int(($0.size.height / row).rounded()), 1) } action: { onRows($0) }
      .hidden()
      .allowsHitTesting(false)
  }
}

/// The Get button's look: filled while a tap is likely to bring something. One style for both looks, so that
/// VoiceOver keeps its place on the button when they change.
private struct WeatherRadarGetStyle: ButtonStyle {
  let isFilled: Bool
  let canAsk: Bool

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .foregroundStyle(
        isFilled ? AnyShapeStyle(.white) : canAsk ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary)
      )
      .padding(.horizontal, 16)
      .padding(.vertical, 8)
      .frame(maxWidth: .infinity, minHeight: 44)
      .background(
        isFilled ? AnyShapeStyle(.tint) : canAsk ? AnyShapeStyle(.tint.opacity(0.15)) : AnyShapeStyle(.quaternary),
        in: .rect(cornerRadius: 14)
      )
      .contentShape(.rect(cornerRadius: 14))
      .opacity(configuration.isPressed ? 0.7 : 1)
  }
}

/// Play or Pause in the panel's header, at every height, while enough of the ground on screen has a last hour to play.
struct WeatherRadarPlayButton: View {
  let screen: WeatherPageScreen

  static func isOffered(on page: WeatherRadarPage?, isRunning: Bool) -> Bool { page?.offersPlay == true || isRunning }

  var body: some View {
    let player = screen.model.radarPlayer
    if Self.isOffered(on: screen.radarPage, isRunning: player.run != nil) {
      Button {
        screen.model.tapRadarPlay()
      } label: {
        WeatherPanelButtonLabel(symbol: player.isPlaying ? "pause.fill" : "play.fill")
      }
      .buttonStyle(.plain)
      .accessibilityLabel(
        player.isPlaying ? L10n.Weather.Weather.Radar.Loop.pause : L10n.Weather.Weather.Radar.Loop.play)
      .accessibilityIdentifier("weather.radar.loop.play")
      .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
  }
}

/// The way to the details in Play's place, while there is nothing to play and the last hour can be asked for: the ask
/// is in there. It opens and folds them, and sends nothing.
struct WeatherRadarLastHourButton: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let screen: WeatherPageScreen

  static func isOffered(on page: WeatherRadarPage?, isRunning: Bool = false) -> Bool {
    page?.hourTile != nil && !WeatherRadarPlayButton.isOffered(on: page, isRunning: isRunning)
  }

  var body: some View {
    let model = screen.model
    if Self.isOffered(on: screen.radarPage, isRunning: model.radarPlayer.run != nil) {
      Button {
        withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { model.toggleRadarDetails() }
      } label: {
        WeatherPanelButtonLabel(symbol: "clock.arrow.circlepath", isOn: model.isRadarOpen)
      }
      .buttonStyle(.plain)
      .accessibilityLabel(L10n.Weather.Weather.Radar.Loop.Request.title)
      .accessibilityAddTraits(model.isRadarOpen ? .isSelected : [])
      .accessibilityIdentifier("weather.radar.lastHour")
      .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
  }
}

/// One radar ask in a list, one picture on Now and the last hour on the Map: the button, and what it costs at
/// the right of its line while it can be asked. On Now what became of it is under it.
///
/// It knows by itself when the last hour is still arriving: the button that asked for it stays busy, and
/// every other one waits, or the newest picture would be sent twice.
struct WeatherRadarAskRow: View {
  let screen: WeatherPageScreen
  let title: String
  let request: WeatherRequest
  /// The square, when the ask is for its last hour and not for one picture.
  var loopSquare: MeshWXRadarTile?
  /// The square of an ask on Now, for the Map to remember it by.
  var square: MeshWXRadarTile?
  /// The place of that ask, for Show on the Map to go to.
  var place: MeshWXCoordinate?
  /// How many packets it is likely to bring.
  var packets = 1
  /// The first ask on a screen says it when the weather radio has not been heard for a while.
  var showsFootnotes = false

  @State private var touch = WeatherPanelTouch()

  var body: some View {
    let ask = Self.ask(request, loopSquare: loopSquare, arriving: screen.arrivingRadarLoop)
    // The Map's last hour goes by what the Get button goes by, and says nothing of its own: the line under
    // that button does.
    let isLoop = loopSquare != nil
    let canAsk = !isLoop || screen.radarAskLine?.canAsk == true
    WeatherValueRow(alignment: .firstTextBaseline) {
      WeatherAskButton(
        screen: screen, title: title, request: ask.request, showsFootnotes: showsFootnotes, showsPublicNote: false,
        // The first ask on the page says why nothing can be asked.
        showsBlockReason: !isLoop, showsStatus: !isLoop, hold: ask.hold ?? (canAsk ? nil : .waiting),
        onSend: onSend
      )
      .modifier(WeatherRadarTouchWatched(isOn: isLoop, touch: $touch))
    } trailing: {
      if ask.hold == nil, canAsk, screen.model.status(for: ask.request).isAskable {
        Text(isLoop ? WeatherCopy.radarLoopCost(packets) : WeatherAreaMapCopy.packets(packets))
          .font(.footnote)
          .foregroundStyle(.secondary)
          .fixedSize()
      }
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(isLoop ? "weather.radar.loop.ask" : "weather.radar.ask")
  }

  private var onSend: (() async -> Void)? {
    if let square {
      return { [model = screen.model, request, place, name = screen.town] in
        await model.askRadarOnNow(request, square: square, name: name, home: place)
      }
    }
    guard let loopSquare else { return nil }
    return { [screen, packets, isDrag = touch.isDrag] in
      guard !isDrag else { return }
      await screen.model.askRadarLoop(on: screen, shown: loopSquare, cost: packets)
    }
  }

  /// What the row stands for while a last hour is arriving: the ask that brought it is the one remembered,
  /// since the first picture to arrive changes what the next ask would list.
  static func ask(
    _ request: WeatherRequest, loopSquare: MeshWXRadarTile?, arriving: WeatherRadarLoopAsk?
  ) -> (request: WeatherRequest, hold: WeatherAskHold?) {
    guard let arriving else { return (request, nil) }
    return arriving.square == loopSquare ? (arriving.request, .busy) : (request, .waiting)
  }
}

/// `WeatherRadarTouchWatch` on the Map's ask for the last hour. Now's ask is in a list and goes without.
private struct WeatherRadarTouchWatched: ViewModifier {
  /// The same for as long as the button is there.
  let isOn: Bool
  @Binding var touch: WeatherPanelTouch

  func body(content: Content) -> some View {
    if isOn { content.gesture(WeatherRadarTouchWatch(touch: $touch)) } else { content }
  }
}

/// What the colors mean, on one small line, or one under another when it does not fit.
struct WeatherRadarColorKey: View {
  @Environment(\.appState) private var appState
  @Environment(\.mapColorSchemePreference) private var mapColorSchemePreference
  @Environment(\.colorScheme) private var colorScheme
  @AppStorage(AppStorageKey.mapStyleSelection.rawValue)
  private var mapStyleSelection: MapStyleSelection = .standard

  /// With the gray of ground without a picture and the clear of dry ground, for the Map's radar page.
  var showsGround = false

  private static let levels: [MeshWXRadarLevel] = [.light, .moderate, .heavy]

  /// The entries in their order, as VoiceOver reads them.
  static func names(showsGround: Bool) -> [String] {
    levels.map(WeatherCopy.radarLevel)
      + (showsGround ? [L10n.Weather.Weather.Radar.Key.none, L10n.Weather.Weather.Radar.Key.dry] : [])
  }

  var body: some View {
    ViewThatFits(in: .horizontal) {
      HStack(spacing: 14) { swatches }
      if showsGround {
        VStack(alignment: .leading, spacing: 6) {
          HStack(spacing: 14) { levels }
          HStack(spacing: 14) { ground }
        }
      }
      VStack(alignment: .leading, spacing: 6) { swatches }
    }
    .font(.footnote)
    .foregroundStyle(.secondary)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(L10n.Weather.Weather.AreaMap.legend)
    .accessibilityValue(Self.names(showsGround: showsGround).joined(separator: ", "))
  }

  @ViewBuilder
  private var swatches: some View {
    levels
    if showsGround { ground }
  }

  private var levels: some View {
    ForEach(Self.levels, id: \.self) { level in
      swatch(WeatherCopy.radarLevel(level)) {
        $0.fill(WeatherRadarPalette.color(for: level).opacity(WeatherRadarPalette.fillOpacity))
      }
    }
  }

  @ViewBuilder
  private var ground: some View {
    // The very gray that is on the map.
    swatch(L10n.Weather.Weather.Radar.Key.none) {
      $0.fill(Color(uiColor: WeatherRadarPalette.color(of: .veil, isFaint: false, on: basemap)))
    }
    swatch(L10n.Weather.Weather.Radar.Key.dry) { $0.strokeBorder(.tertiary, lineWidth: 1) }
  }

  private var basemap: WeatherRadarPalette.Basemap {
    WeatherRadarPalette.Basemap(
      style: mapStyleSelection,
      isDarkMode: resolvedMapIsDark(preference: mapColorSchemePreference, colorScheme: colorScheme),
      isOffline: !appState.offlineMapService.isNetworkAvailable)
  }

  private func swatch(_ name: String, @ViewBuilder _ draw: (RoundedRectangle) -> some View) -> some View {
    HStack(spacing: 6) {
      draw(RoundedRectangle(cornerRadius: 3))
        .frame(width: 22, height: 14)
      Text(name)
        .lineLimit(1)
        .fixedSize()
    }
  }
}
