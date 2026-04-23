import XCTest
@testable import TVBrowser

final class URLInputResolverTests: XCTestCase {
    private let searchEngine = URL(string: "https://www.google.com/search")!

    func testResolveFullURLReturnsOriginalURL() {
        let url = URLInputResolver.resolve("https://developer.apple.com/tvos", searchEngineBaseURL: searchEngine)
        XCTAssertEqual(url?.absoluteString, "https://developer.apple.com/tvos")
    }

    func testResolveBareDomainPrependsHTTPS() {
        let url = URLInputResolver.resolve("wikipedia.org", searchEngineBaseURL: searchEngine)
        XCTAssertEqual(url?.absoluteString, "https://wikipedia.org")
    }

    func testResolveQueryBuildsSearchURL() {
        let url = URLInputResolver.resolve("best tv browser", searchEngineBaseURL: searchEngine)
        XCTAssertEqual(url?.host, "www.google.com")
        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        XCTAssertEqual(components?.queryItems?.first(where: { $0.name == "q" })?.value, "best tv browser")
    }

    func testResolveRejectsUnsupportedScheme() {
        let url = URLInputResolver.resolve("ftp://example.com", searchEngineBaseURL: searchEngine)
        XCTAssertNil(url)
    }

    func testResolveRejectsEmptyInput() {
        let url = URLInputResolver.resolve("   ", searchEngineBaseURL: searchEngine)
        XCTAssertNil(url)
    }
}
