//
//  Vacuna+CoreDataProperties.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//

import Foundation
import CoreData

extension Vacuna {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Vacuna> {
        return NSFetchRequest<Vacuna>(entityName: "Vacuna")
    }

    @NSManaged public var id: UUID
    @NSManaged public var nombre: String
    @NSManaged public var fecha: Date
    @NSManaged public var aplicada: Bool
    @NSManaged public var mascota: Mascota?

}

extension Vacuna: Identifiable {

}
