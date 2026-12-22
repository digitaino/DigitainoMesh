import CoreLocation

/// Omits `authorizationStatus` so `LocationService` receives status via
/// `locationManagerDidChangeAuthorization(_:)` instead of synchronous `locationd` XPC.
@MainActor
protocol LocationManagerControlling: AnyObject {
  var delegate: (any CLLocationManagerDelegate)? { get set }
  var desiredAccuracy: CLLocationAccuracy { get set }
  func requestWhenInUseAuthorization()
  func requestLocation()

  // The signal mapper's ride stream and its full-accuracy pre-flight.
  var distanceFilter: CLLocationDistance { get set }
  var accuracyAuthorization: CLAccuracyAuthorization { get }
  func startUpdatingLocation()
  func stopUpdatingLocation()
  func requestTemporaryFullAccuracyAuthorization(
    withPurposeKey purposeKey: String, completion: (@Sendable ((any Error)?) -> Void)?
  )
}

extension CLLocationManager: LocationManagerControlling {}
