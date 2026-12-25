@testable import MC1
import MC1Services
import MeshWX
import SwiftUI
import Testing
import UIKit

/// The radar page's panel as SwiftUI lays it out: the camera counts on a height that is worked out, so the header has
/// to be as high as that, with nothing blank in it (docs/MESHWX_UI.md §18.3).
@Suite("Weather radar panel layout", .serialized)
@MainActor
struct WeatherRadarPanelLayoutTests {
  typealias F = WeatherFormattingTests
  typealias R = WeatherRadarFixture

  private final class Measured {
    var header: CGFloat = 0
    var details: CGFloat = 0
    var rows = 0
  }

  /// The heights the panel reports, in a window of its own.
  private func measure(
    _ model: WeatherToolModel, width: CGFloat = 402, size: DynamicTypeSize = .large, isWide: Bool = false, isFolded: Bool = true
  ) async throws -> Measured {
    let measured = Measured()
    let screen = try #require(model.screen)
    let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
    let window = UIWindow(windowScene: scene)
    window.frame = CGRect(x: 0, y: 0, width: width, height: 786)
    window.rootViewController = UIHostingController(rootView: MeasuredPanel(
      screen: screen, isWide: isWide, isFolded: isFolded, width: width,
      onHeader: { measured.header = $0 }, onDetails: { measured.details = $0 }, onRows: { measured.rows = $0 }
    ).dynamicTypeSize(size))
    window.isHidden = false
    defer { window.isHidden = true }
    window.layoutIfNeeded()
    try await waitUntil("the header is laid out") { measured.header > 0 && measured.rows > 0 }
    return measured
  }

  private struct MeasuredPanel: View {
    let screen: WeatherPageScreen
    let isWide: Bool
    let isFolded: Bool
    let width: CGFloat
    let onHeader: (CGFloat) -> Void
    let onDetails: (CGFloat) -> Void
    let onRows: (Int) -> Void
    var onDrag: (CGFloat) -> Void = { _ in }
    var onRelease: () -> Void = {}
    var onDragEnd: () -> Void = {}

    var body: some View {
      ZStack {
        WeatherRadarRowMeter(source: screen.sourceName, width: width - 40, onRows: onRows)
        WeatherMapPanel(
          screen: screen, list: screen.mapList, isWide: isWide, isFolded: isFolded, onOpenNotifications: {},
          onHeaderSize: { onHeader($0.height) }, onDetailsSize: { onDetails($0.height) }, detailsBottom: 68, onDrag: onDrag,
          onRelease: { _ in onRelease() }, onDragEnd: onDragEnd, onShowRadar: {}, onCloseRadar: {}
        )
        .frame(width: width, height: 700, alignment: .top)
      }
    }
  }

  /// The page over Austin, with its words there.
  private func open(_ tiles: [WeatherStoredRadarTile]) async -> WeatherToolModel {
    let model = R.model(tiles: tiles)
    _ = await WeatherRadarHand.open(model)
    return model
  }

  @Test
  func `the header is as high as the camera counts on, at every text size below the accessibility ones`() async throws {
    for size in [DynamicTypeSize.xSmall, .large, .xxLarge, .xxxLarge] {
      for width: CGFloat in [375, 402, 440] {
        let measured = try await measure(open([]), width: width, size: size)
        let nominal = WeatherRadarPanelHeights.nominalHeader(rows: measured.rows, at: size)
        #expect(abs(measured.header - nominal) <= 3, "\(size) at \(width): \(measured.header), not \(nominal)")
      }
    }
  }

  @Test
  func `the header is one height without a picture, with one, and with an hour`() async throws {
    let hour = (0..<5).map { R.picture(minutesOld: UInt32($0) * 15) }
    var heights: [CGFloat] = []
    for tiles in [[], [R.picture()], [R.picture(wet: [])], hour] {
      heights.append(try await measure(open(tiles)).header)
    }
    #expect((heights.max() ?? 0) - (heights.min() ?? 0) <= 1, "\(heights)")
    // With the switch under it, all there is of the resting panel.
    #expect(abs((heights.first ?? 0) + WeatherMapView.switchHeight - 223) <= 2)
  }

