//
//  DogBreedResponse.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  DTOs de la Dog CEO API (https://dog.ceo/dog-api/). Sin autenticación.
//

import Foundation

/// Respuesta de GET /breed/{raza}/images/random y GET /breeds/image/random.
struct DogBreedResponse: Codable {
    let message: String   // URL de la imagen
    let status: String
}

/// Respuesta de GET /breeds/list/all.
/// El diccionario mapea raza -> lista de sub-razas (no usadas en este MVP).
struct DogBreedListResponse: Codable {
    let message: [String: [String]]
    let status: String
}
