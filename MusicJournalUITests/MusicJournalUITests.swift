import XCTest

final class MusicJournalUITests: XCTestCase {
    @MainActor
    func testLaunchShowsLogin() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Music Journal"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Log in"].exists)
    }

    @MainActor
    func testSignupScreenRenders() throws {
        let app = XCUIApplication()
        app.launch()

        app.staticTexts["Create an account"].tap()
        XCTAssertTrue(app.navigationBars["Sign up"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Sign up"].exists)
    }
}
