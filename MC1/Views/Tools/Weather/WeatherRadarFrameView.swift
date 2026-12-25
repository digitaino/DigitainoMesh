import MC1Services
import MeshWX
import SwiftUI

/// Where the frame of the radar page stands on the screen, and what stands in it (docs/MESHWX_UI.md §18.2).
///
/// The frame is worked out from the square and the room alone, by the arithmetic the map frames the same square
/// with (`WeatherMapBounds.around(_:room:)`), so it is there also while the map is on its way.
enum WeatherRadarFrame {
  /// How far the square on the map may be from its frame, in points on any side.
  static let tolerance = 2.0

  /// The frame, in the middle of the room and never larger than it. Nil when the room is too small for one.
  static func rect(_ target: WeatherMapTarget, in room: CGRect) -> CGRect? {
    guard let size = WeatherRadarFit.frame(
      of: target.square, width: room.width, height: room.height, farScale: target.farScale
    ) else { return nil }
    return CGRect(
      x: room.midX - size.width / 2, y: room.midY - size.height / 2, width: size.width, height: size.height
    )
  }

  /// Where the square lies on a map at rest.
  ///
  /// - Parameter seen: that map, in the same room.
  static func ground(_ square: MeshWXRadarTile, seen: WeatherRadarRoom, in room: CGRect) -> CGRect {
    // The map counts its longitudes on past the date line.
    let turns = (((square.west + square.east) / 2 - seen.middle.longitude) / 360).rounded() * 360
    let left = (square.west - turns - seen.middle.longitude) * seen.pointsPerDegree
    // As the frame is worked out, which ends where the map does.
    let up = WeatherRadarFit.mercator(seen.middle.latitude)
    let top = (up - WeatherRadarFit.mercator(square.north)) * seen.pointsPerDegree
    let bottom = (up - WeatherRadarFit.mercator(square.south)) * seen.pointsPerDegree
    return CGRect(
      x: room.midX + left, y: room.midY + top, width: square.spanDegrees * seen.pointsPerDegree, height: bottom - top
    )
  }

  /// Whether the square on the map fills its frame. Nil when there is no frame, or the map was last seen in a
  /// room of another size.
  static func isFramed(_ target: WeatherMapTarget, seen: WeatherRadarRoom, in room: CGRect) -> Bool? {
    guard let frame = rect(target, in: room), abs(seen.width - room.width) < 1, abs(seen.height - room.height) < 1
    else { return nil }
    let ground = ground(target.square, seen: seen, in: room)
    let off = [
      frame.minX - ground.minX, frame.maxX - ground.maxX, frame.minY - ground.minY, frame.maxY - ground.maxY
    ]
    return off.allSatisfy { abs($0) <= tolerance }
  }

  /// The frame to draw in each phase: it keeps its place and size until the map sets out for the square, but
  /// for a map that is far out, where the size is the one the map is at already.
  ///
  /// - Parameter last: the one drawn before.
  static func shown(
    _ target: WeatherMapTarget, phase: WeatherRadarMotion.Phase, seen: WeatherRadarRoom?, in room: CGRect, last: CGRect?
  ) -> CGRect? {
    let frame = rect(target, in: room)
    switch phase {
    case .moving:
      return last ?? frame
    case .waiting:
      guard let last, let frame, target.farScale != nil else { return last ?? frame }
      return CGRect(
        x: last.midX - frame.width / 2, y: last.midY - frame.height / 2, width: frame.width, height: frame.height
      )
    case .gliding:
      return frame
    case .still:
      // At the edge of the map's world the square cannot come into the middle. It has its size there, or is whole in
      // the room. Any other is on a map that has not come to it, and could fill the screen: the frame then stays in
      // the middle, where it is seen.
      guard let frame, let seen, isFramed(target, seen: seen, in: room) == false else { return frame }
      let ground = ground(target.square, seen: seen, in: room)
      let isSized = abs(ground.width - frame.width) <= tolerance && abs(ground.height - frame.height) <= tolerance
      return isSized || room.contains(ground) ? ground : frame
    }
  }

  // MARK: - The dimming

  /// How dark the ground outside the frame is, by what the map under it looks like.
  static func dimming(style: MapStyleSelection, isDarkBasemap: Bool) -> Double {
    if isDarkBasemap { return 0.5 }
    return switch style {
    case .satellite: 0.45
    case .standard, .topo: 0.35
    }
  }

  // MARK: - The label

  /// What a label leaves free on its ground, both sides together.
  static let clearance = 16.0
  /// The place's dot this near the middle of the frame sends the label below it.
  static let dotReach = 40.0

