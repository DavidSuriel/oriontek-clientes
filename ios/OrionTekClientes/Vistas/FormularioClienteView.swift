import SwiftUI

struct FormularioClienteView: View {
    @State private var viewModel: FormularioClienteViewModel
    @Environment(\.dismiss) private var dismiss

    private let alGuardar: () -> Void

    init(cliente: ClienteDetalle? = nil, servicio: ClienteServiceProtocol, alGuardar: @escaping () -> Void) {
        self.alGuardar = alGuardar
        _viewModel = State(initialValue: FormularioClienteViewModel(cliente: cliente, servicio: servicio))
    }

    var body: some View {
        NavigationStack {
            formulario
                .disabled(viewModel.guardando)
                .overlay {
                    if viewModel.guardando { ProgressView() }
                }
                .navigationTitle(viewModel.titulo)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { botones }
        }
        // Se cierra solo con los botones, para no perder lo escrito al deslizar.
        .interactiveDismissDisabled()
        .alert("No se pudo guardar", isPresented: $viewModel.mostrarAlerta) {
            Button("Aceptar") { }
        } message: {
            Text(viewModel.mensajeAlerta)
        }
    }

    private var formulario: some View {
        Form {
            campo("Nombre", texto: $viewModel.nombre, error: viewModel.errorNombre)
                .textInputAutocapitalization(.words)
            campo("Correo", texto: $viewModel.correo, error: viewModel.errorCorreo)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
            campo("Teléfono", ayuda: "Opcional", texto: $viewModel.telefono, error: viewModel.errorTelefono)
                // El teclado de teléfono no trae el guion.
                .keyboardType(.numbersAndPunctuation)
            Toggle("Activo", isOn: $viewModel.activo)
                .tint(.accentColor)
        }
        .autocorrectionDisabled()
        .scrollDismissesKeyboard(.interactively)
    }

    @ToolbarContentBuilder
    private var botones: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancelar") { dismiss() }
                .disabled(viewModel.guardando)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Guardar", action: guardar)
                .disabled(viewModel.guardando)
        }
    }

    private func campo(
        _ titulo: String, ayuda: String = "Obligatorio", texto: Binding<String>, error: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titulo)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            TextField(titulo, text: texto, prompt: Text(ayuda))
                .accessibilityLabel(titulo)
            if let error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private func guardar() {
        Task {
            if await viewModel.guardar() {
                alGuardar()
                dismiss()
            }
        }
    }
}

#Preview {
    FormularioClienteView(servicio: ClienteServiceFalso()) { }
}
