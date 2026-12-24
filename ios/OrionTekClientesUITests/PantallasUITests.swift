import XCTest

@MainActor
final class PantallasUITests: XCTestCase {
    func testAbreLaListaYEntraAUnDetalle() {
        let app = XCUIApplication()
        app.launchArguments = ["-usarDatosDePrueba"]
        app.launch()

        let primeraFila = app.cells.firstMatch
        XCTAssertTrue(primeraFila.waitForExistence(timeout: 10))
        guardarCapturas("lista")

        primeraFila.tap()
        XCTAssertTrue(app.navigationBars["Ana Pérez"].waitForExistence(timeout: 10))
        guardarCapturas("detalle")
    }

    private func guardarCapturas(_ pantalla: String) {
        guardarCaptura("\(pantalla)-claro", apariencia: .light)
        guardarCaptura("\(pantalla)-oscuro", apariencia: .dark)
        XCUIDevice.shared.appearance = .light
    }

    private func guardarCaptura(_ nombre: String, apariencia: XCUIDevice.Appearance) {
        XCUIDevice.shared.appearance = apariencia
        // El cambio de apariencia es animado y no hay un elemento que avise cuándo termina.
        sleep(2)

        let imagen = XCUIScreen.main.screenshot().pngRepresentation
        let adjunto = XCTAttachment(data: imagen, uniformTypeIdentifier: "public.png")
        adjunto.name = nombre
        adjunto.lifetime = .keepAlways
        add(adjunto)
    }
}
