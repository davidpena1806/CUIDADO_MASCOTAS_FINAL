//
//  PersistenceController.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Stack de Core Data de la aplicación. Además de exponer el contenedor
//  persistente compartido, siembra datos de ejemplo la primera vez que se
//  abre la app: un usuario de demo y 5 mascotas con sus vacunas.
//

import CoreData

struct PersistenceController {

    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(enMemoria: Bool = false) {
        // El nombre debe coincidir EXACTAMENTE con el del archivo .xcdatamodeld.
        container = NSPersistentContainer(name: "CUIDADO_MASCOTAS_EVAFINAL")

        if enMemoria {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Error al cargar el almacén de Core Data: \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

        if !enMemoria {
            sembrarDatosInicialesSiHaceFalta()
        }
    }

    /// Guarda el contexto principal si tiene cambios pendientes.
    func guardar() {
        let contexto = container.viewContext
        guard contexto.hasChanges else { return }
        do {
            try contexto.save()
        } catch {
            print("Error al guardar el contexto: \(error.localizedDescription)")
        }
    }

    // MARK: - Datos de ejemplo

    /// Estructura auxiliar solo para armar la semilla de datos; no es una entidad de Core Data.
    private struct MascotaSemilla {
        let nombre: String
        let raza: String
        let razaClaveAPI: String
        let edad: Int16
        /// (nombre de la vacuna, días de diferencia respecto a hoy, ya aplicada)
        let vacunas: [(String, Int, Bool)]
    }

    /// Crea, si es la primera vez que se abre la app, un usuario de demostración
    /// (demo@correo.com / Demo1234) y 5 mascotas de ejemplo con sus vacunas,
    /// para que las pantallas no arranquen vacías. Incluye a propósito los tres
    /// estados de vacuna (Aplicada / Próxima / Vencida) y una raza que solo se
    /// encuentra escribiendo en español ("Pastor Alemán"), para dejar probado
    /// que la búsqueda de razas funciona en español desde el primer uso.
    private func sembrarDatosInicialesSiHaceFalta() {
        let contexto = container.viewContext

        let solicitudUsuarios: NSFetchRequest<Usuario> = Usuario.fetchRequest()
        let totalUsuarios = (try? contexto.count(for: solicitudUsuarios)) ?? 0
        if totalUsuarios == 0 {
            let demo = Usuario(context: contexto)
            demo.id = UUID()
            demo.nombre = "Usuario Demo"
            demo.correo = "demo@correo.com"
            demo.contrasenaHash = PasswordHasher.hash("Demo1234")
        }

        let solicitudMascotas: NSFetchRequest<Mascota> = Mascota.fetchRequest()
        let totalMascotas = (try? contexto.count(for: solicitudMascotas)) ?? 0
        if totalMascotas == 0 {
            let calendario = Calendar.current
            let hoy = Date()

            let semillas: [MascotaSemilla] = [
                MascotaSemilla(nombre: "Firulais", raza: "Labrador", razaClaveAPI: "labrador", edad: 3, vacunas: [
                    ("Antirrábica", -200, true),
                    ("Parvovirus", -60, true),
                    ("Séxtuple", 30, false),
                ]),
                MascotaSemilla(nombre: "Toby", raza: "Caniche (Poodle)", razaClaveAPI: "poodle", edad: 2, vacunas: [
                    ("Moquillo", -90, true),
                    ("Antirrábica", 15, false),
                ]),
                MascotaSemilla(nombre: "Luna", raza: "Beagle", razaClaveAPI: "beagle", edad: 4, vacunas: [
                    ("Antirrábica", -400, true),
                    ("Séxtuple", -20, true),
                    ("Parvovirus", -10, false),   // vencida a propósito
                    ("Moquillo", 45, false),
                ]),
                MascotaSemilla(nombre: "Rocky", raza: "Husky Siberiano", razaClaveAPI: "husky", edad: 1, vacunas: [
                    ("Moquillo", -30, true),
                    ("Antirrábica", 10, false),
                ]),
                MascotaSemilla(nombre: "Diego", raza: "Pastor Alemán", razaClaveAPI: "germanshepherd", edad: 4, vacunas: [
                    ("Antirrábica", -100, true),
                    ("Parvovirus", -5, false),    // vencida a propósito
                    ("Séxtuple", 20, false),
                ]),
            ]

            for semilla in semillas {
                let mascota = Mascota(context: contexto)
                mascota.id = UUID()
                mascota.nombre = semilla.nombre
                mascota.raza = semilla.raza
                mascota.razaClaveAPI = semilla.razaClaveAPI
                mascota.edad = semilla.edad

                for (nombreVacuna, dias, aplicada) in semilla.vacunas {
                    let vacuna = Vacuna(context: contexto)
                    vacuna.id = UUID()
                    vacuna.nombre = nombreVacuna
                    vacuna.fecha = calendario.date(byAdding: .day, value: dias, to: hoy) ?? hoy
                    vacuna.aplicada = aplicada
                    vacuna.mascota = mascota
                }
            }
        }

        if contexto.hasChanges {
            do {
                try contexto.save()
            } catch {
                print("Error al sembrar datos iniciales: \(error.localizedDescription)")
            }
        }
    }
}
