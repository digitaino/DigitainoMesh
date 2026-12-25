import MC1Services
import MeshWX
import SwiftUI

/// The radar page of the map's panel (docs/MESHWX_UI.md §18): the last hour, what the newest picture says
/// about the place, the key to its colors, and the asks for the square outlined on the map. Zooming the map
/// changes the size of that square. When the picture was taken, and Play, are in the panel's header, which
/// stays in view at every height.
struct WeatherRadarPanel: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let screen: WeatherPageScreen

  var body: some View {
    let page = screen.radarPage
    List {
      Group {
        if let warning = screen.radarWarning { warningRow(warning) }
        if let page, let strip = WeatherRadarStrip(loop: page.loop) {
          WeatherRadarStripView(screen: screen, page: page, strip: strip)
        }
        if let picture = page?.picture { reading(picture) }
        if let page {
          let ask = page.ask
          WeatherRadarAskRow(
            screen: screen,
            title: ask.isNewer ? L10n.Weather.Weather.Radar.askNewer : L10n.Weather.Weather.Radar.askShort,
            request: ask.request, showsFootnotes: true
          )
          if !page.loop.isFull {
            WeatherRadarAskRow(
              screen: screen, title: L10n.Weather.Weather.Radar.Loop.ask, request: page.loop.ask(square: page.square),
              loopSquare: page.square, cost: WeatherCopy.radarLoopCost(screen.radarLoopCost(page))
            )
          }
        }
        VStack(alignment: .leading, spacing: 4) {
          if page?.further != nil {
            Text(L10n.Weather.Weather.Radar.zoomHint)
              .accessibilityIdentifier("weather.radar.zoomHint")
          }
          Text(L10n.Weather.Weather.Radar.Ask.footnote)
          if let origin = page?.picture.flatMap(WeatherCopy.radarOrigin) { Text(origin) }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
        .listRowSeparator(.hidden)
      }
      .weatherPanelRow()
    }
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

  private func reading(_ picture: WeatherRadarPicture) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      if picture.age.isOld { caution(L10n.Weather.Weather.Radar.moved) }
      Text(WeatherCopy.radarSummary(picture.summary, placeName: screen.placeName ?? "").joined(separator: " "))
      WeatherRadarColorKey()
      if picture.isPartial { caution(L10n.Weather.Weather.Radar.partial) }
    }
    .fixedSize(horizontal: false, vertical: true)
  }

  private func caution(_ text: String) -> some View {
    Text(text)
      .font(.footnote)
      .foregroundStyle(Color.weatherCaution)
  }
}

/// The line under "Radar" in the panel's header: which picture is on the map. A view of its own, so that a
/// step of the loop redraws it and not the panel.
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
    Text(line.text)
      .font(.subheadline)
      .monospacedDigit()
      .foregroundStyle(line.isCaution ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
      // On one line, so the folded panel shows all of it.
      .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
      .minimumScaleFactor(0.8)
  }
}

/// The size of the radar's square for VoiceOver, on the panel's title: one action for the next size out and
/// one for the next size in, while the radar page is open. Each frames the new square and sends nothing.
struct WeatherRadarSizeActions: ViewModifier {
  let screen: WeatherPageScreen

  func body(content: Content) -> some View {
    let page = screen.model.mapFocus == .radar ? screen.radarPage : nil
    // The conditions are in here and not round the title, so VoiceOver keeps its place on it.
    content.accessibilityActions {
      if let further = page?.further {
        Button(L10n.Weather.Weather.Radar.further) { show(further) }
      }
      if let closer = page?.closer {
        Button(L10n.Weather.Weather.Radar.closer) { show(closer) }
      }
    }
  }

  /// VoiceOver does not read a changed element again, so what came of it is said.
  private func show(_ square: MeshWXRadarTile) {
    screen.model.setRadarSquare(square, forPageID: screen.pageID)
    AccessibilityNotification.Announcement(WeatherCopy.radarSizeSpoken(
      page: screen.radarPage, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )).post()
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

/// One radar ask: the button with what became of it under it, and what it costs at the right of the
/// button's line while it can be asked.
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
    WeatherValueRow(alignment: .firstTextBaseline) {
      WeatherAskButton(
        screen: screen, title: title, request: ask.request, showsFootnotes: showsFootnotes, showsPublicNote: false,
        // The first ask on the page says why nothing can be asked.
        showsBlockReason: loopSquare == nil, hold: ask.hold, onSend: onSend
      )
    } trailing: {
      if ask.hold == nil, screen.model.status(for: ask.request).isAskable {
        Text(cost)
          .font(.footnote)
          .foregroundStyle(.secondary)
          .fixedSize()
      }
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(loopSquare == nil ? "weather.radar.ask" : "weather.radar.loop.ask")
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
