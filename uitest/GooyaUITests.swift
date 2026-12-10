import XCTest

/// Full in-app test of the PDF feature, driven by touches only:
/// PDF button -> Browse -> the PDF file -> "ساده" -> success dialog -> editor text.
/// The iOS file picker runs in another process and is not in the accessibility
/// tree, so its two touches use screen positions taken from a screenshot.
final class GooyaUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launch()
    }

    // MARK: - Helpers

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
        print("SHOT \(name)")
    }

    func tapAt(_ x: CGFloat, _ y: CGFloat) {
        let f = app.frame
        app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
            .withOffset(CGVector(dx: f.width * x, dy: f.height * y))
            .tap()
        print("TAP-AT \(x),\(y)")
    }

    func pause(_ s: TimeInterval) {
        let d = Date().addingTimeInterval(s)
        while Date() < d { RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.2)) }
    }

    func waitFor(_ label: String, _ seconds: TimeInterval) -> Bool {
        let e = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", label)).firstMatch
        let ok = e.waitForExistence(timeout: seconds)
        print("WAIT '\(label)' -> \(ok)")
        return ok
    }

    // MARK: - The test

    func testImportPdfFromUi() throws {
        pause(3)
        shot("01-home")

        // 1. the PDF badge inside the editor box
        app.buttons["انتخاب فایل PDF"].tap()
        print("TAP pdf badge")
        pause(6)
        shot("02-picker")

        // 2. Browse tab of the system picker (lower right)
        tapAt(0.835, 0.915)
        pause(5)
        shot("03-browse")

        // 3. the first file tile (the test PDF)
        tapAt(0.174, 0.270)
        pause(5)
        shot("04-picked")

        // 4. the type dialog, back inside the app
        let dialog = waitFor("نوع PDF", 20)
        print("RESULT typeDialog=\(dialog)")
        shot("05-type-dialog")
        XCTAssertTrue(dialog, "the type dialog did not appear")

        // 5. simple extraction
        let simple = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", "ساده")).firstMatch
        XCTAssertTrue(simple.exists, "the simple option is missing")
        simple.tap()
        print("TAP sade")
        pause(1)
        shot("06-working")

        // 6. the success dialog
        let success = waitFor("تمام شد", 150)
        print("RESULT successDialog=\(success)")
        shot("07-success")
        pause(8)

        // 7. the text must now be in the editor
        shot("08-editor")
        var chars = 0
        var words = ""
        let tv = app.textViews.firstMatch
        if tv.exists, let v = tv.value as? String {
            chars = v.count
            print("EDITOR-SAMPLE \(String(v.prefix(100)).replacingOccurrences(of: "\n", with: " | "))")
        }
        let stats = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "واژه")).firstMatch
        if stats.exists { words = stats.label }
        if let h = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "خطا")).firstMatch as XCUIElement?,
           h.exists { print("ERROR-DIALOG \(h.label)") }
        print("RESULT chars=\(chars) stats=\(words)")
        print("RESULT success=\(success) chars=\(chars)")
        XCTAssertTrue(success && chars > 500, "the PDF text did not reach the editor")
    }
}
