import CoreLocation
import MC1Services
import SwiftUI

/// Picks a repeater for point A or B by typing its name, instead of finding it on the map.
struct LOSRepeaterPickerView: View {
  var viewModel: LineOfSightViewModel
  let pointID: PointID

  @Environment(\.dismiss) private var dismiss
  @State private var query = ""
  @FocusState private var isSearchFocused: Bool

  /// The point at the other end of the path, used to show distances and mark the one already picked.
  private var otherPoint: SelectedPoint? {
    pointID == .pointA ? viewModel.pointB : viewModel.pointA
  }

  private var results: [ContactDTO] {
    let trimmed = query.trimmingCharacters(in: .whitespaces)
    let repeaters = viewModel.repeatersWithLocation
    let matches = trimmed.isEmpty
      ? repeaters
      : repeaters.filter { $0.displayName.localizedStandardContains(trimmed) }
    return matches.sorted { lhs, rhs in
      // Names that start with the query come first, then alphabetical.
      let lhsPrefix = !trimmed.isEmpty && lhs.displayName.lowercased().hasPrefix(trimmed.lowercased())
      let rhsPrefix = !trimmed.isEmpty && rhs.displayName.lowercased().hasPrefix(trimmed.lowercased())
      if lhsPrefix != rhsPrefix { return lhsPrefix }
      return lhs.displayName.localizedStandardCompare(rhs.displayName) == .orderedAscending
    }
  }

  var body: some View {
    NavigationStack {
      List(results) { contact in
        row(for: contact)
      }
      .overlay {
        if viewModel.repeatersWithLocation.isEmpty {
          ContentUnavailableView(
            L10n.Tools.Tools.LineOfSight.noRepeatersWithLocation,
            systemImage: "antenna.radiowaves.left.and.right.slash"
          )
        } else if results.isEmpty {
          ContentUnavailableView.search(text: query)
        }
      }
      .searchable(
        text: $query,
        placement: .navigationBarDrawer(displayMode: .always),
        prompt: L10n.Tools.Tools.LineOfSight.repeaterNamePrompt
      )
      .searchFocused($isSearchFocused)
      .autocorrectionDisabled()
      .textInputAutocapitalization(.never)
      .navigationTitle(L10n.Tools.Tools.LineOfSight.findRepeater)
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button(L10n.Tools.Tools.LineOfSight.cancel) { dismiss() }
        }
      }
      .onAppear { isSearchFocused = true }
    }
  }

  @ViewBuilder
  private func row(for contact: ContactDTO) -> some View {
    let isOtherPoint = otherPoint?.contact?.id == contact.id
    Button {
      viewModel.setPoint(pointID, to: contact)
      dismiss()
    } label: {
      HStack {
        Image(systemName: "antenna.radiowaves.left.and.right")
          .foregroundStyle(.secondary)
        Text(contact.displayName)
          .foregroundStyle(isOtherPoint ? .secondary : .primary)
        Spacer()
        if let otherPoint, !isOtherPoint {
          Text(Measurement(
            value: RFCalculator.distance(from: otherPoint.coordinate, to: contact.coordinate),
            unit: UnitLength.meters
          ).formatted(.measurement(width: .abbreviated, usage: .road)))
            .font(.caption)
            .monospacedDigit()
            .foregroundStyle(.secondary)
        }
      }
    }
    .disabled(isOtherPoint)
  }
}
