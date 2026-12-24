import SwiftUI

// Permite usar la pantalla de UIKit dentro de SwiftUI.
struct FormularioDireccionView: UIViewControllerRepresentable {
    let cliente: ClienteDetalle
    var direccion: Direccion?
    let servicio: ClienteServiceProtocol
    let alGuardar: () -> Void

    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UINavigationController {
        let viewModel = FormularioDireccionViewModel(
            clienteId: cliente.id,
            direccion: direccion,
            esLaPrimera: cliente.direcciones.isEmpty,
            servicio: servicio)

        let pantalla = DireccionViewController(
            viewModel: viewModel,
            alCancelar: { dismiss() },
            alGuardar: {
                alGuardar()
                dismiss()
            })

        let navegacion = UINavigationController(rootViewController: pantalla)
        navegacion.view.tintColor = UIColor(named: "AccentColor")
        return navegacion
    }

    // Los datos solo se cargan al abrir: actualizarlos aquí borraría lo que se está escribiendo.
    func updateUIViewController(_ navegacion: UINavigationController, context: Context) { }
}
