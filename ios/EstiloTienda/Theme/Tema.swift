// Colores, tipografía y estilos comunes para mantener una interfaz consistente.
import SwiftUI

enum Tema {

    static let crema = Color(hex: 0xFBF8F2)
    static let arena = Color(hex: 0xF2ECE1)
    static let blanco = Color(hex: 0xFFFFFF)
    static let tinta = Color(hex: 0x211D18)
    static let tintaSuave = Color(hex: 0x6F665C)
    static let terracota = Color(hex: 0xB4512A)
    static let terracotaSuave = Color(hex: 0xF2E0D5)
    static let oliva = Color(hex: 0x68725A)
    static let borde = Color(hex: 0xE8E0D4)
    static let exito = Color(hex: 0x3E7A57)
    static let error = Color(hex: 0xA33B32)
    static let ambar = Color(hex: 0xB07C2B)

    private static let fuenteRegular = "Manrope-Regular"
    private static let fuenteMedia = "Manrope-Medium"
    private static let fuenteSeminegrita = "Manrope-SemiBold"
    private static let fuenteNegrita = "Manrope-Bold"

    static func titulo(_ tamano: CGFloat) -> Font {
        .custom(fuenteMedia, size: tamano)
    }

    static func tituloFuerte(_ tamano: CGFloat) -> Font {
        .custom(fuenteNegrita, size: tamano)
    }

    /// Fuente de texto principal, con tamaño dinámico según el estilo semántico.
    static func texto(_ estilo: Font.TextStyle, peso: Font.Weight = .regular) -> Font {
        .custom(nombreFuente(peso), size: tamanoBase(estilo), relativeTo: estilo)
    }

    /// Fuente con tamaño fijo para piezas gráficas o etiquetas muy compactas.
    static func fija(_ tamano: CGFloat, peso: Font.Weight = .regular) -> Font {
        .custom(nombreFuente(peso), size: tamano)
    }

    private static func nombreFuente(_ peso: Font.Weight) -> String {
        if peso == .bold || peso == .heavy || peso == .black {
            return fuenteNegrita
        }
        if peso == .semibold {
            return fuenteSeminegrita
        }
        if peso == .medium {
            return fuenteMedia
        }
        return fuenteRegular
    }

    private static func tamanoBase(_ estilo: Font.TextStyle) -> CGFloat {
        if estilo == .largeTitle { return 34 }
        if estilo == .title { return 28 }
        if estilo == .title2 { return 22 }
        if estilo == .title3 { return 20 }
        if estilo == .headline { return 17 }
        if estilo == .callout { return 16 }
        if estilo == .subheadline { return 15 }
        if estilo == .footnote { return 13 }
        if estilo == .caption { return 12 }
        if estilo == .caption2 { return 11 }
        return 17
    }
}

extension Color {
    init(hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

extension View {

    func tarjetaBlanca(radio: CGFloat = 20, relleno: CGFloat = 16) -> some View {
        self
            .padding(relleno)
            .background(
                RoundedRectangle(cornerRadius: radio, style: .continuous)
                    .fill(Tema.blanco)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radio, style: .continuous)
                    .stroke(Tema.borde, lineWidth: 1)
            )
    }

    func fondoPantalla() -> some View {
        self.background(Tema.crema.ignoresSafeArea())
    }
}

struct BotonPrincipal: View {
    let titulo: String
    var icono: String?
    var cargando = false
    var habilitado = true
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 10) {
                if cargando {
                    ProgressView()
                        .tint(.white)
                } else if let icono {
                    Image(systemName: icono)
                }
                Text(titulo)
                    .font(Tema.texto(.headline, peso: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(habilitado ? Tema.tinta : Tema.tinta.opacity(0.35))
            )
        }
        .buttonStyle(.plain)
        .disabled(!habilitado || cargando)
    }
}

struct BotonSecundario: View {
    let titulo: String
    var icono: String?
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                if let icono {
                    Image(systemName: icono)
                }
                Text(titulo)
                    .font(Tema.texto(.subheadline, peso: .semibold))
            }
            .foregroundStyle(Tema.tinta)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Tema.tinta.opacity(0.25), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct EncabezadoSeccion: View {
    let titulo: String
    var subtitulo: String?
    var accionTitulo: String?
    var accion: (() -> Void)?

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(titulo)
                    .font(Tema.titulo(24))
                    .foregroundStyle(Tema.tinta)
                if let subtitulo {
                    Text(subtitulo)
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                }
            }
            Spacer()
            if let accionTitulo, let accion {
                Button(accionTitulo, action: accion)
                    .font(Tema.texto(.footnote, peso: .semibold))
                    .foregroundStyle(Tema.terracota)
            }
        }
    }
}

struct EtiquetaEstado: View {
    let estado: EstadoPedido

    var body: some View {
        Text(estado.titulo)
            .font(Tema.texto(.caption2, peso: .bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.14), in: Capsule())
            .foregroundStyle(color)
    }

    private var color: Color {
        switch estado {
        case .pendiente: return Tema.ambar
        case .confirmado: return Tema.terracota
        case .enviado: return Color(hex: 0x3C6E8F)
        case .entregado: return Tema.exito
        case .cancelado: return Tema.error
        }
    }
}

struct EtiquetaPago: View {
    let estado: EstadoPago

    var body: some View {
        Text(estado.titulo)
            .font(Tema.texto(.caption2, peso: .bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.14), in: Capsule())
            .foregroundStyle(color)
    }

    private var color: Color {
        switch estado {
        case .pendiente: return Tema.ambar
        case .aprobado: return Tema.exito
        case .rechazado: return Tema.error
        case .reembolsado: return Tema.tintaSuave
        }
    }
}
