import Foundation

final class ClienteService: ClienteServiceProtocol {
    private let urlClientes = URL(string: "https://oriontek-clientes.onrender.com/api/clientes")!

    // MARK: - Clientes

    func listarClientes(buscar: String) async throws -> [Cliente] {
        let datos = try await enviar("GET", a: urlDeBusqueda(buscar))
        return try JSONDecoder.api.decode([Cliente].self, from: datos)
    }

    func obtenerCliente(id: Int) async throws -> ClienteDetalle {
        let datos = try await enviar("GET", a: urlCliente(id))
        return try JSONDecoder.api.decode(ClienteDetalle.self, from: datos)
    }

    func crearCliente(_ datos: DatosCliente) async throws -> Cliente {
        let cuerpo = try JSONEncoder().encode(datos)
        let respuesta = try await enviar("POST", a: urlClientes, cuerpo: cuerpo)
        return try JSONDecoder.api.decode(Cliente.self, from: respuesta)
    }

    func actualizarCliente(id: Int, datos: DatosCliente) async throws -> Cliente {
        let cuerpo = try JSONEncoder().encode(datos)
        let respuesta = try await enviar("PUT", a: urlCliente(id), cuerpo: cuerpo)
        return try JSONDecoder.api.decode(Cliente.self, from: respuesta)
    }

    func borrarCliente(id: Int) async throws {
        _ = try await enviar("DELETE", a: urlCliente(id))
    }

    // MARK: - Direcciones

    func listarDirecciones(clienteId: Int) async throws -> [Direccion] {
        let datos = try await enviar("GET", a: urlDirecciones(clienteId))
        return try JSONDecoder.api.decode([Direccion].self, from: datos)
    }

    func crearDireccion(clienteId: Int, datos: DatosDireccion) async throws -> Direccion {
        let cuerpo = try JSONEncoder().encode(datos)
        let respuesta = try await enviar("POST", a: urlDirecciones(clienteId), cuerpo: cuerpo)
        return try JSONDecoder.api.decode(Direccion.self, from: respuesta)
    }

    func actualizarDireccion(clienteId: Int, id: Int, datos: DatosDireccion) async throws -> Direccion {
        let cuerpo = try JSONEncoder().encode(datos)
        let respuesta = try await enviar("PUT", a: urlDireccion(clienteId, id), cuerpo: cuerpo)
        return try JSONDecoder.api.decode(Direccion.self, from: respuesta)
    }

    func borrarDireccion(clienteId: Int, id: Int) async throws {
        _ = try await enviar("DELETE", a: urlDireccion(clienteId, id))
    }

    // MARK: - URLs

    private func urlCliente(_ id: Int) -> URL {
        urlClientes.appending(path: "\(id)")
    }

    private func urlDirecciones(_ clienteId: Int) -> URL {
        urlCliente(clienteId).appending(path: "direcciones")
    }

    private func urlDireccion(_ clienteId: Int, _ id: Int) -> URL {
        urlDirecciones(clienteId).appending(path: "\(id)")
    }

    private func urlDeBusqueda(_ texto: String) -> URL {
        // Se codifica a mano porque URLQueryItem deja el "+" igual y el servidor lo lee como espacio.
        guard !texto.isEmpty,
              let valor = texto.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
              let url = URL(string: urlClientes.absoluteString + "?buscar=" + valor) else {
            return urlClientes
        }
        return url
    }

    // MARK: - Red

    private func enviar(_ metodo: String, a url: URL, cuerpo: Data? = nil) async throws -> Data {
        var peticion = URLRequest(url: url)
        peticion.httpMethod = metodo
        peticion.httpBody = cuerpo
        peticion.setValue("application/json", forHTTPHeaderField: "Content-Type")
        // Render apaga el servidor cuando no se usa y tarda en volver a encenderlo.
        peticion.timeoutInterval = 150

        do {
            let (datos, respuesta) = try await URLSession.shared.data(for: peticion)
            try revisar(respuesta, datos)
            return datos
        } catch let error as URLError {
            throw traducir(error)
        }
    }

    private func revisar(_ respuesta: URLResponse, _ datos: Data) throws {
        guard let http = respuesta as? HTTPURLResponse else {
            throw ErrorAPI.respuestaInesperada
        }
        // El 204 de los DELETE no trae contenido.
        if http.statusCode == 204 {
            return
        }
        if (200...299).contains(http.statusCode) && http.mimeType == "application/json" {
            return
        }
        if let error = try? JSONDecoder.api.decode(RespuestaError.self, from: datos) {
            throw ErrorAPI.servidor(mensaje: error.mensaje)
        }
        throw ErrorAPI.respuestaInesperada
    }

    private func traducir(_ error: URLError) -> Error {
        switch error.code {
        case .cancelled:
            // Cancelar no es una falla: la pantalla puede ignorarlo sin mostrar un mensaje.
            return CancellationError()
        case .timedOut:
            return ErrorAPI.tiempoAgotado
        default:
            return ErrorAPI.sinConexion
        }
    }
}
