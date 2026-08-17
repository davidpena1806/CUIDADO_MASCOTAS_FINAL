//
//  VacunasDetalleView.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Pantalla 5 de 5: Vacunas (detalle) — al tocar una mascota, lista de vacunas
//  con estado (Aplicada / Próxima / Vencida) y fecha. Se puede deslizar una
//  vacuna próxima o vencida para marcarla como aplicada.
//

import SwiftUI

struct VacunasDetalleView: View {
    @ObservedObject var mascota: Mascota
    
    @State private var mostrarAgregarVacuna = false
    
    private var totalAplicadas: Int {
        mascota.vacunasArray.filter { $0.estado == .aplicada }.count
    }
    private var totalVencidas: Int {
        mascota.vacunasArray.filter { $0.estado == .vencida }.count
    }
    private var totalProximas: Int {
        mascota.vacunasArray.filter { $0.estado == .proxima }.count
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    RazaAsyncImageView(mascota: mascota)
                        .frame(width: 70, height: 70)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(mascota.nombre)
                            .font(.title3.bold())
                        Text("\(mascota.raza.capitalized) · \(textoEdad)")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
                .listRowSeparator(.hidden)
            }

            if !mascota.vacunasArray.isEmpty {
                Section {
                    HStack(spacing: 20) {
                        resumen(numero: totalAplicadas, texto: "Aplicadas", color: .green)
                        resumen(numero: totalProximas, texto: "Próximas", color: .orange)
                        if totalVencidas > 0 {
                            resumen(numero: totalVencidas, texto: "Vencidas", color: .red)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
                }
            }

            Section("Vacunas") {
                if mascota.vacunasArray.isEmpty {
                    Text("Sin vacunas registradas todavía.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(mascota.vacunasArray) { vacuna in
                        VacunaRowView(vacuna: vacuna)
                    }
                }
            }
        }
        .navigationTitle(mascota.nombre)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    AsignarVacunasView(mascota: mascota)
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        // Botón azul inferior fijo parecido al diseño de tu app
                .safeAreaInset(edge: .bottom) {
                    Button(action: {
                        mostrarAgregarVacuna = true
                    }) {
                        HStack {
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .bold))
                            Text("AGREGAR VACUNA")
                                .font(.headline.weight(.bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.blue)
                        .cornerRadius(27)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                    }
                    .background(.ultraThinMaterial)
                }
                .sheet(isPresented: $mostrarAgregarVacuna) {
                    AgregarVacunaSheet(mascota: mascota)
                }    }

    private func resumen(numero: Int, texto: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(numero)")
                .font(.title2.bold())
                .foregroundStyle(color)
            Text(texto)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var textoEdad: String {
        mascota.edad == 1 ? "1 año" : "\(mascota.edad) años"
    }
}
