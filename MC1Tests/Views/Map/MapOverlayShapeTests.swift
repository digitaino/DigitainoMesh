import CoreLocation
import MapLibre
@testable import MC1
import Testing

/// MapLibre shades an open ring with a wedge missing wherever it crosses a map tile.
@Suite("Map overlay shapes")
@MainActor
struct MapOverlayShapeTests {
  private let warning = [(30.45, -97.93), (30.52, -97.70), (30.27, -97.55), (30.17, -97.83)]
    .map { CLLocationCoordinate2D(latitude: $0.0, longitude: $0.1) }

  private func polygon(_ ring: [CLLocationCoordinate2D]) -> MLNPolygonFeature? {
    MC1MapView.Coordinator.shapeFeature(
      for: MapOverlay.Feature(id: "warning", geometry: .polygon(ring), weight: 1)
    ) as? MLNPolygonFeature
  }

  @Test func `a shaded area ends where it starts`() throws {
    let shape = try #require(polygon(warning))
    #expect(shape.pointCount == 5)
    let points = UnsafeBufferPointer(start: shape.coordinates, count: 5)
    #expect(points[0].latitude == points[4].latitude && points[0].longitude == points[4].longitude)
  }

  @Test func `a ring that is already closed is left alone`() {
    #expect(polygon(warning + [warning[0]])?.pointCount == 5)
    #expect(polygon(Array(warning.prefix(2))) == nil)
  }
}
