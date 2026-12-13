import CoreLocation
import Foundation
import ImageIO
@testable import MC1Services
import Testing
import UniformTypeIdentifiers

private let origin = CLLocationCoordinate2D(latitude: 37.75, longitude: -122.45)

private func parameters(
  originHeight: Double = 10,
  receiverHeight: Double = 2,
  radius: Double = 30_000,
  radials: Int = 8,
  spacing: Double = 100,
  refractionK: Double = 1
) -> ViewshedParameters {
  ViewshedParameters(
    origin: origin,
    originHeightAboveGround: originHeight,
    receiverHeightAboveGround: receiverHeight,
    radiusMeters: radius,
    radialCount: radials,
    sampleSpacingMeters: spacing,
    frequencyMHz: 906,
    refractionK: refractionK
  )
}

@Suite("Viewshed")
struct ViewshedTests {
  @Test
  func `flat ground ends at the radio horizon`() throws {
    // Radio horizon for 10 m and 2 m antennas with k = 1: √(2R·10) + √(2R·2) ≈ 16.3 km.
    let result = try #require(Viewshed.compute(parameters()) { _ in 0 })

    for radial in 0..<8 {
      #expect(result.clearance(radial: radial, sample: 149) != .blocked) // 15 km
      #expect(result.clearance(radial: radial, sample: 169) == .blocked) // 17 km
    }
  }

  @Test
  func `a stronger refraction factor pushes the horizon out`() throws {
    let standard = try #require(Viewshed.compute(parameters(refractionK: 1)) { _ in 0 })
    let refracted = try #require(Viewshed.compute(parameters(refractionK: 4.0 / 3.0)) { _ in 0 })

    // 17.5 km: past the k = 1 horizon (16.3 km), inside the k = 4/3 horizon (18.8 km).
    #expect(standard.clearance(radial: 0, sample: 174) == .blocked)
    #expect(refracted.clearance(radial: 0, sample: 174) != .blocked)
  }

  @Test
  func `a ridge shadows the ground behind it but not the hilltop beyond`() throws {
    // A 100 m ridge 2–2.5 km east, and a 500 m hill 10 km east; flat elsewhere.
    let terrain: (CLLocationCoordinate2D) -> Double? = { point in
      let east = RFCalculator.distance(from: CLLocationCoordinate2D(latitude: point.latitude, longitude: origin.longitude), to: point)
      guard point.longitude > origin.longitude else { return 0 }
      if (2000...2500).contains(east) { return 100 }
      if (9800...10_200).contains(east) { return 500 }
      return 0
    }
    // Radial 2 of 8 points due east.
    let result = try #require(Viewshed.compute(parameters(radius: 12_000), elevation: terrain))

    #expect(result.clearance(radial: 2, sample: 19) != .blocked) // 2 km, the ridge face
    #expect(result.clearance(radial: 2, sample: 39) == .blocked) // 4 km, in its shadow
    #expect(result.clearance(radial: 2, sample: 97) != .blocked) // 9.8 km, the hill's face
    #expect(result.clearance(radial: 2, sample: 110) == .blocked) // 11.1 km, behind the hill
    // West is untouched by the ridge.
    #expect(result.clearance(radial: 6, sample: 39) != .blocked)
  }

  @Test
  func `a low receiver over flat ground is only partly clear of the Fresnel zone`() throws {
    // At 5 km and 906 MHz the mid-path Fresnel radius is ~20 m; a 10 m → 2 m line is far
    // below 60 % of that, so the link is visible but partial.
    let low = try #require(Viewshed.compute(parameters(radius: 6000)) { _ in 0 })
    #expect(low.clearance(radial: 0, sample: 49) == .partial)

    // Raise both ends well clear of the zone and it reads clear.
    let high = try #require(Viewshed.compute(parameters(originHeight: 60, receiverHeight: 60, radius: 6000)) { _ in 0 })
    #expect(high.clearance(radial: 0, sample: 49) == .clear)
  }

  @Test
  func `places without terrain data are unknown and left out of the visible share`() throws {
    let result = try #require(Viewshed.compute(parameters(radius: 5000)) { point in
      point.longitude > origin.longitude ? nil : 0
    })
    #expect(result.clearance(radial: 2, sample: 10) == .unknown)
    #expect(result.visibleAreaFraction == 1)
  }

  @Test
  func `no terrain at the origin gives no result`() {
    #expect(Viewshed.compute(parameters()) { _ in nil } == nil)
  }

  @Test
  func `clearance lookup by coordinate finds the matching cell`() throws {
    let result = try #require(Viewshed.compute(parameters(radius: 20_000)) { _ in 0 })
    let near = Viewshed.destination(from: origin, bearingDegrees: 90, distanceMeters: 1000)
    let far = Viewshed.destination(from: origin, bearingDegrees: 90, distanceMeters: 19_000)
    let outside = Viewshed.destination(from: origin, bearingDegrees: 90, distanceMeters: 25_000)

    #expect(result.clearance(at: near) != .blocked)
    #expect(result.clearance(at: far) == .blocked)
    #expect(result.clearance(at: outside) == nil)
  }

  @Test
  func `destination and bearing agree`() {
    let point = Viewshed.destination(from: origin, bearingDegrees: 135, distanceMeters: 12_345)
    #expect(abs(RFCalculator.distance(from: origin, to: point) - 12_345) < 0.5)
    #expect(abs(Viewshed.initialBearing(from: origin, to: point) - 135) < 0.01)
  }
}

@Suite("Terrain tiles")
struct TerrainTileTests {
  @Test
  func `tile URL follows the Terrarium layout`() {
    let url = TerrainTiles.url(for: TerrainTileID(zoom: 12, x: 654, y: 1583))
    #expect(url.absoluteString == "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/12/654/1583.png")
  }

