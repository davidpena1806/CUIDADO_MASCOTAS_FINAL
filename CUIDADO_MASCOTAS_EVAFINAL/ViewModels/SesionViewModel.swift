//
//  SesionViewModel.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Maneja el inicio de sesión, el registro y el estado de la sesión actual.
//  Toda la validación es local contra Core Data (no hay backend propio).
//
//  La sesión persiste entre aperturas de la app: se guarda el id del usuario
//  en UserDefaults y se restaura al iniciar, para no pedir login cada vez.
//

import Foundation
import CoreData

@MainActor
final class SesionViewModel: ObservableObject {

    private static let claveUsuarioGuardado = "sesion_usuario_id"

    /// Usuario con la sesión iniciada. Mientras sea nil, se muestra la pantalla de Login.
    @Published var usuarioActual: Usuario?

    @Published var cargandoSesionGuardada = true

    private let contexto: NSManagedObjectContext

    init(contexto: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.contexto = contexto
        restaurarSesionGuardada()
    }

    private func normalizarCorreo(_ correo: String) -> String {
        correo.trimmingCharacters(in: .whitespaces).lowercased()
    }

    /// Al abrir la app, intenta recuperar la sesión de la última vez (si el
    /// usuario sigue existiendo en Core Data).
    private func restaurarSesionGuardada() {
        defer { cargandoSesionGuardada = false }
        guard let idTexto = UserDefaults.standard.string(forKey: Self.claveUsuarioGuardado),
              let id = UUID(uuidString: idTexto) else {
            return
        }
        let solicitud: NSFetchRequest<Usuario> = Usuario.fetchRequest()
        solicitud.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        solicitud.fetchLimit = 1
        usuarioActual = try? contexto.fetch(solicitud).first
    }

    private func guardarSesion(_ usuario: Usuario?) {
        if let usuario {
            UserDefaults.standard.set(usuario.id.uuidString, forKey: Self.claveUsuarioGuardado)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.claveUsuarioGuardado)
        }
    }

    /// Intenta iniciar sesión. Devuelve un mensaje de error si falla, o nil si tuvo éxito.
    func iniciarSesion(correo: String, contrasena: String) -> String? {
        let correoNormalizado = normalizarCorreo(correo)
        guard !correoNormalizado.isEmpty, !contrasena.isEmpty else {
            return "Ingresa tu correo y contraseña."
        }

        let solicitud: NSFetchRequest<Usuario> = Usuario.fetchRequest()
        solicitud.predicate = NSPredicate(format: "correo ==[c] %@", correoNormalizado)
        solicitud.fetchLimit = 1

        guard let usuario = try? contexto.fetch(solicitud).first else {
            return "Correo o contraseña incorrectos."
        }

        guard usuario.contrasenaHash == PasswordHasher.hash(contrasena) else {
            return "Correo o contraseña incorrectos."
        }

        usuarioActual = usuario
        guardarSesion(usuario)
        return nil
    }

    /// Intenta registrar una cuenta nueva y, si tiene éxito, inicia sesión automáticamente.
    /// Devuelve un mensaje de error si falla, o nil si tuvo éxito.
    func registrar(nombre: String, correo: String, contrasena: String, confirmarContrasena: String) -> String? {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespaces)
        let correoNormalizado = normalizarCorreo(correo)

        guard !nombreLimpio.isEmpty else {
            return "Ingresa tu nombre."
        }
        guard correoNormalizado.contains("@"), correoNormalizado.contains(".") else {
            return "Ingresa un correo válido."
        }
        guard contrasena.count >= 6 else {
            return "La contraseña debe tener al menos 6 caracteres."
        }
        guard contrasena == confirmarContrasena else {
            return "Las contraseñas no coinciden."
        }

        let solicitud: NSFetchRequest<Usuario> = Usuario.fetchRequest()
        solicitud.predicate = NSPredicate(format: "correo ==[c] %@", correoNormalizado)
        solicitud.fetchLimit = 1
        if let existentes = try? contexto.count(for: solicitud), existentes > 0 {
            return "Ya existe una cuenta registrada con ese correo."
        }

        let nuevoUsuario = Usuario(context: contexto)
        nuevoUsuario.id = UUID()
        nuevoUsuario.nombre = nombreLimpio
        nuevoUsuario.correo = correoNormalizado
        nuevoUsuario.contrasenaHash = PasswordHasher.hash(contrasena)

        do {
            try contexto.save()
        } catch {
            contexto.rollback()
            return "No se pudo crear la cuenta: \(error.localizedDescription)"
        }
        return nil
    }

    func cerrarSesion() {
        usuarioActual = nil
        guardarSesion(nil)
    }
}
