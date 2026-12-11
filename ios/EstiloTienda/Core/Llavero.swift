import Foundation
import Security

enum Llavero {

    private static let servicio = "com.estilotienda.app"

    static func guardar(_ valor: String, clave: String) {
        guard let datos = valor.data(using: .utf8) else { return }

        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: clave
        ]
        SecItemDelete(consulta as CFDictionary)

        var nuevo = consulta
        nuevo[kSecValueData as String] = datos
        nuevo[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(nuevo as CFDictionary, nil)
    }

    static func leer(_ clave: String) -> String? {
        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: clave,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var resultado: CFTypeRef?
        let estado = SecItemCopyMatching(consulta as CFDictionary, &resultado)
        guard estado == errSecSuccess,
              let datos = resultado as? Data,
              let texto = String(data: datos, encoding: .utf8) else {
            return nil
        }
        return texto
    }

    static func eliminar(_ clave: String) {
        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: clave
        ]
        SecItemDelete(consulta as CFDictionary)
    }
}
