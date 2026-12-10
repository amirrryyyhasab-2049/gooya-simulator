import XCTest

/// Drives the real Gooya app in the iPhone simulator:
/// open the PDF button, pick the PDF file, choose "ساده", wait for the result.
final class GooyaUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launch()
    }

    // MARK: - Helpers

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
        print("SHOT \(name)")
    }

    func dump(_ tag: String) {
        print("=== TREE \(tag) START ===")
        print(app.debugDescription)
        print("=== TREE \(tag) END ===")
    }

    func element(_ predicate: NSPredicate) -> XCUIElement {
        return app.descendants(matching: .any).matching(predicate).firstMatch
    }

    @discardableResult
    func tapExact(_ labels: [String]) -> Bool {
        for l in labels {
            let e = element(NSPredicate(format: "label == %@", l))
            if e.exists && e.isHittable {
                e.tap()
                print("TAP exact \(l)")
                return true
            }
        }
        return false
    }

    @discardableResult
    func tapPrefix(_ prefixes: [String]) -> Bool {
        for p in prefixes {
            let e = element(NSPredicate(format: "label BEGINSWITH %@", p))
            if e.exists && e.isHittable {
                e.tap()
                print("TAP prefix \(p)")
                return true
            }
        }
        return false
    }

    @discardableResult
    func tapFile() -> Bool {
        for part in ["6491392", "0445"] {
            let e = element(NSPredicate(format: "label CONTAINS %@", part))
            if e.exists && e.isHittable {
                e.tap()
                print("TAP file \(part)")
                return true
            }
        }
        return false
    }

    func waitFor(_ predicate: NSPredicate, _ seconds: TimeInterval) -> Bool {
        let e = element(predicate)
        let ok = e.waitForExistence(timeout: seconds)
        print("WAIT \(predicate.predicateFormat) -> \(ok)")
        return ok
    }

    func pause(_ seconds: TimeInterval) {
        let d = Date().addingTimeInterval(seconds)
        while Date() < d {
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.2))
        }
    }

    // MARK: - The test

    func testImportPdfFromUi() throws {
        pause(3)
        shot("01-home")

        // 1. the PDF button inside the editor box
        var ok = tapExact(["انتخاب فایل PDF"])
        if !ok { ok = tapPrefix(["انتخاب فایل PDF"]) }
        XCTAssertTrue(ok, "PDF button not found on the home screen")
        pause(4)
        dump("picker")
        shot("02-picker")

        // 2. pick the file: recent list first, then Browse -> On My iPhone
        var picked = tapFile()
        if !picked {
            _ = tapExact(["مرور", "Browse"])
            pause(3)
            dump("browse")
            shot("03-browse")
            _ = tapExact(["روی iPhone من", "On My iPhone", "iPhone من"])
            pause(3)
            dump("local")
            shot("04-local")
            picked = tapFile()
        }
        print("RESULT picked=\(picked)")
        XCTAssertTrue(picked, "could not tap the PDF in the file picker")

        // 3. the type dialog
        pause(3)
        dump("after-pick")
        shot("05-after-pick")
        let typeSeen = waitFor(NSPredicate(format: "label CONTAINS %@", "نوع PDF"), 15)
        print("RESULT typeDialog=\(typeSeen)")
        XCTAssertTrue(typeSeen, "type dialog did not appear")

        // 4. choose the simple extraction
        ok = tapExact(["ساده"]) || tapPrefix(["ساده"])
        XCTAssertTrue(ok, "simple option not found")
        pause(1)
        shot("06-extracting")

        // 5. wait for the success dialog
        let success = waitFor(NSPredicate(format: "label CONTAINS %@", "تمام شد"), 120)
        print("RESULT successDialog=\(success)")
        shot("07-success")
        pause(6)

        // 6. the editor should now hold the text
        dump("editor")
        shot("08-editor")
        var chars = 0
        let tv = app.textViews.firstMatch
        if tv.exists, let v = tv.value as? String {
            chars = v.count
            print("EDITOR-SAMPLE \(String(v.prefix(120)).replacingOccurrences(of: "\n", with: " | "))")
        }
        print("RESULT success=\(success) chars=\(chars) picked=\(picked)")
        XCTAssertTrue(success && chars > 500, "import did not fill the editor")
    }
}