  /// A weather radio that takes the ask, on a page over gray ground.
  private func asked(_ tiles: [WeatherStoredRadarTile] = []) async throws -> (WeatherToolModel, WeatherPendingRequest) {
    let model = await open(tiles)
    var sent: WeatherPendingRequest?
    model.clock = { F.now }
    model.sendStandIn = { request, bot in
      let entry = WeatherPendingRequest(request: request, botID: bot.botID, botPublicKey: bot.publicKey, sentAt: F.now)
      sent = entry
      return entry
    }
    await model.askRadar(on: try #require(model.screen))
    await model.radarRefreshed()
    return (model, try #require(sent))
  }

  @Test
  func `the button does not move through ask, answer and Up to date`() async throws {
    for width: CGFloat in [375, 402] {
      var heights = [try await measure(open([]), width: width).header]
      let (model, sent) = try await asked()
      #expect(model.screen?.radarAskLine?.isBusy == true)
      heights.append(try await measure(model, width: width).header)
      await model.settle(sent, outcome: .answered, states: { [:] }, pending: { [] })
      model.land(R.build(tiles: [R.picture(minutesOld: 1)]), isSelected: true)
      await model.radarRefreshed()
      #expect(model.radarPage?.aim.button == .upToDate)
      heights.append(try await measure(model, width: width).header)
      #expect((heights.max() ?? 0) - (heights.min() ?? 0) <= 1, "\(heights)")
    }
  }

  @Test
  func `a pan does not change the resting header, whatever it brings`() async throws {
    let tiles = [
      R.picture(minutesOld: 5, wet: [.light, .heavy]), R.picture(R.houstonClosest, minutesOld: 5, wet: []),
      R.picture(R.houstonMiddle, minutesOld: 50, wet: [.heavy])
    ]
    for width: CGFloat in [375, 402] {
      let model = R.model(tiles: tiles)
      let hand = await WeatherRadarHand.open(model)
      var heights = [try await measure(model, width: width).header]
      for (middle, across) in [(R.houston, 1.0), (R.houston, 2.5), (R.dallas, 1), (R.dallas, 12), (R.austin.coordinate, 1.4)] {
        await hand.pan(to: middle)
        await hand.zoom(to: across)
        heights.append(try await measure(model, width: width).header)
      }
      #expect((heights.max() ?? 0) - (heights.min() ?? 0) <= 1, "\(heights)")
    }
  }

  @Test
  func `a long outcome keeps its rows while the map goes away from its ground and back`() async throws {
    let outcomes: [WeatherRequestOutcome] = [.timedOut(botWasHeard: true), .notAvailable(.rateLimited)]
    for outcome in outcomes {
      for width: CGFloat in [375, 402] {
        let model = R.model()
        let hand = await WeatherRadarHand.open(model)
        let resting = try await measure(model, width: width).header
        var sent: WeatherPendingRequest?
        model.clock = { F.now }
        model.sendStandIn = { request, bot in
          let entry = WeatherPendingRequest(request: request, botID: bot.botID, botPublicKey: bot.publicKey, sentAt: F.now)
          sent = entry
          return entry
        }
        await model.askRadar(on: try #require(model.screen))
        await model.settle(try #require(sent), outcome: outcome, states: { [:] }, pending: { [] })
        await model.radarRefreshed()
        var heights = [try await measure(model, width: width).header]
        #expect(heights[0] > resting + 10, "it takes a second row")
        for middle in [R.houston, R.dallas, R.austin.coordinate] {
          hand.drag(over: middle)
          heights.append(try await measure(model, width: width).header)
          await hand.rest()
          heights.append(try await measure(model, width: width).header)
        }
        #expect((heights.max() ?? 0) - (heights.min() ?? 0) <= 1, "\(outcome) at \(width): \(heights)")
      }
    }
  }

  /// The strings are read once in the phone's language, so the other tables are measured here by their words.
  @Test
  func `in every language the button's words are on one line, and what a pan brings keeps to the room under it`() throws {
    let font = UIFont.preferredFont(
      forTextStyle: .footnote, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large))
    let title = UIFont.systemFont(ofSize: 17, weight: .semibold)
    func rows(_ text: String, _ width: CGFloat) -> Int {
      let box = (text as NSString).boundingRect(
        with: CGSize(width: width, height: 1000), options: .usesLineFragmentOrigin, attributes: [.font: font], context: nil)
      return Int((box.height / font.lineHeight).rounded())
    }
    for language in ["de", "en", "es", "fr", "it", "nl", "pl", "pt", "ru", "uk", "zh-Hans"] {
      let bundle = try #require(Bundle.main.url(forResource: language, withExtension: "lproj").flatMap(Bundle.init(url:)))
      func text(_ key: String, _ values: CVarArg...) -> String {
        String(format: bundle.localizedString(forKey: "weather.radar." + key, value: nil, table: "Weather"), arguments: values)
      }
      let town = "San Antonio"
      let dry = text("here.dry", town)
      let brought = [
        dry + " " + text("nearest", "123 mi", "NNW"), dry + " " + text("area.none"), text("here.moderate", town),
        text("area.noneKnown"), text("area.little"), text("area.light"), text("area.moderate"), text("area.heavy"),
        text("area.heavySpot"), text("farOut"), text("someOld"), text("wider"), text("elsewhere.pending", town)
      ]
      for width: CGFloat in [375, 402, 440] {
        let kept = rows(text("get.tap", "WX-AUS"), width - 40)
        for line in brought { #expect(rows(line, width - 40) <= kept, "\(language) at \(width): \(line)") }
        let packet = bundle.localizedString(forKey: "weather.areaMap.packetsOne", value: nil, table: "Weather")
        let cost = (packet as NSString).size(withAttributes: [.font: font]).width
        for key in ["get.here", "get.sharper", "get.newer", "get.zoomIn", "get.upToDate"] {
          let words = (text(key) as NSString).size(withAttributes: [.font: title]).width
          // The button's margins, and for those that cost something the packet and the spinner.
          let taken = 40 + 32 + (key == "get.zoomIn" || key == "get.upToDate" ? 0 : cost + 24 + 28)
          #expect(words * 0.7 <= width - taken, "\(language) at \(width): \(text(key))")
        }
      }
    }
  }

  @Test
  func `where Tap to ask takes two rows, a shorter line leaves the button where it is`() async throws {
    let asking = try await measure(open([]), width: 300)
    let short = try await measure(open([R.picture(wet: [])]), width: 300)
    #expect(asking.rows == 2 && abs(asking.header - short.header) <= 1, "\(asking.header), \(short.header)")
    #expect(abs(asking.header - WeatherRadarPanelHeights.nominalHeader(rows: 2, at: .large)) <= 3)
  }

  @Test
  func `the details are measured while folded, at least the key and the note`() async throws {
    for size in [DynamicTypeSize.large, .accessibility3] {
      let folded = try await measure(open([R.picture()]), size: size).details
      let shown = try await measure(open([R.picture()]), size: size, isFolded: false).details
      #expect(folded > 80 && abs(folded - shown) <= 1, "\(size): \(folded), \(shown)")
    }
  }

  /// The panel with nothing held, under a finger. `sent` counts the asks.
  @MainActor
  private final class Touched {
    private(set) var sent = 0
    /// How far the panel is held off its height, as the map keeps it, and how often it was let go.
    private(set) var drag: CGFloat = 0
    private(set) var releases = 0
    private(set) var ends = 0
    let finger: TestFinger
    private let window: UIWindow

    init(_ model: WeatherToolModel, size: DynamicTypeSize, isWide: Bool, isFolded: Bool? = nil) async throws {
      let screen = try #require(model.screen)
      let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
      window = UIWindow(windowScene: scene)
      window.frame = CGRect(x: 0, y: 0, width: 402, height: 786)
      finger = try #require(TestFinger(window))
      var header: CGFloat = 0
      window.rootViewController = UIHostingController(rootView: MeasuredPanel(
        screen: screen, isWide: isWide, isFolded: isFolded ?? !isWide, width: 402, onHeader: { header = $0 }, onDetails: { _ in },
        onRows: { _ in }, onDrag: { [unowned self] in drag = $0 }, onRelease: { [unowned self] in releases += 1 },
        onDragEnd: { [unowned self] in ends += 1 }
      ).dynamicTypeSize(size))
      window.makeKeyAndVisible()
      model.sendProbe = { [unowned self] _ in sent += 1 }
      try await waitUntil("the header is laid out") { header > 0 }
      try await Task.sleep(for: .milliseconds(200))
    }

    func close() { window.isHidden = true }
  }

  @Test
  func `a drag that the system takes away is over too, and is no release`() async throws {
    let panel = try await Touched(open([R.picture()]), size: .large, isWide: false)
    defer { panel.close() }
    // On the title, wherever in it the finger comes down.
    let title = CGPoint(x: 100, y: 125)
    try await panel.finger.swipe(from: title, by: CGSize(width: 0, height: -60), isCancelled: true)
    try await waitUntil("the drag is over") { panel.ends > 0 }
    #expect(panel.drag > 20 && panel.releases == 0)
    try await panel.finger.swipe(from: title, by: CGSize(width: 0, height: -60))
    try await waitUntil("the panel is let go") { panel.releases == 1 }
  }

  /// In the layouts where nothing else takes the touch from the button too.
  @Test
  func `a swipe that begins on the Get button sends nothing, and the next tap does`() async throws {
    for (name, size, isWide) in [
      ("the largest text", DynamicTypeSize.accessibility3, false), ("at the side", .large, true), ("at the foot", .large, false)
    ] {
      // Where the button is: taps from the top down until one asks.
      let probe = try await Touched(open([]), size: size, isWide: isWide)
      var y: CGFloat = 40
      while probe.sent == 0, y < 600 {
        y += 8
        try await probe.finger.swipe(from: CGPoint(x: 150, y: y), by: .zero)
        try await Task.sleep(for: .milliseconds(30))
      }
      probe.close()
      try #require(probe.sent == 1, "\(name): no button")

      let onButton = CGPoint(x: 150, y: y + 20)
      for way in [CGSize(width: 0, height: -18), CGSize(width: 0, height: 15), CGSize(width: 90, height: 0)] {
        let panel = try await Touched(open([]), size: size, isWide: isWide)
        defer { panel.close() }
        try await panel.finger.swipe(from: onButton, by: way)
        try await Task.sleep(for: .milliseconds(200))
        #expect(panel.sent == 0, "\(name): \(way)")
        try await panel.finger.swipe(from: onButton, by: .zero)
        try await waitUntil("\(name): the tap asks") { panel.sent == 1 }
      }
    }
  }

  @Test
  func `a swipe that begins on the ask for the last hour sends nothing`() async throws {
    let probe = try await Touched(open([R.picture()]), size: .large, isWide: true)
    var y: CGFloat = 230
    while probe.sent == 0, y < 700 {
      y += 6
      try await probe.finger.swipe(from: CGPoint(x: 80, y: y), by: .zero)
      try await Task.sleep(for: .milliseconds(30))
    }
    probe.close()
    try #require(probe.sent == 1, "no button")
    for way in [CGSize(width: 0, height: -14), CGSize(width: 60, height: 0)] {
      let panel = try await Touched(open([R.picture()]), size: .large, isWide: true)
      defer { panel.close() }
      try await panel.finger.swipe(from: CGPoint(x: 80, y: y + 4), by: way)
      try await Task.sleep(for: .milliseconds(200))
      #expect(panel.sent == 0, "\(way)")
      try await panel.finger.swipe(from: CGPoint(x: 80, y: y + 4), by: .zero)
      try await waitUntil("the tap asks") { panel.sent == 1 }
    }
  }

  @Test
  func `a swipe that begins on the ask for the last hour in the open details sends nothing either`() async throws {
    let probe = try await Touched(open([R.picture()]), size: .large, isWide: false, isFolded: false)
    var y: CGFloat = 250
    while probe.sent == 0, y < 700 {
      y += 6
      try await probe.finger.swipe(from: CGPoint(x: 80, y: y), by: .zero)
      try await Task.sleep(for: .milliseconds(30))
    }
    probe.close()
    try #require(probe.sent == 1, "no button")
    for way in [CGSize(width: 0, height: -14), CGSize(width: 0, height: 14), CGSize(width: 60, height: 0)] {
      let panel = try await Touched(open([R.picture()]), size: .large, isWide: false, isFolded: false)
      defer { panel.close() }
      try await panel.finger.swipe(from: CGPoint(x: 80, y: y + 4), by: way)
      try await Task.sleep(for: .milliseconds(200))
      #expect(panel.sent == 0, "\(way)")
    }
  }

  @Test
  func `at the largest text the whole header is measured, however high`() async throws {
    let large = try await measure(open([]), size: .accessibility5).header
    #expect(large > 300)
  }
}

/// A finger on the simulator's screen, made with UIKit's own private calls, since SwiftUI's buttons can be pressed in
/// no other way from a hosted test.
@MainActor
final class TestFinger {
  private let window: UIWindow
  private var touch = UITouch()
  private let event: UIEvent

  init?(_ window: UIWindow) {
    let selector = NSSelectorFromString("_touchesEvent")
    guard UIApplication.shared.responds(to: selector),
          let event = UIApplication.shared.perform(selector)?.takeUnretainedValue() as? UIEvent else { return nil }
    self.window = window
    self.event = event
  }

  func swipe(from start: CGPoint, by way: CGSize, isCancelled: Bool = false) async throws {
    touch = UITouch()
    send(.began, at: start)
    for step in 1...6 where way != .zero {
      try await Task.sleep(for: .milliseconds(16))
      let part = CGFloat(step) / 6
      send(.moved, at: CGPoint(x: start.x + way.width * part, y: start.y + way.height * part))
    }
    try await Task.sleep(for: .milliseconds(60))
    send(isCancelled ? .cancelled : .ended, at: CGPoint(x: start.x + way.width, y: start.y + way.height))
  }

  /// The point is in the window for every view, also inside a scroll view.
  private static func responder(at point: CGPoint, in view: UIView) -> AnyObject? {
    typealias Make = @convention(c) (AnyObject, Selector, CGPoint, CGFloat) -> Unmanaged<AnyObject>?
    let make = NSSelectorFromString("contextWithPoint:radius:")
    let test = NSSelectorFromString("_hitTestWithContext:")
    guard let kind = NSClassFromString("_UIHitTestContext"), let method = class_getClassMethod(kind, make),
          view.responds(to: test) else { return nil }
    let context = unsafeBitCast(method_getImplementation(method), to: Make.self)(kind, make, point, 0)
    return view.perform(test, with: context?.takeUnretainedValue())?.takeUnretainedValue()
  }

  /// What the digitizer reports, without which UIKit drops the touch.
  private static func hidEvent(_ phase: UITouch.Phase, at point: CGPoint) -> AnyObject? {
    typealias Hand = @convention(c) (
      CFAllocator?, UInt64, UInt32, UInt32, UInt32, UInt32, UInt32, Double, Double, Double, Double, Double, Bool, Bool, UInt32
    ) -> Unmanaged<AnyObject>?
    typealias Finger = @convention(c) (
      CFAllocator?, UInt64, UInt32, UInt32, UInt32, Double, Double, Double, Double, Double, Double, Double, Double, Double, Double,
      Bool, Bool, UInt32
    ) -> Unmanaged<AnyObject>?
    typealias Append = @convention(c) (AnyObject, AnyObject, UInt32) -> Void
    typealias SetInteger = @convention(c) (AnyObject, UInt32, Int) -> Void
    let kit = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_NOW)
    guard let makeHand = dlsym(kit, "IOHIDEventCreateDigitizerEvent"),
          let makeFinger = dlsym(kit, "IOHIDEventCreateDigitizerFingerEventWithQuality"),
          let append = dlsym(kit, "IOHIDEventAppendEvent"), let setInteger = dlsym(kit, "IOHIDEventSetIntegerValue")
    else { return nil }
    let now = mach_absolute_time()
    let isDown = phase != .ended && phase != .cancelled
    let hand = unsafeBitCast(makeHand, to: Hand.self)(nil, now, 3, 0, 0, 2, 0, 0, 0, 0, 0, 0, false, true, 0)?.takeRetainedValue()
    let finger = unsafeBitCast(makeFinger, to: Finger.self)(
      nil, now, 1, 2, phase == .moved ? 4 : 3, point.x, point.y, 0, 0, 0, 5, 5, 1, 1, 1, isDown, isDown, 0
    )?.takeRetainedValue()
    guard let hand, let finger else { return nil }
    let isDisplayIntegrated: UInt32 = 0xB0019
    unsafeBitCast(setInteger, to: SetInteger.self)(hand, isDisplayIntegrated, 1)
    unsafeBitCast(setInteger, to: SetInteger.self)(finger, isDisplayIntegrated, 1)
    unsafeBitCast(append, to: Append.self)(hand, finger, 0)
    return hand
  }

  private func send(_ phase: UITouch.Phase, at point: CGPoint) {
    typealias Point = @convention(c) (NSObject, Selector, CGPoint, Bool) -> Void
    typealias Number = @convention(c) (NSObject, Selector, Int) -> Void
    typealias Object = @convention(c) (NSObject, Selector, AnyObject?) -> Void
    typealias Time = @convention(c) (NSObject, Selector, TimeInterval) -> Void
    typealias Bit = @convention(c) (NSObject, Selector, Bool) -> Void
    typealias Flag = @convention(c) (NSObject, Selector, AnyObject, Bool) -> Void
    func call<T>(_ object: NSObject, _ name: String, as _: T.Type) -> (T, Selector)? {
      let selector = NSSelectorFromString(name)
      guard object.responds(to: selector) else {
        Issue.record("UIKit has no \(name)")
        return nil
      }
      return (unsafeBitCast(object.method(for: selector), to: T.self), selector)
    }
    if phase == .began {
      if let (set, name) = call(touch, "setWindow:", as: Object.self) { set(touch, name, window) }
      if let (set, name) = call(touch, "setTapCount:", as: Number.self) { set(touch, name, 1) }
    }
    if let (set, name) = call(touch, "_setLocationInWindow:resetPrevious:", as: Point.self) { set(touch, name, point, phase == .began) }
    if phase == .began {
      let view = window.hitTest(point, with: nil)
      if let (set, name) = call(touch, "setView:", as: Object.self) { set(touch, name, view) }
      if let (set, name) = call(touch, "_setIsFirstTouchForView:", as: Bit.self) { set(touch, name, true) }
      // The part of SwiftUI's view that takes the touch, which is no view.
      if let responder = view.flatMap({ Self.responder(at: point, in: $0) }),
         let (set, name) = call(touch, "_setResponder:", as: Object.self) { set(touch, name, responder) }
    }
    if let (set, name) = call(touch, "setPhase:", as: Number.self) { set(touch, name, phase.rawValue) }
    if let (set, name) = call(touch, "setTimestamp:", as: Time.self) { set(touch, name, ProcessInfo.processInfo.systemUptime) }
    event.perform(NSSelectorFromString("_clearTouches"))
    if let hid = Self.hidEvent(phase, at: point) {
      if let (set, name) = call(event, "_setHIDEvent:", as: Object.self) { set(event, name, hid) }
      if let (set, name) = call(touch, "_setHidEvent:", as: Object.self) { set(touch, name, hid) }
    }
    if let (add, name) = call(event, "_addTouch:forDelayedDelivery:", as: Flag.self) { add(event, name, touch, false) }
    UIApplication.shared.sendEvent(event)
  }
}
