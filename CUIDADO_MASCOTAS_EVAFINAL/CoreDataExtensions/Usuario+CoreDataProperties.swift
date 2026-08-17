//
//  Usuario+CoreDataProperties.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//

import Foundation
import CoreData

extension Usuario {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Usuario> {
        return NSFetchRequest<Usuario>(entityName: "Usuario")
    }

    @NSManaged public var id: UUID
    @NSManaged public var nombre: String
    @NSManaged public var correo: String
    @NSManaged public var contrasenaHash: String
    @NSManaged public var mascotas: NSSet?

}

extension Usuario: Identifiable {

}
