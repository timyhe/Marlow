import XCTest

/// Walks the app and screenshots the screens PRs usually change, so reviewers can see a change without
/// building it. Run with Product › Test (⌘U) on an iPhone simulator.
///
/// Each shot is saved as `screenshots/<name>.png` at the repo root (git-ignored) and attached to the test
/// report. The tests run in name order and share one signed-in session (test owner +1 555-555-0103).
/// Nothing is saved: editors are cancelled and no updates are posted.
///
/// To cover a new screen in a PR, add a `testNN_…` method that gets there and calls `snap(_:)`.
final class ScreenshotTour: XCTestCase {
    private let app = XCUIApplication()

    /// The test owner. See CLAUDE.md for the test numbers; the code is always 111111.
    private static let ownerNumber = "5555550103"

    /// `screenshots/` next to this folder, on the Mac: the simulator can write there directly.
    private static let outputDir: URL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("screenshots", isDirectory: true)

    override func setUp() {
        continueAfterFailure = false
    }

    /// Launches the app, signed out (welcome screen) or keeping the stored session.
    private func launch(signedOut: Bool = false) {
        app.launchArguments = signedOut ? ["-uiTestSignedOut"] : []
        app.launch()
    }

    // MARK: - Tour

    func test01_Welcome() {
        // A fresh run: drop the last run's failure notes.
        try? FileManager.default.removeItem(at: Self.outputDir.appendingPathComponent("failures.txt"))
        launch(signedOut: true)
        XCTAssertTrue(app.buttons["Continue"].waitForExistence(timeout: 10))
        snap("01-welcome")
    }

    func test02_PhoneEntry() {
        launch(signedOut: true)
        app.buttons["Continue"].tapWhenReady()
        let field = app.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText(Self.ownerNumber)
        snap("02-phone-entry")
        // Double-tap selects part of the number, to show the highlight lines up with the digits.
        field.doubleTap()
        snap("03-phone-selection")
        signIn(fromPhoneScreen: true)
    }

    func test10_Activity() {
        launch()
        signInIfNeeded()
        // Wait for the routine to load.
        _ = app.buttons.matching(NSPredicate(format: "label ENDSWITH ' details'")).firstMatch.waitForExistence(timeout: 15)
        snap("10-activity")
    }

    func test11_UpdatesSheet() {
        launch()
        signInIfNeeded()
        // The bell: "Updates" once #46 is in, "Notifications" before.
        let bell = app.buttons["Updates"].exists ? app.buttons["Updates"] : app.buttons["Notifications"]
        bell.tapWhenReady()
        snap("11-updates-sheet")
        app.swipeDown(velocity: .fast)
    }

    func test12_TaskDetail() {
        launch()
        signInIfNeeded()
        let task = app.buttons.matching(NSPredicate(format: "label ENDSWITH ' details'")).firstMatch
        task.tapWhenReady()
        snap("12-task-detail")
        app.swipeDown(velocity: .fast)
    }

    func test13_NewTaskEditor() {
        launch()
        signInIfNeeded()
        app.buttons["Add"].tapWhenReady()
        app.buttons["Add a task"].tapWhenReady()
        // A new task starts as food: its time card (Time sensitive) and amount (number + unit).
        XCTAssertTrue(app.buttons["Cancel"].waitForExistence(timeout: 10))
        snap("13-new-task-editor")
        let unit = app.buttons["Unit"]
        if unit.waitForExistence(timeout: 3) {
            unit.tap()
            snap("14-amount-units")
            // Closes the menu without picking.
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.1)).tap()
        }
        app.buttons["Cancel"].tapWhenReady()
    }

    func test15_InviteSitterSettings() {
        launch()
        signInIfNeeded()
        // The pet's tab is named after the pet, and iOS 26's tab bar isn't queryable as `tabBars`, so tap
        // it by position: the middle of the three tabs, left of the orange add button.
        XCTAssertTrue(app.buttons["Me"].waitForExistence(timeout: 10))
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.41, dy: 0.94)).tap()
        app.buttons["Share invite"].tapWhenReady()
        // A new invite starts as a sitter; scroll to "Updates you'd like".
        XCTAssertTrue(app.buttons["Cancel"].waitForExistence(timeout: 10))
        app.swipeUp()
        snap("15-invite-sitter-settings")
        app.buttons["Cancel"].tapWhenReady()
    }

    // MARK: - Helpers

    /// Saves what's on screen as `screenshots/<name>.png` and attaches it to the report.
    private func snap(_ name: String) {
        // Let springs and sheets settle.
        Thread.sleep(forTimeInterval: 1.2)
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        do {
            try FileManager.default.createDirectory(at: Self.outputDir, withIntermediateDirectories: true)
            try shot.pngRepresentation.write(to: Self.outputDir.appendingPathComponent("\(name).png"))
        } catch {
            // The attachment in the test report still has it.
            print("ScreenshotTour: couldn't write \(name).png: \(error)")
        }
    }

    /// Waits for the launch to settle on the app (signed in) or the welcome screen (signed out).
    private var isSignedIn: Bool {
        let deadline = Date().addingTimeInterval(25)
        while Date() < deadline {
            if app.buttons["Me"].exists { return true }
            if app.buttons["Continue"].exists { return false }
            Thread.sleep(forTimeInterval: 0.5)
        }
        return false
    }

    /// On any failure: a screenshot of where it got stuck, and a line in screenshots/failures.txt.
    override func record(_ issue: XCTIssue) {
        let test = name.components(separatedBy: " ").last?.trimmingCharacters(in: CharacterSet(charactersIn: "]")) ?? name
        let line = "\(test): \(issue.compactDescription)\n"
        try? FileManager.default.createDirectory(at: Self.outputDir, withIntermediateDirectories: true)
        let log = Self.outputDir.appendingPathComponent("failures.txt")
        if let handle = try? FileHandle(forWritingTo: log) {
            handle.seekToEndOfFile()
            handle.write(Data(line.utf8))
            try? handle.close()
        } else {
            try? Data(line.utf8).write(to: log)
        }
        try? XCUIScreen.main.screenshot().pngRepresentation
            .write(to: Self.outputDir.appendingPathComponent("FAIL-\(test).png"))
        super.record(issue)
    }

    private func signInIfNeeded() {
        guard !isSignedIn else { return }
        app.buttons["Continue"].tapWhenReady()
        let field = app.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText(Self.ownerNumber)
        signIn(fromPhoneScreen: true)
    }

    /// From the phone screen with the number typed: sends the code, enters it, and waits for the app.
    private func signIn(fromPhoneScreen: Bool) {
        app.buttons["Send code"].tapWhenReady()
        // The code field is hidden and takes the keyboard on its own, once the code screen has slid in.
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 10))
        Thread.sleep(forTimeInterval: 2)
        app.typeText("111111")
        XCTAssertTrue(app.buttons["Me"].waitForExistence(timeout: 20), "Didn't reach the app after the code")
    }
}

private extension XCUIElement {
    func tapWhenReady(timeout: TimeInterval = 10, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(waitForExistence(timeout: timeout), "\(self) never appeared", file: file, line: line)
        tap()
    }
}
