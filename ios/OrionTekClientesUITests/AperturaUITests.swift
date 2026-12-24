import XCTest

final class AperturaUITests: XCTestCase {
    func testAbreLaApp() {
        let app = XCUIApplication()
        app.launchArguments = ["-usarDatosDePrueba"]
        app.launch()

        XCTAssertTrue(app.staticTexts["OrionTek Clientes"].waitForExistence(timeout: 10))
    }
}
