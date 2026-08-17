//
//  RootView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Decide qué mostrar según haya o no una sesión iniciada: Login (con acceso
//  a Registro) o el flujo principal (Mis Mascotas → Agregar Mascota / Vacunas).
//

import SwiftUI

struct RootView: View {
    @StateObject private var sesion = SesionViewModel()

    var body: some View {
        Group {
            if sesion.cargandoSesionGuardada {
                ProgressView()
            } else if sesion.usuarioActual != nil {
                NavigationStack {
                    MisMascotasView()
                }
            } else {
                NavigationStack {
                    LoginView()
                }
            }
        }
        .environmentObject(sesion)
    }
}
