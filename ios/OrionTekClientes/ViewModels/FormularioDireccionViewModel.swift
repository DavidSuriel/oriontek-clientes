import Foundation

// No usa @Observable porque su pantalla es de UIKit y lee los valores al terminar de guardar.
@MainActor
final class FormularioDireccionViewModel {
    var calle: String
    var ciudad: String
    var provincia: String
    var principal: Bool

    private(set) var errorCalle: String?
    private(set) var errorCiudad: String?
    private(set) var errorProvincia: String?
    private(set) var mensajeError: String?
    private(set) var guardando = false

    let titulo: String
    let principalBloqueada: Bool
    let notaPrincipal: String

    private let clienteId: Int
    private let direccionId: Int?
    private let servicio: ClienteServiceProtocol

    // Sin dirección, el formulario crea una nueva.
    init(clienteId: Int, direccion: Direccion?, esLaPrimera: Bool, servicio: ClienteServiceProtocol) {
        self.clienteId = clienteId
        self.servicio = servicio
        direccionId = direccion?.id
        titulo = direccion == nil ? "Nueva dirección" : "Editar dirección"
        calle = direccion?.calle ?? ""
        ciudad = direccion?.ciudad ?? ""
        provincia = direccion?.provincia ?? ""

        // La API no deja a un cliente sin principal: en estos casos ignoraría un "false".
        principalBloqueada = direccion?.principal ?? esLaPrimera
        principal = principalBloqueada
        notaPrincipal = direccion == nil
            ? "La primera dirección siempre es la principal."
            : "Para cambiarla, marca otra dirección como principal."
    }

    // Devuelve true si se guardó, para que la pantalla sepa si debe cerrarse.
    func guardar() async -> Bool {
        mensajeError = nil
        guard !guardando, validar() else { return false }
        guardando = true
        defer { guardando = false }

        do {
            try await enviar()
            return true
        } catch {
            mensajeError = error.localizedDescription
            return false
        }
    }

    private func enviar() async throws {
        let datos = DatosDireccion(
            calle: limpiar(calle), ciudad: limpiar(ciudad),
            provincia: limpiar(provincia), principal: principal)

        if let direccionId {
            _ = try await servicio.actualizarDireccion(clienteId: clienteId, id: direccionId, datos: datos)
        } else {
            _ = try await servicio.crearDireccion(clienteId: clienteId, datos: datos)
        }
    }

    private func validar() -> Bool {
        errorCalle = validar(calle, nombre: "La calle", maximo: 200)
        errorCiudad = validar(ciudad, nombre: "La ciudad", maximo: 100)
        errorProvincia = validar(provincia, nombre: "La provincia", maximo: 100)
        return errorCalle == nil && errorCiudad == nil && errorProvincia == nil
    }

    private func validar(_ texto: String, nombre: String, maximo: Int) -> String? {
        let limpio = limpiar(texto)
        if limpio.isEmpty { return "\(nombre) es obligatoria" }
        if limpio.count > maximo { return "\(nombre) no puede pasar de \(maximo) caracteres" }
        return nil
    }

    private func limpiar(_ texto: String) -> String {
        texto.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
