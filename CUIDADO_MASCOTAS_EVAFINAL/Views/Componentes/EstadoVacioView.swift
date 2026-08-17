//
//  EstadoVacioView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Vista informativa reutilizable para estados vacíos (sin mascotas, sin vacunas).
//

import SwiftUI

struct EstadoVacioView: View {
    let icono: String
    let titulo: String
    let mensaje: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icono)
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text(titulo)
                .font(.headline)
            Text(mensaje)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
