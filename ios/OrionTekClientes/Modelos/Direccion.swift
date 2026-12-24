import Foundation

struct Direccion: Codable, Identifiable {
    let id: Int
    var calle: String
    var ciudad: String
    var provincia: String
    var principal: Bool
}
