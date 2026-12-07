// Copyright 2026 Vindhya Data Science
import Foundation
import XCTest

final class VDSURLAccessorTests: XCTestCase {
    /// Foundation's legacy `query` and `fragment` stay percent-encoded; the decoded form is `percentEncoded: false`;
    /// the legacy `path` is decoded.
    func testQueryAndFragmentAreEncodedLikeFoundation() throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/a%20b/c?q=x%20y%26z#f%20g"))
        XCTAssertEqual(url.query, "q=x%20y%26z")
        XCTAssertEqual(url.query(percentEncoded: true), "q=x%20y%26z")
        XCTAssertEqual(url.query(percentEncoded: false), "q=x y&z")
        XCTAssertEqual(url.fragment, "f%20g")
        XCTAssertEqual(url.fragment(percentEncoded: true), "f%20g")
        XCTAssertEqual(url.fragment(percentEncoded: false), "f g")
        XCTAssertEqual(url.path, "/a b/c")
        XCTAssertEqual(url.path(percentEncoded: true), "/a%20b/c")
    }
}
