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

    @MainActor
    func testLogSheetOpensFromMusicDetail() throws {
        let app = launchMockDetail()

        XCTAssertTrue(app.buttons["Rate or log"].waitForExistence(timeout: 5))
        app.buttons["Rate or log"].tap()
        XCTAssertTrue(app.navigationBars["Log music"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testRatingInputAccessibilityValue() throws {
        let app = launchMockDetail()
        app.buttons["Rate or log"].tap()

        let ratingInput = app.otherElements["rating-input"]
        XCTAssertTrue(ratingInput.waitForExistence(timeout: 5))
        XCTAssertEqual(ratingInput.label, "Rating")
        XCTAssertEqual(ratingInput.value as? String, "No rating")
        app.buttons["3.5 stars"].tap()
        XCTAssertEqual(ratingInput.value as? String, "3.5 stars")
    }

    @MainActor
    private func launchMockDetail() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-test-search-result"]
        app.launch()
        let searchField = app.searchFields.firstMatch
        searchField.tap()
        searchField.typeText("test")
        app.buttons["Search"].tap()
        app.buttons["music-search-result"].tap()
        XCTAssertTrue(app.otherElements["music-detail"].waitForExistence(timeout: 5))
        return app
    }
}
