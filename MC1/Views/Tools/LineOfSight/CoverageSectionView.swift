import MC1Services
import SwiftUI

/// Controls and summary for the terrain coverage map around point A.
struct CoverageSectionView: View {
  var viewModel: LineOfSightViewModel

  private typealias Strings = L10n.Tools.Tools.LineOfSight.Coverage

  private var coverage: LOSCoverageModel { viewModel.coverage }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Label(Strings.title, systemImage: "dot.radiowaves.left.and.right")
          .font(.headline)
        Spacer()
        if coverage.state == .ready || coverage.isWorking {
          Button(Strings.hide) { coverage.clear() }
            .liquidGlassSecondaryButtonStyle()
            .controlSize(.small)
        }
      }

      settings

      if coverage.state != .ready {
        showButton
      }

      switch coverage.state {
      case .ready:
        legend
        summary
        repeatersInView
        footnote
      case let .failed(message):
        Label(message, systemImage: "exclamationmark.triangle.fill")
          .font(.caption)
          .foregroundStyle(.orange)
      default:
        EmptyView()
      }
    }
    .padding(12)
  }

  // MARK: - Settings

  private var settings: some View {
    Grid(alignment: .leading, verticalSpacing: 10) {
      GridRow {
        Text(Strings.radius)
          .font(.caption)
          .foregroundStyle(.secondary)
        Picker(Strings.radius, selection: radiusBinding) {
          ForEach(LOSCoverageModel.radiusOptions, id: \.self) { meters in
            Text(Self.radiusLabel(meters)).tag(meters)
          }
        }
        .pickerStyle(.segmented)
        .disabled(coverage.isWorking)
      }

      GridRow {
        Text(Strings.receiverHeight)
          .font(.caption)
          .foregroundStyle(.secondary)
        HStack {
          Spacer()
          TypedHeightField(
            meters: receiverHeightBinding,
            range: 0...200,
            accessibilityLabel: Strings.receiverHeight
          )
        }
        .disabled(coverage.isWorking)
      }
    }
  }

  /// Changing a setting after a run hides the old map, which no longer matches.
  private var radiusBinding: Binding<Double> {
    Binding(
      get: { coverage.radiusMeters },
      set: { newValue in
        guard newValue != coverage.radiusMeters else { return }
        coverage.radiusMeters = newValue
        if coverage.state == .ready { coverage.clear() }
      }
    )
  }

  private var receiverHeightBinding: Binding<Double> {
    Binding(
      get: { coverage.receiverHeightMeters },
      set: { newValue in
        coverage.receiverHeightMeters = newValue
        if coverage.state == .ready { coverage.clear() }
      }
    )
  }

  private static func radiusLabel(_ meters: Double) -> String {
    let unit: UnitLength = Locale.current.measurementSystem == .metric ? .kilometers : .miles
    let value = Measurement(value: meters, unit: UnitLength.meters).converted(to: unit)
    return value.formatted(.measurement(width: .abbreviated, numberFormatStyle: .number.precision(.fractionLength(0))))
  }

  // MARK: - Run

  private var showButton: some View {
    Button {
      viewModel.showCoverage()
    } label: {
      Group {
        switch coverage.state {
        case let .loadingTerrain(loaded, total):
          HStack {
            ProgressView().controlSize(.small)
            Text(total > 0 ? Strings.loading(loaded, total) : Strings.loadingStart)
          }
        case .computing:
          HStack {
            ProgressView().controlSize(.small)
            Text(Strings.computing)
          }
        default:
          Label(Strings.show, systemImage: "scope")
        }
      }
      .frame(maxWidth: .infinity)
    }
    .liquidGlassSecondaryButtonStyle()
    .controlSize(.large)
    .disabled(coverage.isWorking || viewModel.pointA == nil)
  }

  // MARK: - Result

  private var legend: some View {
    VStack(alignment: .leading, spacing: 4) {
      legendRow(color: Color(LOSCoverageRenderer.clearColor), text: Strings.legendClear)
      legendRow(color: Color(LOSCoverageRenderer.partialColor), text: Strings.legendPartial)
    }
  }

  private func legendRow(color: Color, text: String) -> some View {
    HStack(spacing: 8) {
      RoundedRectangle(cornerRadius: 3)
        .fill(color.opacity(0.6))
        .frame(width: 16, height: 12)
      Text(text)
        .font(.caption)
    }
    .accessibilityElement(children: .combine)
  }

  @ViewBuilder
  private var summary: some View {
    if let result = coverage.result {
      Text(Strings.visibleShare(result.visibleAreaFraction.formatted(.percent.precision(.fractionLength(0)))))
        .font(.subheadline)
    }
  }

  private var repeatersInView: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(Strings.repeatersInView)
        .font(.caption)
        .foregroundStyle(.secondary)

      if coverage.visibleRepeaters.isEmpty {
        Text(Strings.noRepeatersInView)
          .font(.caption)
          .foregroundStyle(.secondary)
      } else {
        ForEach(coverage.visibleRepeaters) { repeater in
          Button {
            viewModel.setPoint(.pointB, to: repeater.contact)
          } label: {
            HStack(spacing: 8) {
              Circle()
                .fill(Color(repeater.clearance == .clear ? LOSCoverageRenderer.clearColor : LOSCoverageRenderer.partialColor))
                .frame(width: 8, height: 8)
              Text(repeater.contact.displayName)
                .foregroundStyle(.primary)
              Spacer()
              Text(Measurement(value: repeater.distanceMeters, unit: UnitLength.meters)
                .formatted(.measurement(width: .abbreviated, usage: .road)))
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
            }
            .font(.subheadline)
            .contentShape(.rect)
          }
          .buttonStyle(.plain)
          .accessibilityHint(Strings.setAsPointB)
        }
      }
    }
  }

  private var footnote: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(Strings.bareEarthNote)
      Text(TerrainTiles.attribution)
    }
    .font(.caption2)
    .foregroundStyle(.secondary)
  }
}
