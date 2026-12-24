import Foundation

struct DatosCliente: Codable {
    var nombre: String
    var correo: String
    var telefono: String?
    var activo: Bool
}
