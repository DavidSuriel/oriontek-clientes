import SwiftUI

struct FilaClienteView: View {
    let cliente: Cliente

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(cliente.nombre)
                    .font(.headline)
                Text(cliente.correo)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if !cliente.activo {
                Text("Inactivo")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.quaternary, in: Capsule())
            }
        }
    }
}
