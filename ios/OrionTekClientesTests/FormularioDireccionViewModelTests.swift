import XCTest
@testable import OrionTekClientes

@MainActor
final class FormularioDireccionViewModelTests: XCTestCase {
    private let servicio = ClienteServiceFalso()

    func testPideTodosLosCamposSinEnviar() async throws {
        let viewModel = FormularioDireccionViewModel(
            clienteId: 3, direccion: nil, esLaPrimera: true, servicio: servicio)
        viewModel.calle = "   "

        let guardado = await viewModel.guardar()

        XCTAssertFalse(guardado)
        XCTAssertEqual(viewModel.errorCalle, "La calle es obligatoria")
        XCTAssertEqual(viewModel.errorCiudad, "La ciudad es obligatoria")
        XCTAssertEqual(viewModel.errorProvincia, "La provincia es obligatoria")
        let direcciones = try await servicio.listarDirecciones(clienteId: 3)
        XCTAssertTrue(direcciones.isEmpty)
    }

    func testRechazaTextosMuyLargos() async {
        let viewModel = crearFormularioValido()
        viewModel.calle = String(repeating: "a", count: 201)
        viewModel.ciudad = String(repeating: "a", count: 101)
        viewModel.provincia = String(repeating: "a", count: 101)

        let guardado = await viewModel.guardar()

        XCTAssertFalse(guardado)
        XCTAssertEqual(viewModel.errorCalle, "La calle no puede pasar de 200 caracteres")
        XCTAssertEqual(viewModel.errorCiudad, "La ciudad no puede pasar de 100 caracteres")
        XCTAssertEqual(viewModel.errorProvincia, "La provincia no puede pasar de 100 caracteres")
    }

    func testCreaLaDireccionConLosDatosLimpios() async throws {
        let viewModel = crearFormularioValido()
        viewModel.calle = "  Av. Independencia 20 "

        let guardado = await viewModel.guardar()

        XCTAssertTrue(guardado)
        let direcciones = try await servicio.listarDirecciones(clienteId: 3)
        XCTAssertEqual(direcciones.map(\.calle), ["Av. Independencia 20"])
        XCTAssertEqual(direcciones.map(\.principal), [true])
    }

    func testBloqueaPrincipalSoloCuandoLaAPINoDejaQuitarla() async throws {
        let direcciones = try await servicio.listarDirecciones(clienteId: 1)

        let primera = crearFormularioValido()
        let editaPrincipal = FormularioDireccionViewModel(
            clienteId: 1, direccion: direcciones[0], esLaPrimera: false, servicio: servicio)
        let editaOtra = FormularioDireccionViewModel(
            clienteId: 1, direccion: direcciones[1], esLaPrimera: false, servicio: servicio)

        XCTAssertTrue(primera.principalBloqueada && primera.principal)
        XCTAssertTrue(editaPrincipal.principalBloqueada && editaPrincipal.principal)
        XCTAssertFalse(editaOtra.principalBloqueada || editaOtra.principal)
    }

    func testEditarPuedeCambiarLaPrincipal() async throws {
        let mella = try await servicio.listarDirecciones(clienteId: 1)[1]
        let viewModel = FormularioDireccionViewModel(
            clienteId: 1, direccion: mella, esLaPrimera: false, servicio: servicio)
        viewModel.principal = true

        let guardado = await viewModel.guardar()

        XCTAssertTrue(guardado)
        let direcciones = try await servicio.listarDirecciones(clienteId: 1)
        XCTAssertEqual(direcciones.map(\.principal), [false, true])
    }

    func testUnErrorDeLaAPIConservaLoEscrito() async {
        servicio.error = .sinConexion
        let viewModel = crearFormularioValido()

        let guardado = await viewModel.guardar()

        XCTAssertFalse(guardado)
        XCTAssertEqual(viewModel.mensajeError, ErrorAPI.sinConexion.localizedDescription)
        XCTAssertEqual(viewModel.calle, "Av. Independencia 20")
        XCTAssertFalse(viewModel.guardando)
    }

    // El cliente 3 no tiene direcciones.
    private func crearFormularioValido() -> FormularioDireccionViewModel {
        let viewModel = FormularioDireccionViewModel(
            clienteId: 3, direccion: nil, esLaPrimera: true, servicio: servicio)
        viewModel.calle = "Av. Independencia 20"
        viewModel.ciudad = "Santo Domingo"
        viewModel.provincia = "Distrito Nacional"
        return viewModel
    }
}
