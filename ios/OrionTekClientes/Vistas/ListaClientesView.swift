import SwiftUI

struct ListaClientesView: View {
    @State private var viewModel: ListaClientesViewModel
    @State private var clientePorBorrar: Cliente?
    @State private var confirmarBorrado = false
    @State private var mostrarFormulario = false

    private let servicio: ClienteServiceProtocol

    init(servicio: ClienteServiceProtocol) {
        self.servicio = servicio
        _viewModel = State(initialValue: ListaClientesViewModel(servicio: servicio))
    }

    var body: some View {
        NavigationStack {
            lista
                .overlay { aviso }
                .navigationTitle("Clientes")
                .searchable(text: $viewModel.busqueda, prompt: "Nombre o correo")
                .toolbar {
                    Button("Agregar cliente", systemImage: "plus") {
                        mostrarFormulario = true
                    }
                }
                .navigationDestination(for: Int.self) { id in
                    DetalleClienteView(clienteId: id, servicio: servicio, alCambiar: recargar)
                }
        }
        .sheet(isPresented: $mostrarFormulario) {
            FormularioClienteView(servicio: servicio, alGuardar: recargar)
        }
        // Al cambiar el texto, SwiftUI cancela la búsqueda anterior y empieza otra.
        .task(id: viewModel.busqueda) {
            await viewModel.buscar()
        }
        .alert("No se pudo completar", isPresented: $viewModel.mostrarAlerta) {
            Button("Aceptar") { }
        } message: {
            Text(viewModel.mensajeAlerta)
        }
    }

    private func recargar() {
        Task { await viewModel.cargar() }
    }

    private var lista: some View {
        List(viewModel.clientes) { cliente in
            NavigationLink(value: cliente.id) {
                FilaClienteView(cliente: cliente)
            }
            .swipeActions(allowsFullSwipe: false) {
                // Sin role destructive, porque quitaría la fila antes de confirmar.
                Button("Borrar", systemImage: "trash") {
                    clientePorBorrar = cliente
                    confirmarBorrado = true
                }
                .tint(.red)
            }
        }
        .refreshable {
            await viewModel.cargar()
        }
        .alert("¿Borrar cliente?", isPresented: $confirmarBorrado, presenting: clientePorBorrar) { cliente in
            Button("Borrar", role: .destructive) {
                Task { await viewModel.borrar(cliente) }
            }
            Button("Cancelar", role: .cancel) { }
        } message: { cliente in
            Text("Se borrará a \(cliente.nombre) con todas sus direcciones.")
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
            if viewModel.clientes.isEmpty {
                listaVacia
            }
        }
    }

    @ViewBuilder
    private var listaVacia: some View {
        if viewModel.busqueda.isEmpty {
            ContentUnavailableView(
                "No hay clientes",
                systemImage: "person.2",
                description: Text("Los clientes que agregues aparecerán aquí."))
        } else {
            ContentUnavailableView(
                "Sin resultados",
                systemImage: "magnifyingglass",
                description: Text("Ningún nombre o correo coincide con “\(viewModel.busqueda)”."))
        }
    }
}

#Preview {
    ListaClientesView(servicio: ClienteServiceFalso())
}
