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

    func labels(_ tag: String) {
        let all = app.descendants(matching: .any).allElementsBoundByIndex
        var out: [String] = []
        for e in all {
            let l = e.label
            if !l.isEmpty { out.append("\(e.elementType.rawValue):\(l)") }
        }
        print("LABELS \(tag) count=\(all.count) :: \(out.joined(separator: " | "))")
    }

    /// Tap a point given as fractions of the screen.
    func tapAt(_ x: CGFloat, _ y: CGFloat) {
        let f = app.frame
        let p = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
            .withOffset(CGVector(dx: f.width * x, dy: f.height * y))
        p.tap()
        print("TAP-AT \(x),\(y) on \(f)")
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
        pause(5)
        shot("02-picker")
        labels("picker")

        // Browse tab (bottom right)
        tapAt(0.83, 0.896)
        pause(4)
        shot("03-browse")
        labels("browse")

        // First location row
        tapAt(0.50, 0.20)
        pause(4)
        shot("04-first-row")
        labels("first-row")

        // Second location row
        tapAt(0.50, 0.30)
        pause(4)
        shot("05-second-row")
        labels("second-row")

        // Middle of the list, where a file row would be
        tapAt(0.50, 0.35)
        pause(4)
        shot("06-file-try")
        labels("file-try")
    }
}
