import SwiftUI

struct CargandoView: View {
    @State private var tardaMucho = false

    var body: some View {
        VStack(spacing: 12) {
            Image(decorative: "SimboloOrionTek")
            ProgressView()
            if tardaMucho {
                Text("Conectando con el servidor…")
                    .foregroundStyle(.secondary)
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(5))
            tardaMucho = !Task.isCancelled
        }
    }
}
