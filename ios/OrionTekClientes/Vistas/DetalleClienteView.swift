import SwiftUI

struct DetalleClienteView: View {
    @State private var viewModel: DetalleClienteViewModel

    init(clienteId: Int, servicio: ClienteServiceProtocol) {
        _viewModel = State(initialValue: DetalleClienteViewModel(clienteId: clienteId, servicio: servicio))
    }

    var body: some View {
        List {
            if let cliente = viewModel.cliente {
                seccionDatos(cliente)
                seccionDirecciones(cliente.direcciones)
            }
        }
        .overlay { aviso }
        .navigationTitle(viewModel.cliente?.nombre ?? "Cliente")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // La acción llega con el formulario de cliente.
            Button("Editar") { }
                .disabled(viewModel.cliente == nil)
        }
        .task {
            await viewModel.cargar()
        }
    }

    private func seccionDatos(_ cliente: ClienteDetalle) -> some View {
        Section("Datos") {
            LabeledContent("Nombre", value: cliente.nombre)
            LabeledContent("Correo", value: cliente.correo)
            LabeledContent("Teléfono", value: cliente.telefono ?? "Sin teléfono")
            LabeledContent("Estado", value: cliente.activo ? "Activo" : "Inactivo")
            LabeledContent("Registrado") {
                Text(cliente.creadoEn, format: .dateTime.day().month(.wide).year())
            }
        }
    }

    private func seccionDirecciones(_ direcciones: [Direccion]) -> some View {
        Section("Direcciones") {
            if direcciones.isEmpty {
                Text("Este cliente no tiene direcciones.")
                    .foregroundStyle(.secondary)
            }
            ForEach(direcciones) { direccion in
                FilaDireccionView(direccion: direccion)
            }
            // La acción llega con la pantalla de dirección.
            Button("Agregar dirección", systemImage: "plus") { }
        }
    }

    @ViewBuilder
    private var aviso: some View {
        switch viewModel.estado {
        case .cargando:
            CargandoView()
        case .error(let mensaje):
            ErrorView(mensaje: mensaje) {
                Task { await viewModel.reintentar() }
            }
        case .listo:
            EmptyView()
        }
    }
}

#Preview {
    NavigationStack {
        DetalleClienteView(clienteId: 1, servicio: ClienteServiceFalso())
    }
}
