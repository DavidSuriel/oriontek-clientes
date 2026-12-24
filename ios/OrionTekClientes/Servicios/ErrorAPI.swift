import Foundation

enum ErrorAPI: LocalizedError {
    case servidor(mensaje: String)
    case tiempoAgotado
    case sinConexion
    case respuestaInesperada

    var errorDescription: String? {
        switch self {
        case .servidor(let mensaje):
            return mensaje
        case .tiempoAgotado:
            return "El servidor tardó demasiado en responder. Inténtalo de nuevo."
        case .sinConexion:
            return "No se pudo conectar con el servidor. Revisa tu conexión a internet."
        case .respuestaInesperada:
            return "El servidor dio una respuesta inesperada. Inténtalo más tarde."
        }
    }
}

// Formato de los errores que manda la API. "errores" solo viene cuando falla la validación.
struct RespuestaError: Codable {
    let detail: String
    let errores: [String: String]?

    var mensaje: String {
        guard let errores, !errores.isEmpty else {
            return detail
        }
        return detail + ":\n" + errores.values.sorted().joined(separator: "\n")
    }
}
