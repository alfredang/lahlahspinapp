import XCTest

/// After a spin the winner can be taken off the wheel, and put back later.
final class RemoveWinnerUITests: XCTestCase {
    private func launch(demoWin: Bool, labels: String = "(Ann, Ben, Cat)") -> XCUIApplication {
        let app = XCUIApplication()
        // The argument domain overrides saved settings, so every run starts from the same wheel.
        app.launchArguments = ["-wheel.labels", labels, "-wheel.removedLabels", "()",
                               "-wheel.soundEnabled", "NO", "-wheel.musicEnabled", "NO"]
        if demoWin { app.launchEnvironment["SCREENSHOT_DEMO"] = "win" }
        app.launch()
        return app
    }

    func testRemoveWinnerThenRestore() {
        let app = launch(demoWin: true)
        let remove = app.buttons["removeWinnerButton"]
        XCTAssertTrue(remove.waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["3/20"].exists)

        remove.tap()
        XCTAssertTrue(app.staticTexts["2/20"].waitForExistence(timeout: 5))
        XCTAssertFalse(remove.exists)
        let restore = app.buttons["restoreRemovedButton"]
        XCTAssertTrue(restore.exists)

        restore.tap()
        XCTAssertTrue(app.staticTexts["3/20"].waitForExistence(timeout: 5))
        XCTAssertFalse(restore.exists)
    }

    func testRealSpinOffersRemoval() {
        let app = launch(demoWin: false)
        XCTAssertFalse(app.buttons["removeWinnerButton"].exists)
        app.buttons["Spin the wheel"].tap()
        let remove = app.buttons["removeWinnerButton"]
        XCTAssertTrue(remove.waitForExistence(timeout: 15))
        remove.tap()
        XCTAssertTrue(app.staticTexts["2/20"].waitForExistence(timeout: 5))
        // Two choices left: the wheel can still spin.
        XCTAssertTrue(app.buttons["Spin the wheel"].isEnabled)
    }

    /// The only way to spin is the button in the middle of the wheel.
    func testCenterButtonSpins() {
        let app = launch(demoWin: false)
        XCTAssertTrue(app.staticTexts["Press the center button to spin"].waitForExistence(timeout: 10))
        let spin = app.buttons["spinButton"]
        XCTAssertEqual(app.buttons.matching(identifier: "spinButton").count, 1)
        XCTAssertEqual(spin.frame.midX, app.windows.firstMatch.frame.midX, accuracy: 2)
        XCTAssertGreaterThanOrEqual(spin.frame.width, 44)

        let pressed = Date()
        spin.tap()
        XCTAssertTrue(app.staticTexts["Spinning…"].waitForExistence(timeout: 2))
        XCTAssertFalse(spin.isEnabled)
        attach(app, "spinning")
        XCTAssertTrue(app.buttons["removeWinnerButton"].waitForExistence(timeout: 15))
        // The winner may only be announced once the wheel has stopped.
        XCTAssertGreaterThan(Date().timeIntervalSince(pressed), 4.9)
        XCTAssertTrue(spin.isEnabled)
    }

    /// The app name is on the About tab only; the wheel screen has no title.
    func testAppNameOnAboutOnly() {
        let app = launch(demoWin: false)
        XCTAssertTrue(app.buttons["spinButton"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.staticTexts["LahLah Spin"].exists)
        app.buttons["About"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["LahLah Spin"].waitForExistence(timeout: 5))
    }

    /// The largest wheel, and the editor that lists it.
    func testFullWheelAndEditor() {
        let names = (1...20).map { "Player\($0)" }
        let app = launch(demoWin: false, labels: "(\(names.joined(separator: ", ")))")
        XCTAssertTrue(app.staticTexts["20/20"].waitForExistence(timeout: 10))
        attach(app, "full-wheel")
        app.staticTexts["Edit Labels"].tap()
        XCTAssertTrue(app.staticTexts["Maximum of 20 choices reached"].waitForExistence(timeout: 5))
        attach(app, "editor")
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["spinButton"].waitForExistence(timeout: 5))
    }

    private func attach(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
