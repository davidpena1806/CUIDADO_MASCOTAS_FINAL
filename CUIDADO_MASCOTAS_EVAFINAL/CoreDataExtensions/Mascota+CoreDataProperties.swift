//
//  Mascota+CoreDataProperties.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//

import Foundation
import CoreData

extension Mascota {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Mascota> {
        return NSFetchRequest<Mascota>(entityName: "Mascota")
    }

    @NSManaged public var id: UUID
    @NSManaged public var nombre: String
    @NSManaged public var raza: String
    @NSManaged public var razaClaveAPI: String?
    @NSManaged public var edad: Int16
    @NSManaged public var fotoURL: String?
    @NSManaged public var vacunas: NSSet?
    @NSManaged public var usuario: Usuario?

}

extension Mascota: Identifiable {

}
