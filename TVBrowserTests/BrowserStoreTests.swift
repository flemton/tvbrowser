import XCTest
@testable import TVBrowser

@MainActor
final class BrowserStoreTests: XCTestCase {
    private var storageDirectoryURL: URL!
    private var persistence: BrowserPersistence!

    override func setUp() {
        super.setUp()
        storageDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("TVBrowserStoreTests-\(UUID().uuidString)", isDirectory: true)
        persistence = BrowserPersistence(storageURL: storageDirectoryURL.appendingPathComponent("state.json"))
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: storageDirectoryURL)
        persistence = nil
        storageDirectoryURL = nil
        super.tearDown()
    }

    func testToggleFavoriteAddsAndRemovesCurrentPage() {
        let store = BrowserStore(persistence: persistence)
        let url = URL(string: "https://developer.apple.com")!

        store.navigate(to: url)
        store.displayedTitle = "Apple Developer"
        store.toggleFavorite()

        XCTAssertEqual(store.favorites.count, 1)
        XCTAssertEqual(store.favorites.first?.urlString, url.absoluteString)

        store.toggleFavorite()
        XCTAssertTrue(store.favorites.isEmpty)
    }

    func testRecordHistoryDedupesConsecutiveAndCapsLength() {
        let store = BrowserStore(persistence: persistence, historyLimit: 3)

        let url1 = URL(string: "https://example.com/1")!
        let url2 = URL(string: "https://example.com/2")!
        let url3 = URL(string: "https://example.com/3")!
        let url4 = URL(string: "https://example.com/4")!

        store.recordHistoryVisit(url: url1, title: "One")
        store.recordHistoryVisit(url: url1, title: "One duplicate")
        store.recordHistoryVisit(url: url2, title: "Two")
        store.recordHistoryVisit(url: url3, title: "Three")
        store.recordHistoryVisit(url: url4, title: "Four")

        XCTAssertEqual(store.history.count, 3)
        XCTAssertEqual(store.history.map(\.urlString), [url4.absoluteString, url3.absoluteString, url2.absoluteString])
    }

    func testNavigateSearchInputBuildsGoogleURLAndHandoffMode() {
        let store = BrowserStore(persistence: persistence)

        store.navigate(input: "swiftui tvos browser")

        XCTAssertEqual(store.currentURL?.host, "www.google.com")
        XCTAssertFalse(store.isShowingHome)
        XCTAssertEqual(store.surfaceMode, .handoff)
        XCTAssertTrue(store.handoffURLString.contains("google.com/search"))
        XCTAssertNil(store.lastError)
    }

    func testOpenLocalMockPageSetsOfflineMode() {
        let store = BrowserStore(persistence: persistence)

        store.openLocalMockPage()

        XCTAssertEqual(store.surfaceMode, .offline)
        XCTAssertEqual(store.offlineContent?.title, "Local Test Page")
    }

    func testBackAndForwardUseLocalHistoryCursor() {
        let store = BrowserStore(persistence: persistence)
        let one = URL(string: "https://example.com/one")!
        let two = URL(string: "https://example.com/two")!

        store.navigate(to: one)
        store.navigate(to: two)

        XCTAssertTrue(store.canGoBack)
        store.goBack()
        XCTAssertEqual(store.currentURL?.absoluteString, one.absoluteString)
        XCTAssertTrue(store.canGoForward)
    }
}
