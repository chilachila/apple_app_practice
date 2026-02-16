import XCTest

@MainActor
final class AIChatUITests: XCTestCase {

    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launch()
    }

    func testAppLaunches() throws {
        // Verify the app launches and shows the navigation title
        XCTAssertTrue(app.navigationBars["AI Chat"].waitForExistence(timeout: 5))
    }

    func testPromptInputExists() throws {
        let input = app.textFields["promptInput"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
    }

    func testSendButtonExists() throws {
        let button = app.buttons["sendButton"]
        XCTAssertTrue(button.waitForExistence(timeout: 5))
    }

    func testSendMessageShowsResponse() throws {
        let input = app.textFields["promptInput"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.tap()
        input.typeText("Hello AI")

        let sendButton = app.buttons["sendButton"]
        sendButton.tap()

        // Should show user message
        let userMessage = app.staticTexts["userMessage"]
        XCTAssertTrue(userMessage.waitForExistence(timeout: 5))

        // Should show response (even if error, since providers are stubs)
        let response = app.staticTexts["responseOutput"]
        XCTAssertTrue(response.waitForExistence(timeout: 10))

        // Capture screenshot
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "After-Send-Message"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
