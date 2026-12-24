import Foundation
import Observation

// @MainActor asegura que los cambios que ve la pantalla ocurran en el hilo principal.
@MainActor
@Observable
final class ListaClientesViewModel {
    private(set) var clientes: [Cliente] = []
    private(set) var estado = EstadoCarga.cargando
    private(set) var mensajeAlerta = ""
    var mostrarAlerta = false
    var busqueda = ""

    private let servicio: ClienteServiceProtocol

    init(servicio: ClienteServiceProtocol) {
        self.servicio = servicio
    }

    func buscar() async {
        if !busqueda.isEmpty {
            // Espera a que la persona termine de escribir para no enviar una petición por letra.
            try? await Task.sleep(for: .milliseconds(300))
            if Task.isCancelled { return }
        }
        await cargar()
    }

    func cargar() async {
        do {
            let resultado = try await servicio.listarClientes(buscar: busqueda)
            if Task.isCancelled { return }
            clientes = resultado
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

    func borrar(_ cliente: Cliente) async {
        do {
            try await servicio.borrarCliente(id: cliente.id)
            clientes.removeAll { $0.id == cliente.id }
        } catch {
            alertar(error)
        }
    }

    // Si ya hay una lista en pantalla se conserva, y el error sale en una alerta.
    private func mostrarErrorDeCarga(_ error: Error) {
        if estado == .listo {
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
