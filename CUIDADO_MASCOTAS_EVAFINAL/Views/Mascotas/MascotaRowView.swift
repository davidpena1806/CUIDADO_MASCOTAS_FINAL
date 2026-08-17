//
//  MascotaRowView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//

import SwiftUI

struct MascotaRowView: View {
    @ObservedObject var mascota: Mascota

    var body: some View {
        HStack(spacing: 12) {
            RazaAsyncImageView(mascota: mascota)
                .frame(width: 50, height: 50)

            VStack(alignment: .leading, spacing: 4) {
                Text(mascota.nombre)
                    .font(.headline)
                Text(mascota.raza.capitalized)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(textoEdad)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private var textoEdad: String {
        mascota.edad == 1 ? "1 año" : "\(mascota.edad) años"
    }
}
