import Foundation

final class ClienteServiceFalso: ClienteServiceProtocol {
    // Permite a las pruebas simular que falla la lista, guardar o borrar.
    var error: ErrorAPI?

    private var siguienteId = 100

    private var clientes = [
        ClienteDetalle(
            id: 1, nombre: "Ana Pérez", correo: "ana@ejemplo.com", telefono: "809-555-0101",
            activo: true, creadoEn: Date(),
            direcciones: [
                Direccion(id: 1, calle: "Calle Duarte 10", ciudad: "Santiago", provincia: "Santiago", principal: true),
                Direccion(id: 2, calle: "Calle Mella 5", ciudad: "Moca", provincia: "Espaillat", principal: false)
            ]),
        ClienteDetalle(
            id: 2, nombre: "Luis Gómez", correo: "luis@ejemplo.com", telefono: nil,
            activo: true, creadoEn: Date(),
            direcciones: [
                Direccion(id: 3, calle: "Calle Colón 8", ciudad: "La Vega", provincia: "La Vega", principal: true)
            ]),
        ClienteDetalle(
            id: 3, nombre: "Rosa Díaz", correo: "rosa@ejemplo.com", telefono: "829-555-0103",
            activo: false, creadoEn: Date(), direcciones: [])
    ]

    // MARK: - Clientes

    func listarClientes(buscar: String) async throws -> [Cliente] {
        if let error { throw error }
        let encontrados = clientes.filter {
            buscar.isEmpty
                || $0.nombre.localizedCaseInsensitiveContains(buscar)
                || $0.correo.localizedCaseInsensitiveContains(buscar)
        }
        return encontrados.map(resumen)
    }

    func obtenerCliente(id: Int) async throws -> ClienteDetalle {
        clientes[try posicionCliente(id)]
    }

    func crearCliente(_ datos: DatosCliente) async throws -> Cliente {
        if let error { throw error }
        let nuevo = ClienteDetalle(
            id: nuevoId(), nombre: datos.nombre, correo: datos.correo, telefono: datos.telefono,
            activo: datos.activo, creadoEn: Date(), direcciones: [])
        clientes.append(nuevo)
        return resumen(nuevo)
    }

    func actualizarCliente(id: Int, datos: DatosCliente) async throws -> Cliente {
        if let error { throw error }
        let i = try posicionCliente(id)
        clientes[i].nombre = datos.nombre
        clientes[i].correo = datos.correo
        clientes[i].telefono = datos.telefono
        clientes[i].activo = datos.activo
        return resumen(clientes[i])
    }

    func borrarCliente(id: Int) async throws {
        if let error { throw error }
        let i = try posicionCliente(id)
        clientes.remove(at: i)
    }

    // MARK: - Direcciones

    func listarDirecciones(clienteId: Int) async throws -> [Direccion] {
        clientes[try posicionCliente(clienteId)].direcciones
    }

    func crearDireccion(clienteId: Int, datos: DatosDireccion) async throws -> Direccion {
        if let error { throw error }
        let i = try posicionCliente(clienteId)
        let nueva = Direccion(
            id: nuevoId(), calle: datos.calle, ciudad: datos.ciudad,
            provincia: datos.provincia, principal: datos.principal)
        clientes[i].direcciones.append(nueva)
        dejarUnaPrincipal(cliente: i, preferida: datos.principal ? nueva.id : nil)
        return clientes[i].direcciones[try posicionDireccion(nueva.id, cliente: i)]
    }

    func actualizarDireccion(clienteId: Int, id: Int, datos: DatosDireccion) async throws -> Direccion {
        if let error { throw error }
        let i = try posicionCliente(clienteId)
        let j = try posicionDireccion(id, cliente: i)
        clientes[i].direcciones[j].calle = datos.calle
        clientes[i].direcciones[j].ciudad = datos.ciudad
        clientes[i].direcciones[j].provincia = datos.provincia
        dejarUnaPrincipal(cliente: i, preferida: datos.principal ? id : nil)
        return clientes[i].direcciones[j]
    }

    func borrarDireccion(clienteId: Int, id: Int) async throws {
        if let error { throw error }
        let i = try posicionCliente(clienteId)
        let j = try posicionDireccion(id, cliente: i)
        clientes[i].direcciones.remove(at: j)
        dejarUnaPrincipal(cliente: i, preferida: nil)
    }

    // MARK: - Ayudas

    // Sin una preferida, conserva la principal actual o usa la primera.
    private func dejarUnaPrincipal(cliente i: Int, preferida: Int?) {
        let direcciones = clientes[i].direcciones
        let actual = direcciones.first { $0.principal } ?? direcciones.first
        let principalId = preferida ?? actual?.id
        for j in direcciones.indices {
            clientes[i].direcciones[j].principal = direcciones[j].id == principalId
        }
    }

    private func posicionCliente(_ id: Int) throws -> Int {
        guard let posicion = clientes.firstIndex(where: { $0.id == id }) else {
            throw ErrorAPI.servidor(mensaje: "No existe un cliente con id \(id)")
        }
        return posicion
    }

    private func posicionDireccion(_ id: Int, cliente i: Int) throws -> Int {
        guard let posicion = clientes[i].direcciones.firstIndex(where: { $0.id == id }) else {
            throw ErrorAPI.servidor(mensaje: "No existe una dirección con id \(id)")
        }
        return posicion
    }

    private func nuevoId() -> Int {
        siguienteId += 1
        return siguienteId
    }

    private func resumen(_ cliente: ClienteDetalle) -> Cliente {
        Cliente(
            id: cliente.id, nombre: cliente.nombre, correo: cliente.correo,
            telefono: cliente.telefono, activo: cliente.activo, creadoEn: cliente.creadoEn)
    }
}
