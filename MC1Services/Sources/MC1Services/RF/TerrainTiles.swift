import CoreLocation
import Foundation
import ImageIO

/// One slippy-map tile address (Web Mercator, `z/x/y`).
public struct TerrainTileID: Hashable, Sendable, CustomStringConvertible {
  public let zoom: Int
  public let x: Int
  public let y: Int

  public init(zoom: Int, x: Int, y: Int) {
    self.zoom = zoom
    self.x = x
    self.y = y
  }

  public var description: String { "\(zoom)/\(x)/\(y)" }
}

/// Elevation tiles in the "Terrarium" encoding: 256 × 256 PNGs whose red, green and blue
/// bytes hold a height as `(R × 256 + G + B / 256) − 32768` meters.
///
/// The source is the public AWS Terrain Tiles dataset (Mapzen/Tilezen "Joerd"), built from
/// SRTM, GMTED2010, 3DEP and ETOPO1 among others. Heights are bare earth: buildings and
/// vegetation are not in it. Its terms require attribution wherever the data is shown; see
/// ``attribution``.
public enum TerrainTiles {
  public static let tileSize = 256
  public static let maximumZoom = 15

  /// The public, anonymous HTTPS endpoint for one Terrarium tile.
  public static func url(for tile: TerrainTileID) -> URL {
    // swiftlint:disable:next force_unwrapping
    URL(string: "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/\(tile.zoom)/\(tile.x)/\(tile.y).png")!
  }

  // MARK: - Projection

  /// The global pixel position of a coordinate at `zoom` (`tileSize` pixels per tile).
  public static func pixel(for coordinate: CLLocationCoordinate2D, zoom: Int) -> (x: Double, y: Double) {
    let scale = Double(tileSize) * pow(2, Double(zoom))
    let latitude = min(max(coordinate.latitude, -85.051_128_78), 85.051_128_78) * .pi / 180
    let x = (coordinate.longitude + 180) / 360 * scale
    let y = (1 - log(tan(latitude) + 1 / cos(latitude)) / .pi) / 2 * scale
    return (x, y)
  }

  /// Ground size of one pixel at `latitude` and `zoom`, in meters.
  public static func metersPerPixel(latitude: Double, zoom: Int) -> Double {
    let equatorCircumference = 2 * .pi * RFCalculator.earthRadiusKm * 1000
    return equatorCircumference * cos(latitude * .pi / 180) / (Double(tileSize) * pow(2, Double(zoom)))
  }

  /// Every tile touching the square that encloses a circle of `radiusMeters` around `center`.
  public static func tiles(
    covering center: CLLocationCoordinate2D,
    radiusMeters: Double,
    zoom: Int
  ) -> [TerrainTileID] {
    let latitudeDelta = radiusMeters / (RFCalculator.earthRadiusKm * 1000) * 180 / .pi
    let longitudeDelta = latitudeDelta / max(cos(center.latitude * .pi / 180), 0.01)
    let northWest = pixel(
      for: CLLocationCoordinate2D(latitude: center.latitude + latitudeDelta, longitude: center.longitude - longitudeDelta),
      zoom: zoom
    )
    let southEast = pixel(
      for: CLLocationCoordinate2D(latitude: center.latitude - latitudeDelta, longitude: center.longitude + longitudeDelta),
      zoom: zoom
    )
    let tileCount = Int(pow(2, Double(zoom)))
    let minX = Int(floor(northWest.x / Double(tileSize)))
    let maxX = Int(floor(southEast.x / Double(tileSize)))
    let minY = max(0, Int(floor(northWest.y / Double(tileSize))))
    let maxY = min(tileCount - 1, Int(floor(southEast.y / Double(tileSize))))
    guard minY <= maxY, minX <= maxX else { return [] }

    var result: [TerrainTileID] = []
    for y in minY...maxY {
      for x in minX...maxX {
        // Wrap across the antimeridian.
        let wrappedX = ((x % tileCount) + tileCount) % tileCount
        result.append(TerrainTileID(zoom: zoom, x: wrappedX, y: y))
      }
    }
    return result
  }

  /// The most detailed zoom whose tiles for this circle stay within `maximumTiles`,
  /// so a wide radius trades resolution for a download that stays small.
  public static func zoom(
    for center: CLLocationCoordinate2D,
    radiusMeters: Double,
    maximumTiles: Int = 36,
    zoomRange: ClosedRange<Int> = 8...13
  ) -> Int {
    for zoom in zoomRange.reversed()
      where tiles(covering: center, radiusMeters: radiusMeters, zoom: zoom).count <= maximumTiles {
      return zoom
    }
    return zoomRange.lowerBound
  }

  // MARK: - Decoding

  public enum DecodeError: Error, Equatable {
    case notAnImage
    case unexpectedSize(width: Int, height: Int)
    case unsupportedPixelFormat
  }

