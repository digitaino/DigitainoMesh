import CoreLocation
import Foundation
import MC1Services
import os.log

private let logger = Logger(subsystem: "com.mc1", category: "PacketScopeTownNames")

/// Names the towns that repeaters and observers are in.
///
/// Apple's place lookup is sent the locations they publish, never the user's location and nothing
/// about a message. Each spot is looked up once and kept, so a second look at the same mesh asks
/// nothing. A spot is about a kilometre across: enough to name a town, and repeaters on one site share it.
actor PacketScopeTownNames {
  static let shared = PacketScopeTownNames()

  private static let maxEntries = 5000
  private static let lookupTimeout: Duration = .seconds(8)

  private let geocoder: any Geocoder
  private let fileURL: URL?
  private let locale: Locale
  private var names: [String: String]?

  init(
    geocoder: any Geocoder = AppleGeocoder(),
    fileURL: URL? = URL.applicationSupportDirectory.appending(path: "packet-scope-towns.json"),
    locale: Locale = .current
  ) {
    self.geocoder = geocoder
    self.fileURL = fileURL
    self.locale = locale
  }

  /// The names already known, by place id.
  func known(for places: [PacketScopePlace]) -> [String: String] {
    let names = load()
    return places.reduce(into: [:]) { result, place in
      if let name = names[key(place.coordinate)], !name.isEmpty { result[place.id] = name }
    }
  }

  /// Looks up the spots nobody has asked about yet, one at a time, as the service requires.
  /// Stops at the first failure, which is usually no network or too many requests: the rest are
  /// asked next time.
  func lookUpMissing(in places: [PacketScopePlace], progress: @Sendable (Int, Int) async -> Void) async {
    var seen: Set<String> = []
    let missing = places.filter { load()[key($0.coordinate)] == nil && seen.insert(key($0.coordinate)).inserted }
    guard !missing.isEmpty else { return }
    defer { save() }
    for (index, place) in missing.enumerated() {
      guard !Task.isCancelled else { return }
      await progress(index, missing.count)
      let location = CLLocation(latitude: place.coordinate.latitude, longitude: place.coordinate.longitude)
      do {
        let result = try await withTimeout(Self.lookupTimeout, operationName: "townName") { [geocoder, locale] in
          try await geocoder.reverseGeocode(location, preferredLocale: locale)
        }
        // Remembered even when empty: the middle of a lake will not have a town tomorrow either.
        names?[key(place.coordinate)] = result?.locality ?? result?.subAdministrativeArea ?? ""
      } catch let error as CLError where error.code == .geocodeFoundNoResult {
        names?[key(place.coordinate)] = ""
      } catch {
        logger.info("Town lookup stopped after \(index) of \(missing.count): \(error.localizedDescription)")
        return
      }
    }
  }

  private func key(_ coordinate: CLLocationCoordinate2D) -> String {
    String(format: "%@|%.2f,%.2f", locale.language.languageCode?.identifier ?? "", coordinate.latitude, coordinate.longitude)
  }

  @discardableResult
  private func load() -> [String: String] {
    if let names { return names }
    let stored = fileURL.flatMap { try? Data(contentsOf: $0) }
      .flatMap { try? JSONDecoder().decode([String: String].self, from: $0) } ?? [:]
    names = stored
    return stored
  }

  private func save() {
    guard let fileURL, var names else { return }
    if names.count > Self.maxEntries { names = [:] }
    self.names = names
    do {
      try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
      try JSONEncoder().encode(names).write(to: fileURL, options: .atomic)
    } catch {
      logger.warning("Could not save town names: \(error.localizedDescription)")
    }
  }
}
