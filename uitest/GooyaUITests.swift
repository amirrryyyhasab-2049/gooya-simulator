import XCTest

/// Full in-app test of the PDF feature, driven by touches only.
/// The iOS file picker runs in another process and is not in the accessibility
/// tree, so its touches use screen positions taken from a screenshot.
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

    func point(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        let f = app.frame
        return app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
            .withOffset(CGVector(dx: f.width * x, dy: f.height * y))
    }

    func pause(_ s: TimeInterval) {
        let d = Date().addingTimeInterval(s)
        while Date() < d { RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.2)) }
    }

    func dialogVisible() -> Bool {
        let e = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "نوع PDF")).firstMatch
        return e.exists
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

        app.buttons["انتخاب فایل PDF"].tap()
        print("TAP pdf badge")
        pause(6)
        shot("02-picker")

        // Browse tab of the system picker (lower right)
        point(0.835, 0.915).tap()
        print("TAP browse tab")
        pause(6)
        shot("03-browse")

        // The PDF tile: try the name label, then the thumbnail, then a double tap
        if !dialogVisible() {
            point(0.174, 0.338).tap()
            print("TAP file label")
            pause(5)
            shot("04-tap-label")
        }
        if !dialogVisible() {
            point(0.174, 0.280).tap()
            print("TAP file tile")
            pause(5)
            shot("05-tap-tile")
        }
        if !dialogVisible() {
            point(0.174, 0.280).doubleTap()
            print("DOUBLE TAP file tile")
            pause(5)
            shot("06-double-tap")
        }

        let dialog = waitFor("نوع PDF", 10)
        print("RESULT typeDialog=\(dialog)")
        shot("07-type-dialog")
        XCTAssertTrue(dialog, "the type dialog did not appear")

        // simple extraction
        let simple = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", "ساده")).firstMatch
        XCTAssertTrue(simple.exists, "the simple option is missing")
        simple.tap()
        print("TAP sade")
        pause(1)
        shot("08-working")

        let success = waitFor("تمام شد", 150)
        print("RESULT successDialog=\(success)")
        shot("09-success")
        pause(8)
        shot("10-editor")

        var chars = 0
        let tv = app.textViews.firstMatch
        if tv.exists, let v = tv.value as? String {
            chars = v.count
            print("EDITOR-SAMPLE \(String(v.prefix(100)).replacingOccurrences(of: "\n", with: " | "))")
        }
        let stats = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "واژه")).firstMatch
        print("RESULT chars=\(chars) stats=\(stats.exists ? stats.label : "-")")
        print("RESULT success=\(success) chars=\(chars)")
        XCTAssertTrue(success && chars > 500, "the PDF text did not reach the editor")
    }
}