  @Test
  func `tiles covering a point include the tile it sits in`() {
    let tiles = TerrainTiles.tiles(covering: origin, radiusMeters: 1000, zoom: 12)
    let pixel = TerrainTiles.pixel(for: origin, zoom: 12)
    let home = TerrainTileID(zoom: 12, x: Int(pixel.x) / 256, y: Int(pixel.y) / 256)
    #expect(tiles.contains(home))
    #expect(tiles.count <= 4)
  }

  @Test
  func `zoom choice keeps the download within the tile budget`() {
    for radius in [5000.0, 10_000, 25_000, 50_000] {
      let zoom = TerrainTiles.zoom(for: origin, radiusMeters: radius)
      #expect(TerrainTiles.tiles(covering: origin, radiusMeters: radius, zoom: zoom).count <= 36)
    }
    #expect(TerrainTiles.zoom(for: origin, radiusMeters: 5000) > TerrainTiles.zoom(for: origin, radiusMeters: 50_000))
  }

  @Test
  func `Terrarium decoding reads heights from the colour bytes`() throws {
    // 1000.5 m → 33768.5 → R 131, G 232, B 128.
    let png = try makeTerrariumPNG(red: 131, green: 232, blue: 128)
    let heights = try TerrainTiles.decodeTerrarium(png)
    #expect(heights.count == 256 * 256)
    #expect(heights.allSatisfy { abs($0 - 1000.5) < 0.01 })
  }

  @Test
  func `mosaic interpolates inside a loaded tile and is nil outside`() {
    let pixel = TerrainTiles.pixel(for: origin, zoom: 12)
    let id = TerrainTileID(zoom: 12, x: Int(pixel.x) / 256, y: Int(pixel.y) / 256)
    let mosaic = TerrainMosaic(zoom: 12, tiles: [id: [Float](repeating: 42, count: 256 * 256)])

    // A point a few pixels inside the tile, clear of its edges.
    let inside = CLLocationCoordinate2D(
      latitude: tileCentreLatitude(id), longitude: tileCentreLongitude(id)
    )
    #expect(mosaic.elevation(at: inside) == 42)
    #expect(mosaic.elevation(at: CLLocationCoordinate2D(latitude: 0, longitude: 0)) == nil)
  }

  private func tileCentreLongitude(_ id: TerrainTileID) -> Double {
    (Double(id.x) + 0.5) / pow(2, Double(id.zoom)) * 360 - 180
  }

  private func tileCentreLatitude(_ id: TerrainTileID) -> Double {
    let n = Double.pi - 2 * .pi * (Double(id.y) + 0.5) / pow(2, Double(id.zoom))
    return atan(sinh(n)) * 180 / .pi
  }

  private func makeTerrariumPNG(red: UInt8, green: UInt8, blue: UInt8) throws -> Data {
    var bytes = [UInt8](repeating: 0, count: 256 * 256 * 3)
    for index in 0..<(256 * 256) {
      bytes[index * 3] = red
      bytes[index * 3 + 1] = green
      bytes[index * 3 + 2] = blue
    }
    let provider = try #require(CGDataProvider(data: Data(bytes) as CFData))
    let image = try #require(CGImage(
      width: 256, height: 256, bitsPerComponent: 8, bitsPerPixel: 24, bytesPerRow: 256 * 3,
      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
      provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent
    ))
    let output = NSMutableData()
    let destination = try #require(CGImageDestinationCreateWithData(output, UTType.png.identifier as CFString, 1, nil))
    CGImageDestinationAddImage(destination, image, nil)
    #expect(CGImageDestinationFinalize(destination))
    return output as Data
  }
}

@Suite("Terrain pixel layouts")
struct TerrainPixelLayoutTests {
  @Test
  func `channel offsets for the layouts decoders hand back`() throws {
    let rgb = try #require(TerrainTiles.channelOffsets(alphaInfo: .none, byteOrder: .orderDefault, bytesPerPixel: 3))
    #expect(rgb == (0, 1, 2))
    let rgbx = try #require(TerrainTiles.channelOffsets(alphaInfo: .noneSkipLast, byteOrder: .orderDefault, bytesPerPixel: 4))
    #expect(rgbx == (0, 1, 2))
    // iOS's usual BGRA: alpha-first ARGB stored little-endian.
    let bgra = try #require(TerrainTiles.channelOffsets(alphaInfo: .premultipliedFirst, byteOrder: .order32Little, bytesPerPixel: 4))
    #expect(bgra == (2, 1, 0))
    let xrgb = try #require(TerrainTiles.channelOffsets(alphaInfo: .noneSkipFirst, byteOrder: .order32Big, bytesPerPixel: 4))
    #expect(xrgb == (1, 2, 3))
  }

  @Test
  func `heights decode from a little-endian BGRA image`() throws {
    // 1000.5 m → R 131, G 232, B 128, stored in memory as B, G, R, A.
    var bytes = [UInt8](repeating: 0, count: 256 * 256 * 4)
    for index in 0..<(256 * 256) {
      bytes[index * 4] = 128
      bytes[index * 4 + 1] = 232
      bytes[index * 4 + 2] = 131
      bytes[index * 4 + 3] = 255
    }
    let provider = try #require(CGDataProvider(data: Data(bytes) as CFData))
    let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGImageByteOrderInfo.order32Little.rawValue)
    let image = try #require(CGImage(
      width: 256, height: 256, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 256 * 4,
      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info,
      provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent
    ))
    let heights = try TerrainTiles.heights(from: image)
    #expect(heights.allSatisfy { abs($0 - 1000.5) < 0.01 })
  }
}
