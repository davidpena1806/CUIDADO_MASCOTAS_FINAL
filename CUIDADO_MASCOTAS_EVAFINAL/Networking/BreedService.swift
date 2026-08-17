//
//  BreedService.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Servicio de consulta de razas de perro e imagen referencial contra
//  Dog CEO API (https://dog.ceo/api, sin autenticación).
//
//  El catálogo de razas se muestra y se busca en español (ver
//  RazaTraducciones), y se cachea en disco (UserDefaults) para no tener que
//  descargarlo de nuevo cada vez que se abre "Agregar Mascota". La imagen
//  referencial también se cachea en memoria por clave de raza.
//

import Foundation

final class BreedService {

    static let shared = BreedService()
    private init() {}

    private let baseURL = "https://dog.ceo/api"
    private var cacheImagenPorClave: [String: URL] = [:]
    private let claveCacheUserDefaults = "razas_cache_v1"

    // MARK: - Catálogo de razas

    /// Catálogo completo de razas (nivel superior, sin sub-razas), con nombre en español.
    /// Usa una copia cacheada en disco si ya se descargó antes, para abrir la pantalla
    /// de inmediato sin esperar a la red; igual refresca la caché en segundo plano.
    func obtenerRazas() async throws -> [Raza] {
        guard let url = URL(string: "\(baseURL)/breeds/list/all") else {
            throw NetworkError.respuestaInvalida
        }
        do {
            let respuesta: DogBreedListResponse = try await APIClient.shared.get(url: url)
            let razas = respuesta.message.keys.sorted().map {
                Raza(id: $0, nombre: RazaTraducciones.nombreLegible(paraClaveRaza: $0))
            }
            guardarEnCache(razas)
            return razas
        } catch {
            // Sin conexión: si hay una copia previa en caché, se usa como respaldo
            // en vez de dejar la pantalla sin ninguna raza disponible.
            if let cacheadas = leerDeCache(), !cacheadas.isEmpty {
                return cacheadas
            }
            throw error
        }
    }

    private func guardarEnCache(_ razas: [Raza]) {
        let pares = razas.map { [$0.id, $0.nombre] }
        UserDefaults.standard.set(pares, forKey: claveCacheUserDefaults)
    }

    private func leerDeCache() -> [Raza]? {
        guard let pares = UserDefaults.standard.array(forKey: claveCacheUserDefaults) as? [[String]] else {
            return nil
        }
        return pares.compactMap { par in
            guard par.count == 2 else { return nil }
            return Raza(id: par[0], nombre: par[1])
        }
    }

    // MARK: - Imagen referencial

    /// Imagen referencial para una mascota. Si se conoce la clave real de Dog CEO
    /// (`claveAPI`, guardada cuando el usuario eligió una sugerencia), se usa
    /// directamente. Si no, intenta recuperar la clave a partir del nombre en
    /// español ya escrito; si tampoco es posible, cae en una imagen genérica
    /// aleatoria en vez de fallar o dejar la mascota sin foto.
    func obtenerImagen(claveAPI: String?, nombreRaza: String) async throws -> URL {
        let clave = claveAPI ?? RazaTraducciones.clave(paraNombre: nombreRaza)

        if let clave {
            if let cacheada = cacheImagenPorClave[clave] {
                return cacheada
            }
            if let url = try? await obtenerImagenPorClave(clave) {
                cacheImagenPorClave[clave] = url
                return url
            }
        }

        return try await obtenerImagenGenerica()
    }

    private func obtenerImagenPorClave(_ clave: String) async throws -> URL {
        guard let url = URL(string: "\(baseURL)/breed/\(clave)/images/random") else {
            throw NetworkError.respuestaInvalida
        }
        let respuesta: DogBreedResponse = try await APIClient.shared.get(url: url)
        guard let imagenURL = URL(string: respuesta.message) else {
            throw NetworkError.respuestaInvalida
        }
        return imagenURL
    }

    private func obtenerImagenGenerica() async throws -> URL {
        guard let url = URL(string: "\(baseURL)/breeds/image/random") else {
            throw NetworkError.respuestaInvalida
        }
        let respuesta: DogBreedResponse = try await APIClient.shared.get(url: url)
        guard let imagenURL = URL(string: respuesta.message) else {
            throw NetworkError.respuestaInvalida
        }
        return imagenURL
    }
}
