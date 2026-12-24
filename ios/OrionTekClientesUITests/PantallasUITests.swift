import XCTest

@MainActor
final class PantallasUITests: XCTestCase {
    func testAbreLaListaYEntraAUnDetalle() {
        let app = abrirApp()

        let primeraFila = app.cells.firstMatch
        XCTAssertTrue(primeraFila.waitForExistence(timeout: 10))
        guardarCaptura("lista")

        primeraFila.tap()
        XCTAssertTrue(app.navigationBars["Ana Pérez"].waitForExistence(timeout: 10))
        guardarCaptura("detalle")
    }

    func testCreaUnClienteYLeAgregaUnaDireccion() {
        let app = abrirApp()
        let agregarCliente = app.buttons["Agregar cliente"].firstMatch
        XCTAssertTrue(agregarCliente.waitForExistence(timeout: 10))
        agregarCliente.tap()

        escribir("Carla Méndez", en: "Nombre", app)
        escribir("carla@ejemplo.com", en: "Correo", app)
        escribir("809-555-0199", en: "Teléfono", app)
        guardarCaptura("formulario-cliente")
        app.buttons["Guardar"].firstMatch.tap()

        let filaCliente = fila(con: "Carla Méndez", app)
        XCTAssertTrue(filaCliente.waitForExistence(timeout: 10))
        filaCliente.tap()

        let agregarDireccion = app.buttons["Agregar dirección"].firstMatch
        XCTAssertTrue(agregarDireccion.waitForExistence(timeout: 10))
        agregarDireccion.tap()

        escribir("Av. Independencia 20", en: "Calle", app)
        escribir("Santo Domingo", en: "Ciudad", app)
        escribir("Distrito Nacional", en: "Provincia", app)
        XCTAssertFalse(app.switches["Dirección principal"].firstMatch.isEnabled)
        guardarCaptura("formulario-direccion")
        app.buttons["Guardar"].firstMatch.tap()

        XCTAssertTrue(fila(con: "Av. Independencia 20", app).waitForExistence(timeout: 10))
    }

    private func abrirApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-usarDatosDePrueba"]
        app.launch()
        return app
    }

    private func escribir(_ texto: String, en nombre: String, _ app: XCUIApplication) {
        let campo = app.textFields[nombre].firstMatch
        XCTAssertTrue(campo.waitForExistence(timeout: 10))
        campo.tap()
        campo.typeText(texto)
    }

    private func fila(con texto: String, _ app: XCUIApplication) -> XCUIElement {
        app.cells.containing(NSPredicate(format: "label CONTAINS %@", texto)).firstMatch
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
