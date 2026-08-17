//
//  Vacuna+Extensions.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Propiedades calculadas sobre Vacuna (no declarar aquí @NSManaged).
//

import Foundation
import SwiftUI

enum EstadoVacuna {
    case aplicada
    case vencida
    case proxima

    var texto: String {
        switch self {
        case .aplicada: return "Aplicada"
        case .vencida: return "Vencida"
        case .proxima: return "Próxima"
        }
    }

    var color: Color {
        switch self {
        case .aplicada: return .green
        case .vencida: return .red
        case .proxima: return .orange
        }
    }
}

extension Vacuna {

    /// Estado de la vacuna: Aplicada, Vencida (no aplicada y la fecha ya pasó)
    /// o Próxima (no aplicada y la fecha todavía no llega).
    var estado: EstadoVacuna {
        if aplicada { return .aplicada }
        return fecha < Date() ? .vencida : .proxima
    }

    /// Marca la vacuna como aplicada hoy y guarda el cambio.
    func marcarComoAplicada() {
        aplicada = true
        try? managedObjectContext?.save()
    }
}
