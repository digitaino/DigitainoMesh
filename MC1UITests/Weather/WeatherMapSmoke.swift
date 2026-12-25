import XCTest

/// The one map and its panel (docs/MESHWX_UI.md §23): every page the panel turns into, and the way
/// back from each, without leaving the map.
///
/// Nothing here asks the radio for anything, and nothing is chosen in the state picker: the map is
/// left as the phone's owner had it, apart from the radar layer, which is put back.
@MainActor
final class WeatherMapSmoke: XCTestCase {
  func testThePanelOpensEachPageAndComesBack() throws {
    continueAfterFailure = true
    let driver = WeatherDriver(self, run: "WeatherMapSmoke")
    XCTAssertTrue(driver.openWeather(), "the Weather tool never opened")
    driver.goToFirstPage()
    let place = driver.pageTitle

    try XCTUnwrap(section(driver, WeatherLabel.map), "no Map in the switch").tap()
    XCTAssertTrue(driver.exists(WeatherID.mapHandle, timeout: WeatherTimeout.screen), "the map has no panel")
    XCTAssertTrue(driver.exists(WeatherID.mapRefresh, timeout: WeatherTimeout.short), "the map has no refresh")
    XCTAssertFalse(driver.element(WeatherID.mapBack).exists, "the map did not open on its list")
    XCTAssertEqual(driver.pageTitle, place, "the map is titled for another place")
    driver.settle(1)
    driver.snap("list")
    driver.dumpTree("map")

    // The state picker, and back.
    driver.element(WeatherID.mapStates).tap()
    XCTAssertTrue(driver.exists(WeatherID.mapStateSearch, timeout: WeatherTimeout.short), "no state picker")
    driver.snap("states")
    closePage(driver, "the state picker")

    // The radar, and back. Closing its page leaves the layer on: one tap opens the page again, and a tap
    // with the page open turns the layer off.
    let radar = driver.element(WeatherID.mapRadar)
    if radar.exists, !radar.isSelected {
      radar.tap()
      driver.settle(1)
      XCTAssertTrue(radar.isSelected, "the radar button did not turn on")
      driver.snap("radar")
      closePage(driver, "the radar")
      XCTAssertTrue(radar.isSelected, "closing the radar page turned the radar off")
      radar.tap()
      driver.settle(1)
      XCTAssertTrue(radar.isSelected, "one tap turned the radar off instead of opening its page")
      XCTAssertTrue(driver.element(WeatherID.mapBack).exists, "one tap did not open the radar page again")
      pinchTheRadar(driver)
      radar.tap()
      driver.settle(0.5)
      XCTAssertFalse(radar.isSelected, "the radar button did not turn off")
    }

    // Folded and unfolded by its handle.
    let open = driver.element(WeatherID.mapHandle).frame.minY
    driver.element(WeatherID.mapHandle).tap()
    driver.settle(1)
    XCTAssertGreaterThan(driver.element(WeatherID.mapHandle).frame.minY, open + 100, "the panel did not fold")
    driver.snap("folded")
    driver.element(WeatherID.mapHandle).tap()
    driver.settle(1)
    XCTAssertEqual(driver.element(WeatherID.mapHandle).frame.minY, open, accuracy: 2, "the panel did not unfold")

    // Now, and its alerts line is another way to the same map.
    try XCTUnwrap(section(driver, WeatherLabel.now), "no Now in the switch").tap()
    driver.settle(1)
    XCTAssertFalse(driver.element(WeatherID.mapHandle).exists, "Now still shows the map")
    let line = driver.element(WeatherID.alertsLine)
    if line.waitForExistence(timeout: WeatherTimeout.short) {
      driver.tap(line, "the alerts line")
      XCTAssertTrue(driver.exists(WeatherID.mapHandle, timeout: WeatherTimeout.short), "the alerts line did not open the map")
    }
  }

  /// Zooming and moving the map by hand, with the panel folded: at half its edge is at the middle of the
  /// screen, where the gestures land. The way back to the place is there after a gesture. The size is not
  /// checked, since the phone may already be on the widest. The Get button is only looked for: it sends.
  private func pinchTheRadar(_ driver: WeatherDriver) {
    let handle = driver.element(WeatherID.mapHandle)
    guard handle.exists else { return }
    handle.tap()
    driver.settle(1)
    driver.element(WeatherID.map).pinch(withScale: 0.4, velocity: -1)
    driver.settle(1)
    XCTAssertTrue(driver.element(WeatherID.mapRecenter).exists, "the map did not take the pinch")
    XCTAssertTrue(driver.element(WeatherID.mapBack).exists, "zooming the map closed the radar page")
    XCTAssertTrue(driver.element(WeatherID.radarAsk).exists, "the folded panel has no Get button")
    driver.snap("radar-zoomed-out")
    driver.element(WeatherID.map).swipeLeft()
    driver.settle(1)
    XCTAssertTrue(driver.element(WeatherID.mapRecenter).exists, "a moved map has no way back to the place")
    XCTAssertTrue(driver.element(WeatherID.radarAsk).exists, "moving the map took the Get button away")
    XCTAssertTrue(driver.element(WeatherID.mapBack).exists, "moving the map closed the radar page")
    driver.snap("radar-moved")
    handle.tap()
    driver.settle(1)
  }

  private func section(_ driver: WeatherDriver, _ name: String) -> XCUIElement? {
    let button = driver.element(WeatherID.section).buttons[name]
    return button.waitForExistence(timeout: WeatherTimeout.short) ? button : nil
  }

  private func closePage(_ driver: WeatherDriver, _ what: String) {
    let back = driver.element(WeatherID.mapBack)
    XCTAssertTrue(back.waitForExistence(timeout: WeatherTimeout.short), "\(what) has no way back")
    back.tap()
    driver.settle(1)
    XCTAssertFalse(driver.element(WeatherID.mapBack).exists, "\(what) did not close")
  }
}
