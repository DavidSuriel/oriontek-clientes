import Foundation
import Observation

@MainActor
@Observable
final class DetalleClienteViewModel {
    private(set) var cliente: ClienteDetalle?
    private(set) var estado = EstadoCarga.cargando
    private(set) var mensajeAlerta = ""
    var mostrarAlerta = false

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
            mostrarErrorDeCarga(error)
        }
    }

    func reintentar() async {
        estado = .cargando
        await cargar()
    }

    // Devuelve true si se borró, para que la vista avise a la lista.
    func borrar(_ direccion: Direccion) async -> Bool {
        do {
            try await servicio.borrarDireccion(clienteId: clienteId, id: direccion.id)
        } catch {
            alertar(error)
            return false
        }
        // Se vuelve a pedir porque, al borrar la principal, el servidor elige otra.
        await cargar()
        return true
    }

    // Si el cliente ya está en pantalla se conserva, y el error sale en una alerta.
    private func mostrarErrorDeCarga(_ error: Error) {
        if cliente != nil {
            alertar(error)
        } else {
            estado = .error(mensaje: error.localizedDescription)
        }
    }

    private func alertar(_ error: Error) {
        mensajeAlerta = error.localizedDescription
        mostrarAlerta = true
    }
}
