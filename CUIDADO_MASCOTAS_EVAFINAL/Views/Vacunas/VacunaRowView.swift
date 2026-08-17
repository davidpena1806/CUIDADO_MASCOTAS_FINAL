//
//  VacunaRowView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//

import SwiftUI

struct VacunaRowView: View {
    @ObservedObject var vacuna: Vacuna

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(vacuna.nombre)
                    .font(.headline)
                Text(vacuna.fecha.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            EstadoBadgeView(texto: vacuna.estado.texto, color: vacuna.estado.color)
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            if !vacuna.aplicada {
                Button {
                    vacuna.marcarComoAplicada()
                } label: {
                    Label("Aplicada", systemImage: "checkmark.circle.fill")
                }
                .tint(.green)
            }
        }
    }
}
