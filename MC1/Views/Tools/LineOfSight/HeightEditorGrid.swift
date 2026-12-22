import SwiftUI

/// Ground elevation, a typed additional height (see ``TypedHeightField``), and the total.
struct HeightEditorGrid: View {
  let groundElevation: Double?
  @Binding var additionalHeight: Double
  let range: ClosedRange<Double>
  var onHeightChanged: (() -> Void)?

  var body: some View {
    Grid(alignment: .leading, verticalSpacing: 8) {
      if let groundElevation {
        GridRow {
          Text(L10n.Tools.Tools.LineOfSight.groundElevation)
            .font(.caption)
            .foregroundStyle(.secondary)

          Spacer()

          Text(Measurement(value: groundElevation, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated)))
            .font(.caption)
            .monospacedDigit()
        }
      } else {
        GridRow {
          Text(L10n.Tools.Tools.LineOfSight.groundElevation)
            .font(.caption)
            .foregroundStyle(.secondary)

          Spacer()

          ProgressView()
            .controlSize(.mini)
        }
      }

      GridRow {
        Text(L10n.Tools.Tools.LineOfSight.additionalHeight)
          .font(.caption)
          .foregroundStyle(.secondary)

        Spacer()

        TypedHeightField(
          meters: $additionalHeight,
          range: range,
          accessibilityLabel: L10n.Tools.Tools.LineOfSight.additionalHeight,
          onCommit: onHeightChanged
        )
      }

      if let groundElevation {
        Divider()
          .gridCellColumns(2)

        GridRow {
          Text(L10n.Tools.Tools.LineOfSight.totalHeight)
            .font(.caption)
            .bold()

          Spacer()

          Text(Measurement(value: groundElevation + additionalHeight, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated)))
            .font(.caption)
            .monospacedDigit()
            .bold()
        }
      }
    }
  }
}
