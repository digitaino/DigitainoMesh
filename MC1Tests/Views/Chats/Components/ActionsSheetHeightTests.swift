@testable import MC1
import SwiftUI
import Testing
import UIKit

/// Fork: opening Path & Details takes the sheet to full height, and going back returns it to the
/// height it had.
@Suite("Actions sheet height", .serialized, .timeLimit(.minutes(1)))
@MainActor
struct ActionsSheetHeightTests {
  @Observable
  final class Model {
    var isPresented = false
    var isShowingDetails = false
  }

  private struct Presenter: View {
    @Bindable var model: Model

    var body: some View {
      Color.clear.sheet(isPresented: $model.isPresented) {
        ActionsSheetContainer(isShowingDetails: $model.isShowingDetails) {
          Text(verbatim: "Actions")
        } detail: {
          Text(verbatim: "Details")
        }
        .environment(\.horizontalSizeClass, .compact)
        .environment(\.dynamicTypeSize, .large)
      }
    }
  }

  @Test(arguments: [UISheetPresentationController.Detent.Identifier.medium, .large])
  func `details open at full height and going back restores the height`(
    start: UISheetPresentationController.Detent.Identifier
  ) async throws {
    let model = Model()
    let host = try HostedWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844), root: Presenter(model: model))
    defer { host.close() }
    host.layout()
    model.isPresented = true
    try await waitUntil("the sheet did not open at half height") { selected(in: host) == .medium }
    if start == .large {
      // As a drag does it: UIKit moves the sheet, then tells SwiftUI.
      let sheet = try #require(host.controller.presentedViewController?.sheetPresentationController)
      sheet.selectedDetentIdentifier = .large
      sheet.delegate?.sheetPresentationControllerDidChangeSelectedDetentIdentifier?(sheet)
      try await waitUntil("the sheet did not take the dragged height") { selected(in: host) == .large }
    }

    model.isShowingDetails = true
    try await waitUntil("details did not open at full height") { selected(in: host) == .large }

    model.isShowingDetails = false
    try await waitUntil("the earlier height did not come back") { selected(in: host) == start }
  }

  private func selected(in host: HostedWindow) -> UISheetPresentationController.Detent.Identifier? {
    host.layout()
    return host.controller.presentedViewController?.sheetPresentationController?.selectedDetentIdentifier
  }
}
