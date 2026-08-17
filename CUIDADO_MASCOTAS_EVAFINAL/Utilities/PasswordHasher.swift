//
//  PasswordHasher.swift
//  CUIDADO_MASCOTAS_EVAFINAL
//
//  Utilidad para hashear contraseñas con SHA-256 (framework del sistema,
//  CryptoKit, no es una dependencia externa). Como el curso no permite un
//  backend propio, la validación de credenciales es local, pero al menos
//  no se guarda la contraseña en texto plano.
//

import Foundation
import CryptoKit

enum PasswordHasher {
    static func hash(_ texto: String) -> String {
        let datos = Data(texto.utf8)
        let digest = SHA256.hash(data: datos)
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
