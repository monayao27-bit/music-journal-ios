import XCTest
@testable import MusicJournal

final class MusicJournalTests: XCTestCase {
    func testValidUsernamePassesValidation() {
        XCTAssertNil(ProfileValidation.validate(username: "music.journal_27"))
    }

    func testUsernameValidationRejectsInvalidValues() {
        XCTAssertEqual(ProfileValidation.validate(username: "Abc"), .usernameMustBeLowercase)
        XCTAssertEqual(ProfileValidation.validate(username: ".music"), .usernameBoundary)
        XCTAssertEqual(ProfileValidation.validate(username: "music..journal"), .usernameConsecutiveDots)
        XCTAssertEqual(ProfileValidation.validate(username: "ab"), .usernameLength)
    }

    func testDisplayNameValidation() {
        XCTAssertEqual(ProfileValidation.validate(displayName: "   "), .displayNameRequired)
        XCTAssertEqual(ProfileValidation.validate(displayName: String(repeating: "a", count: 51)), .displayNameLength)
        XCTAssertNil(ProfileValidation.validate(displayName: "Maya"))
    }

    func testBioValidation() {
        XCTAssertNil(ProfileValidation.validate(bio: String(repeating: "a", count: 160)))
        XCTAssertEqual(ProfileValidation.validate(bio: String(repeating: "a", count: 161)), .bioLength)
    }

    func testVisibilityDecoding() throws {
        XCTAssertEqual(try JSONDecoder().decode(ContentVisibility.self, from: Data(#""friends""#.utf8)), .friends)
    }
}
