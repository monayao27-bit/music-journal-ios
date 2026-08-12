import XCTest

final class MusicJournalUITests: XCTestCase {
    @MainActor
    func testLaunchShowsLogin() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Sound Column"].waitForExistence(timeout: 5))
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
        XCTAssertEqual(ratingInput.label, "Rating: no rating selected")
        ratingInput.swipeUp()
        XCTAssertEqual(ratingInput.label, "Rating: 0.5 out of 5 stars")
    }

    @MainActor
    func testReviewEditorOpensFromMusicDetail() throws {
        let app = launchMockDetail()

        app.buttons["Write a review"].tap()
        XCTAssertTrue(app.navigationBars["Write a review"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSaveToListenLaterUpdatesButtonState() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-test-save"]
        app.launch()

        let saveButton = app.buttons["Save to listen later"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()
        XCTAssertTrue(app.buttons["Saved to listen later"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testReviewEditorSavesDraftAndPublishedReview() throws {
        let draftApp = launchReviewEditor()
        fillReview(in: draftApp, title: "A quiet favourite")
        draftApp.buttons["Save Draft"].tap()
        XCTAssertTrue(draftApp.staticTexts["Saved draft"].waitForExistence(timeout: 5))
        draftApp.terminate()

        let publishedApp = launchReviewEditor()
        fillReview(in: publishedApp, title: "A record worth returning to")
        publishedApp.buttons["Publish"].tap()
        XCTAssertTrue(publishedApp.staticTexts["Published review"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testFollowingPublicProfileUpdatesButtonState() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-test-follow"]
        app.launch()

        XCTAssertTrue(app.buttons["Follow"].waitForExistence(timeout: 5))
        app.buttons["Follow"].tap()
        XCTAssertTrue(app.buttons["Following"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testFeedScreenRendersMockContent() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-test-feed"]
        app.launch()

        XCTAssertTrue(app.navigationBars["Home"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["From someone you follow"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testConnectionsScreenRendersFollowingAndFollowers() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-test-connections"]
        app.launch()

        XCTAssertTrue(app.navigationBars["Connections"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Test Listener"].waitForExistence(timeout: 5))
        app.segmentedControls.buttons["Followers"].tap()
        XCTAssertTrue(app.staticTexts["Test Listener"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testProfileSearchReachesFollowButton() throws {
        let app = launchProfileSearch(argument: "--ui-test-profile-search")

        XCTAssertTrue(app.staticTexts["Test Listener"].waitForExistence(timeout: 5))
        app.staticTexts["Test Listener"].tap()
        XCTAssertTrue(app.buttons["Follow"].waitForExistence(timeout: 5))
        app.buttons["Follow"].tap()
        XCTAssertTrue(app.buttons["Following"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testPrivateProfileSearchShowsRequestedState() throws {
        let app = launchProfileSearch(argument: "--ui-test-private-profile-search")

        XCTAssertTrue(app.staticTexts["Test Listener"].waitForExistence(timeout: 5))
        app.staticTexts["Test Listener"].tap()
        XCTAssertTrue(app.otherElements["limited-profile-content"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Private test bio"].exists)
        app.buttons["Follow"].tap()
        XCTAssertTrue(app.buttons["Requested"].waitForExistence(timeout: 5))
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

    @MainActor
    private func launchReviewEditor() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-test-review-editor"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Write a review"].waitForExistence(timeout: 5))
        return app
    }

    @MainActor
    private func launchProfileSearch(argument: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [argument]
        app.launch()
        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 5))
        searchField.tap()
        searchField.typeText("test")
        app.buttons["Search"].tap()
        return app
    }

    @MainActor
    private func fillReview(in app: XCUIApplication, title: String) {
        app.textFields["review-title"].tap()
        app.textFields["review-title"].typeText(title)
        app.textViews["review-body"].tap()
        app.textViews["review-body"].typeText("A measured, detailed reflection on this record.")
    }
}
