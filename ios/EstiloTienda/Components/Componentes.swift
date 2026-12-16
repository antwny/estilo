// Piezas visuales reutilizables; reciben datos y closures, sin manejar la sesión.
import SwiftUI

struct ImagenRemota: View {
    let url: String?
    var contentMode: ContentMode = .fill

    private var urlReal: URL? {
        url.flatMap { URL(string: $0) }
    }

    var body: some View {
        // Color.clear toma el tamaño disponible del contenedor: así la imagen
        // (scaledToFill) no impone su ancho intrínseco y el layout no se desborda.
        Color.clear
            .overlay {
                AsyncImage(url: urlReal, transaction: Transaction(animation: .easeInOut(duration: 0.25))) { fase in
                    switch fase {
                    case .empty:
                        ZStack {
                            Tema.arena
                            ProgressView()
                                .tint(Tema.terracota)
                        }
                    case .success(let imagen):
                        imagen
                            .resizable()
                            .aspectRatio(contentMode: contentMode)
                    case .failure:
                        ZStack {
                            Tema.arena
                            Image(systemName: "tshirt")
                                .font(.system(size: 34, weight: .light))
                                .foregroundStyle(Tema.tintaSuave.opacity(0.45))
                        }
                    @unknown default:
                        Tema.arena
                    }
                }
            }
            .clipped()
    }
}

struct EstrellasView: View {
    let calificacion: Decimal
    var tamano: CGFloat = 12
    var color: Color = Tema.ambar

    private var valor: Double { calificacion.comoDouble }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { indice in
                Image(systemName: icono(indice: indice))
                    .font(.system(size: tamano))
                    .foregroundStyle(color)
            }
        }
        .accessibilityLabel("Calificación \(String(format: "%.1f", valor)) de 5")
    }

    private func icono(indice: Int) -> String {
        if valor >= Double(indice) - 0.2 {
            return "star.fill"
        }
        if valor >= Double(indice) - 0.7 {
            return "star.leadinghalf.filled"
        }
        return "star"
    }
}

struct BotonFavorito: View {
    let productoId: Int
    var sobreImagen = true
    @Environment(AppState.self) private var app

    private var esFavorito: Bool {
        app.favoritos.contains(productoId)
    }

    var body: some View {
        Button {
            Task { await app.alternarFavorito(productoId) }
        } label: {
            Image(systemName: esFavorito ? "heart.fill" : "heart")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(esFavorito ? Tema.terracota : Tema.tinta)
                .frame(width: 34, height: 34)
                .background(
                    Circle()
                        .fill(sobreImagen ? AnyShapeStyle(.ultraThinMaterial) : AnyShapeStyle(Tema.arena))
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(esFavorito ? "Quitar de favoritos" : "Agregar a favoritos")
    }
}

struct ProductoCard: View {
    let producto: Producto
    var altoImagen: CGFloat = 230
    let onSeleccion: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ZStack(alignment: .topLeading) {
                ImagenRemota(url: producto.imagenPrincipal)
                    .frame(maxWidth: .infinity)
                    .frame(height: altoImagen)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                if producto.enOferta {
                    Text("-\(producto.porcentajeDescuento)%")
                        .font(Tema.texto(.caption2, peso: .heavy))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Tema.terracota, in: Capsule())
                        .padding(10)
                }
            }
            .overlay(alignment: .topTrailing) {
                BotonFavorito(productoId: producto.id)
                    .padding(10)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(producto.nombre)
                    .font(Tema.texto(.subheadline, peso: .medium))
                    .foregroundStyle(Tema.tinta)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(height: 38, alignment: .top)

                if producto.totalResenas > 0 {
                    HStack(spacing: 4) {
                        EstrellasView(calificacion: producto.calificacionPromedio, tamano: 10)
                        Text("(\(producto.totalResenas))")
                            .font(Tema.texto(.caption2))
                            .foregroundStyle(Tema.tintaSuave)
                    }
                }

                HStack(spacing: 6) {
                    Text(Formato.precio(producto.precioEfectivo))
                        .font(Tema.texto(.subheadline, peso: .bold))
                        .foregroundStyle(Tema.tinta)

                    if producto.enOferta {
                        Text(Formato.precio(producto.precio))
                            .font(Tema.texto(.caption))
                            .strikethrough()
                            .foregroundStyle(Tema.tintaSuave)
                    }
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onSeleccion)
        .accessibilityElement(children: .combine)
    }
}

struct GrillaProductos: View {
    let productos: [Producto]
    var columnas = 2
    let onSeleccion: (Producto) -> Void

    private var columnasGrid: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 14), count: columnas)
    }

    var body: some View {
        LazyVGrid(columns: columnasGrid, spacing: 22) {
            ForEach(productos) { producto in
                ProductoCard(producto: producto) {
                    onSeleccion(producto)
                }
            }
        }
    }
}

struct CargandoView: View {
    var texto = "Cargando..."

    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
                .tint(Tema.terracota)
            Text(texto)
                .font(Tema.texto(.footnote))
                .foregroundStyle(Tema.tintaSuave)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 56)
    }
}

struct EstadoVacioView: View {
    let icono: String
    let titulo: String
    let mensaje: String
    var accionTitulo: String?
    var accion: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icono)
                .font(.system(size: 42, weight: .light))
                .foregroundStyle(Tema.terracota)
                .frame(width: 88, height: 88)
                .background(Tema.terracotaSuave, in: Circle())

            VStack(spacing: 6) {
                Text(titulo)
                    .font(Tema.titulo(24))
                    .foregroundStyle(Tema.tinta)
                    .multilineTextAlignment(.center)
                Text(mensaje)
                    .font(Tema.texto(.subheadline))
                    .foregroundStyle(Tema.tintaSuave)
                    .multilineTextAlignment(.center)
            }

            if let accionTitulo, let accion {
                Button(accionTitulo, action: accion)
                    .font(Tema.texto(.subheadline, peso: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)
                    .background(Tema.tinta, in: Capsule())
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 44)
        .frame(maxWidth: .infinity)
    }
}

struct AvisoError: View {
    let mensaje: String
    var reintentar: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(Tema.error)
            Text(mensaje)
                .font(Tema.texto(.footnote))
                .foregroundStyle(Tema.error)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let reintentar {
                Button("Reintentar", action: reintentar)
                    .font(Tema.texto(.caption, peso: .bold))
                    .foregroundStyle(Tema.error)
            }
        }
        .padding(12)
        .background(Tema.error.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct ToastView: View {
    let mensaje: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Tema.exito)
            Text(mensaje)
                .font(Tema.texto(.footnote, peso: .semibold))
                .foregroundStyle(Tema.tinta)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .background(.regularMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
    }
}
