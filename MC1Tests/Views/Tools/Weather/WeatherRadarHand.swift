import CoreGraphics
import Foundation
import MC1Services
import MeshWX

@testable import MC1

/// The Map's radar page under somebody's hand, without its views: a map that lies north up and goes where it is taken,
/// and what the canvas tells the model of it. `WeatherRadarOnMapTests` has the real one.
@MainActor
final class WeatherRadarHand {
  typealias R = WeatherRadarFixture

  let model: WeatherToolModel
  var camera = WeatherMapCamera()
  /// What the map shows.
  private(set) var ground: WeatherRadarGround
  /// How often the app has moved the map.
  private(set) var frames = 0

  init(_ model: WeatherToolModel) {
    self.model = model
    // Where the list's map stands: on all of Texas.
    ground = .flat(middle: MeshWXCoordinate(latitude: 31, longitude: -99), pointsPerDegree: 30, size: R.view)
    model.radarWordsWait = .zero
    model.readRadarGround = { [weak self] in self?.ground }
    camera.landed(model.mapSubject(forPageID: model.selectedPageID))
  }

  /// The page open on the home view.
  static func open(_ model: WeatherToolModel) async -> WeatherRadarHand {
    let hand = WeatherRadarHand(model)
    model.openMap(.radar)
    await hand.update()
    return hand
  }

  /// The canvas has seen what the model wants, and the words have followed.
  func update() async {
    setOut()
    if frames != camera.frameRequest {
      frames = camera.frameRequest
      if let destination = camera.destination {
        ground = .flat(destination.spot(in: ground.size), size: ground.size)
        camera.settled()
        camera.arrived()
        model.radarCameToRest(on: ground)
      }
    }
    await model.radarRefreshed()
  }

  /// A trip is taken up, and begins once the map does not drift any more.
  private func setOut() {
    if let trip = model.mapTrip, let destination = model.destination(of: trip) {
      camera.plan(destination)
      model.radarSetsOut(for: .flat(destination.spot(in: ground.size), size: ground.size))
    }
    if !camera.isMoving { camera.go() }
  }

  /// The finger moves the map, or it drifts.
  func drag(to spot: WeatherRadarGround.Spot) {
    camera.moved()
    model.radarMoveBegan()
    ground = .flat(spot, size: ground.size)
  }

  func drag(over middle: MeshWXCoordinate, width: Double? = nil) {
    drag(to: WeatherRadarGround.Spot(
      middle: middle, pointsPerDegree: width.map { Double(ground.size.width) / $0 } ?? ground.pointsPerDegree))
  }

  /// The map stands still.
  func rest() async {
    camera.settled()
    if model.mapFocus == .radar, camera.trip == nil { model.radarCameToRest(on: ground) }
    await update()
  }

  func pan(to middle: MeshWXCoordinate) async {
    drag(over: middle)
    await rest()
  }

  /// A pinch about the middle, until so many degrees are across the view.
  func zoom(to width: Double) async {
    drag(over: ground.middle, width: width)
    await rest()
  }

  /// X, or the Radar button with the page open.
  func close() async {
    model.closeRadar()
    camera.stay(on: model.mapSubject(forPageID: model.selectedPageID))
    await update()
  }

  /// The Radar button with the page closed.
  func tapRadar() async {
    model.tapRadarButton(isMapUntouched: camera.isUntouched(on: model.mapFocus))
    if model.mapTrip == nil { model.radarCameToRest(on: ground, atOnce: true) }
    await update()
  }

  var page: WeatherRadarPage? { model.radarPage }
  var line: WeatherRadarAskLine? { model.screen?.radarAskLine }
  /// The home view of a place.
  func home(_ place: WeatherPlace = R.austin) -> WeatherRadarGround.Spot { .home(for: place.coordinate, size: ground.size) }
}
