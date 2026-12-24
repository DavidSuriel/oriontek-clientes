import Foundation
import Observation

@MainActor
@Observable
final class DetalleClienteViewModel {
    private(set) var cliente: ClienteDetalle?
    private(set) var estado = EstadoCarga.cargando

    private let clienteId: Int
    private let servicio: ClienteServiceProtocol

    init(clienteId: Int, servicio: ClienteServiceProtocol) {
        self.clienteId = clienteId
        self.servicio = servicio
    }

    func cargar() async {
        do {
            cliente = try await servicio.obtenerCliente(id: clienteId)
            estado = .listo
        } catch is CancellationError {
            return
        } catch {
            estado = .error(mensaje: error.localizedDescription)
        }
    }

    func reintentar() async {
        estado = .cargando
        await cargar()
    }
}