  /// The middle of the label. Nil when it is not to be drawn: before it is measured, and when it is about a
  /// part of the square that has no room for it.
  ///
  /// - Parameters:
  ///   - part: the ground without a picture, for the label that is about that part alone.
  ///   - place: where the map draws a dot.
  static func labelSpot(
    for size: CGSize, part: WeatherRadarRectangle?, place: MeshWXCoordinate?, square: MeshWXRadarTile,
    frame: CGRect, room: CGRect
  ) -> CGPoint? {
    guard size.width > 0, size.height > 0, frame.width > 0 else { return nil }
    let framed = WeatherRadarRoom(
      width: frame.width, height: frame.height, pointsPerDegree: frame.width / square.spanDegrees,
      middle: WeatherRadarFit.middle(of: square)
    )
    if let part {
      return spot(for: size, over: part, in: framed).map { CGPoint(x: frame.midX + $0.x, y: frame.midY + $0.y) }
    }
    let middle = CGPoint(x: frame.midX, y: frame.midY)
    guard frame.width >= size.width + clearance, frame.height >= size.height + clearance else {
      let under = CGPoint(x: frame.midX, y: frame.maxY + 12 + size.height / 2)
      // A frame as high as the room has the panel under it.
      return under.y + size.height / 2 <= room.maxY ? under : middle
    }
    guard let place else { return middle }
    let east = place.longitude - framed.middle.longitude
    let across = (east - (east / 360).rounded() * 360) * framed.pointsPerDegree
    let down = (WeatherMapMercator.up(framed.middle.latitude) - WeatherMapMercator.up(place.latitude)) * framed.pointsPerDegree
    guard hypot(across, down) <= dotReach else { return middle }
    let lowest = frame.maxY - (clearance + size.height) / 2
    return CGPoint(x: frame.midX, y: min(frame.minY + frame.height * 0.72, lowest))
  }

  /// The middle of the part of the ground that is inside the room, in points right of and below the middle of
  /// the room. Nil when a label of this size does not fit there: it never crosses an edge of its ground.
  static func spot(for size: CGSize, over ground: WeatherRadarRectangle, in room: WeatherRadarRoom) -> CGPoint? {
    guard size.width > 0, size.height > 0, room.pointsPerDegree > 0 else { return nil }
    // The map counts its longitudes on past the date line.
    let turns = (((ground.west + ground.east) / 2 - room.middle.longitude) / 360).rounded() * 360
    func across(_ longitude: Double) -> Double {
      (longitude - turns - room.middle.longitude) * room.pointsPerDegree
    }
    let up = WeatherMapMercator.up(room.middle.latitude)
    func down(_ latitude: Double) -> Double {
      (up - WeatherMapMercator.up(latitude)) * room.pointsPerDegree
    }
    let left = max(across(ground.west), -room.width / 2)
    let right = min(across(ground.east), room.width / 2)
    let top = max(down(ground.north), -room.height / 2)
    let bottom = min(down(ground.south), room.height / 2)
    guard right - left >= size.width + clearance, bottom - top >= size.height + clearance else { return nil }
    return CGPoint(x: (left + right) / 2, y: (top + bottom) / 2)
  }
}

