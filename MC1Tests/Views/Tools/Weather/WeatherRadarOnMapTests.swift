import MapLibre
@testable import MC1
import MC1Services
import MeshWX
import SwiftUI
import Testing
import UIKit

/// The Map with its radar page on the shared map itself: the frame is worked out by the app and the ground under it
/// is placed by MapLibre, and the two have to agree (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar on the shared map", .serialized)
@MainActor
struct WeatherRadarOnMapTests {
  typealias R = WeatherRadarFixture

  /// The map as a phone shows it.
  @MainActor
  private final class Phone {
    let model: WeatherToolModel
    let map: MLNMapView
    private let window: UIWindow

    init(_ model: WeatherToolModel) async throws {
      self.model = model
      let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
      let screen = try #require(model.screen)
      window = UIWindow(windowScene: scene)
      window.rootViewController = UIHostingController(rootView: NavigationStack {
        WeatherMapView(screen: screen, onOpenNotifications: {}).navigationBarTitleDisplayMode(.inline)
      }.dynamicTypeSize(.large))
      window.makeKeyAndVisible()
      func find(_ view: UIView) -> MLNMapView? {
        (view as? MLNMapView) ?? view.subviews.lazy.compactMap(find).first
      }
      let window = window
      try await waitUntil("the map is there") { find(window).map { $0.bounds.height > 100 } ?? false }
      map = try #require(find(window))
    }

    func close() { window.isHidden = true }

    /// A gesture of the person's, as the shared map hears of one.
    func gesture(_ change: (MLNMapView) -> Void) {
      map.delegate?.mapView?(map, regionWillChangeWith: .gesturePan, animated: false)
      change(map)
      map.delegate?.mapView?(map, regionDidChangeWith: .gesturePan, animated: false)
    }

    /// How far the square's edges on the map are from the frame's, in points. The panel rests at its nominal height.
    var gap: CGFloat {
      guard let look = model.radarLook(forPageID: model.selectedPageID) else { return .infinity }
      let padding = WeatherRadarPanelHeights.padding(
        safeArea: map.safeAreaInsets, layout: WeatherMapLayout(isWide: false, panelWidth: 0),
        panel: WeatherRadarPanelHeights.nominalHeader(rows: 1, at: .large) + WeatherMapView.switchHeight
      )
      let room = WeatherAlertMapView.roomRect(bounds: map.bounds, padding: padding, safeArea: .zero)
      guard let frame = WeatherRadarFrame.rect(WeatherMapTarget(look), in: room) else { return .infinity }
      let square = look.square
      let first = map.convert(CLLocationCoordinate2D(latitude: square.north, longitude: square.west), toPointTo: map)
      let last = map.convert(CLLocationCoordinate2D(latitude: square.south, longitude: square.east), toPointTo: map)
      return [first.x - frame.minX, first.y - frame.minY, last.x - frame.maxX, last.y - frame.maxY].map(abs).max() ?? .infinity
    }

    /// The map comes to its square by itself, and asks are on.
    func settles(_ what: String) async throws {
      try await waitUntil("still on the square after \(what)") { self.isThere }
      // Not only for the moment between two moves.
      try await Task.sleep(for: .milliseconds(200))
      try await waitUntil("still on the square after \(what)") { self.isThere }
    }

    private var isThere: Bool { !model.radarMotion.isMoving && gap <= 2 }
  }

  @Test
  func `after every gesture the square on the map fills the frame`() async throws {
    let model = R.model()
    model.openMap()
    let phone = try await Phone(model)
    defer { phone.close() }
    try #require(phone.map.bounds.width < 500, "the test is about an upright phone")
    var sent = 0
    model.sendProbe = { _ in sent += 1 }

    // North up and flat, on the list as on the radar page.
    #expect(!phone.map.isRotateEnabled && !phone.map.isPitchEnabled)
    model.tapRadarButton()
    try await waitUntil("the map sets out") { model.radarMotion.isMoving }
    try await phone.settles("opening")
    #expect(!phone.map.isRotateEnabled && !phone.map.isPitchEnabled)

    // A nudge comes back.
    phone.gesture { map in
      // By points on the screen: the map gives its center within the edges it was last framed in.
      let next = map.convert(CGPoint(x: map.bounds.midX + 15, y: map.bounds.midY), toCoordinateFrom: map)
      map.setCenter(next, zoomLevel: map.zoomLevel, animated: false)
    }
    try await waitUntil("the gesture is seen") { model.radarMotion.isMoving }
    #expect(phone.gap > 2)
    try await phone.settles("a nudge")
    #expect(model.radarSquare(forPageID: model.selectedPageID) == R.closest)

    // Zoomed in to the streets, out to the country, and home.
    phone.gesture { $0.setZoomLevel($0.zoomLevel + 5, animated: false) }
    try await waitUntil("the gesture is seen") { model.radarMotion.isMoving }
    try await phone.settles("a pinch in")
    #expect(model.isRadarPastSmallest && model.radarSquare(forPageID: model.selectedPageID)?.zoom == 0)

    phone.gesture { $0.setZoomLevel($0.zoomLevel - 4.5, animated: false) }
    try await waitUntil("the gesture is seen") { model.radarMotion.isMoving }
    try await phone.settles("a pinch out")
    #expect(model.radarLook(forPageID: model.selectedPageID)?.isFar == true)

    #expect(model.showRadarHome())
    try await waitUntil("the map sets out") { model.radarMotion.isMoving }
    try await phone.settles("the way home")
    #expect(model.radarSquare(forPageID: model.selectedPageID) == R.closest)

    // A finger that only touches the map stops it halfway, twice.
    phone.gesture { $0.setZoomLevel($0.zoomLevel + 5, animated: false) }
    for touch in 1...2 {
      let glides = model.radarMotion.glides
      try await waitUntil("the map sets out for touch \(touch)") { model.radarMotion.phase == .gliding && model.radarMotion.glides > glides }
      try await Task.sleep(for: .milliseconds(80))
      // MapLibre ends any move of its camera when a finger comes down.
      phone.map.touchesBegan([], with: nil)
      #expect(phone.gap > 2, "touch \(touch) came too late")
    }
    try await phone.settles("two touches")
    #expect(sent == 0)
  }
}
