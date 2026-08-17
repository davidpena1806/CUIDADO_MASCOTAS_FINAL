//
//  APIClient.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Cliente REST genérico basado en URLSession + async/await, sin dependencias externas.
//

import Foundation

final class APIClient {

    static let shared = APIClient()
    private init() {}

    private let session: URLSession = {
        let configuracion = URLSessionConfiguration.default
        configuracion.timeoutIntervalForRequest = 10
        configuracion.timeoutIntervalForResource = 15
        return URLSession(configuration: configuracion)
    }()

    /// Ejecuta una petición GET y decodifica la respuesta JSON al tipo indicado.
    func get<T: Decodable>(url: URL, headers: [String: String] = [:]) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        headers.forEach { request.setValue($1, forHTTPHeaderField: $0) }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .notConnectedToInternet {
            throw NetworkError.sinConexion
        } catch let error as URLError where error.code == .timedOut {
            throw NetworkError.tiempoAgotado
        } catch {
            throw NetworkError.desconocido(error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else {
            throw NetworkError.respuestaInvalida
        }
        guard (200...299).contains(http.statusCode) else {
            if http.statusCode == 404 {
                throw NetworkError.noEncontrado
            }
            throw NetworkError.codigoHTTP(http.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw NetworkError.decodificacion(error.localizedDescription)
        }
    }
}
