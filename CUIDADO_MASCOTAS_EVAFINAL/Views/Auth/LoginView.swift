//
//  LoginView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Pantalla 1 de 5: Login (correo, contraseña, INGRESAR, link a Registro).
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var sesion: SesionViewModel

    @State private var correo: String
    @State private var contrasena: String
    @State private var mensajeError: String?
    @State private var ingresando = false
    @FocusState private var campoEnfocado: Campo?

    private enum Campo {
        case correo, contrasena
    }
    
    init(correoInicial: String = "", contrasenaInicial: String = ""){
            _correo = State(initialValue: correoInicial)
            _contrasena = State(initialValue: contrasenaInicial)
    }

    private var formularioValido: Bool {
        !correo.trimmingCharacters(in: .whitespaces).isEmpty && !contrasena.isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Image(systemName: "pawprint.circle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.tint)
                    Text("Cuidado Mascotas")
                        .font(.title.bold())
                }
                .padding(.top, 48)

                VStack(spacing: 16) {
                    TextField("Correo", text: $correo)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($campoEnfocado, equals: .correo)
                        .submitLabel(.next)
                        .onSubmit { campoEnfocado = .contrasena }
                        .estiloCampoTexto()

                    CampoContrasenaView(titulo: "Contraseña", texto: $contrasena, contentType: .password)
                        .focused($campoEnfocado, equals: .contrasena)
                        .submitLabel(.go)
                        .onSubmit { intentarIngresar() }

                    if let mensajeError {
                        Text(mensajeError)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button {
                        intentarIngresar()
                    } label: {
                        if ingresando {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Text("INGRESAR")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!formularioValido || ingresando)

                    NavigationLink {
                        RegistroView()
                    } label: {
                        (Text("¿No tienes cuenta? ") + Text("REGÍSTRATE").fontWeight(.semibold))
                            .font(.footnote)
                    }
                    .padding(.top, 8)

                    Text("Cuenta de prueba: demo@correo.com / Demo1234")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.top, 12)
                }
                .padding(.horizontal, 24)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Iniciar sesión")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func intentarIngresar() {
        guard formularioValido else { return }
        ingresando = true
        // Pequeño respiro para que el spinner sea visible incluso en un login
        // instantáneo local; refuerza que "algo está pasando" al tocar el botón.
        Task {
            try? await Task.sleep(nanoseconds: 200_000_000)
            mensajeError = sesion.iniciarSesion(correo: correo, contrasena: contrasena)
            ingresando = false
        }
    }
}
