//
//  RegistroView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Pantalla 2 de 5: Registro (nombre, correo, contraseña, confirmar, REGISTRARME).
//

import SwiftUI

struct RegistroView: View {
    @EnvironmentObject private var sesion: SesionViewModel
    
    @State private var nombre = ""
    @State private var correo = ""
    @State private var contrasena = ""
    @State private var confirmarContrasena = ""
    @State private var mensajeError: String?
    @State private var registrando = false
    @FocusState private var campoEnfocado: Campo?
    @State private var irAlLogin = false
    
    private enum Campo {
        case nombre, correo, contrasena, confirmar
    }
    
    private var contrasenasCoinciden: Bool {
        confirmarContrasena.isEmpty || contrasena == confirmarContrasena
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                TextField("Nombre", text: $nombre)
                    .textContentType(.name)
                    .focused($campoEnfocado, equals: .nombre)
                    .submitLabel(.next)
                    .onSubmit { campoEnfocado = .correo }
                    .estiloCampoTexto()
                
                TextField("Correo", text: $correo)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($campoEnfocado, equals: .correo)
                    .submitLabel(.next)
                    .onSubmit { campoEnfocado = .contrasena }
                    .estiloCampoTexto()
                
                CampoContrasenaView(titulo: "Contraseña", texto: $contrasena, contentType: .newPassword)
                    .focused($campoEnfocado, equals: .contrasena)
                    .submitLabel(.next)
                    .onSubmit { campoEnfocado = .confirmar }
                
                VStack(alignment: .leading, spacing: 4) {
                    CampoContrasenaView(titulo: "Confirmar contraseña", texto: $confirmarContrasena, contentType: .newPassword)
                        .focused($campoEnfocado, equals: .confirmar)
                        .submitLabel(.go)
                        .onSubmit { intentarRegistrar() }
                    
                    if !contrasenasCoinciden {
                        Text("Las contraseñas no coinciden todavía.")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
                
                if let mensajeError {
                    Text(mensajeError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                Button {
                    intentarRegistrar()
                } label: {
                    if registrando {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        Text("REGISTRARME")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(registrando)
                .padding(.top, 8)
            }
            .padding(24)
            .navigationDestination(isPresented: $irAlLogin) {
                LoginView(
                    correoInicial: correo,
                    contrasenaInicial: contrasena
                )
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Crear cuenta")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
        
    private func intentarRegistrar() {
        registrando = true
            
        Task {
            try? await Task.sleep(nanoseconds: 200_000_000)
                
            let resultado = sesion.registrar(
                nombre: nombre,
                correo: correo,
                contrasena: contrasena,
                confirmarContrasena: confirmarContrasena
            )
                
            await MainActor.run {
                mensajeError = resultado
                registrando = false
                    
                if resultado == nil {
                    irAlLogin = true
                }
            }
        }
    }
}


