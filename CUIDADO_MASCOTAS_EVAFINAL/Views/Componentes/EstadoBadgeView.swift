//
//  EstadoBadgeView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Insignia visual genérica (usada para "Aplicada" / "Próxima").
//

import SwiftUI

struct EstadoBadgeView: View {
    let texto: String
    let color: Color

    var body: some View {
        Text(texto)
            .font(.caption.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}
