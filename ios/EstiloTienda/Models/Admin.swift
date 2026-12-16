// DTOs del panel administrativo; Codable conecta estas estructuras con JSON.
import Foundation

// MARK: - Panel de administración

struct ResumenAdmin: Codable {
    let ventasTotales: Decimal
    let ventasSemana: Decimal
    let ventasSemanaAnterior: Decimal
    let pedidosTotales: Int
    let pedidosPorAtender: Int
    let pedidosHoy: Int
    let clientes: Int
    let productosActivos: Int
    let productosStockBajo: Int
    let ventasUltimos7Dias: [VentaDiaAdmin]
    let pedidosRecientes: [PedidoResumen]
    let stockBajo: [ProductoStockAdmin]

    var variacionSemanal: Double? {
        guard ventasSemanaAnterior > 0 else { return nil }
        let diferencia = ventasSemana.comoDouble - ventasSemanaAnterior.comoDouble
        return diferencia / ventasSemanaAnterior.comoDouble * 100
    }

    var ventaMaximaSemana: Double {
        max(ventasUltimos7Dias.map(\.total.comoDouble).max() ?? 0, 1)
    }
}

struct VentaDiaAdmin: Codable, Identifiable, Hashable {
    let fecha: String
    let etiqueta: String
    let total: Decimal
    let pedidos: Int

    var id: String { fecha }
}

struct ProductoStockAdmin: Codable, Identifiable, Hashable {
    let id: Int
    let nombre: String
    let sku: String
    let stock: Int
    let imagenPrincipal: String?
    let categoriaNombre: String
}

struct ProductoAdmin: Codable, Identifiable, Hashable {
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
    let activo: Bool
    let categoriaId: Int
    let categoriaNombre: String
    let imagenes: [String]
    let calificacionPromedio: Decimal
    let totalResenas: Int
    let fechaCreacion: Date?

    var imagenPrincipal: String? { imagenes.first }

    var stockBajo: Bool { stock <= 5 }
}

struct ProductoAdminInput: Encodable {
    let categoriaId: Int
    let nombre: String
    let descripcion: String
    let sku: String
    let precio: Decimal
    let precioOferta: Decimal?
    let stock: Int
    let destacado: Bool
    let imagenes: [String]
}

struct ProductoEstadoInput: Encodable {
    let activo: Bool
}

// MARK: - Presentación del panel

extension EstadoPedido {
    var colorAdmin: String {
        switch self {
        case .pendiente: return "ambar"
        case .confirmado: return "terracota"
        case .enviado: return "azul"
        case .entregado: return "exito"
        case .cancelado: return "error"
        }
    }

    var descripcionAdmin: String {
        switch self {
        case .pendiente: return "Esperando confirmación"
        case .confirmado: return "Listo para preparar"
        case .enviado: return "En camino al cliente"
        case .entregado: return "Entrega completada"
        case .cancelado: return "Pedido cancelado"
        }
    }

    var icono: String {
        switch self {
        case .pendiente: return "clock"
        case .confirmado: return "checkmark.seal"
        case .enviado: return "truck.box"
        case .entregado: return "checkmark.circle"
        case .cancelado: return "xmark.circle"
        }
    }
}

extension MetodoPago {
    var tituloAdmin: String {
        switch self {
        case .tarjeta: return "Tarjeta"
        case .efectivo: return "Efectivo al recibir"
        }
    }
}
