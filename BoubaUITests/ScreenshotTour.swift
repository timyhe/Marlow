import XCTest

/// Walks through the main screens and saves a screenshot of each, so two builds can be compared
/// side by side. Not a pass/fail check of the UI: steps that can't find their control still take
/// their screenshot and move on.
///
/// Screenshots go to the folder in the `SCREENSHOT_DIR` environment variable (pass it to
/// `xcodebuild test` as `TEST_RUNNER_SCREENSHOT_DIR`), and are attached to the test result too.
final class ScreenshotTour: XCTestCase {
    private var app: XCUIApplication!
    private var outputDir: URL?

    override func setUp() {
        continueAfterFailure = true
        app = XCUIApplication()
        if let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !dir.isEmpty {
            outputDir = URL(fileURLWithPath: dir)
            try? FileManager.default.createDirectory(at: outputDir!, withIntermediateDirectories: true)
        }
    }

    func testTour() {
        app.launch()
        onboardingToSample()
        ownerActivity()
        ownerPetProfile()
        me()
        mochi()
        caretaker()
        join()
    }

    /// Onboarding as a new owner: create a pet from scratch.
    func testCreatePet() {
        app.launch()
        tap(app.buttons["Continue"])
        type("9175550101", into: app.textFields.firstMatch)
        tap(app.buttons["Send code"])
        type("123456", into: app.textFields.firstMatch)
        _ = app.staticTexts["I have a pet"].waitForExistence(timeout: 5)
        tap(app.staticTexts["I have a pet"])
        tap(app.buttons["Continue"])
        createPet()
    }

    // MARK: Steps

    private func onboardingToSample() {
        shot("01-welcome")
        tap(app.buttons["Continue"])
        shot("02-phone")
        type("9175550101", into: app.textFields.firstMatch)
        tap(app.buttons["Send code"])
        shot("03-verify")
        type("123456", into: app.textFields.firstMatch)
        _ = app.staticTexts["Just exploring? Try a sample pet"].waitForExistence(timeout: 5)
        shot("04-choice")
        tap(app.buttons["Just exploring? Try a sample pet"])
        settle(1.5)
    }

    private func ownerActivity() {
        shot("10-activity-owner")
        app.swipeUp()
        shot("11-activity-owner-scrolled")
        app.swipeDown()
        app.swipeDown()

        tap(app.buttons["Walk details"])
        shot("12-task-detail")
        tap(app.buttons["Close"])

        tap(app.buttons["Breakfast details"])
        shot("13-task-detail-done")
        tap(app.buttons["Edit"])
        shot("14-task-editor")
        tap(app.buttons["Cancel"])
        tap(app.buttons["Close"])

        app.swipeUp()
        tap(app.buttons["Add a task"])
        shot("15-task-new")
        tap(app.buttons["Cancel"])
        app.swipeDown()

        // Late in the day everything is done, so undo one first.
        let complete = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Complete '")).firstMatch
        if !complete.waitForExistence(timeout: 1) {
            tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Completed'")).firstMatch)
            tap(app.buttons["Mark as not done"])
            shot("16a-undone")
        }
        for _ in 0..<3 where complete.exists && !complete.isHittable { app.swipeUp() }
        tap(complete)
        shot("16-completed-toast")
        tap(app.buttons["Add photo or note"])
        shot("17-completion-details")
        tap(app.buttons["Cancel"])
        app.swipeDown()
        app.swipeDown()

        tap(app.buttons["Emergency info"])
        shot("18-emergency")
        app.swipeUp()
        shot("19-emergency-scrolled")
        tap(app.buttons["Close"])

        tap(app.buttons["Notifications"])
        shot("20-notifications")
        tap(app.buttons["Close"])
    }

