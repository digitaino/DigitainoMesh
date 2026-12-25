import MC1Services
import Observation

/// Which picture of the last hour the Map shows, and whether the loop plays (docs/MESHWX_UI.md §18.5).
///
/// An object of its own, so that a step redraws only the views that read it. The position is the minute
/// printed on the picture and not an index: pictures of the hour arrive while the loop is up.
@Observable
@MainActor
final class WeatherRadarPlayer {
  /// The minute of the picture chosen; nil at rest, on the newest. Views read `position(in:)`.
  private(set) var shown: UInt32?
  private(set) var isPlaying = false

  /// Play from rest starts at the oldest picture, from a pause where it paused.
  func toggle(loop: WeatherRadarLoop) {
    if isPlaying {
      // Paused on the newest is at rest: the next picture to arrive is then the one shown.
      if let at = position(in: loop) { show(at, loop: loop) } else { reset() }
    } else if loop.canPlay {
      shown = position(in: loop) ?? loop.frames.first?.takenMinutes
      isPlaying = true
    }
  }

  /// Pauses on one picture. The newest is at rest.
  func show(_ taken: UInt32, loop: WeatherRadarLoop) {
    isPlaying = false
    shown = taken == loop.newest?.takenMinutes ? nil : taken
  }

  /// One step on, and round again after the newest. With fewer than two pictures left it stops, so that
  /// a picture arriving later does not start it.
  func advance(loop: WeatherRadarLoop) {
    guard let strip = WeatherRadarStrip(loop: loop), let at = position(in: loop) else {
      reset()
      return
    }
    // On the newest it is at rest already, so a pause there, however it comes, does not hold the map back
    // from the next picture to arrive.
    let next = strip.next(after: at)
    shown = next == loop.newest?.takenMinutes ? nil : next
  }

  /// The picture on the map, or nil at rest. One that has dropped out of the hour gives way to the oldest
  /// held while playing, and to the newest while paused.
  func position(in loop: WeatherRadarLoop) -> UInt32? {
    guard loop.canPlay else { return nil }
    guard let shown else { return isPlaying ? loop.newest?.takenMinutes : nil }
    if loop.held.contains(shown) { return shown }
    return isPlaying ? loop.frames.first?.takenMinutes : nil
  }

  /// The square changed under the person's zoom: the same moment of the new one's hour, or its newest.
  func follow(loop: WeatherRadarLoop) {
    guard let at = position(in: loop) else {
      reset()
      return
    }
    // The newest is at rest, as everywhere else in the player.
    shown = at == loop.newest?.takenMinutes ? nil : at
  }

  func pause() {
    isPlaying = false
  }

  func reset() {
    isPlaying = false
    shown = nil
  }
}
