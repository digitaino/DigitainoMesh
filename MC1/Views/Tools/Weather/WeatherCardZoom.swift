import SwiftUI
import UIKit

/// The weather card growing into the weather page and back (docs/MESHWX_UI.md §21).
///
/// SwiftUI's zoom brings gestures with it that close the page: any drag down from the top of it,
/// and any drag to the right. On this page a drag down is the pull that refreshes and a drag to the
/// right is the previous place. So once the page is up, its transition is replaced by the same zoom
/// with one difference: only a swipe from the left edge, the way back everywhere else, closes it.
@MainActor
final class WeatherCardZoom {
  weak var card: UIView?

  static let edgeWidth: CGFloat = 32

  func transition() -> UIViewController.Transition {
    let options = UIViewController.Transition.ZoomOptions()
    options.interactiveDismissShouldBegin = { context in
      Self.closes(from: context.location, velocity: context.velocity)
    }
    return .zoom(options: options) { [weak self] _ in self?.card }
  }

  static func closes(from location: CGPoint, velocity: CGVector) -> Bool {
    location.x <= edgeWidth && velocity.dx > abs(velocity.dy)
  }
}

/// Finds the list cell the card is drawn in: the view the page shrinks back into.
struct WeatherCardAnchor: UIViewRepresentable {
  let zoom: WeatherCardZoom

  func makeUIView(context: Context) -> AnchorView {
    let view = AnchorView()
    view.isUserInteractionEnabled = false
    view.zoom = zoom
    return view
  }

  func updateUIView(_ view: AnchorView, context: Context) {}

  final class AnchorView: UIView {
    var zoom: WeatherCardZoom?

    override func didMoveToWindow() {
      super.didMoveToWindow()
      guard window != nil else { return }
      var view: UIView? = superview
      while let current = view, !(current is UICollectionViewCell) { view = current.superview }
      zoom?.card = view ?? self
    }
  }
}

/// Sits in the weather page and gives the page's controller the transition above.
struct WeatherCardZoomInstaller: UIViewControllerRepresentable {
  let zoom: WeatherCardZoom

  func makeUIViewController(context: Context) -> Controller {
    let controller = Controller()
    controller.zoom = zoom
    return controller
  }

  func updateUIViewController(_ controller: Controller, context: Context) {}

  final class Controller: UIViewController {
    var zoom: WeatherCardZoom?

    override func viewDidAppear(_ animated: Bool) {
      super.viewDidAppear(animated)
      guard let zoom, let navigation = navigationController else { return }
      var page: UIViewController = self
      while let parent = page.parent, parent !== navigation { page = parent }
      page.preferredTransition = zoom.transition()
    }
  }
}
