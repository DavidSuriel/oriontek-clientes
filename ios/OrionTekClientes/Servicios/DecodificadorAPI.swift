import Foundation

extension JSONDecoder {
    static var api: JSONDecoder {
        let decodificador = JSONDecoder()
        decodificador.dateDecodingStrategy = .custom { decoder in
            let contenedor = try decoder.singleValueContainer()
            let texto = try contenedor.decode(String.self)

            // La cantidad de decimales varía y .iso8601 no los acepta, por eso se quitan.
            let sinDecimales = texto.replacingOccurrences(of: "\\.[0-9]+", with: "", options: .regularExpression)

            guard let fecha = ISO8601DateFormatter().date(from: sinDecimales) else {
                throw DecodingError.dataCorruptedError(in: contenedor, debugDescription: "Fecha inválida: \(texto)")
            }
            return fecha
        }
        return decodificador
    }
}
