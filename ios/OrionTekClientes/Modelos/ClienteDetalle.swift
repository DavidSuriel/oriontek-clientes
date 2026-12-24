import Foundation

struct ClienteDetalle: Codable, Identifiable {
    let id: Int
    var nombre: String
    var correo: String
    var telefono: String?
    var activo: Bool
    let creadoEn: Date
    var direcciones: [Direccion]
}
