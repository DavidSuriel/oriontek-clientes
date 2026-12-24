import SwiftUI

@main
struct OrionTekClientesApp: App {
    private let servicio: ClienteServiceProtocol

    init() {
        if ProcessInfo.processInfo.arguments.contains("-usarDatosDePrueba") {
            servicio = ClienteServiceFalso()
        } else {
            servicio = ClienteService()
        }
    }

    var body: some Scene {
        WindowGroup {
            ListaClientesView(servicio: servicio)
                // Los textos están en español, así que las fechas también.
                .environment(\.locale, Locale(identifier: "es_DO"))
        }
    }
}
