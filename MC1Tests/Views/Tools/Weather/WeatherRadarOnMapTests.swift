import MapLibre
@testable import MC1
import MC1Services
import MeshWX
import SwiftUI
import Testing
import UIKit

/// The Map with its radar page on the shared map itself: the map is the person's, and goes nowhere but on a trip that
/// was asked for (docs/MESHWX_UI.md §18.2).
@Suite("Weather radar on the shared map", .serialized)
@MainActor
struct WeatherRadarOnMapTests {
  typealias R = WeatherRadarFixture

  /// What is round the Map on the phone.
  @MainActor
  @Observable
  final class Shell {
    /// A screen is pushed over it.
    var isCovered = false
    var size = DynamicTypeSize.large
  }

  private struct Root: View {
    @Bindable var shell: Shell
    let screen: WeatherPageScreen

    var body: some View {
      NavigationStack {
        WeatherMapView(screen: screen, onOpenNotifications: {}).navigationBarTitleDisplayMode(.inline)
          .navigationDestination(isPresented: $shell.isCovered) { Text(verbatim: "over it") }
      }
      .dynamicTypeSize(shell.size)
    }
  }

  /// The map as a phone shows it.
  @MainActor
  private final class Phone {
    let model: WeatherToolModel
    let map: MLNMapView
    private(set) var sent = 0
    let shell = Shell()
    private let window: UIWindow

    init(_ model: WeatherToolModel) async throws {
      self.model = model
      let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
      let screen = try #require(model.screen)
      window = UIWindow(windowScene: scene)
      window.rootViewController = UIHostingController(rootView: Root(shell: shell, screen: screen))
      window.makeKeyAndVisible()
      func find(_ view: UIView) -> MLNMapView? {
        (view as? MLNMapView) ?? view.subviews.lazy.compactMap(find).first
      }
      let window = window
      try await waitUntil("the map is there") { find(window).map { $0.bounds.height > 100 } ?? false }
      map = try #require(find(window))
      model.sendProbe = { [unowned self] _ in sent += 1 }
      // A size it settles in, and the list's own framing.
      try await Task.sleep(for: .milliseconds(700))
    }

    /// Taps from one point on until something happens.
    func tap(from start: CGPoint, by step: CGSize, times: Int = 40, until isDone: () -> Bool) async throws {
      let finger = try #require(TestFinger(window))
      for index in 0..<times where !isDone() {
        try await finger.swipe(
          from: CGPoint(x: start.x + step.width * CGFloat(index), y: start.y + step.height * CGFloat(index)), by: .zero)
        try await Task.sleep(for: .milliseconds(40))
      }
      try #require(isDone())
    }

    /// The screen's own measures: the window is as large as that.
    var bounds: CGRect { window.bounds }

    func close() { window.isHidden = true }

    func resize(to size: CGSize) { window.frame.size = size }

    func begin(_ reason: MLNCameraChangeReason) {
      map.delegate?.mapView?(map, regionWillChangeWith: reason, animated: true)
    }

    func end(_ reason: MLNCameraChangeReason) {
      map.delegate?.mapView?(map, regionDidChangeWith: reason, animated: true)
    }

    /// A gesture of the person's, as the shared map hears of one: it begins, moves the map frame by frame, and ends.
    func gesture(_ reason: MLNCameraChangeReason = .gesturePan, steps: Int = 3, _ change: (MLNMapView) -> Void) async throws {
      begin(reason)
      for _ in 0..<steps {
        try await Task.sleep(for: .milliseconds(16))
        map.delegate?.mapViewRegionIsChanging?(map)
        change(map)
      }
      end(reason)
    }

    /// By points on the screen: the map gives its center within the edges it was last framed in.
    func pan(by points: CGSize, steps: Int = 3) async throws {
      try await gesture(steps: steps) { map in
        let next = map.convert(
          CGPoint(x: map.bounds.midX + points.width / CGFloat(steps), y: map.bounds.midY + points.height / CGFloat(steps)),
          toCoordinateFrom: map)
        map.setCenter(next, zoomLevel: map.zoomLevel, animated: false)
      }
    }

    /// Where the map stands, by two of its corners and its scale.
    var stand: [Double] {
      let one = map.convert(CGPoint(x: 10, y: 10), toCoordinateFrom: map)
      let other = map.convert(CGPoint(x: map.bounds.maxX - 10, y: map.bounds.maxY - 10), toCoordinateFrom: map)
      return [one.latitude, one.longitude, other.latitude, other.longitude, map.zoomLevel, map.direction, map.camera.pitch]
    }

