import XCTest

@MainActor
final class PantallasUITests: XCTestCase {
    func testAbreLaListaYEntraAUnDetalle() {
        let app = XCUIApplication()
        app.launchArguments = ["-usarDatosDePrueba"]
        app.launch()

        let primeraFila = app.cells.firstMatch
        XCTAssertTrue(primeraFila.waitForExistence(timeout: 10))
        guardarCaptura("lista")

        primeraFila.tap()
        XCTAssertTrue(app.navigationBars["Ana Pérez"].waitForExistence(timeout: 10))
        guardarCaptura("detalle")
    }

    private func guardarCaptura(_ nombre: String) {
        // Deja terminar la animación al abrir la pantalla.
        sleep(1)

        let imagen = XCUIScreen.main.screenshot().pngRepresentation
        let adjunto = XCTAttachment(data: imagen, uniformTypeIdentifier: "public.png")
        adjunto.name = nombre
        adjunto.lifetime = .keepAlways
        add(adjunto)
    }
}
