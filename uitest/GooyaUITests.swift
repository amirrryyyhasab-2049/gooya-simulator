import XCTest

/// Diagnostic pass: the iOS file picker is a separate process whose contents
/// are not in the accessibility tree, so this pass taps by screen position and
/// records what each tap shows.
final class GooyaUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launch()
    }

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
        print("SHOT \(name)")
    }

    func tapAt(_ x: CGFloat, _ y: CGFloat) {
        let f = app.frame
        let p = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
            .withOffset(CGVector(dx: f.width * x, dy: f.height * y))
        p.tap()
        print("TAP-AT \(x),\(y)")
    }

    func pause(_ s: TimeInterval) {
        let d = Date().addingTimeInterval(s)
        while Date() < d { RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.2)) }
    }

    func testExplorePicker() throws {
        pause(3)
        shot("01-home")
        print("FRAME \(app.frame)")

        app.buttons["انتخاب فایل PDF"].tap()
        pause(6)
        shot("02-picker")

        // bottom tab bar: Browse
        tapAt(0.83, 0.896)
        pause(5)
        shot("03-browse")

        // list rows
        tapAt(0.50, 0.16)
        pause(5)
        shot("04-row1")

        tapAt(0.50, 0.25)
        pause(5)
        shot("05-row2")

        tapAt(0.50, 0.32)
        pause(5)
        shot("06-row3")
    }
}
