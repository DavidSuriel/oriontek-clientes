import Foundation

enum EstadoCarga: Equatable {
    case cargando
    case listo
    case error(mensaje: String)
}
