import XCTest
@testable import TVBrowser

final class BrowserPersistenceTests: XCTestCase {
    private var storageDirectoryURL: URL!

    override func setUp() {
        super.setUp()
        storageDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("TVBrowserPersistenceTests-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: storageDirectoryURL)
        storageDirectoryURL = nil
        super.tearDown()
    }

    func testFavoritesRoundTrip() {
        let persistence = BrowserPersistence(storageURL: storageDirectoryURL.appendingPathComponent("state.json"))
        let favorites = [
            FavoriteItem(title: "Apple", urlString: "https://apple.com"),
            FavoriteItem(title: "Wikipedia", urlString: "https://wikipedia.org")
        ]

        persistence.saveFavorites(favorites)
        XCTAssertEqual(persistence.loadFavorites(), favorites)
    }

    func testHistoryRoundTrip() {
        let persistence = BrowserPersistence(storageURL: storageDirectoryURL.appendingPathComponent("state.json"))
        let history = [
            HistoryItem(title: "First", urlString: "https://example.com/1"),
            HistoryItem(title: "Second", urlString: "https://example.com/2")
        ]

        persistence.saveHistory(history)
        XCTAssertEqual(persistence.loadHistory(), history)
    }
}
