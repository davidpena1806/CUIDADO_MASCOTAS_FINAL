//
//  CampoTextoView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Estilo de campo de texto reutilizable para los formularios de Login/Registro,
//  para que todos los campos se vean consistentes.
//

import SwiftUI

struct EstiloCampoTexto: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

extension View {
    func estiloCampoTexto() -> some View {
        modifier(EstiloCampoTexto())
    }
}
