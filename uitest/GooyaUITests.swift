import XCTest

/// Diagnostic pass 3: the file picker's grid does not react to taps sent through
/// the app, so this pass tries a few other ways to touch the PDF tile.
final class GooyaUITests: XCTestCase {

    var app: XCUIApplication!
    var springboard: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        app.launch()
    }

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
        print("SHOT \(name)")
    }

    func pause(_ s: TimeInterval) {
        let d = Date().addingTimeInterval(s)
        while Date() < d { RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.2)) }
    }

    func appPoint(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        let f = app.frame
        return app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: f.width * x, dy: f.height * y))
    }

    func sbPoint(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        let f = springboard.frame
        return springboard.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: f.width * x, dy: f.height * y))
    }

    func dialogVisible() -> Bool {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "نوع PDF")).firstMatch.exists
    }

    func testTryPickerTaps() throws {
        pause(3)
        app.buttons["انتخاب فایل PDF"].tap()
        pause(6)
        appPoint(0.835, 0.915).tap()   // Browse tab
        pause(6)
        shot("01-browse")

        // 1. app coordinate, centre of the tile, immediate screenshot
        appPoint(0.179, 0.305).tap()
        pause(1)
        shot("02-app-centre")
        pause(3)

        // 2. springboard coordinate (goes to whatever is on top)
        if !dialogVisible() {
            sbPoint(0.179, 0.305).tap()
            pause(1)
            shot("03-sb-centre")
            pause(3)
        }

        // 3. press on the thumbnail
        if !dialogVisible() {
            appPoint(0.174, 0.235).press(forDuration: 0.2)
            pause(1)
            shot("04-app-press")
            pause(3)
        }

        // 4. press on the file name
        if !dialogVisible() {
            appPoint(0.174, 0.338).press(forDuration: 0.2)
            pause(1)
            shot("05-name-press")
            pause(3)
        }

        print("RESULT dialog=\(dialogVisible())")
        shot("06-end")
    }
}
