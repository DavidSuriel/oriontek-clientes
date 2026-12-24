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
                // Label dentro de una List separa demasiado el icono del texto.
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .accessibilityHidden(true)
                    Text("Principal")
                }
                .font(.caption)
                .foregroundStyle(.tint)
            }
        }
    }
}