    func isSame(_ one: [Double], _ other: [Double]) -> Bool { zip(one, other).allSatisfy { abs($0 - $1) < 1e-7 } }

    /// The middle of the view on screen, as the model reads it.
    var ground: WeatherRadarGround? { model.readRadarGround?() }

    func isHome(of place: WeatherPlace = R.austin) -> Bool {
      guard let ground else { return false }
      let home = WeatherRadarGround.Spot.home(for: place.coordinate, size: ground.size)
      return abs(ground.middle.latitude - place.coordinate.latitude) * ground.pointsPerDegree < 1.5
        && abs(ground.middle.longitude - place.coordinate.longitude) * ground.pointsPerDegree < 1.5
        && abs(ground.pointsPerDegree / home.pointsPerDegree - 1) < 0.005
    }
  }

  /// Runs with the setting for all maps as it is shipped, and puts it back.
  private func withNorthLocked<T>(_ isLocked: Bool, _ body: () async throws -> T) async throws -> T {
    let name = AppStorageKey.mapNorthLocked.rawValue
    let before = UserDefaults.standard.object(forKey: name)
    UserDefaults.standard.set(isLocked, forKey: name)
    defer { UserDefaults.standard.set(before, forKey: name) }
    return try await body()
  }

  /// Pictures of every size over Texas, sharp and wide, new and old.
  private static let held = [
    R.picture(), R.picture(R.middle, minutesOld: 20), R.picture(R.widest, minutesOld: 40), R.picture(R.houstonClosest, minutesOld: 3),
    R.picture(MeshWXRadarTile(south: 24, west: -104, zoom: 3), minutesOld: 25), R.picture(minutesOld: 27), R.picture(minutesOld: 42)
  ]

  @Test
  func `no camera move ever follows a pan or a zoom on the radar page`() async throws {
    let model = R.model(tiles: Self.held)
    model.openMap(.radar)
    let phone = try await Phone(model)
    defer { phone.close() }
    try await waitUntil("home") { phone.isHome() }
    try await Task.sleep(for: .milliseconds(700))

    let widths = [0.05, 0.2, 0.7, 1.2, 1.6, 2.5, 4, 7, 15, 60.0]
    for (index, width) in widths.enumerated() {
      let scale = Double(phone.map.bounds.width) / width
      // A pinch to this scale, a nudge, a pan over a line of the grid, and a flick with its drift.
      let gestures: [(String, () async throws -> Void)] = [
        ("a pinch", {
          try await phone.gesture(.gesturePinch) { map in
            map.setZoomLevel(map.zoomLevel + log2(scale / WeatherAlertMapView.pointsPerDegree(of: map)), animated: false)
          }
        }),
        ("a nudge", { try await phone.pan(by: CGSize(width: 14, height: -9)) }),
        ("a pan", { try await phone.pan(by: CGSize(width: index.isMultiple(of: 2) ? 160 : -170, height: 120)) }),
        ("a flick", { try await phone.pan(by: CGSize(width: -90, height: index.isMultiple(of: 2) ? -260 : 200), steps: 25) })
      ]
      for (name, gesture) in gestures {
        try await gesture()
        let (left, trips) = (phone.stand, model.mapTrip)
        for _ in 0..<6 {
          try await Task.sleep(for: .milliseconds(250))
          #expect(phone.isSame(phone.stand, left), "\(name) at \(width) degrees: the map moved by itself")
        }
        #expect(trips == nil && model.mapTrip == nil && !model.isRadarMoving)
        // The words are about where it was left.
        let shown = try #require(phone.ground)
        #expect(model.radarPage?.ground.middle == shown.middle, "\(name) at \(width) degrees")
      }
    }
    #expect(phone.sent == 0)
  }

  @Test
  func `from home to where the 1 degree patch is on offer and back, no camera moves and nothing is sent`() async throws {
    let model = R.model(tiles: Self.held, offersFine: true)
    model.openMap(.radar)
    let phone = try await Phone(model)
    defer { phone.close() }
    try await waitUntil("home") { phone.isHome() }
    try await Task.sleep(for: .milliseconds(700))
    let home = try #require(phone.ground).width
    for (width, isFine) in [(0.7, true), (home, false)] {
      let scale = Double(phone.map.bounds.width) / width
      try await phone.gesture(.gesturePinch) { map in
        map.setZoomLevel(map.zoomLevel + log2(scale / WeatherAlertMapView.pointsPerDegree(of: map)), animated: false)
      }
      let left = phone.stand
      for _ in 0..<4 {
        try await Task.sleep(for: .milliseconds(250))
        #expect(phone.isSame(phone.stand, left), "at \(width) degrees the map moved by itself")
      }
      #expect(model.mapTrip == nil && !model.isRadarMoving)
      #expect((model.radarPage?.aim.tile?.zoom == -1) == isFine, "at \(width) degrees")
    }
    #expect(phone.sent == 0)
  }

