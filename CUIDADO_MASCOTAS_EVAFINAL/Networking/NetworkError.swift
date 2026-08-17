//
//  NetworkError.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Errores de red normalizados y con mensajes en español listos para mostrar en la UI.
//

import Foundation

enum NetworkError: LocalizedError {
    case sinConexion
    case tiempoAgotado
    case noEncontrado
    case respuestaInvalida
    case codigoHTTP(Int)
    case decodificacion(String)
    case desconocido(String)

    var errorDescription: String? {
        switch self {
        case .sinConexion:
            return "No hay conexión a internet. Revisa tu red e intenta nuevamente."
        case .tiempoAgotado:
            return "La solicitud tardó demasiado en responder. Intenta nuevamente."
        case .noEncontrado:
            return "No se encontró información para esta raza."
        case .respuestaInvalida:
            return "La respuesta del servidor no es válida."
        case .codigoHTTP(let codigo):
            return "El servidor respondió con un error (código \(codigo))."
        case .decodificacion:
            return "No se pudo interpretar la respuesta del servidor."
        case .desconocido(let mensaje):
            return "Ocurrió un error inesperado: \(mensaje)"
        }
    }
}
