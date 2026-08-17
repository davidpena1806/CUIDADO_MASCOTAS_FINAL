//
//  CUIDADO_MASCOTAS_EVAFINALApp.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Punto de entrada de la aplicación.
//

import SwiftUI

@main
struct CUIDADO_MASCOTAS_EVAFINALApp: App {

    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
