import MC1Services
import MeshWX
import SwiftUI

extension WeatherRadarPage {
  /// The rest of the last hour can be asked for: only with the square's own picture up, and not all of it held.
  var offersLastHour: Bool { reach == .own && !loop.isFull }
  /// The notes say that the map can be moved. With the square's own picture up the line under the Get button
  /// says it.
  var showsMoveNote: Bool { reach != .own }
}

/// The radar page of the map's panel under its header (docs/MESHWX_UI.md §18.2): the last hour, what the
/// picture says about the town in the title, the key to its colors, and the ask for the last hour. All of it is
/// about the square outlined on the map, which follows where the map looks. Which ground that is, when the
/// picture was taken, Play and the Get button are in the header, which stays in view at every height.
struct WeatherRadarPanel: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let screen: WeatherPageScreen

  var body: some View {
    // Without a page there is nothing to say yet: the place is still being built.
    let page = screen.radarPage
    List {
      if let page {
        Group {
          if let warning = screen.radarWarning { warningRow(warning) }
          if let strip = WeatherRadarStrip(loop: page.loop) {
            WeatherRadarStripView(screen: screen, page: page, strip: strip)
          }
          if let picture = page.picture { reading(picture, on: page) }
          if page.offersLastHour {
            WeatherRadarAskRow(
              screen: screen, title: L10n.Weather.Weather.Radar.Loop.ask, request: page.loop.ask(square: page.square),
              loopSquare: page.square, cost: WeatherCopy.radarLoopCost(screen.radarLoopCost(page))
            )
          }
          notes(page)
        }
        .weatherPanelRow()
      }
    }
  }

  private func notes(_ page: WeatherRadarPage) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      if page.showsMoveNote {
        Text(L10n.Weather.Weather.Radar.moveHint)
          .accessibilityIdentifier("weather.radar.moveHint")
      }
      Text(L10n.Weather.Weather.Radar.Ask.footnote)
      if let origin = page.picture.flatMap(WeatherCopy.radarOrigin) { Text(origin) }
    }
    .font(.footnote)
    .foregroundStyle(.secondary)
    .fixedSize(horizontal: false, vertical: true)
    .listRowSeparator(.hidden)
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

  private func reading(_ picture: WeatherRadarPicture, on page: WeatherRadarPage) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      if picture.age.isOld { caution(L10n.Weather.Weather.Radar.moved) }
      if let sentence = WeatherCopy.radarSentence(page) {
        Text(sentence.text)
          .foregroundStyle(sentence.isCaution ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.primary))
      }
      if picture.summary.hasPrecipitation { WeatherRadarColorKey() }
      // A borrowed picture brings no gray cells for this to be about.
      if page.reach == .own, picture.isPartial { caution(L10n.Weather.Weather.Radar.partial) }
    }
    .fixedSize(horizontal: false, vertical: true)
  }

  private func caution(_ text: String) -> some View {
    Text(text)
      .font(.footnote)
      .foregroundStyle(Color.weatherCaution)
  }
}

/// The line under the title in the panel's header: which picture is on the map. A view of its own, so that a
/// step of the loop redraws it and not the panel. Nothing while the place's page is being built.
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
        // On one line, so the folded panel shows all of it.
        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
        .minimumScaleFactor(0.8)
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

  func body(content: Content) -> some View {
    content.opacity(motion.isMoving ? 0.4 : 1)
  }
}

/// The finger on the panel's header. A drag that begins on the Get button moves the panel, and must not ask for
/// radar when it ends on the button.
struct WeatherPanelTouch: Equatable {
  /// The panel has been dragged since the finger came down.
  private(set) var isDrag = false

  mutating func began() { isDrag = false }
  mutating func moved() { if !isDrag { isDrag = true } }
  mutating func ended() { isDrag = false }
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
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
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
          isFilled: screen.isRadarGetProminent && line.canAsk, canAsk: line.canAsk, onPress: { touch.began() }
        ))
        .disabled(!screen.canAskRadar)
        .accessibilityLabel("\(title), \(cost)")
        .accessibilityInputLabels([title])
        .accessibilityValue(words.text)
        .accessibilityIdentifier("weather.radar.ask")

        HStack(alignment: .top, spacing: 8) {
          Text(words.text)
            .font(.footnote)
            .foregroundStyle(words.isCaution ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
            // The room is kept, so the header stays as high as it is whatever the line says. Only that the
            // request was received and the answer was not needs a third row, in every language but Chinese.
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3...3 : 2...3)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: line.offersShow ? nil : .infinity, alignment: .leading)
            .accessibilityHidden(true)
            .accessibilityIdentifier("weather.radar.ask.line")
          if line.offersShow { show(line) }
        }
      }
      // The panel would otherwise press it into half of its height when folded.
      .fixedSize(horizontal: false, vertical: true)
      .modifier(WeatherRadarDimmed(motion: screen.model.radarMotion))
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

/// The Get button's look: filled while a tap is likely to bring something. One style for both looks, so that
/// VoiceOver keeps its place on the button when they change.
private struct WeatherRadarGetStyle: ButtonStyle {
  let isFilled: Bool
  let canAsk: Bool
  /// The finger came down on it.
  let onPress: () -> Void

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
      .onChange(of: configuration.isPressed) { _, isPressed in
        if isPressed { onPress() }
      }
  }
}

/// Play or Pause in the panel's header, at every height, while there are two pictures to play.
struct WeatherRadarPlayButton: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let screen: WeatherPageScreen

  var body: some View {
    let isPlaying = screen.model.radarPlayer.isPlaying
    if screen.radarPage?.loop.canPlay == true {
      Button {
        screen.model.tapRadarPlay(on: screen, reduceMotion: reduceMotion)
      } label: {
        WeatherPanelButtonLabel(symbol: isPlaying ? "pause.fill" : "play.fill")
      }
      .buttonStyle(.plain)
      .accessibilityLabel(isPlaying ? L10n.Weather.Weather.Radar.Loop.pause : L10n.Weather.Weather.Radar.Loop.play)
      .accessibilityIdentifier("weather.radar.loop.play")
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
    return { [model = screen.model, request] in await model.askRadarLoop(request, square: loopSquare) }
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
