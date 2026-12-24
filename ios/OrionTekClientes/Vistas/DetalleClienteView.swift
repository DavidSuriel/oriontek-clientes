import SwiftUI

struct DetalleClienteView: View {
    @State private var viewModel: DetalleClienteViewModel
    @State private var editarCliente = false
    @State private var agregarDireccion = false
    @State private var direccionPorEditar: Direccion?
    @State private var direccionPorBorrar: Direccion?
    @State private var confirmarBorrado = false

    private let servicio: ClienteServiceProtocol
    // Avisa a la lista para que se actualice.
    private let alCambiar: () -> Void

    init(clienteId: Int, servicio: ClienteServiceProtocol, alCambiar: @escaping () -> Void) {
        self.servicio = servicio
        self.alCambiar = alCambiar
        _viewModel = State(initialValue: DetalleClienteViewModel(clienteId: clienteId, servicio: servicio))
    }

    var body: some View {
        contenido
            .overlay { aviso }
            .navigationTitle(viewModel.cliente?.nombre ?? "Cliente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Editar") { editarCliente = true }
                    .disabled(viewModel.cliente == nil)
            }
            .task {
                await viewModel.cargar()
            }
            .sheet(isPresented: $editarCliente) {
                FormularioClienteView(cliente: viewModel.cliente, servicio: servicio, alGuardar: actualizar)
            }
            .sheet(isPresented: $agregarDireccion) { formularioDireccion(nil) }
            .sheet(item: $direccionPorEditar) { formularioDireccion($0) }
            .alert("No se pudo completar", isPresented: $viewModel.mostrarAlerta) {
                Button("Aceptar") { }
            } message: {
                Text(viewModel.mensajeAlerta)
            }
    }

    private var contenido: some View {
        List {
            if let cliente = viewModel.cliente {
                seccionDatos(cliente)
                seccionDirecciones(cliente.direcciones)
            }
        }
        .alert("¿Borrar dirección?", isPresented: $confirmarBorrado, presenting: direccionPorBorrar) { direccion in
            Button("Borrar", role: .destructive) { borrar(direccion) }
            Button("Cancelar", role: .cancel) { }
        } message: { direccion in
            Text("Se borrará \(direccion.calle), \(direccion.ciudad).")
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
                filaDireccion(direccion)
            }
            Button("Agregar dirección", systemImage: "plus") {
                agregarDireccion = true
            }
        }
    }

    private func filaDireccion(_ direccion: Direccion) -> some View {
        Button {
            direccionPorEditar = direccion
        } label: {
            FilaDireccionView(direccion: direccion)
                // Dentro de un botón, el texto saldría morado.
                .foregroundStyle(Color.primary)
        }
        .swipeActions(allowsFullSwipe: false) {
            // Sin role destructive, porque quitaría la fila antes de confirmar.
            Button("Borrar", systemImage: "trash") {
                direccionPorBorrar = direccion
                confirmarBorrado = true
            }
            .tint(.red)
        }
    }

    @ViewBuilder
    private func formularioDireccion(_ direccion: Direccion?) -> some View {
        if let cliente = viewModel.cliente {
            FormularioDireccionView(
                cliente: cliente, direccion: direccion, servicio: servicio, alGuardar: actualizar)
                // UIKit ya acomoda el teclado; sin esto SwiftUI lo haría otra vez.
                .ignoresSafeArea()
                .interactiveDismissDisabled()
        }
    }

    private func actualizar() {
        Task { await viewModel.cargar() }
        alCambiar()
    }

    private func borrar(_ direccion: Direccion) {
        Task {
            if await viewModel.borrar(direccion) {
                alCambiar()
            }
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
        DetalleClienteView(clienteId: 1, servicio: ClienteServiceFalso()) { }
    }
}
