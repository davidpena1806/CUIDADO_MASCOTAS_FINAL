//
//  MisMascotasView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Pantalla 3 de 5: Mis Mascotas — tabla (ícono, nombre, raza, edad), buscador,
//  deslizar para eliminar, y botón + AGREGAR.
//

import SwiftUI

struct MisMascotasView: View {
    @EnvironmentObject private var sesion: SesionViewModel

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Mascota.nombre, ascending: true)],
        animation: .default
    )
    private var mascotas: FetchedResults<Mascota>

    @State private var mostrandoFormulario = false
    @State private var textoBusqueda = ""
    @State private var mascotaAEliminar: Mascota?
    
    private var mascotasDelUsuario: [Mascota] {
        guard let usuarioActual = sesion.usuarioActual else {
            return []
        }

        return mascotas.filter { mascota in
            mascota.usuario?.id == usuarioActual.id
        }
    }

    private var mascotasFiltradas: [Mascota] {
        guard !textoBusqueda.isEmpty else {
            return mascotasDelUsuario
        }

        return mascotasDelUsuario.filter {
            $0.nombre.localizedCaseInsensitiveContains(textoBusqueda)
                || $0.raza.localizedCaseInsensitiveContains(textoBusqueda)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if mascotasDelUsuario.isEmpty {
                EstadoVacioView(
                    icono: "pawprint",
                    titulo: "Aún no tienes mascotas",
                    mensaje: "Toca \"+ AGREGAR\" para registrar tu primera mascota."
                )
            } else if mascotasFiltradas.isEmpty {
                EstadoVacioView(
                    icono: "magnifyingglass",
                    titulo: "Sin resultados",
                    mensaje: "No encontramos ninguna mascota que coincida con \"\(textoBusqueda)\"."
                )
            } else {
                List {
                    ForEach(mascotasFiltradas) { mascota in
                        NavigationLink(value: mascota) {
                            MascotaRowView(mascota: mascota)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                mascotaAEliminar = mascota
                            } label: {
                                Label("Eliminar", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .searchable(text: $textoBusqueda, prompt: "Buscar por nombre o raza")
            }

            Button {
                mostrandoFormulario = true
            } label: {
                Text("+ AGREGAR")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }
        .navigationTitle("Mis Mascotas")
        .navigationDestination(for: Mascota.self) { mascota in
            VacunasDetalleView(mascota: mascota)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    sesion.cerrarSesion()
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                }
            }
        }
        .sheet(isPresented: $mostrandoFormulario) {
            NavigationStack {
                AgregarMascotaView()
                    .environmentObject(sesion)
            }
        }
        .confirmationDialog(
            "¿Eliminar a \(mascotaAEliminar?.nombre ?? "esta mascota")?",
            isPresented: Binding(
                get: { mascotaAEliminar != nil },
                set: { if !$0 { mascotaAEliminar = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Eliminar", role: .destructive) {
                if let mascota = mascotaAEliminar {
                    eliminar(mascota)
                }
                mascotaAEliminar = nil
            }
            Button("Cancelar", role: .cancel) {
                mascotaAEliminar = nil
            }
        } message: {
            Text("También se eliminará su historial de vacunas. Esta acción no se puede deshacer.")
        }
    }

    private func eliminar(_ mascota: Mascota) {
        let contexto = mascota.managedObjectContext
        contexto?.delete(mascota)
        do {
            try contexto?.save()
        } catch {
            print("Error al eliminar mascota: \(error.localizedDescription)")
        }
    }
}
