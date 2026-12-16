import Foundation

// MARK: - Usuario y autenticación

// Codable equivale a serializar/deserializar JSON; Identifiable aporta id para ForEach.
// Hashable permite usar el valor en colecciones y navegación que requieren identidad.
struct Usuario: Codable, Identifiable, Hashable {
    let id: Int
    var nombre: String
    var apellido: String
    var email: String
    var telefono: String? // Optional: puede venir nil desde la API.
    let rol: String

    var nombreCompleto: String { "\(nombre) \(apellido)" }

    var iniciales: String {
        let primera = nombre.first.map(String.init) ?? ""
        let segunda = apellido.first.map(String.init) ?? ""
        return (primera + segunda).uppercased()
    }
}

struct AuthRespuesta: Codable {
    let token: String
    let tipo: String
    let expiraEnSegundos: Int
    let usuario: Usuario
}

// Los Request solo se codifican hacia JSON; no necesitan Decodable.
struct LoginRequest: Encodable {
    let email: String
    let contrasena: String
}

struct RegistroRequest: Encodable {
    let nombre: String
    let apellido: String
    let email: String
    let contrasena: String
}

struct PerfilRequest: Encodable {
    let nombre: String
    let apellido: String
    let telefono: String?
}

struct CambioContrasenaRequest: Encodable {
    let contrasenaActual: String
    let contrasenaNueva: String
}

struct MensajeRespuesta: Codable {
    let mensaje: String
}

// MARK: - Catálogo

struct Categoria: Codable, Identifiable, Hashable {
    let id: Int
    let nombre: String
    let slug: String
    let descripcion: String?
    let imagenUrl: String?
}

struct Producto: Codable, Identifiable, Hashable {
    let id: Int
    let nombre: String
    let sku: String
    let precio: Decimal
    let precioOferta: Decimal?
    let precioEfectivo: Decimal
    let enOferta: Bool
    let imagenPrincipal: String?
    let calificacionPromedio: Decimal
    let totalResenas: Int
    let destacado: Bool
    let stock: Int

    var porcentajeDescuento: Int {
        guard enOferta, precio > 0, precioEfectivo < precio else { return 0 }
        let diferencia = (precio - precioEfectivo).comoDouble
        return Int((diferencia / precio.comoDouble * 100).rounded())
    }
}

struct ImagenProducto: Codable, Hashable, Identifiable {
    let url: String
    let orden: Int
    var id: String { url }
}

struct ProductoDetalle: Codable, Identifiable, Hashable {
    let id: Int
    let nombre: String
    let descripcion: String
    let sku: String
    let precio: Decimal
    let precioOferta: Decimal?
    let precioEfectivo: Decimal
    let enOferta: Bool
    let stock: Int
    let destacado: Bool
    let calificacionPromedio: Decimal
    let totalResenas: Int
    let categoria: Categoria
    let imagenes: [ImagenProducto]

    var porcentajeDescuento: Int {
        guard enOferta, precio > 0, precioEfectivo < precio else { return 0 }
        let diferencia = (precio - precioEfectivo).comoDouble
        return Int((diferencia / precio.comoDouble * 100).rounded())
    }
}

// Genérico como Pagina<T> en Java: sirve para páginas de Producto u otro DTO.
struct Pagina<T: Codable>: Codable {
    let contenido: [T]
    let pagina: Int
    let tamano: Int
    let totalElementos: Int
    let totalPaginas: Int
    let ultima: Bool
}

struct Resena: Codable, Identifiable, Hashable {
    let id: Int
    let autor: String
    let calificacion: Int
    let comentario: String?
    let fechaCreacion: Date
}

struct CrearResenaRequest: Encodable {
    let calificacion: Int
    let comentario: String?
}

struct FavoritosRespuesta: Codable {
    let ids: [Int]
    let productos: [Producto]
}
