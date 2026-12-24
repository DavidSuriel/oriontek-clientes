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
            InicioView()
        }
    }
}
