import SwiftUI
import CoreData

struct AsignarVacunasView: View {
    
    @ObservedObject var mascota: Mascota
    @Environment(\.managedObjectContext) private var viewContext
    
    // Catálogo de vacunas disponibles
    private let vacunasDisponibles = [
        "Rabia",
        "Moquillo canino",
        "Parvovirus canino",
        "Adenovirus canino",
        "Parainfluenza canina",
        "Bordetella",
        "Leptospirosis",
        "Influenza canina",
        "Enfermedad de Lyme",
        "Coronavirus canino",
        "Crotalus"
    ]
    
    @State private var seleccionadas: Set<String> = []
    @State private var fechas: [String: Date] = [:]
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        List {
            
            Section {
                HStack(spacing: 12) {
                    RazaAsyncImageView(mascota: mascota)
                        .frame(width: 55, height: 55)
                    
                    VStack(alignment: .leading) {
                        Text(mascota.nombre)
                            .font(.headline)
                        
                        Text("\(mascota.raza.capitalized) · \(textoEdad)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            
            Section("Selecciona las vacunas") {
                
                ForEach(vacunasDisponibles, id: \.self) { nombre in
                    
                    Button {
                        alternarSeleccion(nombre)
                    } label: {
                        HStack {
                            Image(systemName:
                                seleccionadas.contains(nombre)
                                ? "checkmark.circle.fill"
                                : "circle"
                            )
                            .font(.title3)
                            .foregroundStyle(
                                seleccionadas.contains(nombre)
                                ? .green
                                : .secondary
                            )
                            
                            Text(nombre)
                                .foregroundStyle(.primary)
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            
            if !seleccionadas.isEmpty {
                
                Section("Fecha de cada vacuna") {
                    
                    ForEach(Array(seleccionadas).sorted(), id: \.self) { nombre in
                        
                        DatePicker(
                            nombre,
                            selection: Binding(
                                get: {
                                    fechas[nombre] ?? Date()
                                },
                                set: {
                                    fechas[nombre] = $0
                                }
                            ),
                            displayedComponents: .date
                        )
                    }
                }
            }
            
            Section {
                Button {
                    asignarVacunas()
                } label: {
                    HStack {
                        Spacer()
                        
                        Image(systemName: "syringe.fill")
                        
                        Text("Asignar vacunas")
                            .fontWeight(.semibold)
                        
                        Spacer()
                    }
                }
                .disabled(seleccionadas.isEmpty)
            }
        }
        .navigationTitle("Asignar vacunas")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Agregar o quitar vacunas
    
    private func alternarSeleccion(_ nombre: String) {
        
        if seleccionadas.contains(nombre) {
            seleccionadas.remove(nombre)
            fechas.removeValue(forKey: nombre)
        } else {
            seleccionadas.insert(nombre)
            fechas[nombre] = Date()
        }
    }
    
    // Guardar vacunas
    
    private func asignarVacunas() {
        
        for nombre in seleccionadas {
            
            // Evitar duplicar una vacuna que la mascota ya tiene
            let yaExiste = mascota.vacunasArray.contains {
                $0.nombre.caseInsensitiveCompare(nombre) == .orderedSame
            }
            
            if yaExiste {
                continue
            }
            
            let nuevaVacuna = Vacuna(context: viewContext)
            
            nuevaVacuna.id = UUID()
            nuevaVacuna.nombre = nombre
            nuevaVacuna.fecha = fechas[nombre] ?? Date()
            nuevaVacuna.aplicada = false
            
            // Relación con la mascota
            nuevaVacuna.mascota = mascota
        }
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error al guardar vacunas: \(error.localizedDescription)")
        }
    }
    
    private var textoEdad: String {
        mascota.edad == 1
            ? "1 año"
            : "\(mascota.edad) años"
    }
}
