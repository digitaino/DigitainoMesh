import MC1Services
import MeshWX
import SwiftUI

/// A button that puts one request on the air, with the request's status in place
/// (docs/MESHWX_UI.md §11).
///
/// A blocking reason replaces the button. From the tap until the answer, the button is disabled
/// with a spinner, and every other button is disabled and says so. `showsFootnotes` marks the
/// first ask button on a screen: it carries the "everyone gets the answer" note and the quiet-bot
/// caption.
struct WeatherAskButton: View {
  /// The page this button is on, so the bot it names and the reason it is blocked are that
  /// page's and not the pager's last build (docs/MESHWX_UI.md §13).
  let screen: WeatherPageScreen
  let title: String
  let request: WeatherRequest
  /// The bot the request goes to when that is not the page's source: the one the sentence above
  /// the button names (`WeatherPageScreen.alertsBotID`).
  var botID: UInt16?
  var showsFootnotes = false
  /// False where the section's own footer already says the answer goes to everyone; the quiet-
  /// radio caption, which nothing else says, stays.
  var showsPublicNote = true
  /// This button is the screen's own voice for why nothing can be asked. False on a screen that
  /// already says it once — the station screen's Update control carries it above these buttons,
  /// and METAR and TAF printed the same sentence twice more under it (docs/MESHWX_UI.md §3.1
  /// U-24). The button then stays, disabled, which is the same fact without the third telling.
  var showsBlockReason = true

  private var model: WeatherToolModel { screen.model }

  var body: some View {
    let status = model.status(for: request)
    let text = model.statusText(for: request, source: botID.map { model.botName($0) } ?? screen.sourceName)
    let saysBlock = isBlocked(status) && showsBlockReason
    VStack(alignment: .leading, spacing: 4) {
      if saysBlock {
        Text(text ?? "")
          .font(.footnote)
          .foregroundStyle(.secondary)
      } else if isAskable(status), let reply = model.freshOwnedReply(for: request) {
        // Named from the reply's own bot: the answer on screen came from whoever sent it.
        Text(text ?? WeatherCopy.ownedReply(
          source: model.botName(reply.botID), at: reply.assembly.lastReceivedAt, now: model.now,
          calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent))
        .font(.footnote)
        .foregroundStyle(.secondary)
      } else {
        Button {
          Task { await model.send(request, to: botID) }
        } label: {
          HStack(spacing: 8) {
            if case .pending = status {
              ProgressView()
            }
            Text(title)
          }
        }
        .buttonStyle(.borderless)
        .disabled(isDisabled(status))
        .accessibilityValue(text ?? "")

        // The blocked text is the screen's, not this row's, whenever the screen says it itself:
        // the button's accessibility value still carries it, so VoiceOver is not left guessing
        // why the button is disabled.
        if let text, !isBlocked(status) {
          Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
        }
        if showsFootnotes {
          WeatherAskFootnotes(screen: screen, showsPublicNote: showsPublicNote)
        }
      }
    }
  }

  private func isBlocked(_ status: WeatherRequestStatus) -> Bool {
    if case .blocked = status { return true }
    return false
  }

  private func isAskable(_ status: WeatherRequestStatus) -> Bool {
    switch status {
    case .idle, .settled: true
    case .pending, .waitingForOther, .blocked: false
    }
  }

  private func isDisabled(_ status: WeatherRequestStatus) -> Bool {
    switch status {
    case .pending, .waitingForOther, .blocked: true
    case .idle, .settled: false
    }
  }
}

/// "Everyone listening on #meshwx gets the answer." and, for a quiet bot, that it may not answer.
struct WeatherAskFootnotes: View {
  let screen: WeatherPageScreen
  var showsPublicNote = true

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      if showsPublicNote {
        Text(L10n.Weather.Weather.Request.publicNote)
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      if let since = screen.snapshot.sourceQuietSince {
        Text(WeatherCopy.quietCaption(
          source: screen.sourceName, since: since, now: screen.now, calendar: .autoupdatingCurrent,
          locale: .autoupdatingCurrent))
        .font(.caption)
        .foregroundStyle(Color.weatherCaution)
      }
    }
  }
}

