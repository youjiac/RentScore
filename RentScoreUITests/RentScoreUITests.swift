import XCTest

final class RentScoreUITests: XCTestCase {
    private func pause(_ seconds: Double = 1.0) {
        Thread.sleep(forTimeInterval: seconds)
    }

    @MainActor private func snap(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    /// Form 是 lazy 的，要往下捲到元件出現才找得到
    @MainActor private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        var tries = 0
        while !(element.exists && element.isHittable) && tries < 10 {
            // 從右側邊緣拖曳，避免捲到 MultiDatePicker 的月曆
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.985, dy: 0.75))
            let to = app.coordinate(withNormalizedOffset: CGVector(dx: 0.985, dy: 0.35))
            from.press(forDuration: 0.05, thenDragTo: to)
            tries += 1
        }
        XCTAssertTrue(element.exists && element.isHittable, "找不到 \(element)")
    }

    @MainActor private func scrollToTop(_ app: XCUIApplication) {
        for _ in 0..<8 { app.collectionViews.firstMatch.swipeDown() }
    }


    @MainActor func testDemoFlow() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        pause(1.5)

        app.buttons["addButton"].tap()
        let name = app.textFields["nameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        pause(1.2)

        // TextField
        name.tap()
        name.typeText("海大旁邊的套房\n")
        pause(0.8)

        // Picker（segmented）
        app.segmentedControls["typePicker"].buttons["整層"].tap()
        pause(1.0)

        // ColorPicker：開啟再關閉
        let color = app.buttons["colorPicker"]
        color.tap()
        pause(1.0)
        if app.buttons["關閉"].exists { app.buttons["關閉"].tap() } else { app.swipeDown() }
        pause(1.0)
        XCTAssertTrue(name.waitForExistence(timeout: 5))

        // Slider / Stepper
        let rent = app.sliders["rentSlider"]
        reveal(rent, in: app)
        rent.adjust(toNormalizedSliderPosition: 0.25)
        pause(0.8)
        let size = app.steppers["sizeStepper"]
        size.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        pause(0.5)

        // Toggle / 安靜 Slider
        let cooking = app.switches["可開伙"]
        reveal(cooking, in: app)
        cooking.tap()
        pause(0.5)
        app.switches["可報稅／租補"].tap()
        pause(0.5)
        let quiet = app.sliders["quietSlider"]
        reveal(quiet, in: app)
        quiet.adjust(toNormalizedSliderPosition: 0.75)
        pause(0.8)
        snap("form_inputs")

        // DatePicker（compact，彈出日曆後點旁邊關閉）與 MultiDatePicker
        let visit = app.datePickers["visitDatePicker"]
        reveal(visit, in: app)
        visit.buttons.element(boundBy: 0).tap()
        pause(1.5)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.04)).tap()
        pause(1.0)
        // 日期按鈕限定在 moveInPicker 內，不然會點到看房日 DatePicker 的月曆
        let moveIn = app.descendants(matching: .any).matching(identifier: "moveInPicker").firstMatch
        reveal(moveIn, in: app)
        let days = moveIn.buttons.matching(NSPredicate(format: "label MATCHES %@", ".*12月(1[0-9]|2[0-9])日.*"))
        XCTAssertGreaterThan(days.count, 2)
        let d0 = days.element(boundBy: 0), d2 = days.element(boundBy: 2)
        d0.tap()
        pause(0.4)
        d2.tap()
        pause(0.8)
        snap("move_in_days")

        // PhotosPicker：模擬器內建照片，選第一張
        let photo = app.descendants(matching: .any).matching(identifier: "photoPicker").firstMatch
        reveal(photo, in: app)
        photo.tap()
        let grid = app.images.matching(identifier: "PXGGridLayout-Info")
        XCTAssertTrue(grid.firstMatch.waitForExistence(timeout: 20))
        pause(1.0)
        snap("photos_picker")
        grid.element(boundBy: 0).tap()
        pause(2.0)

        // TextEditor + contextMenu
        let note = app.descendants(matching: .any).matching(identifier: "noteEditor").firstMatch
        reveal(note, in: app)
        note.tap()
        note.typeText("近捷運站，")
        pause(0.8)
        note.press(forDuration: 1.2)
        pause(1.0)
        let weak = app.buttons["水壓弱"]
        XCTAssertTrue(weak.waitForExistence(timeout: 5))
        snap("note_context_menu")
        weak.tap()
        pause(1.0)

        // 評分 → alert → 加入清單
        app.buttons["evaluateButton"].tap()
        XCTAssertTrue(app.alerts.buttons["加入清單"].waitForExistence(timeout: 5))
        pause(1.0)
        snap("score_alert")
        app.alerts.buttons["加入清單"].tap()
        pause(1.5)

        // 清單 row 的 contextMenu
        let row = app.staticTexts["海大旁邊的套房"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.press(forDuration: 1.2)
        let copy = app.buttons["複製一份"]
        XCTAssertTrue(copy.waitForExistence(timeout: 5))
        pause(1.0)
        snap("list_context_menu")
        copy.tap()
        pause(1.5)
        XCTAssertTrue(app.staticTexts["海大旁邊的套房（複本）"].exists)
    }
}
