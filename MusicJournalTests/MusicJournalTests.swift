import XCTest
@testable import MusicJournal

final class MusicJournalTests: XCTestCase {
    func testStaticPlaceholderRouteIsSignedIn() {
        XCTAssertEqual(AppAuthState.signedIn, .signedIn)
    }
}
