import MC1Services
import MeshWX
import SwiftUI

/// The one decorated part of the tool (docs/MESHWX_UI.md §21): a deep, theme-colored ground with
/// lines that follow the wind. The top of a place page and the card in Tools are the same drawing,
/// which is what makes one read as a piece of the other.
struct WeatherHeroStyle {
  let ground: Color
  let line: Color

  /// The default theme gets the navy of the app's own icon, or its pale counterpart; every other
  /// theme gets its canvas with some of its accent in it, so the hero belongs to the theme.
  static func make(theme: Theme, colorScheme: ColorScheme) -> WeatherHeroStyle {
    let isDark = colorScheme == .dark
    guard let canvas = theme.surfaces?.canvas else {
      return isDark
        ? WeatherHeroStyle(ground: Color(red: 0.071, green: 0.106, blue: 0.165), line: Color(red: 0.37, green: 0.53, blue: 0.72))
        : WeatherHeroStyle(ground: Color(red: 0.84, green: 0.89, blue: 0.95), line: Color(red: 0.36, green: 0.52, blue: 0.72))
    }
    return WeatherHeroStyle(ground: canvas.mix(with: theme.accentColor, by: isDark ? 0.16 : 0.14), line: theme.accentColor)
  }
}

/// The wind at a place, for the lines and the arrow. Nil when nothing was reported, and calm is
/// calm: neither draws a line.
struct WeatherHeroWind: Hashable {
  /// Where it comes from, in degrees.
  var fromDegrees: Double
  var mph: Int

  init?(_ observation: MeshWXStationObservation?) {
    guard let observation else { return nil }
    let reading = MeshWXWindReading(observation: observation)
    guard let direction = reading.direction, let speed = reading.speedMph, speed > 0 else { return nil }
    fromDegrees = Double(direction.rawValue) * 22.5
    mph = Int(speed)
  }
}

/// Lines running the way the wind blows, closer together the harder it does. Still on purpose: this
/// is a reading, not an animation.
struct WeatherWindLines: View {
  let wind: WeatherHeroWind?
  let color: Color

  var body: some View {
    Canvas { context, size in
      guard let wind else { return }
      let gap = 34 - Double(min(wind.mph, 45)) * 0.5
      let towards = (wind.fromDegrees + 180) * .pi / 180
      let along = CGVector(dx: sin(towards), dy: -cos(towards))
      let reach = (size.width + size.height) * 0.8
      let centre = CGPoint(x: size.width / 2, y: size.height / 2)
      let count = Int(reach / gap)
      for index in -count...count {
        var path = Path()
        for step in stride(from: -reach, through: reach, by: 14) {
          let drift = sin(step / 150 + Double(index) * 0.33) * 13 + sin(step / 67 + Double(index) * 0.8) * 3.5
          let across = Double(index) * gap + drift
          let point = CGPoint(
            x: centre.x + along.dx * step - along.dy * across,
            y: centre.y + along.dy * step + along.dx * across
          )
          if path.isEmpty { path.move(to: point) } else { path.addLine(to: point) }
        }
        let isMajor = index.isMultiple(of: 4)
        context.stroke(path, with: .color(color.opacity(isMajor ? 0.42 : 0.2)), lineWidth: isMajor ? 1.6 : 1)
      }
    }
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }
}

/// How far the page on screen has scrolled. An object of its own, read by the backdrop alone, so a
/// scroll does not rebuild the pager.
@Observable
@MainActor
final class WeatherHeroScroll {
  private(set) var offsets: [String: CGFloat] = [:]
  /// The pages whose text has reached the navigation bar. Apart from the offsets, so the bar is
  /// told once and not on every frame.
  private(set) var scrolled: Set<String> = []

  func moved(_ pageID: String, to offset: CGFloat) {
    offsets[pageID] = offset
    let isScrolled = offset > 24
    guard isScrolled != scrolled.contains(pageID) else { return }
    if isScrolled { scrolled.insert(pageID) } else { scrolled.remove(pageID) }
  }
}

/// The hero's ground behind the top of a place page. It goes up with the page and fades into the
/// app's own background, where the cards begin.
struct WeatherHeroBackdrop: View {
  @Environment(\.appTheme) private var theme
  @Environment(\.colorScheme) private var colorScheme

  let wind: WeatherHeroWind?
  let pageID: String
  let scroll: WeatherHeroScroll