  /// Decodes a Terrarium PNG into row-major heights in meters (`tileSize × tileSize`).
  public static func decodeTerrarium(_ data: Data) throws -> [Float] {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
      throw DecodeError.notAnImage
    }
    return try heights(from: image)
  }

  /// Reads Terrarium heights straight from a decoded image's pixel bytes.
  ///
  /// The bytes are read as they are, without drawing into a colour-managed context: they
  /// are numbers, not colours, and any colour conversion would corrupt them. That means
  /// honouring whatever layout the decoder chose — iOS typically hands back 32-bit
  /// little-endian BGRA where macOS gives RGBA — so the red, green and blue offsets are
  /// worked out from the alpha position and byte order rather than assumed.
  public static func heights(from image: CGImage) throws -> [Float] {
    guard image.width == tileSize, image.height == tileSize else {
      throw DecodeError.unexpectedSize(width: image.width, height: image.height)
    }
    let bytesPerPixel = image.bitsPerPixel / 8
    guard image.bitsPerComponent == 8, bytesPerPixel == 3 || bytesPerPixel == 4,
          let pixelData = image.dataProvider?.data as Data?,
          let offsets = channelOffsets(
            alphaInfo: image.alphaInfo,
            byteOrder: image.byteOrderInfo,
            bytesPerPixel: bytesPerPixel
          ) else {
      throw DecodeError.unsupportedPixelFormat
    }
    let bytesPerRow = image.bytesPerRow
    guard pixelData.count >= bytesPerRow * (tileSize - 1) + tileSize * bytesPerPixel else {
      throw DecodeError.unsupportedPixelFormat
    }

    var heights = [Float](repeating: 0, count: tileSize * tileSize)
    pixelData.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
      for row in 0..<tileSize {
        let rowStart = row * bytesPerRow
        for column in 0..<tileSize {
          let pixel = rowStart + column * bytesPerPixel
          let red = Float(buffer[pixel + offsets.red])
          let green = Float(buffer[pixel + offsets.green])
          let blue = Float(buffer[pixel + offsets.blue])
          heights[row * tileSize + column] = red * 256 + green + blue / 256 - 32768
        }
      }
    }
    return heights
  }

  /// Where red, green and blue sit within one pixel's bytes in memory.
  static func channelOffsets(
    alphaInfo: CGImageAlphaInfo,
    byteOrder: CGImageByteOrderInfo,
    bytesPerPixel: Int
  ) -> (red: Int, green: Int, blue: Int)? {
    if bytesPerPixel == 3 {
      guard alphaInfo == .none else { return nil }
      return (0, 1, 2)
    }
    guard bytesPerPixel == 4 else { return nil }

    // Channel order as a 32-bit value, most significant byte first.
    let alphaFirst: Bool
    switch alphaInfo {
    case .first, .premultipliedFirst, .noneSkipFirst: alphaFirst = true
    case .last, .premultipliedLast, .noneSkipLast: alphaFirst = false
    default: return nil
    }
    var logical = alphaFirst ? ["a", "r", "g", "b"] : ["r", "g", "b", "a"]

    // Little-endian 32-bit storage puts the least significant byte first in memory.
    switch byteOrder {
    case .order32Little: logical.reverse()
    case .orderDefault, .order32Big: break
    default: return nil
    }
    guard let red = logical.firstIndex(of: "r"),
          let green = logical.firstIndex(of: "g"),
          let blue = logical.firstIndex(of: "b") else { return nil }
    return (red, green, blue)
  }

  /// The credit line the dataset's terms ask for wherever its heights are shown.
  public static let attribution =
    "Terrain: SRTM, GMTED2010 and 3DEP courtesy of the U.S. Geological Survey; ETOPO1 courtesy of NOAA. Via AWS Terrain Tiles (Mapzen)."
}

/// Decoded tiles at one zoom, answering "how high is the ground here?" by bilinear
/// interpolation across tile edges.
public struct TerrainMosaic: Sendable {
  public let zoom: Int
  private let tiles: [TerrainTileID: [Float]]

  public init(zoom: Int, tiles: [TerrainTileID: [Float]]) {
    self.zoom = zoom
    self.tiles = tiles
  }

  public var isEmpty: Bool { tiles.isEmpty }

  /// Ground height in meters, or nil where no tile was loaded.
  public func elevation(at coordinate: CLLocationCoordinate2D) -> Double? {
    let position = TerrainTiles.pixel(for: coordinate, zoom: zoom)
    // Pixel centres sit at half-pixel offsets.
    let x = position.x - 0.5
    let y = position.y - 0.5
    let x0 = Int(floor(x))
    let y0 = Int(floor(y))
    let fx = x - Double(x0)
    let fy = y - Double(y0)

    guard let h00 = height(globalX: x0, globalY: y0),
          let h10 = height(globalX: x0 + 1, globalY: y0),
          let h01 = height(globalX: x0, globalY: y0 + 1),
          let h11 = height(globalX: x0 + 1, globalY: y0 + 1) else {
      return nil
    }
    let top = h00 + (h10 - h00) * fx
    let bottom = h01 + (h11 - h01) * fx
    return top + (bottom - top) * fy
  }

  private func height(globalX: Int, globalY: Int) -> Double? {
    let size = TerrainTiles.tileSize
    let tileCount = Int(pow(2, Double(zoom)))
    let worldWidth = size * tileCount
    let x = ((globalX % worldWidth) + worldWidth) % worldWidth
    let y = min(max(globalY, 0), size * tileCount - 1)
    let id = TerrainTileID(zoom: zoom, x: x / size, y: y / size)
    guard let heights = tiles[id] else { return nil }
    return Double(heights[(y % size) * size + (x % size)])
  }
}
