import XCTest

/// Drives the real Gooya app in the iPhone simulator:
/// open the PDF button, pick the PDF file, choose "ساده", wait for the result.
/// The iOS file picker runs in its own process, so the test also talks to it.
final class GooyaUITests: XCTestCase {

    var app: XCUIApplication!

    let pickerIDs = [
        "com.apple.DocumentManagerUICore",
        "com.apple.DocumentsApp",
        "com.apple.DocumentManager",
        "com.apple.MobileDocuments"
    ]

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

    func dump(_ tag: String, _ a: XCUIElement? = nil) {
        let target: XCUIElement = a ?? app
        print("=== TREE \(tag) START ===")
        print(target.debugDescription)
        print("=== TREE \(tag) END ===")
    }

    func element(_ predicate: NSPredicate, in root: XCUIElement? = nil) -> XCUIElement {
        return (root ?? app).descendants(matching: .any).matching(predicate).firstMatch
    }

    @discardableResult
    func tapExact(_ labels: [String], in root: XCUIElement? = nil) -> Bool {
        for l in labels {
            let e = element(NSPredicate(format: "label == %@", l), in: root)
            if e.exists && e.isHittable {
                e.tap()
                print("TAP exact \(l)")
                return true
            }
        }
        return false
    }

    @discardableResult
    func tapPrefix(_ prefixes: [String], in root: XCUIElement? = nil) -> Bool {
        for p in prefixes {
            let e = element(NSPredicate(format: "label BEGINSWITH %@", p), in: root)
            if e.exists && e.isHittable {
                e.tap()
                print("TAP prefix \(p)")
                return true
            }
        }
        return false
    }

    @discardableResult
    func tapFile(in root: XCUIElement? = nil) -> Bool {
        for part in ["6491392", "0445"] {
            let e = element(NSPredicate(format: "label CONTAINS %@", part), in: root)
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

    /// The picker is a separate process; find the one that is running.
    func pickerProcess() -> XCUIApplication? {
        for id in pickerIDs {
            let other = XCUIApplication(bundleIdentifier: id)
            let state = other.state
            print("PROC \(id) state=\(state.rawValue)")
            if state == .runningForeground || state == .runningBackground {
                return other
            }
        }
        return nil
    }

    // MARK: - The test

    func testImportPdfFromUi() throws {
        pause(3)
        shot("01-home")

        // 1. the PDF button inside the editor box
        var ok = tapExact(["انتخاب فایل PDF"])
        if !ok { ok = tapPrefix(["انتخاب فایل PDF"]) }
        XCTAssertTrue(ok, "PDF button not found on the home screen")
        pause(5)
        shot("02-picker")

        // 2. find the picker process and the PDF inside it
        let picker = pickerProcess()
        let root: XCUIElement? = picker
        if let p = picker { dump("picker", p) }
        shot("03-picker-tree")

        var picked = tapFile(in: root)
        if !picked {
            _ = tapExact(["مرور", "Browse", "مرور کنید"], in: root)
            pause(3)
            if let p = picker { dump("browse", p) }
            shot("04-browse")
            _ = tapExact(["روی iPhone من", "On My iPhone", "iPhone من"], in: root)
            pause(3)
            if let p = picker { dump("local", p) }
            shot("05-local")
            picked = tapFile(in: root)
        }
        print("RESULT picked=\(picked) picker=\(picker != nil)")
        XCTAssertTrue(picked, "could not tap the PDF in the file picker")

        // 3. the type dialog (back in the app)
        pause(3)
        shot("06-after-pick")
        dump("after-pick")
        let typeSeen = waitFor(NSPredicate(format: "label CONTAINS %@", "نوع PDF"), 15)
        print("RESULT typeDialog=\(typeSeen)")
        XCTAssertTrue(typeSeen, "type dialog did not appear")

        // 4. choose the simple extraction
        ok = tapExact(["ساده"]) || tapPrefix(["ساده"])
        XCTAssertTrue(ok, "simple option not found")
        pause(1)
        shot("07-extracting")

        // 5. wait for the success dialog
        let success = waitFor(NSPredicate(format: "label CONTAINS %@", "تمام شد"), 120)
        print("RESULT successDialog=\(success)")
        shot("08-success")
        pause(6)

        // 6. the editor should now hold the text
        dump("editor")
        shot("09-editor")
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
