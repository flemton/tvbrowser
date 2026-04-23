import XCTest

final class BrowserUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testHomeScreenDisplaysPrimaryQuickLinks() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.otherElements["home.screen"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.buttons["home.quick.google"].exists)
        XCTAssertTrue(app.buttons["home.quick.youtube"].exists)
        XCTAssertTrue(app.buttons["home.quick.wikipedia"].exists)
        XCTAssertTrue(app.buttons["home.quick.reddit"].exists)
    }

    @MainActor
    func testLocalTestPageShortcutIsAvailable() throws {
        let app = XCUIApplication()
        app.launch()

        let localButton = app.buttons["home.quick.local-test"]
        XCTAssertTrue(localButton.waitForExistence(timeout: 6))
    }

    @MainActor
    func testSelectingQuickLinkShowsCompanionSurface() throws {
        let app = XCUIApplication()
        app.launch()

        let google = app.buttons["home.quick.google"]
        XCTAssertTrue(google.waitForExistence(timeout: 6))
        google.tap()

        XCTAssertTrue(app.otherElements["companion.surface"].waitForExistence(timeout: 6))
    }

    @MainActor
    func testToolbarAndAddressControlsAreExposedForTVNavigation() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["toolbar.back"].exists)
        XCTAssertTrue(app.buttons["toolbar.forward"].exists)
        XCTAssertTrue(app.buttons["toolbar.refresh"].exists)
        XCTAssertTrue(app.buttons["toolbar.home"].exists)
        XCTAssertTrue(app.buttons["toolbar.favorites"].exists)
        XCTAssertTrue(app.textFields["address.field"].exists)
        XCTAssertTrue(app.buttons["address.go"].exists)
    }
}
