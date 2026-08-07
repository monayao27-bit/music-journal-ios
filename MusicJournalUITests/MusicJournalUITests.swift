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

    @MainActor
    func testSearchEmptyStateRenders() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-test-search-empty"]
        app.launch()

        XCTAssertTrue(app.staticTexts["Search for an album, EP, track, or single."].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSearchResultOpensMusicDetail() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-test-search-result"]
        app.launch()

        let searchField = app.searchFields.firstMatch
        searchField.tap()
        searchField.typeText("test")
        app.buttons["Search"].tap()
        XCTAssertTrue(app.buttons["music-search-result"].waitForExistence(timeout: 5))
        app.buttons["music-search-result"].tap()
        XCTAssertTrue(app.otherElements["music-detail"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Test Album"].exists)
    }
}
