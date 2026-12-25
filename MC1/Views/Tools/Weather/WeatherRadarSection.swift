import MC1Services
import MeshWX
import SwiftUI

/// The Radar section of a place page (docs/MESHWX_UI.md §18, §21): one quiet row, and a map only
/// when there is something on it to look at. The map used to stand above the forecast whatever it
/// showed, which was mostly nothing.
///
/// A place with no coordinate has no section at all, because a tile is decided by a coordinate and
/// by nothing else. The map here is a **still**: the whole row opens the Map's radar page at the
/// place, where the map moves and zooms. The ask is for that square, the place's own,
/// whatever ground the picture in the still was made for.
struct WeatherRadarSection: View {
  @Environment(\.appTheme) private var theme

  /// The page this radar answers for, so the square, the place named in the sentences and the
  /// radio asked are that page's (docs/MESHWX_UI.md §13).
  let screen: WeatherPageScreen
  /// The tool's map with the radar on it.
  let onOpen: () -> Void

  @State private var drawing = WeatherMapDrawing()
  /// Compact height is a landscape iPhone, where a full-width square is twice the screen.
  @Environment(\.verticalSizeClass) private var verticalSizeClass

  var body: some View {
    switch screen.radar {
    case .noCoordinate:
      // No section at all. Not an empty card: there is nothing to ask for and nothing to say.
      EmptyView()
    case .missing:
      row(title: L10n.Weather.Weather.Radar.noneRecent, detail: nil)
    case let .held(picture):
      if Self.isWorthDrawing(screen) { heldSection(picture) } else { quietRow(picture) }
    }
  }

  /// A recent picture with rain or snow on it, or any recent one while a warning covers the place.
  static func isWorthDrawing(_ screen: WeatherPageScreen) -> Bool {
    guard case let .held(picture) = screen.radar, !picture.age.isOld else { return false }
    let isWet = picture.summary.nearest != nil || (picture.summary.here ?? .none) != .none
    return isWet || screen.isUnderWarning
  }

  // MARK: - The row

  private func quietRow(_ picture: WeatherRadarPicture) -> some View {
    let time = WeatherFormatting.clockTime(
      picture.stored.takenAt, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent
    )
    let title = if picture.age.isOld {
      L10n.Weather.Weather.Radar.noneRecent
    } else if picture.summary.isAllDry {
      L10n.Weather.Weather.Radar.nothing
    } else {
      // The place is outside a partial picture: nothing can be said about it.
      L10n.Weather.Weather.Radar.title
    }
    return row(
      title: title, detail: picture.age.isOld ? L10n.Weather.Weather.Radar.last(time) : time
    )
  }

  private func row(title: String, detail: String?) -> some View {
    Section {
      Button(action: onOpen) {
        HStack(spacing: 12) {
          WeatherValueRow {
            Label(title, systemImage: "cloud.rain")
          } trailing: {
            if let detail {
              Text(detail)
                .foregroundStyle(.secondary)
            }
          }
          Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
        }
        .contentShape(.rect)
      }
      .foregroundStyle(.primary)
      .accessibilityIdentifier("weather.radar.open")
    }
    .themedRowBackground(theme)
  }

  // MARK: - A picture

  private func heldSection(_ picture: WeatherRadarPicture) -> some View {
    Section {
      WeatherCardHeading(title: L10n.Weather.Weather.Radar.title)
        .listRowSeparator(.hidden)

      Button(action: onOpen) {
        VStack(alignment: .leading, spacing: 8) {
          map(picture)
          Text(summaryLine(picture))
            .font(.subheadline)
            .fixedSize(horizontal: false, vertical: true)
          Text(timeLine(picture))
            .font(.footnote)
            .foregroundStyle(picture.age.isOld ? AnyShapeStyle(Color.weatherCaution) : AnyShapeStyle(.secondary))
            .fixedSize(horizontal: false, vertical: true)
        }
        // The map has stopped taking hits, so the row needs a hit area of its own or it looks
        // tappable and does nothing (docs/MESHWX_UI.md §3.1 U-32).
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel([
        L10n.Weather.Weather.Radar.title, summaryLine(picture), timeLine(picture)
      ].joined(separator: ". "))
      .accessibilityAddTraits(.isButton)
      .accessibilityIdentifier("weather.radar.open")

      // One line under the button at most: a weather radio that has been quiet is said in orange, and how
      // often pictures are made is on the Map's radar page (docs/MESHWX_UI.md §3.1 U-56, U-57).
      if let place = screen.place {
        let home = WeatherRadarSquare.opening(place: place, tiles: screen.context.radarTiles, now: screen.now)
        WeatherRadarAskRow(
          screen: screen, title: L10n.Weather.Weather.Radar.askNewer, request: WeatherRadarCard.ask(square: home),
          square: home, place: place.coordinate, showsFootnotes: true)
      }
    }
    .themedRowBackground(theme)
  }

  /// Keeps the outline of the square clear of the still's own edge.
  private static let outlineRoom = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)

  /// A square of the tile, which is the shape the tile is: two degrees by two degrees. The outer
  /// frame is a floor and not the layout — a map has no size of its own, so if the aspect ratio is
  /// ever handed a proposal it cannot resolve the card is still a full-width map and not a
  /// vanished row.
  ///
  /// The shapes are built here rather than on the section, keyed on the picture: a `task` hung on
  /// the `Section` itself would be a modifier between the list and its rows, and this is a plain
  /// view inside one.
  private func map(_ picture: WeatherRadarPicture) -> some View {
    WeatherAlertMapView(drawing: drawing, isInteractive: false, fitPadding: Self.outlineRoom)
      // Wider than the tile, which stays whole inside it: a full-width square was most of a
      // screen now that the card stands above the forecast.
      .aspectRatio(4 / 3, contentMode: .fit)
      // In landscape the square is capped and centred, so the card is a picture on the page
      // rather than the page (docs/MESHWX_UI.md §3.1 U-57).
      .frame(maxWidth: verticalSizeClass == .compact ? 260 : .infinity, minHeight: 180)
      .clipShape(.rect(cornerRadius: 10))
      .frame(maxWidth: .infinity)
      .allowsHitTesting(false)
      .accessibilityHidden(true)
      .task(id: drawingKey(picture)) {
        let key = drawingKey(picture)
        let made = await Task.detached(priority: .userInitiated) {
          WeatherRadarDrawing.make(key)
        }.value
        guard !Task.isCancelled else { return }
        drawing = made
      }
  }

  /// No alerts on this map: the card is a picture of the precipitation, and the page already
  /// carries the one alert that covers the place in the banner above it (§7.3). The Map draws
  /// the two together.
  private func drawingKey(_ picture: WeatherRadarPicture) -> WeatherRadarMapKey {
    WeatherRadarMapKey(
      radar: picture.stored.radar, tile: picture.stored.tile, place: screen.place)
  }

  // MARK: - Words

  private func summaryLine(_ picture: WeatherRadarPicture) -> String {
    WeatherCopy.radarSummary(picture.summary, placeName: screen.placeName ?? "")
      .joined(separator: " ")
  }

  private func timeLine(_ picture: WeatherRadarPicture) -> String {
    WeatherCopy.radarTime(
      picture, now: screen.now, calendar: .autoupdatingCurrent, locale: .autoupdatingCurrent)
  }
}
