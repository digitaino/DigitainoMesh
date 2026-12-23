import XCTest

/// Opens the alert-notifications screen and photographs it. **Read-only**: no bell is touched,
/// no toggle is flipped, nothing is asked of the radio (docs/MESHWX_UI.md §16).
///
/// The way in is the menu under the place's name.
@MainActor
final class WeatherNotificationsScreen: XCTestCase {
  func testAlertNotificationsOpensAndChangesNothing() throws {
    continueAfterFailure = true
    let driver = WeatherDriver(self, run: "WeatherNotificationsScreen")

    XCTAssertTrue(driver.openWeather(), "the Weather tool never opened")
    let place = driver.pageTitle
    driver.log("from \"\(place)\"")

    XCTAssertTrue(driver.tap(driver.element(WeatherID.title), "the place's name"), "the title has no menu")
    XCTAssertTrue(
      driver.tap(driver.app.buttons[WeatherLabel.alertNotifications].firstMatch, "Alert notifications"),
      "the menu has no Alert notifications")
    XCTAssertTrue(
      driver.exists(WeatherID.notificationsPromise, timeout: WeatherTimeout.screen),
      "the alert-notifications screen did not appear")
    XCTAssertEqual(
      driver.navigationTitle, WeatherLabel.alertNotifications,
      "something other than Alert notifications opened")
    driver.snap("alert-notifications")
    driver.dumpTree("alert-notifications")

    // Out the way we came in, touching nothing.
    XCTAssertTrue(driver.goBack(), "could not leave the alert-notifications screen")
    XCTAssertEqual(driver.pageTitle, place, "the pager moved while the screens were open")
  }
}
