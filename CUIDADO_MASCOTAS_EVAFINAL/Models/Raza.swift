//
//  Raza.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Modelo simple para poblar la búsqueda de raza en el formulario de mascota.
//

import Foundation

struct Raza: Identifiable, Hashable {
    let id: String     // nombre usado para pedir la imagen a la API (clave de Dog CEO)
    let nombre: String  
}
