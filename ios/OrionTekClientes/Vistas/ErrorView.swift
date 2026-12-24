import SwiftUI

struct ErrorView: View {
    let mensaje: String
    let reintentar: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Algo salió mal", systemImage: "exclamationmark.triangle")
        } description: {
            Text(mensaje)
        } actions: {
            Button("Reintentar", action: reintentar)
                .buttonStyle(.borderedProminent)
        }
    }
}
