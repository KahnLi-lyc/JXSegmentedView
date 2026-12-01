import XCTest

/// 通过真实触摸验证玻璃装饰下方的选中、分页和可见状态。
@MainActor
final class GlassUITests: XCTestCase {
    func testTapCodeSelectionAndGeometryDuringRealPageDrag() {
        let app = launch()
        let first = item(0, in: app)
        let second = item(1, in: app)
        XCTAssertTrue(first.isSelected)
        second.tap()
        observe("selected=1 click=1 scroll=0", in: app)
        XCTAssertTrue(second.isSelected)
        XCTAssertFalse(first.isSelected)

        app.buttons["glass.selectFirst"].tap()
        observe("selected=0 click=1 scroll=0", in: app)
        XCTAssertTrue(first.isSelected)
        XCTAssertFalse(second.isSelected)
        app.staticTexts["glass.page.0"].swipeLeft()
        observe("selected=1 click=1 scroll=1", in: app)
        observe("interpolated=yes", in: app)
        XCTAssertTrue(app.staticTexts["glass.page.1"].isHittable)
        XCTAssertTrue(second.isSelected)
        XCTAssertFalse(first.isSelected)
    }

    func testModesRefreshEmptyReloadAndMaterial() {
        let app = launch()
        let expectedMaterial: String
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) { expectedMaterial = "glass" } else { expectedMaterial = "fallback" }
        #else
        expectedMaterial = "fallback"
        #endif

        observe("track=\(expectedMaterial) capsule=\(expectedMaterial)", in: app)
        app.buttons["glass.trackOnly"].tap()
        observe("track=\(expectedMaterial) capsule=hidden", in: app)
        app.buttons["glass.capsuleOnly"].tap()
        observe("track=hidden capsule=\(expectedMaterial)", in: app)
        app.buttons["glass.both"].tap()
        observe("track=\(expectedMaterial) capsule=\(expectedMaterial)", in: app)

        app.buttons["glass.refresh"].tap()
        XCTAssertTrue(app.staticTexts["Recent"].waitForExistence(timeout: 5) || item(0, in: app).label == "Recent")
        item(1, in: app).tap()
        XCTAssertFalse(item(0, in: app).isSelected)
        app.buttons["glass.empty"].tap()
        observe("track=hidden capsule=hidden", in: app)
        XCTAssertFalse(item(0, in: app).exists)
        app.buttons["glass.empty"].tap()
        observe("track=\(expectedMaterial) capsule=\(expectedMaterial)", in: app)
        XCTAssertTrue(item(0, in: app).isSelected)
    }

    func testRightToLeftLightAndDarkKeepLabelsUsable() {
        for appearance in ["light", "dark"] {
            let app = launch(arguments: ["--rtl", "--\(appearance)"])
            let first = item(0, in: app)
            let second = item(1, in: app)
            XCTAssertGreaterThan(first.frame.midX, second.frame.midX)
            observe("direction=rtl appearance=\(appearance)", in: app)
            app.staticTexts["glass.page.0"].swipeRight()
            observe("selected=1 click=0 scroll=1", in: app)
            observe("interpolated=yes", in: app)
            XCTAssertTrue(second.isSelected)
            let screenshot = XCTAttachment(screenshot: app.screenshot())
            screenshot.name = "glass-rtl-\(appearance)"
            screenshot.lifetime = .keepAlways
            add(screenshot)
            app.terminate()
        }
    }

    private func launch(arguments: [String] = []) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launch()
        XCTAssertTrue(item(0, in: app).waitForExistence(timeout: 10))
        return app
    }

    private func item(_ index: Int, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "JXSegmentedView.item.\(index)").firstMatch
    }

    private func observe(_ fragment: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let metric = app.staticTexts["glass.state"]
        let predicate = NSPredicate(format: "label CONTAINS %@", fragment)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: metric)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 7), .completed, metric.label, file: file, line: line)
    }
}
