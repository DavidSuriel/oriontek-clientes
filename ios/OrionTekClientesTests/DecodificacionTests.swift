import XCTest
@testable import OrionTekClientes

// Los JSON son respuestas reales del backend.
final class DecodificacionTests: XCTestCase {
    // 2026-12-23T22:26:47Z
    private let fechaEsperada = Date(timeIntervalSince1970: 1798064807)

    func testDecodificaListaConTelefonoNullYSeisDecimales() throws {
        let json = """
        [{"id":5,"nombre":"Yokasta Guzmán","correo":"yokasta.guzman@ejemplo.com","telefono":null,\
        "activo":true,"creadoEn":"2026-12-23T22:26:47.212502Z"}]
        """

        let clientes = try JSONDecoder.api.decode([Cliente].self, from: Data(json.utf8))

        XCTAssertEqual(clientes.count, 1)
        XCTAssertEqual(clientes[0].nombre, "Yokasta Guzmán")
        XCTAssertNil(clientes[0].telefono)
        XCTAssertEqual(clientes[0].creadoEn, fechaEsperada)
    }

    func testDecodificaDetalleConDirecciones() throws {
        let json = """
        {"id":5,"nombre":"Yokasta Guzmán","correo":"yokasta.guzman@ejemplo.com","telefono":null,\
        "activo":true,"creadoEn":"2026-12-23T22:26:47.212502Z","direcciones":[{"id":9,\
        "calle":"Av. Constitución 88","ciudad":"San Cristóbal","provincia":"San Cristóbal","principal":true}]}
        """

        let cliente = try JSONDecoder.api.decode(ClienteDetalle.self, from: Data(json.utf8))

        XCTAssertEqual(cliente.direcciones.count, 1)
        XCTAssertEqual(cliente.direcciones[0].calle, "Av. Constitución 88")
        XCTAssertTrue(cliente.direcciones[0].principal)
    }

    func testDecodificaError404() throws {
        let json = """
        {"detail":"No existe un cliente con id 999999","status":404,"title":"Not Found"}
        """

        let error = try JSONDecoder.api.decode(RespuestaError.self, from: Data(json.utf8))

        XCTAssertEqual(error.mensaje, "No existe un cliente con id 999999")
    }

    func testDecodificaError400ConLosMensajesDeCadaCampo() throws {
        let json = """
        {"detail":"Hay datos inválidos","status":400,"title":"Bad Request",\
        "errores":{"correo":"El correo no es válido","nombre":"El nombre es obligatorio"}}
        """

        let error = try JSONDecoder.api.decode(RespuestaError.self, from: Data(json.utf8))

        XCTAssertEqual(error.mensaje, "Hay datos inválidos:\nEl correo no es válido\nEl nombre es obligatorio")
    }
}