/// The frame of the radar page: the area the page gets radar for, with the ground outside it dimmed, and the
/// words for clear ground in it (docs/MESHWX_UI.md §18.2).
///
/// It belongs to the screen and not to the map, so no gesture can take it away; the map moves under it. It is
/// faint until the map is still, so a bright frame always shows what a tap on the Get button brings. The panel's
/// header says the same to VoiceOver.
struct WeatherRadarFrameView: View {
  @Environment(\.appState) private var appState
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.mapColorSchemePreference) private var mapColorSchemePreference
  @Environment(\.colorScheme) private var colorScheme

  @AppStorage(AppStorageKey.mapStyleSelection.rawValue)
  private var mapStyleSelection: MapStyleSelection = .standard

  let screen: WeatherPageScreen
  let target: WeatherMapTarget
  let course: WeatherRadarCourse
  @Binding var watch: WeatherMapRestWatch

  /// The frame as it is drawn, kept while the map is under the person's finger.
  @State private var last: CGRect?
  @State private var labelSize = CGSize.zero

  private var phase: WeatherRadarMotion.Phase { screen.model.radarMotion.phase }

  var body: some View {
    let frame = WeatherRadarFrame.shown(
      target, phase: phase, seen: watch.room(for: course.padding), in: course.room, last: last
    )
    let isStill = phase == .still
    let isGoing = phase == .still || phase == .gliding
    ZStack {
      if let frame {
        WeatherRadarOutside(frame: frame)
          .fill(.black.opacity(dimming), style: FillStyle(eoFill: true))
          .opacity(isStill ? 1 : 0.5)
        lines(frame, isStill: isStill)
      }
      if isStill, let frame, let words {
        label(words, in: frame)
          .transition(.opacity)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .animation(reduceMotion || !isGoing ? nil : .easeInOut(duration: 0.25), value: frame)
    .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: isStill)
    .onChange(of: frame, initial: true) { _, frame in last = frame }
    .ignoresSafeArea()
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }

  private var dimming: Double {
    let isDark = resolvedMapIsDark(preference: mapColorSchemePreference, colorScheme: colorScheme)
    return WeatherRadarFrame.dimming(
      style: mapStyleSelection,
      isDarkBasemap: mapStyleSelection.usesDarkBasemap(
        isDarkMode: isDark, isOffline: !appState.offlineMapService.isNetworkAvailable
      )
    )
  }

  /// White, with a black edge that shows it on light ground and over the rain.
  private func lines(_ frame: CGRect, isStill: Bool) -> some View {
    let corners = WeatherRadarCorners(frame: frame)
    return ZStack {
      ZStack {
        WeatherRadarOutline(frame: frame).stroke(.black, lineWidth: 5)
        corners.stroke(.black, lineWidth: 7).opacity(isStill ? 1 : 0)
      }
      // As one shape: where the two meet it is no darker.
      .compositingGroup()
      .opacity(0.6)
      WeatherRadarOutline(frame: frame).stroke(.white, lineWidth: 3)
      corners.stroke(.white, lineWidth: 5).opacity(isStill ? 1 : 0)
    }
    .opacity(isStill ? 1 : 0.5)
  }

  private func label(_ words: (text: String, part: WeatherRadarRectangle?), in frame: CGRect) -> some View {
    let spot = WeatherRadarFrame.labelSpot(
      for: labelSize, part: words.part, place: screen.place?.coordinate, square: target.square, frame: frame,
      room: course.room
    )
    return Text(words.text)
      .font(.subheadline)
      .lineLimit(1)
      .fixedSize()
      .padding(.horizontal, 14)
      .padding(.vertical, 8)
      .liquidGlass(in: .capsule)
      // It stops growing where the buttons over the map do, or it would cover the frame.
      .dynamicTypeSize(...DynamicTypeSize.xxLarge)
      .onGeometryChange(for: CGSize.self) { $0.size } action: { labelSize = $0 }
      .opacity(spot == nil ? 0 : 1)
      .position(spot ?? CGPoint(x: frame.midX, y: frame.midY))
      .accessibilityIdentifier("weather.radar.label")
  }

  /// The words, and the ground they are about when that is only a part of the square. None over an older picture
  /// of the loop: they are about the newest.
  private var words: (text: String, part: WeatherRadarRectangle?)? {
    guard let page = screen.radarPage, screen.model.radarPlayer.position(in: page.loop) == nil,
          let label = page.emptyLabel else { return nil }
    let text = WeatherCopy.radarEmptyLabel(
      label, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )
    guard label == .partMissing else { return (text, nil) }
    return page.emptyLabelGround.first.map { (text, $0) }
  }
}

/// Everything but the frame, to be filled by the even-odd rule.
private struct WeatherRadarOutside: Shape {
  var frame: CGRect

  var animatableData: CGRect.AnimatableData {
    get { frame.animatableData }
    set { frame.animatableData = newValue }
  }

  func path(in rect: CGRect) -> Path {
    var path = Path(rect)
    path.addRect(frame)
    return path
  }
}

private struct WeatherRadarOutline: Shape {
  var frame: CGRect

  var animatableData: CGRect.AnimatableData {
    get { frame.animatableData }
    set { frame.animatableData = newValue }
  }

  func path(in _: CGRect) -> Path { Path(frame) }
}

/// The four corners of the frame. A very small one has none.
private struct WeatherRadarCorners: Shape {
  var frame: CGRect

  var animatableData: CGRect.AnimatableData {
    get { frame.animatableData }
    set { frame.animatableData = newValue }
  }

  func path(in _: CGRect) -> Path {
    var path = Path()
    guard frame.width >= 60 else { return path }
    let arm = min(frame.width < 100 ? 12 : 24, frame.height / 2)
    for (x, right) in [(frame.minX, 1.0), (frame.maxX, -1.0)] {
      for (y, down) in [(frame.minY, 1.0), (frame.maxY, -1.0)] {
        path.move(to: CGPoint(x: x + arm * right, y: y))
        path.addLine(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: x, y: y + arm * down))
      }
    }
    return path
  }
}
