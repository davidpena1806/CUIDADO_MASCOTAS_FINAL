//
//  AgregarMascotaView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Pantalla 4 de 5: Agregar Mascota — nombre, raza (con autocompletado desde
//  Dog CEO API, pero aceptando cualquier texto), edad, GUARDAR.
//

import SwiftUI

struct AgregarMascotaView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var sesion: SesionViewModel
    @StateObject private var viewModel = AgregarMascotaViewModel()
    @FocusState private var campoEnfocado: Campo?

    private enum Campo {
        case nombre, raza, edad
    }

    var body: some View {
        Form {
            Section("Datos de la mascota") {
                TextField("Nombre", text: $viewModel.nombre)
                    .focused($campoEnfocado, equals: .nombre)
                    .submitLabel(.next)
                    .onSubmit { campoEnfocado = .raza }

                VStack(alignment: .leading, spacing: 0) {
                    TextField("Raza (ej. Pastor Alemán, Labrador, Criollo…)", text: $viewModel.raza)
                        .focused($campoEnfocado, equals: .raza)
                        .submitLabel(.next)
                        .onSubmit { campoEnfocado = .edad }
                        .onChange(of: viewModel.raza) { _ in
                            viewModel.razaEditadaManualmente()
                        }

                    if campoEnfocado == .raza && !viewModel.sugerenciasRaza.isEmpty {
                        Divider()
                        ForEach(viewModel.sugerenciasRaza) { sugerencia in
                            Button {
                                viewModel.seleccionarRaza(sugerencia)
                                campoEnfocado = .edad
                            } label: {
                                Text(sugerencia.nombre)
                                    .foregroundStyle(.primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }

                if viewModel.cargandoRazas {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Cargando catálogo de razas…")
                            .foregroundStyle(.secondary)
                    }
                } else if let errorCarga = viewModel.errorCargaRazas {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(errorCarga)
                            .font(.footnote)
                            .foregroundStyle(.orange)
                        Text("Puedes seguir escribiendo la raza a mano; solo no habrá sugerencias.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Button("Reintentar") {
                            Task { await viewModel.cargarRazas() }
                        }
                        .font(.footnote)
                    }
                }

                TextField("Edad (años)", text: $viewModel.edadTexto)
                    .focused($campoEnfocado, equals: .edad)
                    .keyboardType(.numberPad)
                    .submitLabel(.done)
            }

            if let mensajeValidacion = viewModel.mensajeValidacion {
                Section {
                    Text(mensajeValidacion)
                        .foregroundStyle(.orange)
                        .font(.footnote)
                }
            }

            if let mensajeError = viewModel.mensajeError {
                Section {
                    Text(mensajeError)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
        }
        .navigationTitle("Agregar Mascota")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancelar") { dismiss() }
                    .disabled(viewModel.guardando)
            }
            ToolbarItem(placement: .confirmationAction) {
                if viewModel.guardando {
                    ProgressView()
                } else {
                    Button("GUARDAR") {
                        Task {
                            if await viewModel.guardar(usuario: sesion.usuarioActual) {
                                dismiss()
                            }
                        }
                    }
                    .disabled(!viewModel.formularioValido)
                }
            }
        }
        .task {
            await viewModel.cargarRazas()
        }
    }
}
