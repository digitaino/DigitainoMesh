import MC1Services
import Observation

/// Which mark of the last hour the Map shows, and whether Play runs (docs/MESHWX_UI.md §18.5).
///
/// An object of its own, so that a step redraws only the views that read it. A run is fixed from the tap on Play, or
/// the touch on the strip, to its end: pictures that arrive and moves of the map change nothing in it.
@Observable
@MainActor
final class WeatherRadarPlayer {
  /// The run under way, nil at rest on the newest pictures.
  private(set) var run: WeatherRadarRun?
  /// The mark on the map, by its place in the run. Nil at rest, and between the tap on Play and the first mark.
  private(set) var mark: Int?
  private(set) var isPlaying = false

  /// How long what is on the map stays up before the next step.
  var seconds: Double {
    guard let run, let mark else { return WeatherRadarRun.startSeconds }
    return run.seconds(for: mark)
  }

  /// Play from rest begins with the first mark, from a pause where it paused.
  ///
  /// - Parameter offered: what a run would show now. Nothing begins without one.
  func toggle(_ offered: WeatherRadarRun?) {
    if isPlaying {
      pause()
    } else if run != nil {
      isPlaying = true
    } else if let offered {
      run = offered
      isPlaying = true
    }
  }

  /// Stops on one mark. The last one ends the run.
  func show(_ mark: Int, of offered: WeatherRadarRun?) {
    guard let run = run ?? offered, run.marks.indices.contains(mark) else { return }
    self.run = run
    self.mark = mark
    pause()
  }

  /// One step on, and round again after the last.
  func advance() {
    guard let run, isPlaying else { return }
    mark = mark.map { ($0 + 1) % run.marks.count } ?? 0
  }

  /// Stays on its mark. On the last one, and before the first, there is nothing to stay on, and the run ends.
  func pause() {
    isPlaying = false
    if mark == nil || mark == run.map({ $0.marks.count - 1 }) { reset() }
  }

  /// Back to the newest pictures.
  func reset() {
    isPlaying = false
    run = nil
    mark = nil
  }
}
