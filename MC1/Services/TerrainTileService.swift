import CoreLocation
import Foundation
import MC1Services
import os.log

enum TerrainTileServiceError: LocalizedError {
  /// Not one tile could be loaded, or the tile under the transmitter is missing.
  case noTerrain

  var errorDescription: String? {
    L10n.Tools.Tools.LineOfSight.Coverage.failed
  }
}

/// Supplies decoded terrain for a circle around a point (for testability).
protocol TerrainTileProviding: Sendable {
  func mosaic(
    covering center: CLLocationCoordinate2D,
    radiusMeters: Double,
    zoom: Int,
    progress: @escaping @Sendable (_ loaded: Int, _ total: Int) -> Void
  ) async throws -> TerrainMosaic
}

/// Downloads Terrarium elevation tiles from the public AWS Terrain Tiles bucket and keeps
/// them: decoded in memory for this run, and as the original PNGs in Caches so the same
/// area works again offline. Terrain does not change, so cached tiles never expire; the
/// system may still purge Caches under storage pressure.
actor TerrainTileService: TerrainTileProviding {
  static let shared = TerrainTileService()

  private static let maximumConcurrentDownloads = 6
  private static let memoryCacheLimit = 128

  private let session: URLSession
  private let cacheDirectory: URL?
  private var memoryCache: [TerrainTileID: [Float]] = [:]
  private let logger = Logger(subsystem: "com.mc1", category: "TerrainTiles")

  init(session: URLSession = .shared, cacheDirectory: URL? = TerrainTileService.defaultCacheDirectory) {
    self.session = session
    self.cacheDirectory = cacheDirectory
  }

  static var defaultCacheDirectory: URL? {
    FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
      .appending(path: "TerrainTiles", directoryHint: .isDirectory)
  }

  func mosaic(
    covering center: CLLocationCoordinate2D,
    radiusMeters: Double,
    zoom: Int,
    progress: @escaping @Sendable (_ loaded: Int, _ total: Int) -> Void
  ) async throws -> TerrainMosaic {
    let ids = TerrainTiles.tiles(covering: center, radiusMeters: radiusMeters, zoom: zoom)
    let total = ids.count
    var loaded: [TerrainTileID: [Float]] = [:]
    var finished = 0
    progress(0, total)

    try await withThrowingTaskGroup(of: (TerrainTileID, [Float]?).self) { group in
      var pending = ids[...]
      func startNext() {
        guard let id = pending.popFirst() else { return }
        group.addTask { [self] in
          do {
            return (id, try await heights(for: id))
          } catch is CancellationError {
            throw CancellationError()
          } catch {
            await logFailure(id, error)
            return (id, nil)
          }
        }
      }
      for _ in 0..<Self.maximumConcurrentDownloads {
        startNext()
      }
      while let (id, heights) = try await group.next() {
        if let heights {
          loaded[id] = heights
        }
        finished += 1
        progress(finished, total)
        startNext()
      }
    }

    let centerPixel = TerrainTiles.pixel(for: center, zoom: zoom)
    let tileCount = Int(pow(2, Double(zoom)))
    let centerTile = TerrainTileID(
      zoom: zoom,
      x: (Int(centerPixel.x) / TerrainTiles.tileSize) % tileCount,
      y: Int(centerPixel.y) / TerrainTiles.tileSize
    )
    guard loaded[centerTile] != nil else { throw TerrainTileServiceError.noTerrain }
    return TerrainMosaic(zoom: zoom, tiles: loaded)
  }

  // MARK: - One tile

  private func heights(for id: TerrainTileID) async throws -> [Float] {
    if let cached = memoryCache[id] {
      return cached
    }
    let data = try await pngData(for: id)
    let heights = try TerrainTiles.decodeTerrarium(data)
    if memoryCache.count >= Self.memoryCacheLimit {
      memoryCache.removeAll(keepingCapacity: true)
    }
    memoryCache[id] = heights
    return heights
  }

  private func pngData(for id: TerrainTileID) async throws -> Data {
    let fileURL = cacheDirectory?.appending(path: "\(id.zoom)/\(id.x)/\(id.y).png")
    if let fileURL, let data = try? Data(contentsOf: fileURL) {
      return data
    }

    var request = URLRequest(url: TerrainTiles.url(for: id))
    request.timeoutInterval = 20
    let (data, response) = try await session.data(for: request)
    guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
      throw URLError(.badServerResponse)
    }

    if let fileURL {
      do {
        try FileManager.default.createDirectory(
          at: fileURL.deletingLastPathComponent(),
          withIntermediateDirectories: true
        )
        try data.write(to: fileURL, options: .atomic)
      } catch {
        logger.warning("Could not cache terrain tile \(id.description): \(error.localizedDescription)")
      }
    }
    return data
  }

  private func logFailure(_ id: TerrainTileID, _ error: Error) {
    logger.error("Terrain tile \(id.description) failed: \(error.localizedDescription)")
  }
}