  @Test
  func `an arrival, opened details, Play and closing leave the map where a gesture left it`() async throws {
    let model = R.model(tiles: Self.held)
    model.openMap(.radar)
    let phone = try await Phone(model)
    defer { phone.close() }
    try await waitUntil("home") { phone.isHome() }
    for isMoved in [false, true] {
      if isMoved { try await phone.pan(by: CGSize(width: 60, height: 40)) }
      try await Task.sleep(for: .milliseconds(700))
      let left = phone.stand
      let steps: [(String, () -> Void)] = [
        ("an arrival", { model.land(R.build(tiles: Self.held + [R.picture(minutesOld: 1)]), isSelected: true) }),
        ("the details", { model.toggleRadarDetails() }), ("Play", { model.tapRadarPlay() }),
        ("folding them", { model.toggleRadarDetails() }), ("a refusal's longer line", { model.noteBlockedPull("x") })
      ]
      for (name, step) in steps {
        step()
        try await Task.sleep(for: .milliseconds(600))
        #expect(phone.isSame(phone.stand, left), "\(name), moved by hand: \(isMoved)")
      }
    }
    #expect(phone.sent == 0)
  }

  @Test
  func `the weather map follows the north setting and can be tilted`() async throws {
    for isLocked in [false, true] {
      try await withNorthLocked(isLocked) {
        let model = R.model()
        model.openMap(.radar)
        let phone = try await Phone(model)
        defer { phone.close() }
        #expect(phone.map.isRotateEnabled == !isLocked && phone.map.isPitchEnabled)
      }
    }
  }

  @Test
  func `a trip from a turned and tilted map ends north up, flat and at home, also during a drift`() async throws {
    try await withNorthLocked(false) {
      let model = R.model()
      model.openMap(.radar)
      let phone = try await Phone(model)
      defer { phone.close() }
      try await waitUntil("home") { phone.isHome() }
      func turnAway() async throws {
        try await phone.gesture(.gestureRotate, steps: 1) { map in
          let camera = map.camera
          camera.heading = 60
          camera.pitch = 35
          map.setCamera(camera, animated: false)
        }
        try await phone.pan(by: CGSize(width: 300, height: 100))
      }
      for drifts in [false, true] {
        try await turnAway()
        if drifts {
          phone.begin(.gesturePan)
          try await Task.sleep(for: .milliseconds(40))
          let left = phone.stand
          model.showRadarHome()
          try await Task.sleep(for: .milliseconds(300))
          #expect(phone.isSame(phone.stand, left), "it waits for the drift to end")
          // The words are those of the destination already.
          #expect(model.radarPage?.isPlaceInView == true)
          phone.end(.gesturePan)
        } else {
          try await Task.sleep(for: .milliseconds(500))
          model.showRadarHome()
        }
        try await waitUntil("home, drift: \(drifts)") { phone.isHome() && WeatherRadarMapLayer.isStraight(phone.map) }
        #expect(phone.map.camera.pitch < 1)
      }
      // Not held: in another size the same target is framed again.
      try await Task.sleep(for: .milliseconds(600))
      phone.resize(to: CGSize(width: 375, height: 700))
      try await Task.sleep(for: .milliseconds(200))
      try await waitUntil("home in the new size") { phone.isHome() && phone.ground?.size.width == 375 }
    }
  }

  @Test
  func `a map that comes back from under another screen stands as it was left`() async throws {
    try await withNorthLocked(false) {
      let model = R.model(tiles: Self.held)
      model.openMap(.radar)
      let phone = try await Phone(model)
      defer { phone.close() }
      try await waitUntil("home") { phone.isHome() }
      try await phone.pan(by: CGSize(width: 260, height: 60))
      try await phone.gesture(.gestureRotate, steps: 1) { map in
        let camera = map.camera
        camera.heading = 50
        camera.pitch = 30
        map.setCamera(camera, animated: false)
      }
      try await Task.sleep(for: .milliseconds(700))
      let (left, page) = (phone.stand, model.radarPage)
      #expect(!WeatherRadarMapLayer.isStraight(phone.map))
      phone.shell.isCovered = true
      try await waitUntil("a screen is over it") { phone.map.window == nil }
      try await Task.sleep(for: .milliseconds(700))
      phone.shell.isCovered = false
      try await waitUntil("it is back") { phone.map.window != nil }
      try await Task.sleep(for: .milliseconds(1500))
      #expect(phone.isSame(phone.stand, left), "\(left), \(phone.stand)")
      #expect(model.mapTrip == nil && model.radarPage?.spot == page?.spot && model.radarPage?.ground.spot == page?.ground.spot)
      // Still the person's: another size does not take it home.
      phone.resize(to: CGSize(width: 375, height: 700))
      try await Task.sleep(for: .milliseconds(1200))
      #expect(!phone.isHome() && !WeatherRadarMapLayer.isStraight(phone.map))
    }
  }

