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

    func testSearchResultDecodesAndMapsToMusicWork() throws {
        let data = Data(
            #"{"source":"spotify","external_id":"album-1","title":"Blue","artist_display_name":"Joni Mitchell","work_type":"album","release_date":"1971-06-22","cover_art_url":"https://example.com/blue.jpg"}"#.utf8
        )
        let result = try JSONDecoder().decode(MusicSearchResult.self, from: data)
        let work = result.musicWork(id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!)

        XCTAssertEqual(result.id, "spotify:album-1")
        XCTAssertEqual(work.title, "Blue")
        XCTAssertEqual(work.workType, .album)
        XCTAssertEqual(work.externalIDs, ["spotify": "album-1"])
        XCTAssertNotNil(work.releaseDate)
    }

    func testShortCommentLengthValidation() {
        XCTAssertNil(RatingLogValidation.validate(shortComment: String(repeating: "a", count: 500)))
        XCTAssertEqual(
            RatingLogValidation.validate(shortComment: String(repeating: "a", count: 501)),
            .shortCommentTooLong
        )
    }

    func testRatingValueValidation() {
        XCTAssertNil(RatingLogValidation.validate(rating: nil))
        XCTAssertNil(RatingLogValidation.validate(rating: 0.5))
        XCTAssertNil(RatingLogValidation.validate(rating: 5.0))
        XCTAssertEqual(RatingLogValidation.validate(rating: 3.25), .invalidRating)
        XCTAssertEqual(RatingLogValidation.validate(rating: 5.5), .invalidRating)
    }
}
