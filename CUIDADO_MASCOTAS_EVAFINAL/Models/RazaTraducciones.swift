//
//  RazaTraducciones.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Traducciones al español de las razas del catálogo de Dog CEO. La API
//  devuelve claves en inglés y sin espacios (ej. "germanshepherd"); este
//  diccionario permite mostrar y BUSCAR por el nombre en español
//  (ej. "pastor alemán") en vez de forzar al usuario a escribir en inglés.
//
//  Si una raza no está en el diccionario, se usa un formateo automático del
//  nombre en inglés como respaldo — nunca bloquea la búsqueda.
//

import Foundation

enum RazaTraducciones {

    static let porClave: [String: String] = [
        "affenpinscher": "Affenpinscher",
        "african": "Basenji Africano",
        "airedale": "Airedale Terrier",
        "akita": "Akita",
        "australian": "Pastor Australiano",
        "basenji": "Basenji",
        "beagle": "Beagle",
        "bluetick": "Bluetick Coonhound",
        "borzoi": "Borzoi",
        "boxer": "Bóxer",
        "brabancon": "Griffon de Bruselas",
        "briard": "Briard",
        "bulldog": "Bulldog",
        "bullterrier": "Bull Terrier",
        "cattledog": "Boyero Australiano",
        "cavapoo": "Cavapoo",
        "chihuahua": "Chihuahua",
        "chow": "Chow Chow",
        "clumber": "Clumber Spaniel",
        "cockapoo": "Cockapoo",
        "collie": "Collie",
        "coonhound": "Coonhound",
        "corgi": "Corgi",
        "cotondetulear": "Coton de Tuléar",
        "dachshund": "Salchicha (Dachshund)",
        "dalmatian": "Dálmata",
        "dane": "Gran Danés",
        "deerhound": "Lebrel Escocés",
        "dhole": "Dhole",
        "dingo": "Dingo",
        "doberman": "Dóberman",
        "elkhound": "Alce Noruego",
        "entlebucher": "Boyero de Entlebuch",
        "eskimo": "Esquimal Americano",
        "finnish": "Lapphund Finlandés",
        "frise": "Bichón Frisé",
        "germanshepherd": "Pastor Alemán",
        "greyhound": "Galgo Italiano",
        "groenendael": "Pastor Belga Groenendael",
        "havanese": "Habanero",
        "hound": "Sabueso",
        "husky": "Husky Siberiano",
        "keeshond": "Keeshond",
        "kelpie": "Kelpie",
        "komondor": "Komondor",
        "kuvasz": "Kuvasz",
        "labradoodle": "Labradoodle",
        "labrador": "Labrador",
        "leonberg": "León de Leonberg",
        "lhasa": "Lhasa Apso",
        "malamute": "Malamute de Alaska",
        "malinois": "Pastor Belga Malinois",
        "maltese": "Maltés",
        "mastiff": "Mastín",
        "mexicanhairless": "Xoloitzcuintle",
        "mix": "Mestizo / Criollo",
        "mountain": "Boyero de Montaña",
        "newfoundland": "Terranova",
        "otterhound": "Otterhound",
        "ovcharka": "Ovcharka del Cáucaso",
        "papillon": "Papillón",
        "pekinese": "Pekinés",
        "pembroke": "Corgi Galés de Pembroke",
        "pinscher": "Pinscher Miniatura",
        "pitbull": "Pitbull",
        "pointer": "Pointer",
        "pomeranian": "Pomerania",
        "poodle": "Caniche (Poodle)",
        "pug": "Pug",
        "puggle": "Puggle",
        "pyrenees": "Gran Pirineo",
        "redbone": "Redbone Coonhound",
        "retriever": "Retriever",
        "ridgeback": "Ridgeback de Rodesia",
        "rottweiler": "Rottweiler",
        "saluki": "Saluki",
        "samoyed": "Samoyedo",
        "schipperke": "Schipperke",
        "schnauzer": "Schnauzer",
        "setter": "Setter",
        "sheepdog": "Pastor Inglés",
        "shiba": "Shiba Inu",
        "shihtzu": "Shih Tzu",
        "spaniel": "Spaniel",
        "spitz": "Spitz Japonés",
        "springer": "Springer Spaniel",
        "stbernard": "San Bernardo",
        "terrier": "Terrier",
        "vizsla": "Vizsla",
        "waterdog": "Perro de Agua Español",
        "weimaraner": "Weimaraner",
        "whippet": "Whippet",
        "wolfhound": "Lebrel Irlandés",
    ]

    /// Búsqueda inversa: dado un nombre en español (o el respaldo en inglés),
    /// intenta recuperar la clave de Dog CEO correspondiente. Se usa cuando
    /// el usuario escribió el nombre a mano en vez de tocar una sugerencia.
    private static let claveParaNombre: [String: String] = {
        var mapa: [String: String] = [:]
        for (clave, nombre) in porClave {
            mapa[nombre.lowercased()] = clave
        }
        return mapa
    }()

    /// Nombre legible para mostrar en la UI a partir de la clave de Dog CEO.
    static func nombreLegible(paraClaveRaza clave: String) -> String {
        porClave[clave] ?? clave.capitalized
    }

    /// Intenta recuperar la clave de Dog CEO a partir de un nombre en español ya escrito.
    static func clave(paraNombre nombre: String) -> String? {
        claveParaNombre[nombre.trimmingCharacters(in: .whitespaces).lowercased()]
    }
}
