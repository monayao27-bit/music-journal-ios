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

    func testAccentColorDecodingAndPalette() throws {
        let accent = try JSONDecoder().decode(AccentColor.self, from: Data(#""transformative_teal""#.utf8))
        XCTAssertEqual(accent, .transformativeTeal)
        XCTAssertEqual(AccentColor.allCases.count, 6)
        XCTAssertTrue(AccentColor.allCases.allSatisfy { $0.hex.hasPrefix("#") && $0.hex.count == 7 })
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

    func testMusicWorkDecodesPlainPostgresDate() throws {
        let data = Data(
            #"{"id":"33333333-3333-3333-3333-333333333333","title":"Blonde","work_type":"album","primary_artist_id":null,"artist_display_name":"Frank Ocean","release_date":"2016-08-20","cover_art_url":null,"external_ids":{"spotify":"album-1"},"created_at":"2026-08-08T12:00:00Z","updated_at":"2026-08-08T12:00:00Z"}"#.utf8
        )
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let work = try decoder.decode(MusicWork.self, from: data)

        XCTAssertEqual(work.releaseDate.map(MusicReleaseDate.isoDateString), "2016-08-20")
        XCTAssertNotNil(work.createdAt)
        XCTAssertNotNil(work.updatedAt)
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

    func testReviewTitleValidation() {
        XCTAssertEqual(ReviewValidation.validate(title: "   "), .titleRequired)
        XCTAssertEqual(
            ReviewValidation.validate(title: String(repeating: "a", count: 201)),
            .titleTooLong
        )
        XCTAssertNil(ReviewValidation.validate(title: "A late-night listen"))
    }

    func testReviewBodyValidation() {
        XCTAssertEqual(ReviewValidation.validate(body: "\n  "), .bodyRequired)
        XCTAssertNil(ReviewValidation.validate(body: "A thoughtful record that rewards close listening."))
    }

    func testLikeValidationRequiresExactlyOneTarget() {
        let logID = UUID()
        let reviewID = UUID()

        XCTAssertEqual(LikeValidation.validate(logID: nil, reviewID: nil), .exactlyOneTargetRequired)
        XCTAssertEqual(LikeValidation.validate(logID: logID, reviewID: reviewID), .exactlyOneTargetRequired)
        XCTAssertNil(LikeValidation.validate(logID: logID, reviewID: nil))
        XCTAssertNil(LikeValidation.validate(logID: nil, reviewID: reviewID))
    }
}
