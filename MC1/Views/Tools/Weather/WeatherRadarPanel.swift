import MC1Services
import MeshWX
import SwiftUI
import UIKit.UIGestureRecognizerSubclass

/// The radar page's details under the header, in a scroll view of their own.
struct WeatherRadarPanel: View {
  let screen: WeatherPageScreen
  /// How high all of it is, 0 with nothing in it.
  let onHeight: (CGFloat) -> Void
  /// Room under the last row.
  let bottom: CGFloat

  var body: some View {
    ScrollView { WeatherRadarDetails(screen: screen, onHeight: onHeight) }
      .contentMargins(.bottom, bottom, for: .scrollContent)
      .scrollBounceBehavior(.basedOnSize)
  }
}

/// What the radar page has to pull up (docs/MESHWX_UI.md §18.3): a warning over the place, the last hour, what the
/// picture says about the square with the key to its colors, the ask for the last hour, and where pictures come
/// from. All of it is about the square in the frame over the map. Which ground that is, when the picture was taken,
/// Play and the Get button are in the header, which stays in view.
struct WeatherRadarDetails: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let screen: WeatherPageScreen
  /// How high all of it is, 0 with nothing in it. The panel opens as far as this, so nothing blank is under it.
  let onHeight: (CGFloat) -> Void

  enum Row: Hashable {
    case warning, strip, reading, lastHour, notes
  }

  /// What there is to show, in its order. Nothing without a picture or a warning.
  static func rows(_ page: WeatherRadarPage, hasWarning: Bool) -> [Row] {
    var rows: [Row] = hasWarning ? [.warning] : []
    guard page.picture != nil else { return rows }
    if WeatherRadarStrip(loop: page.loop) != nil { rows.append(.strip) }
    // Of a dry square the words in the frame say all there is.
    if page.reading != nil || page.isWetInside || hasGray(page) { rows.append(.reading) }
    if page.offersLastHour { rows.append(.lastHour) }
    return rows + [.notes]
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      if let page = screen.radarPage {
        let warning = screen.radarWarning
        ForEach(Self.rows(page, hasWarning: warning != nil), id: \.self) { row in
          switch row {
          case .warning:
            if let warning { warningRow(warning) }
          case .strip:
            if let strip = WeatherRadarStrip(loop: page.loop) {
              WeatherRadarStripView(screen: screen, page: page, strip: strip)
            }
          case .reading:
            reading(page)
          case .lastHour:
            WeatherRadarAskRow(
              screen: screen, title: L10n.Weather.Weather.Radar.Loop.ask, request: page.loop.ask(square: page.square),
              loopSquare: page.square, cost: WeatherCopy.radarLoopCost(screen.radarLoopCost(page))
            )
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
    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { onHeight($0) }
  }

  private func notes(_ picture: WeatherRadarPicture?) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(L10n.Weather.Weather.Radar.Ask.footnote)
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

  /// A borrowed picture brings no gray cells.
  private static func hasGray(_ page: WeatherRadarPage) -> Bool {
    page.reach == .own && page.picture?.isPartial == true
  }

  private func reading(_ page: WeatherRadarPage) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      // That only part was covered has its own line below.
      if page.reading != .partlyCovered, let reading = WeatherCopy.radarReading(page, isFull: true) {
        Text(reading.text)
      }
      if page.isWetInside { WeatherRadarColorKey() }
      if Self.hasGray(page) {
        Text(L10n.Weather.Weather.Radar.partial)
          .font(.footnote)
          .foregroundStyle(Color.weatherCaution)
      }
    }
    .fixedSize(horizontal: false, vertical: true)
  }
}

