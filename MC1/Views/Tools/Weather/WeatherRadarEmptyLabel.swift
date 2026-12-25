import MC1Services
import MeshWX
import SwiftUI

/// The words in the radar's square while there is nothing in it to see (docs/MESHWX_UI.md §18.2): clear ground
/// alone does not say whether it is dry or nothing is known of it.
///
/// It stands over the ground it speaks of, worked out from the map at rest, so it is not there while the map
/// moves, nor on a map that is turned or tilted. The panel's header says the same to VoiceOver.
struct WeatherRadarEmptyLabel: View {
  let screen: WeatherPageScreen
  @Binding var watch: WeatherMapRestWatch
  let fitPadding: UIEdgeInsets
  /// The map is not on its way to something the app frames.
  let isAtRest: Bool

  @State private var size = CGSize.zero

  var body: some View {
    GeometryReader { proxy in
      if let shown {
        let spot = Self.spot(for: size, over: shown.ground, in: shown.room)
        Text(shown.text)
          .font(.subheadline)
          .lineLimit(1)
          .fixedSize()
          .padding(.horizontal, 14)
          .padding(.vertical, 8)
          .liquidGlass(in: .capsule)
          .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
          .opacity(spot == nil ? 0 : 1)
          // The room ends where the padding at the right and at the foot begins.
          .position(
            x: proxy.size.width - fitPadding.right - shown.room.width / 2 + (spot?.x ?? 0),
            y: proxy.size.height - fitPadding.bottom - shown.room.height / 2 + (spot?.y ?? 0)
          )
          .accessibilityIdentifier("weather.radar.label")
      }
    }
    .ignoresSafeArea()
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }

  private var shown: (text: String, ground: WeatherRadarRectangle, room: WeatherRadarRoom)? {
    let model = screen.model
    guard model.mapShowsRadar, isAtRest, !model.radarMotion.isMoving, let page = screen.radarPage,
          model.radarPlayer.position(in: page.loop) == nil,
          let label = page.emptyLabel, let ground = page.emptyLabelGround.first,
          !watch.isMoving, let room = watch.room(for: fitPadding), room.isNorthUp else { return nil }
    let text = WeatherCopy.radarEmptyLabel(
      label, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
    return (text, ground, room)
  }

  /// What a label leaves free on its ground, both sides together.
  static let clearance = 16.0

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