  @Test
  func `from the tap to the arrival the words and a tap on Get are about the destination`() async throws {
    try await withNorthLocked(false) {
      let model = R.model(tiles: Self.held)
      model.openMap(.radar)
      let phone = try await Phone(model)
      defer { phone.close() }
      try await waitUntil("home") { phone.isHome() }
      /// Watches until the map has long arrived.
      @MainActor func watch(_ name: String, _ goal: WeatherRadarGround.Spot) async throws {
        @MainActor func isGoal(_ ground: WeatherRadarGround?) -> Bool {
          guard let ground else { return false }
          let scale = goal.pointsPerDegree
          return abs(ground.middle.latitude - goal.middle.latitude) * scale < 3
            && abs(ground.middle.longitude - goal.middle.longitude) * scale < 3
            && abs(ground.pointsPerDegree / scale - 1) < 0.02
        }
        for look in 0..<120 {
          try await Task.sleep(for: .milliseconds(15))
          let aim = model.radarGroundAtTap
          #expect(isGoal(aim), "\(name): the tap, look \(look)")
          // The words follow in the background.
          let said = model.radarPage?.ground
          if look > 12 { #expect(isGoal(said), "\(name): the words, look \(look)") }
        }
        let shown = phone.ground
        #expect(isGoal(shown), "\(name): the map is there")
      }
      let size = try #require(phone.ground).size
      let home = WeatherRadarGround.Spot.home(for: R.austin.coordinate, size: size)
      try await phone.pan(by: CGSize(width: 300, height: 100))
      try await phone.gesture(.gestureRotate, steps: 1) { $0.setDirection(70, animated: false) }
      try await Task.sleep(for: .milliseconds(700))
      model.showRadarHome()
      try await watch("a turned map", home)
      // One trip after another.
      let east = try #require(model.radarPage?.ground.moved(.east))
      #expect(model.moveRadar(.east))
      try await Task.sleep(for: .milliseconds(90))
      model.showRadarHome()
      try await watch("a second trip", home)
      #expect(model.moveRadar(.east))
      try await watch("a move", east)
    }
  }

  @Test
  func `a touch that stops a trip on its way leaves the words about where it stopped`() async throws {
    let model = R.model()
    model.openMap(.radar)
    let phone = try await Phone(model)
    defer { phone.close() }
    try await waitUntil("home") { phone.isHome() }
    try await phone.pan(by: CGSize(width: 300, height: 100))
    try await Task.sleep(for: .milliseconds(700))
    let left = phone.stand
    model.showRadarHome()
    try await waitUntil("it is on its way") { !phone.isSame(phone.stand, left) }
    phone.map.touchesBegan([], with: nil)
    try await Task.sleep(for: .milliseconds(1300))
    let stopped = try #require(phone.ground)
    #expect(model.radarPage?.ground.middle == stopped.middle && model.radarGroundAtTap?.middle == stopped.middle)
  }

  @Test
  func `another room over the panel moves no map, and the page is about what is seen in it`() async throws {
    let model = R.model()
    model.openMap(.radar)
    let phone = try await Phone(model)
    defer { phone.close() }
    try await waitUntil("home") { phone.isHome() && model.radarPage != nil }
    try await Task.sleep(for: .milliseconds(1500))
    let (left, before) = (phone.stand, try #require(model.radarPage?.ground))
    phone.shell.size = .accessibility3
    try await waitUntil("the panel is higher") { (phone.ground?.size.height ?? 0) < before.size.height - 20 }
    try await waitUntil("the page follows") { model.radarPage?.ground.size == phone.ground?.size }
    // Longer than a view that has changed size waits before it frames anew.
    try await Task.sleep(for: .milliseconds(1500))
    #expect(phone.isSame(phone.stand, left), "\(left), \(phone.stand), \(phone.map.bounds)")
    #expect(model.radarPage?.ground.middle == phone.ground?.middle)
  }

  @Test
  func `X and a radar page opened over an alert leave the map where it is`() async throws {
    let tornado = try R.alert("TO.W")
    let model = R.model(tiles: Self.held, alert: tornado)
    model.openMap(.alert(tornado.identity))
    let phone = try await Phone(model)
    defer { phone.close() }
    try await Task.sleep(for: .milliseconds(1200))
    let left = phone.stand
    #expect(model.mapFocus == .alert(tornado.identity))
    // In the row of buttons under the bar. A tap beside them would be one on the map, which leaves the alert.
    let row = CGPoint(x: 175, y: phone.map.safeAreaInsets.top + 26)
    try await phone.tap(from: row, by: .zero, times: 1) { model.mapFocus == .radar }
    try await Task.sleep(for: .milliseconds(1200))
    #expect(phone.isSame(phone.stand, left), "opened: \(left), \(phone.stand)")
    // At the right of the panel's title. Two taps on the map over the panel would zoom it.
    let title = CGPoint(x: phone.bounds.width - 36, y: phone.bounds.height - 215)
    try await phone.tap(from: title, by: CGSize(width: 0, height: 4), times: 10) {
      model.mapFocus == .list
    }
    try await Task.sleep(for: .milliseconds(1200))
    #expect(phone.isSame(phone.stand, left), "closed: \(left), \(phone.stand)")
    #expect(phone.sent == 0)
  }

  @Test
  func `a touch during the turn drops the trip`() async throws {
    try await withNorthLocked(false) {
      let model = R.model()
      model.openMap(.radar)
      let phone = try await Phone(model)
      defer { phone.close() }
      try await waitUntil("home") { phone.isHome() }
      try await phone.pan(by: CGSize(width: 300, height: 100))
      try await phone.gesture(.gestureRotate, steps: 1) { $0.setDirection(120, animated: false) }
      try await Task.sleep(for: .milliseconds(500))
      model.showRadarHome()
      try await waitUntil("it turns") { abs(phone.map.direction - 120) > 1 }
      phone.map.touchesBegan([], with: nil)
      try await Task.sleep(for: .milliseconds(200))
      let left = phone.stand
      try await Task.sleep(for: .milliseconds(1200))
      #expect(phone.isSame(phone.stand, left) && !phone.isHome())
      #expect(model.radarPage?.isPlaceInView == false, "the words are about where it stopped")
    }
  }

  @Test
  func `a trip is not taken up after the person has let go`() async throws {
    let model = R.model()
    model.openMap(.radar)
    let phone = try await Phone(model)
    defer { phone.close() }
    try await waitUntil("home") { phone.isHome() }
    try await phone.pan(by: CGSize(width: 250, height: 0))
    try await Task.sleep(for: .milliseconds(500))
    // Home is tapped during a drift, and the finger comes down once more.
    phone.begin(.gesturePan)
    try await Task.sleep(for: .milliseconds(40))
    model.showRadarHome()
    try await Task.sleep(for: .milliseconds(80))
    phone.begin(.gesturePan)
    try await Task.sleep(for: .milliseconds(80))
    phone.end(.gesturePan)
    let left = phone.stand
    try await Task.sleep(for: .milliseconds(1200))
    #expect(phone.isSame(phone.stand, left) && !phone.isHome())
  }

  @Test
  func `the veil and the rain are on the map exactly while the radar page is open`() async throws {
    let model = R.model(tiles: Self.held)
    model.openMap()
    let phone = try await Phone(model)
    defer { phone.close() }
    guard phone.map.style != nil else { return }
    func layers() -> [String] {
      phone.map.style?.layers.map(\.identifier).filter { $0.hasPrefix("weather-radar") } ?? []
    }
    #expect(layers().isEmpty)
    model.tapRadarButton()
    try await waitUntil("the radar is on") { layers() == WeatherRadarMapLayer.ID.all }
    let names = try #require(phone.map.style?.layers.map(\.identifier))
    let radar = try #require(names.lastIndex { $0.hasPrefix("weather-radar") })
    #expect(names.indices.filter { names[$0].hasPrefix("overlay-") }.allSatisfy { $0 > radar })
    model.tapRadarButton()
    try await waitUntil("the radar is off") { layers().isEmpty }
    for focus in [WeatherMapFocus.states, .list] {
      model.showInPanel(focus)
      try await Task.sleep(for: .milliseconds(100))
      #expect(layers().isEmpty)
    }
  }
}