    private func ownerPetProfile() {
        tap(tab(1))
        shot("30-pet-owner")
        app.swipeUp()
        shot("31-pet-owner-scrolled")
        app.swipeUp()
        shot("32-pet-owner-bottom")

        tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Kayla'")).firstMatch)
        shot("33-edit-caretaker")
        app.swipeUp()
        shot("34-edit-caretaker-scrolled")
        tap(app.buttons["Cancel"])

        tap(app.buttons["Invite someone new"])
        shot("35-invite")
        tap(app.buttons["Cancel"])

        app.swipeDown()
        app.swipeDown()
        tap(app.buttons["Edit Felix's photo and details"])
        shot("36-edit-pet")
        app.swipeUp()
        shot("37-edit-pet-2")
        app.swipeUp()
        shot("38-edit-pet-3")
        tap(app.buttons["Cancel"])
    }

    private func me() {
        tap(tab(2))
        shot("40-me")
        app.swipeUp()
        shot("41-me-scrolled")
        app.swipeDown()
    }

    private func mochi() {
        tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Mochi'")).firstMatch)
        tap(tab(0))
        settle()
        shot("50-activity-mochi")
        tap(tab(1))
        shot("51-pet-mochi")
        app.swipeUp()
        shot("52-pet-mochi-scrolled")
        tap(tab(2))
        tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Felix'")).firstMatch)
    }

    private func caretaker() {
        tap(app.buttons["Caretaker (Andrew)"])
        shot("60-me-caretaker")
        tap(tab(0))
        settle()
        shot("61-activity-caretaker")
        tap(app.buttons["Post update"])
        shot("62-post-update")
        tap(app.buttons["Cancel"])
        tap(tab(1))
        shot("63-pet-caretaker")
        app.swipeUp()
        shot("64-pet-caretaker-scrolled")
        tap(tab(2))
        tap(app.buttons["Owner (Brian)"])
        tap(tab(0))
    }

    private func join() {
        tap(tab(2))
        app.swipeUp()
        tap(app.buttons["Join a pet with a code"])
        shot("70-join")
        tap(app.buttons["Use demo code"])
        tap(app.buttons["Join"])
        settle()
        for page in 1...5 {
            shot("7\(page)-meet-\(page)")
            let next = app.buttons["Next"]
            if next.exists { next.tap(); settle(0.6) }
        }
        tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Start caring for'")).firstMatch)
        settle(1.5)
        shot("76-after-join")
    }

    private func createPet() {
        shot("81-create-species")
        tap(app.buttons["Continue"])
        type("Rex", into: app.textFields.firstMatch)
        shot("82-create-name")
        tap(app.buttons["Continue"])
        shot("83-create-about")
        tap(app.buttons["Continue"])
        shot("84-create-routine")
        tap(app.buttons["Continue"])
        shot("85-create-emergency")
        tap(app.buttons["Continue"])
        type("Sam", into: app.textFields.firstMatch)
        shot("86-create-invite")
        tap(app.buttons["Create invite link"])
        shot("87-create-share")
        tap(app.buttons["Done"])
        settle(2)
        shot("88-new-pet-activity")
        tap(tab(1))
        shot("89-new-pet-profile")
    }

    // MARK: Helpers

    private func tab(_ index: Int) -> XCUIElement {
        app.tabBars.buttons.element(boundBy: index)
    }

    private func tap(_ element: XCUIElement, required: Bool = true) {
        if element.waitForExistence(timeout: required ? 4 : 0.5), element.isHittable {
            element.tap()
            settle()
        } else if required {
            XCTFail("Couldn't tap \(element)")
        }
    }

    private func type(_ text: String, into field: XCUIElement) {
        guard field.waitForExistence(timeout: 4) else { return XCTFail("No field for \(text)") }
        field.tap()
        field.typeText(text)
        settle()
    }

    private func settle(_ seconds: TimeInterval = 0.8) {
        Thread.sleep(forTimeInterval: seconds)
    }

    private func shot(_ name: String) {
        settle(0.4)
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        if let outputDir {
            try? screenshot.pngRepresentation.write(to: outputDir.appendingPathComponent("\(name).png"))
        }
    }
}
