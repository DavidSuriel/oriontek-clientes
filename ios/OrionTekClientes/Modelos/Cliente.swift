import Foundation

struct Cliente: Codable, Identifiable {
    let id: Int
    let nombre: String
    let correo: String
    let telefono: String?
    let activo: Bool
    let creadoEn: Date
}
