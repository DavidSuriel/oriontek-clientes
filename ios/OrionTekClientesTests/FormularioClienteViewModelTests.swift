import XCTest
@testable import OrionTekClientes

@MainActor
final class FormularioClienteViewModelTests: XCTestCase {
    private let servicio = ClienteServiceFalso()

    func testPideNombreYCorreoSinEnviar() async throws {
        let viewModel = FormularioClienteViewModel(cliente: nil, servicio: servicio)
        viewModel.nombre = "   "

        let guardado = await viewModel.guardar()

        XCTAssertFalse(guardado)
        XCTAssertEqual(viewModel.errorNombre, "El nombre es obligatorio")
        XCTAssertEqual(viewModel.errorCorreo, "El correo es obligatorio")
        XCTAssertNil(viewModel.errorTelefono)
        let clientes = try await servicio.listarClientes(buscar: "")
        XCTAssertEqual(clientes.count, 3)
    }

    func testRechazaCorreosInvalidos() async {
        let viewModel = crearFormularioValido()

        for correo in ["carla", "carla@", "@ejemplo.com", "carla mendez@ejemplo.com"] {
            viewModel.correo = correo
            let guardado = await viewModel.guardar()
            XCTAssertFalse(guardado, correo)
            XCTAssertEqual(viewModel.errorCorreo, "El correo no es válido", correo)
        }
    }

    func testRechazaTextosMuyLargos() async {
        let viewModel = crearFormularioValido()
        viewModel.nombre = String(repeating: "a", count: 121)
        viewModel.correo = String(repeating: "a", count: 140) + "@ejemplo.com"
        viewModel.telefono = String(repeating: "8", count: 21)

        let guardado = await viewModel.guardar()

        XCTAssertFalse(guardado)
        XCTAssertEqual(viewModel.errorNombre, "El nombre no puede pasar de 120 caracteres")
        XCTAssertEqual(viewModel.errorCorreo, "El correo no puede pasar de 150 caracteres")
        XCTAssertEqual(viewModel.errorTelefono, "El teléfono no puede pasar de 20 caracteres")
    }

    func testCreaElClienteConLosDatosLimpios() async throws {
        let viewModel = crearFormularioValido()
        viewModel.nombre = "  Carla Méndez "
        viewModel.telefono = "  "

        let guardado = await viewModel.guardar()

        XCTAssertTrue(guardado)
        let clientes = try await servicio.listarClientes(buscar: "carla@ejemplo.com")
        XCTAssertEqual(clientes.map(\.nombre), ["Carla Méndez"])
        XCTAssertNil(clientes.first?.telefono)
    }

    func testEditaElClienteExistente() async throws {
        let ana = try await servicio.obtenerCliente(id: 1)
        let viewModel = FormularioClienteViewModel(cliente: ana, servicio: servicio)
        XCTAssertEqual(viewModel.correo, "ana@ejemplo.com")
        viewModel.activo = false

        let guardado = await viewModel.guardar()

        XCTAssertTrue(guardado)
        let editada = try await servicio.obtenerCliente(id: 1)
        XCTAssertFalse(editada.activo)
        XCTAssertEqual(editada.nombre, "Ana Pérez")
    }

    func testUnErrorDeLaAPIConservaLoEscrito() async {
        let mensaje = "Ya existe un cliente con el correo carla@ejemplo.com"
        servicio.error = .servidor(mensaje: mensaje)
        let viewModel = crearFormularioValido()

        let guardado = await viewModel.guardar()

        XCTAssertFalse(guardado)
        XCTAssertTrue(viewModel.mostrarAlerta)
        XCTAssertEqual(viewModel.mensajeAlerta, mensaje)
        XCTAssertEqual(viewModel.nombre, "Carla Méndez")
        XCTAssertEqual(viewModel.correo, "carla@ejemplo.com")
        XCTAssertFalse(viewModel.guardando)
    }

    private func crearFormularioValido() -> FormularioClienteViewModel {
        let viewModel = FormularioClienteViewModel(cliente: nil, servicio: servicio)
        viewModel.nombre = "Carla Méndez"
        viewModel.correo = "carla@ejemplo.com"
        return viewModel
    }
}