/// The line under the title in the panel's header: which picture is on the map, or what to do without one. A view of
/// its own, so that a step of the loop redraws it and not the panel. Nothing while the place's page is being built.
struct WeatherRadarHeaderLine: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let screen: WeatherPageScreen

  var body: some View {
    let page = screen.radarPage
    let player = screen.model.radarPlayer
    let line = WeatherCopy.radarHeader(
      page: page, shown: player.position(in: page?.loop ?? .empty), isPlaying: player.isPlaying, now: screen.now,
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )
    if page != nil {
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
}

/// What VoiceOver reads for the panel's title and the line under it, with what the picture says, and the ways to
/// move the square: four moves of half its size, the next size out and the next size in. They are there while
/// the radar page is open. Each frames the new square and sends nothing.
struct WeatherRadarMoveActions: ViewModifier {
  let screen: WeatherPageScreen

  func body(content: Content) -> some View {
    let isOpen = screen.model.mapFocus == .radar
    let page = isOpen ? screen.radarPage : nil
    // The conditions are in here and not round the title, so VoiceOver keeps its place on it.
    content
      .accessibilityLabel(isOpen ? spoken(page) : "", isEnabled: isOpen)
      .accessibilityActions {
        if let page {
          ForEach(page.moves, id: \.self) { direction in
            Button(WeatherCopy.radarMove(direction)) { act { $0.moveRadar(direction) } }
          }
          if page.canSeeFurther {
            Button(L10n.Weather.Weather.Radar.further) { act { $0.resizeRadar(by: 1) } }
          }
          if page.canSeeCloser {
            Button(L10n.Weather.Weather.Radar.closer) { act { $0.resizeRadar(by: -1) } }
          }
        }
      }
  }

  private func spoken(_ page: WeatherRadarPage?) -> String {
    let player = screen.model.radarPlayer
    return WeatherCopy.radarSpoken(
      page: page, shown: player.position(in: page?.loop ?? .empty), isPlaying: player.isPlaying, now: screen.now,
      calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }

  /// VoiceOver does not read a changed element again, so what came of it is said.
  private func act(_ action: (WeatherToolModel) -> Bool) {
    guard action(screen.model) else { return }
    AccessibilityNotification.Announcement(WeatherCopy.radarSpoken(
      page: screen.radarPage, namesButton: true, now: screen.now, calendar: .autoupdatingCurrent,
      locale: .autoupdatingCurrent
    )).post()
  }
}

/// The header's words fade while the person moves the map: they are about ground that is being left. A
/// modifier of its own, so that a drag redraws only what it is on.
struct WeatherRadarDimmed: ViewModifier {
  let motion: WeatherRadarMotion
  /// The Get button stays faded until the map is still, as long as a tap on it does nothing.
  var untilStill = false

  func body(content: Content) -> some View {
    content.opacity((untilStill ? motion.isMoving : motion.phase == .moving) ? 0.4 : 1)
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
/// The button is always for one picture of the square on the map. Nothing for a page without a square.
struct WeatherRadarGetControl: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let screen: WeatherPageScreen
  @Binding var touch: WeatherPanelTouch
  let onShow: () -> Void

  var body: some View {
    let isLarge = dynamicTypeSize.isAccessibilitySize
    if let page = screen.radarPage, let line = screen.radarAskLine, let words = screen.radarAskLineText {
      let title = WeatherCopy.radarGetTitle(page.button)
      let cost = WeatherAreaMapCopy.packets(1)
      VStack(alignment: .leading, spacing: 4) {
        Button {
          guard !touch.isDrag else { return }
          Task { await screen.model.askRadar(on: screen) }
        } label: {
          WeatherValueRow(spacing: 8) {
            HStack(spacing: 8) {
              if line.isBusy { ProgressView() }
              Text(title)
                .font(.body.weight(.semibold))
                .lineLimit(isLarge ? nil : 1)
                .minimumScaleFactor(0.8)
            }
          } trailing: {
            Text(cost)
              .font(.footnote)
              .opacity(0.8)
              .fixedSize()
          }
        }
        // While the map moves it keeps its look and fades with the rest of the header.
        .buttonStyle(WeatherRadarGetStyle(
          isFilled: screen.isRadarGetProminent && line.canAsk, canAsk: line.canAsk
        ))
        .gesture(WeatherRadarTouchWatch(touch: $touch))
        .disabled(!screen.canAskRadar)
        .modifier(WeatherRadarDimmed(motion: screen.model.radarMotion, untilStill: true))
        .accessibilityLabel("\(title), \(cost)")
        .accessibilityInputLabels([title])
        .accessibilityValue(words.text)
        .accessibilityIdentifier("weather.radar.ask")

        // At the accessibility sizes the button comes first, and the line about the picture after it.
        if isLarge {
          WeatherRadarHeaderLine(screen: screen)
            .fixedSize(horizontal: false, vertical: true)
            .modifier(WeatherRadarDimmed(motion: screen.model.radarMotion))
            // The title is read with it.
            .accessibilityHidden(true)
        }

        ZStack(alignment: .topLeading) {
          // The rows that "Tap to ask" takes are kept, so the button stays where it is when it is tapped. Only a
          // longer refusal takes another.
          if !isLarge { WeatherRadarTapLine(source: screen.sourceName).hidden() }
          said(words, on: line)
        }
        .modifier(WeatherRadarDimmed(motion: screen.model.radarMotion))
      }
      // The panel would otherwise press it into half of its height when folded.
      .fixedSize(horizontal: false, vertical: true)
    }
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

/// "Tap to ask WX-AUS…", the line whose room is kept under the Get button. Nobody sees this copy.
private struct WeatherRadarTapLine: View {
  let source: String

  var body: some View {
    Text(L10n.Weather.Weather.Radar.Get.tap(source))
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

/// Play or Pause in the panel's header, at every height, while there are two pictures to play.
struct WeatherRadarPlayButton: View {
  let screen: WeatherPageScreen

  var body: some View {
    let isPlaying = screen.model.radarPlayer.isPlaying
    if screen.radarPage?.loop.canPlay == true {
      Button {
        screen.model.tapRadarPlay(on: screen)
      } label: {
        WeatherPanelButtonLabel(symbol: isPlaying ? "pause.fill" : "play.fill")
      }
      .buttonStyle(.plain)
      .accessibilityLabel(isPlaying ? L10n.Weather.Weather.Radar.Loop.pause : L10n.Weather.Weather.Radar.Loop.play)
      .accessibilityIdentifier("weather.radar.loop.play")
      .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
  }
}

/// The way to the details in Play's place, while the square's own picture is the only one of the hour that is held:
/// the ask for the others is in there. It opens and folds them, and sends nothing.
struct WeatherRadarLastHourButton: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let screen: WeatherPageScreen

  static func isOffered(on page: WeatherRadarPage?) -> Bool {
    guard let page else { return false }
    return page.offersLastHour && !page.loop.canPlay
  }

  var body: some View {
    let model = screen.model
    if Self.isOffered(on: screen.radarPage) {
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
  var cost = WeatherAreaMapCopy.packets(1)
  /// The first ask on a screen says it when the weather radio has not been heard for a while.
  var showsFootnotes = false

  @State private var touch = WeatherPanelTouch()

  var body: some View {
    let ask = Self.ask(request, loopSquare: loopSquare, arriving: screen.arrivingRadarLoop)
    // The Map's last hour goes by what the Get button goes by, and says nothing of its own: the line under
    // that button does.
    let isLoop = loopSquare != nil
    let canAsk = !isLoop || screen.radarAskLine?.canAsk == true
    let isOn = !isLoop || screen.canAskRadar
    WeatherValueRow(alignment: .firstTextBaseline) {
      WeatherAskButton(
        screen: screen, title: title, request: ask.request, showsFootnotes: showsFootnotes, showsPublicNote: false,
        // The first ask on the page says why nothing can be asked.
        showsBlockReason: !isLoop, showsStatus: !isLoop, hold: ask.hold ?? (isOn ? nil : .waiting),
        onSend: onSend
      )
      .modifier(WeatherRadarTouchWatched(isOn: isLoop, touch: $touch))
    } trailing: {
      if ask.hold == nil, canAsk, screen.model.status(for: ask.request).isAskable {
        Text(cost)
          .font(.footnote)
          .foregroundStyle(.secondary)
          .fixedSize()
      }
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(isLoop ? "weather.radar.loop.ask" : "weather.radar.ask")
  }

  private var onSend: (() async -> Void)? {
    guard let loopSquare else { return nil }
    return { [model = screen.model, request, isDrag = touch.isDrag] in
      guard !isDrag else { return }
      await model.askRadarLoop(request, square: loopSquare)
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

/// What the picture's three colors mean, on one small line, or one under another when it does not fit.
struct WeatherRadarColorKey: View {
  private static let levels: [MeshWXRadarLevel] = [.light, .moderate, .heavy]

  var body: some View {
    ViewThatFits(in: .horizontal) {
      HStack(spacing: 14) { swatches }
      VStack(alignment: .leading, spacing: 6) { swatches }
    }
    .font(.footnote)
    .foregroundStyle(.secondary)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(L10n.Weather.Weather.AreaMap.legend)
    .accessibilityValue(Self.levels.map(WeatherCopy.radarLevel).joined(separator: ", "))
  }

  private var swatches: some View {
    ForEach(Self.levels, id: \.self) { level in
      HStack(spacing: 6) {
        RoundedRectangle(cornerRadius: 3)
          .fill(WeatherRadarPalette.color(for: level).opacity(WeatherRadarPalette.fillOpacity))
          .frame(width: 22, height: 14)
        Text(WeatherCopy.radarLevel(level))
          .lineLimit(1)
          .fixedSize()
      }
    }
  }
}
