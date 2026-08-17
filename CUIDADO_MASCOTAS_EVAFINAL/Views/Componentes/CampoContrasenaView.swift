//
//  CampoContrasenaView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Campo de contraseña reutilizable con botón para mostrar/ocultar el texto.
//

import SwiftUI

struct CampoContrasenaView: View {
    let titulo: String
    @Binding var texto: String
    var contentType: UITextContentType = .password

    @State private var mostrarTexto = false

    var body: some View {
        HStack {
            Group {
                if mostrarTexto {
                    TextField(titulo, text: $texto)
                } else {
                    SecureField(titulo, text: $texto)
                }
            }
            .textContentType(contentType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            Button {
                mostrarTexto.toggle()
            } label: {
                Image(systemName: mostrarTexto ? "eye.slash" : "eye")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
