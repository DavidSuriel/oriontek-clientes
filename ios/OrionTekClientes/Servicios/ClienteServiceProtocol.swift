import Foundation

protocol ClienteServiceProtocol {
    func listarClientes(buscar: String) async throws -> [Cliente]
    func obtenerCliente(id: Int) async throws -> ClienteDetalle
    func crearCliente(_ datos: DatosCliente) async throws -> Cliente
    func actualizarCliente(id: Int, datos: DatosCliente) async throws -> Cliente
    func borrarCliente(id: Int) async throws

    func listarDirecciones(clienteId: Int) async throws -> [Direccion]
    func crearDireccion(clienteId: Int, datos: DatosDireccion) async throws -> Direccion
    func actualizarDireccion(clienteId: Int, id: Int, datos: DatosDireccion) async throws -> Direccion
    func borrarDireccion(clienteId: Int, id: Int) async throws
}