/// A request on the air whose button is not on this screen, in a bar that stays in view above
/// the bottom edge rather than a row that scrolls away.
struct WeatherPendingBar: View {
  let model: WeatherToolModel
  let requestsOnScreen: Set<WeatherRequest>

  var body: some View {
    if let request = model.activeRequest, !requestsOnScreen.contains(request),
       let text = model.statusText(for: request) {
      HStack(spacing: 10) {
        ProgressView()
        Text(text)
          .font(.subheadline)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 10)
      .liquidGlass(in: .capsule)
      .padding(.horizontal, 16)
      .padding(.bottom, 8)
      .accessibilityElement(children: .combine)
    }
  }
}

extension View {
  func weatherPendingBar(model: WeatherToolModel, requestsOnScreen: Set<WeatherRequest>) -> some View {
    safeAreaInset(edge: .bottom) {
      WeatherPendingBar(model: model, requestsOnScreen: requestsOnScreen)
    }
  }

  /// The same bar floating **over** the screen rather than insetting it, for a screen whose map
  /// is sized from the space it is given: an inset that comes and goes resizes the map, and
  /// MapLibre relays out its whole style when it is resized (docs/MESHWX_UI.md §3.1 U-33).
  func weatherPendingOverlay(model: WeatherToolModel, requestsOnScreen: Set<WeatherRequest>) -> some View {
    overlay(alignment: .bottom) {
      WeatherPendingBar(model: model, requestsOnScreen: requestsOnScreen)
        .allowsHitTesting(false)
    }
    .animation(.default, value: model.activeRequest)
  }

  /// Every screen of the tool — the pager and everything pushed over it — takes the app's tab bar
  /// off the screen while it is up (docs/MESHWX_UI.md §4).
  ///
  /// The tool owns the bottom edge. The place pages put Places, the page dots and Update there
  /// in a bottom toolbar of the system's own, the way Apple Weather and Photos do, and a pushed
  /// screen simply ends at the home indicator. The tool's own glass capsule floating over the
  /// app's glass tab bar was two bars stacked at the foot of every page — the "disjointed" the
  /// owner named on 16 September — and the 49 pt inset every pushed screen carried to stay clear
  /// of the tab bar goes with it. Chats does the same inside a conversation, and the mapper
  /// during a ride.
  func weatherToolChrome() -> some View {
    hidingBottomTabBar()
  }

  /// A pushed screen's title; nil for one of the tool's own views, which leave the place's name
  /// where it is.
  @ViewBuilder
  func weatherScreenTitle(_ title: String?) -> some View {
    if let title {
      navigationTitle(title).navigationBarTitleDisplayMode(.inline)
    } else {
      self
    }
  }

  /// Room at the end of a list for the Now / Map switch, which floats over it
  /// (docs/MESHWX_UI.md §21). The list still runs under the glass.
  func weatherSwitchInset() -> some View {
    safeAreaInset(edge: .bottom, spacing: 0) {
      Color.clear.frame(height: 80)
    }
  }

  /// Keeps a list's rows to a readable width in a wide column (docs/MESHWX_UI.md §3.1 U-57). An
  /// inset-grouped list on an iPad, or across a landscape Max, stretches "Today" and "102° / 77°"
  /// a thousand points apart; past ``WeatherReadableWidth/maximum`` the rest becomes margin.
  func weatherReadableWidth() -> some View {
    modifier(WeatherReadableWidth())
  }
}

struct WeatherReadableWidth: ViewModifier {
  /// About the width of a readable line of body text, and of the list in a regular iPad column.
  static let maximum: CGFloat = 672

  @State private var width: CGFloat = 0

  func body(content: Content) -> some View {
    content
      // Nil, not zero, on a phone: zero took the list's own margins away, and every card in the tool
      // ran edge to edge while the rest of the app's cards did not.
      .contentMargins(.horizontal, width > Self.maximum ? (width - Self.maximum) / 2 : nil, for: .scrollContent)
      .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
  }
}
