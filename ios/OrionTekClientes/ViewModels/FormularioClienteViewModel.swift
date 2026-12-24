import Foundation
import Observation

@MainActor
@Observable
final class FormularioClienteViewModel {
    var nombre: String
    var correo: String
    var telefono: String
    var activo: Bool
    var mostrarAlerta = false

    private(set) var errorNombre: String?
    private(set) var errorCorreo: String?
    private(set) var errorTelefono: String?
    private(set) var mensajeAlerta = ""
    private(set) var guardando = false

    let titulo: String

    private let clienteId: Int?
    private let servicio: ClienteServiceProtocol

    // Sin cliente, el formulario crea uno nuevo.
    init(cliente: ClienteDetalle?, servicio: ClienteServiceProtocol) {
        clienteId = cliente?.id
        titulo = cliente == nil ? "Nuevo cliente" : "Editar cliente"
        nombre = cliente?.nombre ?? ""
        correo = cliente?.correo ?? ""
        telefono = cliente?.telefono ?? ""
        activo = cliente?.activo ?? true
        self.servicio = servicio
    }

    // Devuelve true si se guardó, para que la vista sepa si debe cerrarse.
    func guardar() async -> Bool {
        guard !guardando, validar() else { return false }
        guardando = true
        defer { guardando = false }

        do {
            try await enviar()
            return true
        } catch {
            mensajeAlerta = error.localizedDescription
            mostrarAlerta = true
            return false
        }
    }

    private func enviar() async throws {
        if let clienteId {
            _ = try await servicio.actualizarCliente(id: clienteId, datos: datos)
        } else {
            _ = try await servicio.crearCliente(datos)
        }
    }

    private var datos: DatosCliente {
        let telefonoLimpio = limpiar(telefono)
        return DatosCliente(
            nombre: limpiar(nombre),
            correo: limpiar(correo),
            telefono: telefonoLimpio.isEmpty ? nil : telefonoLimpio,
            activo: activo)
    }

    private func validar() -> Bool {
        errorNombre = validarNombre(limpiar(nombre))
        errorCorreo = validarCorreo(limpiar(correo))
        errorTelefono = limpiar(telefono).count > 20 ? "El teléfono no puede pasar de 20 caracteres" : nil
        return errorNombre == nil && errorCorreo == nil && errorTelefono == nil
    }

    private func validarNombre(_ texto: String) -> String? {
        if texto.isEmpty { return "El nombre es obligatorio" }
        if texto.count > 120 { return "El nombre no puede pasar de 120 caracteres" }
        return nil
    }

    private func validarCorreo(_ texto: String) -> String? {
        if texto.isEmpty { return "El correo es obligatorio" }
        if texto.count > 150 { return "El correo no puede pasar de 150 caracteres" }
        // Revisión básica: la validación completa la hace la API.
        if texto.range(of: "^[^@\\s]+@[^@\\s]+$", options: .regularExpression) == nil {
            return "El correo no es válido"
        }
        return nil
    }

    private func limpiar(_ texto: String) -> String {
        texto.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