  static let height: CGFloat = 470

  var body: some View {
    let style = WeatherHeroStyle.make(theme: theme, colorScheme: colorScheme)
    ZStack {
      style.ground
      WeatherWindLines(wind: wind, color: style.line)
    }
    .frame(height: Self.height)
    .mask(LinearGradient(
      stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.5), .init(color: .clear, location: 1)],
      startPoint: .top, endPoint: .bottom
    ))
    .offset(y: -max(0, scroll.offsets[pageID] ?? 0))
    .animation(.easeInOut(duration: 0.3), value: pageID)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .clipped()
    .ignoresSafeArea()
  }
}

/// What is behind the pager: the app's own background, with the hero's ground over its top.
struct WeatherHeroGround: View {
  @Environment(\.appTheme) private var theme

  let screen: WeatherPageScreen?
  let pageID: String
  let scroll: WeatherHeroScroll

  var body: some View {
    ZStack {
      (theme.surfaces?.canvas ?? Color(.systemGroupedBackground))
        .ignoresSafeArea()
      WeatherHeroBackdrop(wind: screen?.heroWind, pageID: pageID, scroll: scroll)
    }
  }
}

/// No bar over the ground while the page is at its top; the app's own once text goes under it.
struct WeatherHeroBar: ViewModifier {
  @Environment(\.appTheme) private var theme

  let pageID: String
  let scroll: WeatherHeroScroll
  let isActive: Bool

  func body(content: Content) -> some View {
    content.toolbarBackgroundVisibility(visibility, for: .navigationBar)
  }

  private var visibility: Visibility {
    if !isActive { return .hidden }
    if !scroll.scrolled.contains(pageID) { return .hidden }
    return theme.surfaces?.canvas == nil ? .automatic : .visible
  }
}

extension WeatherPageScreen {
  /// The wind the page's own reading reports. Nothing for a reading too old to be the wind now.
  var heroWind: WeatherHeroWind? {
    switch context.conditions {
    case let .reading(reading) where !reading.isStale, let .nearby(reading, _) where !reading.isStale:
      WeatherHeroWind(reading.stored.observation)
    default: nil
    }
  }
}

/// A temperature in the hero's own lettering: the system face at its widest, which is the only
/// place in the app it is used.
struct WeatherHeroTemperature: View {
  let fahrenheit: Int
  let size: CGFloat

  var body: some View {
    Text(WeatherFormatting.temperature(fahrenheit: fahrenheit))
      .font(.system(size: size, weight: .bold).width(.expanded))
      .tracking(-size * 0.035)
      .lineLimit(1)
      .minimumScaleFactor(0.5)
  }
}

/// The arrow beside the wind: the way it blows.
struct WeatherWindArrow: View {
  let wind: WeatherHeroWind

  var body: some View {
    Image(systemName: "arrow.up")
      .font(.subheadline.weight(.heavy))
      .foregroundStyle(.tint)
      .rotationEffect(.degrees(wind.fromDegrees + 180))
      .accessibilityHidden(true)
  }
}

/// The color of a temperature, the same on every page and in every theme: this one means something.
enum WeatherTemperatureScale {
  private static let stops: [(fahrenheit: Double, red: Double, green: Double, blue: Double)] = [
    (0, 0.55, 0.42, 0.90), (28, 0.36, 0.55, 0.94), (38, 0.31, 0.71, 0.91), (48, 0.30, 0.79, 0.64),
    (58, 0.71, 0.81, 0.31), (66, 0.95, 0.75, 0.25), (78, 0.95, 0.55, 0.24), (92, 0.90, 0.33, 0.22),
    (106, 0.70, 0.13, 0.25)
  ]

  static func color(_ fahrenheit: Double) -> Color {
    guard let first = stops.first, let last = stops.last else { return .gray }
    if fahrenheit <= first.fahrenheit { return Color(red: first.red, green: first.green, blue: first.blue) }
    for (low, high) in zip(stops, stops.dropFirst()) where fahrenheit <= high.fahrenheit {
      let part = (fahrenheit - low.fahrenheit) / (high.fahrenheit - low.fahrenheit)
      return Color(
        red: low.red + (high.red - low.red) * part, green: low.green + (high.green - low.green) * part,
        blue: low.blue + (high.blue - low.blue) * part
      )
    }
    return Color(red: last.red, green: last.green, blue: last.blue)
  }
}
