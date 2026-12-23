import MC1Services
import MeshWX
import SwiftUI

/// The Radar section of a place page (docs/MESHWX_UI.md §18, §21): one quiet row, and a map only
/// when there is something on it to look at. The map used to stand above the forecast whatever it
/// showed, which was mostly nothing.
///
/// A place with no coordinate has no section at all, because a tile is decided by a coordinate and
/// by nothing else. The map here is a **still**: the whole row opens the radar screen, where it
/// zooms, carries the alert outlines and the width control, and asks for a new picture.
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

  /// The page's own ask is the narrowest width: the one that is actually about the place. The
  /// radar screen offers the others.
  private var request: WeatherRequest? { screen.radarRequest(zoom: WeatherRadarCard.pageZoom) }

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
      // The width, quietly, and only when it is not the one this card's ask would fetch: a tile
      // somebody else asked for at another width is a picture of a bigger square than the button
      // below offers, and the card says which rather than letting the reader assume.
      WeatherValueRow(alignment: .firstTextBaseline) {
        WeatherCardHeading(title: L10n.Weather.Weather.Radar.title)
      } trailing: {
        if picture.isWiderThanAsked, let width = WeatherCopy.radarWidthName(picture.stored.tile.zoom) {
          Text(width)
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
      }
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

      ask(title: L10n.Weather.Weather.Radar.askNewer)
    }
    .themedRowBackground(theme)
  }

  /// A square of the tile, which is the shape the tile is: two degrees by two degrees. The outer
  /// frame is a floor and not the layout — a map has no size of its own, so if the aspect ratio is
  /// ever handed a proposal it cannot resolve the card is still a full-width map and not a
  /// vanished row.
  ///
  /// The shapes are built here rather than on the section, keyed on the picture: a `task` hung on
  /// the `Section` itself would be a modifier between the list and its rows, and this is a plain
  /// view inside one.
  private func map(_ picture: WeatherRadarPicture) -> some View {
    WeatherAlertMapView(drawing: drawing, isInteractive: false)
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
        drawing = await Task.detached(priority: .userInitiated) {
          WeatherRadarDrawing.make(key, tables: .shared, geometry: .shared)
        }.value
      }
  }

  /// No alerts on this map: the card is a picture of the precipitation, and the page already
  /// carries the one alert that covers the place in the banner above it (§7.3). The radar screen
  /// is where the two are drawn together.
  private func drawingKey(_ picture: WeatherRadarPicture) -> WeatherRadarMapKey {
    WeatherRadarMapKey(
      radar: picture.stored.radar, tile: picture.stored.tile, warnings: [], place: screen.place,
      isGeometryLoaded: screen.context.isGeometryLoaded)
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

  /// The ask, its cost above it and the footnotes under it — the shape every ask in the tool has
  /// (§11). **Always one packet**, whatever is held and whatever the width: a radar answer is one
  /// packet or a coarser packet, never two (spec §13.2).
  ///
  /// The place page's one inline ask, so it is kept to the cost and the button: "Pictures are
  /// made about every 15 minutes" and the public note are the radar screen's, where the question
  /// of whether to ask is actually being weighed, and *How it works* says the second once for the
  /// whole tool (docs/MESHWX_UI.md §3.1 U-56, U-57). A quiet radio is still said, in orange.
  @ViewBuilder
  private func ask(title: String) -> some View {
    if let request {
      VStack(alignment: .leading, spacing: 6) {
        if screen.model.status(for: request).isAskable {
          Text(WeatherAreaMapCopy.packets(1))
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        WeatherAskButton(
          screen: screen, title: title, request: request, showsFootnotes: true, showsPublicNote: false)
      }
    }
  }
}
