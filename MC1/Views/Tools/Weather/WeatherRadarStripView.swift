import MC1Services
import SwiftUI
import UIKit

/// The last hour as five marks to tap or drag along, a hollow one where a picture is missing
/// (docs/MESHWX_UI.md §18.5). It sends nothing.
struct WeatherRadarStripView: View {
  let screen: WeatherPageScreen
  let page: WeatherRadarPage
  let strip: WeatherRadarStrip

  @State private var width: CGFloat = 0

  private static let spacing: CGFloat = 6

  private var player: WeatherRadarPlayer { screen.model.radarPlayer }
  private var loop: WeatherRadarLoop { page.loop }

  var body: some View {
    let shown = player.position(in: loop) ?? loop.newest?.takenMinutes
    VStack(alignment: .leading, spacing: 4) {
      HStack(spacing: Self.spacing) {
        ForEach(Array(strip.marks.enumerated()), id: \.offset) { _, mark in
          self.mark(mark, isShown: mark.taken != nil && mark.taken == shown)
        }
      }
      .frame(height: 44)
      .contentShape(.rect)
      .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
      .onTapGesture { show(at: $0.x) }
      .gesture(WeatherRadarStripPan { show(at: $0) })
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(L10n.Weather.Weather.Radar.Loop.Request.title)
      .accessibilityValue(WeatherCopy.radarHeader(
        page: page, shown: player.position(in: loop), isPlaying: player.isPlaying, now: screen.now,
        calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
      ).text)
      .accessibilityAdjustableAction { direction in
        guard let shown else { return }
        let next: UInt32? = switch direction {
        case .increment: strip.neighbour(of: shown, by: 1)
        case .decrement: strip.neighbour(of: shown, by: -1)
        @unknown default: nil
        }
        if let next { player.show(next, loop: loop) }
      }
      .accessibilityIdentifier("weather.radar.strip")

      if let first = strip.marks.first, let last = strip.marks.last {
        HStack {
          Text(time(first))
          Spacer(minLength: 8)
          Text(time(last))
        }
        .font(.footnote)
        .monospacedDigit()
        .foregroundStyle(.secondary)
        .accessibilityHidden(true)
      }
      if strip.isMissingAny {
        Text(L10n.Weather.Weather.Radar.Loop.missing)
          .font(.footnote)
          .foregroundStyle(Color.weatherCaution)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
  }

  private func mark(_ mark: WeatherRadarStrip.Mark, isShown: Bool) -> some View {
    Capsule()
      .fill(isShown ? AnyShapeStyle(.tint) : AnyShapeStyle(mark.taken == nil ? Color.clear : Color.secondary))
      .strokeBorder(.secondary, lineWidth: mark.taken == nil ? 1 : 0)
      .frame(height: isShown ? 22 : 10)
      .frame(maxWidth: .infinity)
  }

  private func time(_ mark: WeatherRadarStrip.Mark) -> String {
    WeatherFormatting.timeOfDay(mark.time, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }

  /// Over a missing picture the one last shown stays.
  private func show(at x: CGFloat) {
    guard let index = Self.index(at: x, width: width), let taken = strip.marks[index].taken else { return }
    player.show(taken, loop: loop)
  }

  /// The mark under a finger, the end ones reaching past the strip.
  static func index(at x: CGFloat, width: CGFloat) -> Int? {
    guard width > 0 else { return nil }
    let count = WeatherRadarLoop.maxFrames
    return min(max(Int(x / width * CGFloat(count)), 0), count - 1)
  }
}

/// A sideways drag along the strip. A UIKit recognizer, because a SwiftUI drag keeps the touch and the
/// list under the finger stops scrolling; this one begins only when the finger moves more sideways than
/// up or down.
struct WeatherRadarStripPan: UIGestureRecognizerRepresentable {
  let onMove: (CGFloat) -> Void

  func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
    let recognizer = UIPanGestureRecognizer()
    recognizer.maximumNumberOfTouches = 1
    recognizer.delegate = context.coordinator
    return recognizer
  }

  func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
    switch recognizer.state {
    case .began, .changed: onMove(context.converter.localLocation.x)
    default: break
    }
  }

  func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
    Coordinator()
  }

  final class Coordinator: NSObject, UIGestureRecognizerDelegate {
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
      guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return true }
      let speed = pan.velocity(in: pan.view)
      return abs(speed.x) > abs(speed.y)
    }

    /// The swipe back that starts anywhere on the screen waits for the strip, or a drag to a newer picture
    /// would close the tool. The swipe from the screen's edge and the list's scrolling do not wait.
    func gestureRecognizer(
      _ gestureRecognizer: UIGestureRecognizer,
      shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
      guard #available(iOS 26, *) else { return false }
      var responder: UIResponder? = gestureRecognizer.view
      while let current = responder {
        if let navigation = current as? UINavigationController,
           navigation.interactiveContentPopGestureRecognizer === otherGestureRecognizer { return true }
        responder = current.next
      }
      return false
    }
  }
}
