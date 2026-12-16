// Controles compartidos entre las pantallas del panel administrativo.
import SwiftUI

// MARK: - Piezas compartidas del panel

struct AdminTarjetaMetrica: View {
    let icono: String
    let titulo: String
    let valor: String
    let detalle: String
    var color: Color = Tema.terracota

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icono)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 34, height: 34)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(valor)
                    .font(Tema.tituloFuerte(25))
                    .foregroundStyle(Tema.tinta)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text(titulo)
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                Text(detalle)
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 146, alignment: .topLeading)
        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Tema.borde, lineWidth: 1)
        )
    }
}

struct AdminAccionRapida: View {
    let icono: String
    let titulo: String
    let detalle: String
    var color: Color = Tema.terracota

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icono)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(color.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(titulo)
                    .font(Tema.texto(.subheadline, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                Text(detalle)
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 126, alignment: .topLeading)
        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Tema.borde, lineWidth: 1)
        )
    }
}

struct AdminChipFiltro: View {
    let titulo: String
    let seleccionado: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(titulo)
                .font(Tema.texto(.caption, peso: .semibold))
                .foregroundStyle(seleccionado ? Tema.crema : Tema.tintaSuave)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(seleccionado ? Tema.tinta : Tema.blanco)
                )
                .overlay(
                    Capsule()
                        .stroke(seleccionado ? Color.clear : Tema.borde, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct AdminFilaPedido: View {
    let pedido: PedidoResumen
    var compacta = false

    var body: some View {
        HStack(spacing: 12) {
            ImagenRemota(url: pedido.imagenPrincipal)
                .frame(width: compacta ? 44 : 52, height: compacta ? 54 : 64)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 7) {
                    Text(pedido.numeroPedido)
                        .font(.system(.caption, design: .monospaced).weight(.semibold))
                        .foregroundStyle(Tema.tinta)
                        .lineLimit(1)
                    if !compacta {
                        EtiquetaEstado(estado: pedido.estado)
                    }
                }

                if let cliente = pedido.clienteNombre {
                    Text(cliente)
                        .font(Tema.texto(.caption2, peso: .medium))
                        .foregroundStyle(Tema.tintaSuave)
                        .lineLimit(1)
                }

                HStack(spacing: 5) {
                    if compacta {
                        EtiquetaEstado(estado: pedido.estado)
                    }
                    Text(Formato.fecha(pedido.fechaCreacion))
                        .font(Tema.texto(.caption2))
                        .foregroundStyle(Tema.tintaSuave)
                }
            }

            Spacer(minLength: 6)

            VStack(alignment: .trailing, spacing: 6) {
                Text(Formato.precio(pedido.total))
                    .font(Tema.texto(.footnote, peso: .bold))
                    .foregroundStyle(Tema.tinta)
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Tema.tintaSuave.opacity(0.55))
            }
        }
        .padding(compacta ? 10 : 13)
        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Tema.borde, lineWidth: 1)
        )
    }
}

struct AdminFilaStock: View {
    let producto: ProductoStockAdmin

    var body: some View {
        HStack(spacing: 12) {
            ImagenRemota(url: producto.imagenPrincipal)
                .frame(width: 44, height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(producto.nombre)
                    .font(Tema.texto(.footnote, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                    .lineLimit(1)
                Text("\(producto.categoriaNombre) · \(producto.sku)")
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)
                    .lineLimit(1)
            }

            Spacer()

            Text(producto.stock == 0 ? "Agotado" : "\(producto.stock) uds.")
                .font(Tema.texto(.caption2, peso: .bold))
                .foregroundStyle(producto.stock == 0 ? Tema.error : Tema.ambar)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(
                    (producto.stock == 0 ? Tema.error : Tema.ambar).opacity(0.12),
                    in: Capsule()
                )
        }
        .padding(11)
        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Tema.borde, lineWidth: 1)
        )
    }
}

struct AdminTituloBloque: View {
    let titulo: String
    var subtitulo: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(titulo)
                .font(Tema.titulo(22))
                .foregroundStyle(Tema.tinta)
            if let subtitulo {
                Text(subtitulo)
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
            }
        }
    }
}

struct AdminEtiquetaActivo: View {
    let activo: Bool

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(activo ? Tema.exito : Tema.tintaSuave.opacity(0.45))
                .frame(width: 5, height: 5)
            Text(activo ? "Activo" : "Inactivo")
                .font(Tema.texto(.caption2, peso: .semibold))
                .foregroundStyle(activo ? Tema.exito : Tema.tintaSuave)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            (activo ? Tema.exito : Tema.tintaSuave).opacity(0.09),
            in: Capsule()
        )
    }
}

func colorEstadoAdmin(_ estado: EstadoPedido) -> Color {
    switch estado {
    case .pendiente: return Tema.ambar
    case .confirmado: return Tema.terracota
    case .enviado: return Color(hex: 0x3C6E8F)
    case .entregado: return Tema.exito
    case .cancelado: return Tema.error
    }
}
