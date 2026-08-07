import XCTest

final class MusicJournalUITests: XCTestCase {
    @MainActor
    func testLaunchSmokeTest() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Music Journal"].exists)
    }
}
