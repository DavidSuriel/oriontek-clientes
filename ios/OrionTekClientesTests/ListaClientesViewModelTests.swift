import XCTest
@testable import OrionTekClientes

@MainActor
final class ListaClientesViewModelTests: XCTestCase {
    func testCargaLosClientes() async {
        let viewModel = ListaClientesViewModel(servicio: ClienteServiceFalso())
        XCTAssertEqual(viewModel.estado, .cargando)

        await viewModel.cargar()

        XCTAssertEqual(viewModel.estado, .listo)
        XCTAssertEqual(viewModel.clientes.count, 3)
    }

    func testBuscaPorNombre() async {
        let viewModel = ListaClientesViewModel(servicio: ClienteServiceFalso())
        viewModel.busqueda = "luis"

        await viewModel.buscar()

        XCTAssertEqual(viewModel.clientes.map(\.nombre), ["Luis Gómez"])
    }

    func testMuestraElErrorYPermiteReintentar() async {
        let servicio = ClienteServiceFalso()
        servicio.error = .sinConexion
        let viewModel = ListaClientesViewModel(servicio: servicio)

        await viewModel.cargar()
        XCTAssertEqual(viewModel.estado, .error(mensaje: ErrorAPI.sinConexion.localizedDescription))

        servicio.error = nil
        await viewModel.reintentar()
        XCTAssertEqual(viewModel.estado, .listo)
    }
}
