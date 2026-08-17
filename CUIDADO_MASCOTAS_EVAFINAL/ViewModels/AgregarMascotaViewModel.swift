//
//  AgregarMascotaViewModel.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Maneja el formulario "Agregar Mascota": nombre, raza (con autocompletado
//  asistido contra Dog CEO API, pero sin obligar a elegir de la lista) y
//  edad, y el guardado en Core Data.
//
//  IMPORTANTE (corrección de bug): antes, GUARDAR solo se habilitaba si el
//  usuario tocaba una sugerencia de raza. Como el catálogo de Dog CEO viene
//  en inglés, escribir el nombre en español (ej. "pastor alemán") nunca
//  generaba una coincidencia, así que el botón se quedaba deshabilitado sin
//  ningún aviso. Ahora la raza es un campo de texto normal: las sugerencias
//  son solo una ayuda para completarlo más rápido y para asociar la foto
//  correcta, pero el usuario puede guardar con cualquier texto que escriba.
//

import Foundation
import CoreData

@MainActor
final class AgregarMascotaViewModel: ObservableObject {

    // MARK: - Límites de validación
    private static let edadMinima = 0
    private static let edadMaxima = 35
    private static let longitudMaximaNombre = 40
    private static let longitudMaximaRaza = 60

    // MARK: - Campos del formulario
    @Published var nombre: String = ""
    @Published var raza: String = ""
    @Published var edadTexto: String = ""

    /// Clave real de Dog CEO asociada a `raza`, si el usuario tocó una sugerencia
    /// (o si lo que escribió coincide exactamente con una raza conocida).
    /// Se usa únicamente para traer una foto más precisa; nunca bloquea el guardado.
    private var claveAPIResuelta: String?

    // MARK: - Estado de la búsqueda de raza
    @Published var razasDisponibles: [Raza] = []
    @Published var cargandoRazas = false
    @Published var errorCargaRazas: String?

    // MARK: - Estado general
    @Published var mensajeError: String?
    @Published var guardando = false

    private let contexto: NSManagedObjectContext
    private let breedService: BreedService
//    private let sesion: SesionViewModel

    /// Sugerencias filtradas localmente contra el catálogo ya descargado, según lo que el usuario escribe.
    var sugerenciasRaza: [Raza] {
        let texto = raza.trimmingCharacters(in: .whitespaces)
        guard !texto.isEmpty else { return [] }
        return Array(
            razasDisponibles
                .filter { $0.nombre.localizedCaseInsensitiveContains(texto) }
                .prefix(8)
        )
    }

    var edadValida: Int16? {
        guard let numero = Int(edadTexto), numero >= Self.edadMinima, numero <= Self.edadMaxima else {
            return nil
        }
        return Int16(numero)
    }

    var formularioValido: Bool {
        !nombre.trimmingCharacters(in: .whitespaces).isEmpty
            && !raza.trimmingCharacters(in: .whitespaces).isEmpty
            && edadValida != nil
    }

    /// Mensaje de ayuda cuando el usuario ya escribió algo pero el formulario aún no es válido,
    /// para que quede claro qué falta en vez de solo ver el botón deshabilitado.
    var mensajeValidacion: String? {
        if nombre.trimmingCharacters(in: .whitespaces).isEmpty { return nil }
        if raza.trimmingCharacters(in: .whitespaces).isEmpty { return nil }
        if !edadTexto.isEmpty && edadValida == nil {
            return "La edad debe ser un número entre \(Self.edadMinima) y \(Self.edadMaxima)."
        }
        return nil
    }

    init(
        contexto: NSManagedObjectContext = PersistenceController.shared.container.viewContext,
        breedService: BreedService = .shared
//        sesion: SesionViewModel
    ) {
        self.contexto = contexto
        self.breedService = breedService
//        self.sesion = sesion
    }

    func cargarRazas() async {
        guard razasDisponibles.isEmpty else { return }
        cargandoRazas = true
        errorCargaRazas = nil
        defer { cargandoRazas = false }
        do {
            razasDisponibles = try await breedService.obtenerRazas()
        } catch {
            errorCargaRazas = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func seleccionarRaza(_ sugerencia: Raza) {
        raza = sugerencia.nombre
        claveAPIResuelta = sugerencia.id
    }

    /// El campo de raza cambió por escritura manual: si el texto ya no coincide
    /// con la sugerencia que se había tocado, se olvida la clave asociada
    /// (para no mezclar la foto de una raza con el nombre de otra).
    func razaEditadaManualmente() {
        if let coincidencia = razasDisponibles.first(where: { $0.nombre == raza }) {
            claveAPIResuelta = coincidencia.id
        } else {
            claveAPIResuelta = nil
        }
    }

    @discardableResult
    func guardar(usuario: Usuario?) async -> Bool {
        let nombreLimpio = String(nombre.trimmingCharacters(in: .whitespaces).prefix(Self.longitudMaximaNombre))
        let razaLimpia = String(raza.trimmingCharacters(in: .whitespaces).prefix(Self.longitudMaximaRaza))

        guard !nombreLimpio.isEmpty, !razaLimpia.isEmpty, let edad = edadValida else {
            mensajeError = mensajeValidacion ?? "Completa el nombre, la raza y una edad válida (\(Self.edadMinima)-\(Self.edadMaxima))."
            return false
        }

        guardando = true
        defer { guardando = false }

        let mascota = Mascota(context: contexto)
        mascota.id = UUID()
        mascota.nombre = nombreLimpio
        mascota.raza = razaLimpia
        mascota.razaClaveAPI = claveAPIResuelta
        mascota.edad = edad
        
        guard let usuario = usuario else {
            contexto.delete(mascota)
            mensajeError = "No hay un usuario con sesión iniciada."
            return false
        }

        mascota.usuario = usuario

        mascota.usuario = usuario

        // Intenta resolver de una vez la foto referencial (mejora la primera
        // aparición en "Mis Mascotas"); si falla, no bloquea el guardado —
        // RazaAsyncImageView lo reintentará más adelante.
        if let url = try? await breedService.obtenerImagen(claveAPI: claveAPIResuelta, nombreRaza: razaLimpia) {
            mascota.fotoURL = url.absoluteString
        }

        do {
            try contexto.save()
            return true
        } catch {
            contexto.rollback()
            mensajeError = "No se pudo guardar la mascota: \(error.localizedDescription)"
            return false
        }
    }
}
