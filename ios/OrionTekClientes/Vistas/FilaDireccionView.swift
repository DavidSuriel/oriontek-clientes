import SwiftUI

struct FilaDireccionView: View {
    let direccion: Direccion

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(direccion.calle)
            Text("\(direccion.ciudad), \(direccion.provincia)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if direccion.principal {
                Label("Principal", systemImage: "star.fill")
                    .font(.caption)
                    .foregroundStyle(.tint)
            }
        }
    }
}
