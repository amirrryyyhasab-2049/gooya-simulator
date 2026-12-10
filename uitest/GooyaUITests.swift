import XCTest

/// Diagnostic pass 2: tap the Browse tab with corrected coordinates, then walk
/// down the list and record what each position shows.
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
        app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
            .withOffset(CGVector(dx: f.width * x, dy: f.height * y))
            .tap()
        print("TAP-AT \(x),\(y)")
    }

    func pause(_ s: TimeInterval) {
        let d = Date().addingTimeInterval(s)
        while Date() < d { RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.2)) }
    }

    func testExploreBrowse() throws {
        pause(3)
        app.buttons["انتخاب فایل PDF"].tap()
        pause(6)
        shot("01-picker")

        // Browse tab, lower right
        tapAt(0.835, 0.915)
        pause(5)
        shot("02-browse")

        // walk down the first list rows
        tapAt(0.50, 0.14)
        pause(4)
        shot("03-row-a")

        tapAt(0.50, 0.21)
        pause(4)
        shot("04-row-b")

        tapAt(0.50, 0.28)
        pause(4)
        shot("05-row-c")

        tapAt(0.50, 0.36)
        pause(4)
        shot("06-row-d")
    }
}
