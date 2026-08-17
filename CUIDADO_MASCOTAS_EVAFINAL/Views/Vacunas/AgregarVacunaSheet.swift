//
//  AgregarVacunaSheet.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Created by XCODE on 16/08/26.
//

import SwiftUI

struct AgregarVacunaSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext

    @ObservedObject var mascota: Mascota

    @State private var nombreVacuna: String = ""
    @State private var fecha: Date = Date()
    @State private var aplicada: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Información de la Vacuna")) {
                    TextField("Nombre de la vacuna (ej. Rabia, Parvovirus)", text: $nombreVacuna)

                    DatePicker("Fecha", selection: $fecha, displayedComponents: .date)

                    Toggle("¿Ya fue aplicada?", isOn: $aplicada)
                }
            }
            .navigationTitle("Nueva Vacuna")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        guardarVacuna()
                    }
                    .disabled(nombreVacuna.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func guardarVacuna() {
        let nuevaVacuna = Vacuna(context: viewContext)
        nuevaVacuna.id = UUID()
        nuevaVacuna.nombre = nombreVacuna.trimmingCharacters(in: .whitespaces)
        nuevaVacuna.fecha = fecha
        nuevaVacuna.aplicada = aplicada
        nuevaVacuna.mascota = mascota

        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error al guardar la vacuna: \(error.localizedDescription)")
        }
    }
}
