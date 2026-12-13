import SwiftUI

/// A height typed as a number in the locale's unit (feet or meters), stored in meters.
///
/// The value is applied when the field loses focus or the checkmark is tapped, so a
/// half-typed number never triggers work. `@FocusState` stays on this view: a focus state
/// declared on the parent does not work in sheet content.
struct TypedHeightField: View {
  @Binding var meters: Double
  let range: ClosedRange<Double>
  var accessibilityLabel: String
  /// Called after a changed value is applied.
  var onCommit: (() -> Void)?

  @FocusState private var isFocused: Bool
  @State private var inputText: String?

  private var displayUnit: UnitLength {
    Locale.current.measurementSystem != .metric ? .feet : .meters
  }

  private var unitSymbol: String {
    let formatter = MeasurementFormatter()
    formatter.unitStyle = .short
    return formatter.string(from: displayUnit)
  }

  private var text: Binding<String> {
    Binding(
      get: { inputText ?? Self.editingString(meters: meters, unit: displayUnit) },
      set: { inputText = $0 }
    )
  }

  var body: some View {
    HStack(spacing: 6) {
      TextField(accessibilityLabel, text: text)
        .keyboardType(.decimalPad)
        .multilineTextAlignment(.trailing)
        .monospacedDigit()
        .frame(width: 72)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.fill.tertiary, in: .rect(cornerRadius: 8))
        .focused($isFocused)
        .onChange(of: isFocused) { _, focused in
          if focused {
            inputText = Self.editingString(meters: meters, unit: displayUnit)
          } else {
            commitEdit()
          }
        }
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue("\(text.wrappedValue) \(unitSymbol)")

      Text(unitSymbol)
        .font(.caption)
        .foregroundStyle(.secondary)

      if isFocused {
        Button {
          isFocused = false
        } label: {
          Image(systemName: "checkmark.circle.fill")
            .foregroundStyle(.green)
            .font(.title2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.Localizable.Common.done)
      }
    }
  }

  private func commitEdit() {
    defer { inputText = nil }
    guard let typed = inputText,
          let typedMeters = Self.parseMeters(typed, unit: displayUnit) else { return }
    let clamped = min(max(typedMeters, range.lowerBound), range.upperBound)
    // Compare in the unit the user typed, so re-committing an unchanged value is a no-op
    // and does not rerun anything.
    guard Self.editingString(meters: clamped, unit: displayUnit)
      != Self.editingString(meters: meters, unit: displayUnit) else { return }
    meters = clamped
    onCommit?()
  }

  /// The height as it appears in the field: the locale's unit, at most one decimal, no grouping.
  static func editingString(meters: Double, unit: UnitLength) -> String {
    let value = Measurement(value: meters, unit: UnitLength.meters).converted(to: unit).value
    return value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never))
  }

  /// Parses a typed height in `unit`, accepting either decimal separator, and returns meters.
  static func parseMeters(_ text: String, unit: UnitLength) -> Double? {
    let normalized = text.trimmingCharacters(in: .whitespaces).replacing(",", with: ".")
    guard !normalized.isEmpty, let value = Double(normalized), value.isFinite, value >= 0 else {
      return nil
    }
    return Measurement(value: value, unit: unit).converted(to: .meters).value
  }
}
