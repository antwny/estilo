// Modelos de carrito, direcciones y pedidos que representan respuestas de la API.
import Foundation

// MARK: - Carrito

struct Carrito: Codable {
    let items: [ItemCarrito]
    let cantidadItems: Int
    let subtotal: Decimal
    let costoEnvio: Decimal
    let total: Decimal
    let envioGratisDesde: Decimal
    let montoParaEnvioGratis: Decimal

    static let vacio = Carrito(
        items: [],
        cantidadItems: 0,
        subtotal: 0,
        costoEnvio: 0,
        total: 0,
        envioGratisDesde: AppConfig.envioGratisDesde,
        montoParaEnvioGratis: AppConfig.envioGratisDesde
    )

    var progresoEnvioGratis: Double {
        guard envioGratisDesde > 0 else { return 1 }
        return min(max(subtotal.comoDouble / envioGratisDesde.comoDouble, 0), 1)
    }

    var tieneEnvioGratis: Bool { montoParaEnvioGratis <= 0 && !items.isEmpty }
}

struct ItemCarrito: Codable, Identifiable, Hashable {
    let id: Int
    let productoId: Int
    let nombre: String
    let sku: String
    let imagen: String?
    let precioUnitario: Decimal
    let precioAnterior: Decimal?
    let cantidad: Int
    let stockDisponible: Int
    let subtotal: Decimal
}

struct AgregarItemRequest: Encodable {
    let productoId: Int
    let cantidad: Int
}

struct CantidadRequest: Encodable {
    let cantidad: Int
}

// MARK: - Direcciones

struct Direccion: Codable, Identifiable, Hashable {
    let id: Int
    let alias: String
    let destinatario: String
    let telefono: String
    let calle: String
    let numero: String
    let pisoDepartamento: String?
    let ciudad: String
    let provincia: String
    let codigoPostal: String
    let pais: String
    let predeterminada: Bool

    var lineaCalle: String {
        var texto = "\(calle) \(numero)"
        if let pisoDepartamento, !pisoDepartamento.isEmpty {
            texto += ", \(pisoDepartamento)"
        }
        return texto
    }

    var lineaCiudad: String {
        "\(ciudad), \(provincia) \(codigoPostal)"
    }
}

struct DireccionInput: Encodable {
    let alias: String
    let destinatario: String
    let telefono: String
    let calle: String
    let numero: String
    let pisoDepartamento: String?
    let ciudad: String
    let provincia: String
    let codigoPostal: String
    let pais: String
    let predeterminada: Bool

    init(
        alias: String,
        destinatario: String,
        telefono: String,
        calle: String,
        numero: String,
        pisoDepartamento: String?,
        ciudad: String,
        provincia: String,
        codigoPostal: String,
        pais: String,
        predeterminada: Bool
    ) {
        self.alias = alias
        self.destinatario = destinatario
        self.telefono = telefono
        self.calle = calle
        self.numero = numero
        self.pisoDepartamento = pisoDepartamento?.isEmpty == true ? nil : pisoDepartamento
        self.ciudad = ciudad
        self.provincia = provincia
        self.codigoPostal = codigoPostal
        self.pais = pais
        self.predeterminada = predeterminada
    }

    init(desde direccion: Direccion) {
        self.init(
            alias: direccion.alias,
            destinatario: direccion.destinatario,
            telefono: direccion.telefono,
            calle: direccion.calle,
            numero: direccion.numero,
            pisoDepartamento: direccion.pisoDepartamento,
            ciudad: direccion.ciudad,
            provincia: direccion.provincia,
            codigoPostal: direccion.codigoPostal,
            pais: direccion.pais,
            predeterminada: direccion.predeterminada
        )
    }
}

// MARK: - Pedidos

enum EstadoPedido: String, Codable, CaseIterable {
    case pendiente = "PENDIENTE"
    case confirmado = "CONFIRMADO"
    case enviado = "ENVIADO"
    case entregado = "ENTREGADO"
    case cancelado = "CANCELADO"

    var titulo: String {
        switch self {
        case .pendiente: return "Pendiente"
        case .confirmado: return "Confirmado"
        case .enviado: return "Enviado"
        case .entregado: return "Entregado"
        case .cancelado: return "Cancelado"
        }
    }
}

enum EstadoPago: String, Codable {
    case pendiente = "PENDIENTE"
    case aprobado = "APROBADO"
    case rechazado = "RECHAZADO"
    case reembolsado = "REEMBOLSADO"

    var titulo: String {
        switch self {
        case .pendiente: return "Pago pendiente"
        case .aprobado: return "Pago aprobado"
        case .rechazado: return "Pago rechazado"
        case .reembolsado: return "Reembolsado"
        }
    }
}

enum MetodoPago: String, Codable, CaseIterable, Identifiable {
    case tarjeta = "TARJETA_SIMULADA"
    case efectivo = "EFECTIVO"

    var id: String { rawValue }

    var titulo: String {
        switch self {
        case .tarjeta: return "Tarjeta de crédito o débito"
        case .efectivo: return "Efectivo al recibir"
        }
    }

    var subtitulo: String {
        switch self {
        case .tarjeta: return "Paga con la tarjeta que prefieras"
        case .efectivo: return "Coordinamos el pago en la entrega"
        }
    }

    var icono: String {
        switch self {
        case .tarjeta: return "creditcard"
        case .efectivo: return "banknote"
        }
    }
}

struct PedidoResumen: Codable, Identifiable, Hashable {
    let id: Int
    let numeroPedido: String
    let estado: EstadoPedido
    let estadoPago: EstadoPago
    let metodoPago: MetodoPago
    let fechaCreacion: Date
    let cantidadItems: Int
    let total: Decimal
    let imagenPrincipal: String?
    let clienteNombre: String?
}

struct Pedido: Codable, Identifiable, Hashable {
    let id: Int
    let numeroPedido: String
    let estado: EstadoPedido
    let metodoPago: MetodoPago
    let estadoPago: EstadoPago
    let fechaCreacion: Date
    let subtotal: Decimal
    let costoEnvio: Decimal
    let total: Decimal
    let envio: DireccionEnvio
    let items: [ItemPedido]
    let pago: Pago?
    let notas: String?
    let clienteNombre: String?
    let clienteEmail: String?

    var puedeCancelarse: Bool {
        estado == .pendiente || estado == .confirmado
    }
}

struct DireccionEnvio: Codable, Hashable {
    let destinatario: String
    let telefono: String
    let calle: String
    let numero: String
    let pisoDepartamento: String?
    let ciudad: String
    let provincia: String
    let codigoPostal: String
    let pais: String

    var lineaCalle: String {
        var texto = "\(calle) \(numero)"
        if let pisoDepartamento, !pisoDepartamento.isEmpty {
            texto += ", \(pisoDepartamento)"
        }
        return texto
    }

    var lineaCiudad: String {
        "\(ciudad), \(provincia) \(codigoPostal)"
    }
}

struct ItemPedido: Codable, Identifiable, Hashable {
    let id: Int
    let productoId: Int?
    let nombreProducto: String
    let sku: String
    let imagen: String?
    let precioUnitario: Decimal
    let cantidad: Int
    let subtotal: Decimal
}

struct Pago: Codable, Identifiable, Hashable {
    let id: Int
    let referencia: String
    let metodo: MetodoPago
    let estado: EstadoPago
    let monto: Decimal
    let mensaje: String?
    let fechaCreacion: Date
}

struct CrearPedidoRequest: Encodable {
    let direccionId: Int
    let metodoPago: String
    let notas: String?
}
