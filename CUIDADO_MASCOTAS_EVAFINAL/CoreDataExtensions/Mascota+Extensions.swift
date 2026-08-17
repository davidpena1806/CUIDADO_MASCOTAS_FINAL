//
//  Mascota+Extensions.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Propiedades calculadas sobre Mascota (no declarar aquí @NSManaged).
//

import Foundation

extension Mascota {

    /// Vacunas de la mascota como arreglo ordenado por fecha (más próxima primero).
    var vacunasArray: [Vacuna] {
        let conjunto = vacunas as? Set<Vacuna> ?? []
        return conjunto.sorted { $0.fecha < $1.fecha }
    }
}
