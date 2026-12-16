// Pantalla inicial que solicita categorías y productos destacados o recientes.
import SwiftUI

struct InicioView: View {

    @Environment(AppState.self) private var app

    @State private var categorias: [Categoria] = []
    @State private var destacados: [Producto] = []
    @State private var novedades: [Producto] = []
    @State private var cargando = true
    @State private var error: String?
    @State private var productoSeleccionado: Producto?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    cabecera

                    if let error {
                        AvisoError(mensaje: error) {
                            Task { await cargar() }
                        }
                        .padding(.horizontal, 20)
                    }

                    if cargando && categorias.isEmpty {
                        CargandoView(texto: "Preparando la colección...")
                    } else {
                        hero
                        beneficios
                        seccionCategorias
                        seccionDestacados
                        seccionNovedades
                        pie
                    }
                }
                .padding(.top, 10)
                .padding(.bottom, 34)
            }
            .background(Tema.crema.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .refreshable { await cargar() }
            .task {
                if categorias.isEmpty {
                    await cargar()
                }
            }
            .navigationDestination(item: $productoSeleccionado) { producto in
                ProductoDetalleView(productoId: producto.id)
            }
        }
    }

    private var cabecera: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text("ESTILO TIENDA")
                    .font(Tema.texto(.caption2, peso: .semibold))
                    .tracking(3.2)
                    .foregroundStyle(Tema.terracota)

                Text(app.usuario.map { "Hola, \($0.nombre)" } ?? "Hola, bienvenida")
                    .font(Tema.titulo(27))
                    .foregroundStyle(Tema.tinta)
            }

            Spacer()

            Button {
                app.tab = .perfil
            } label: {
                ZStack {
                    Circle()
                        .fill(Tema.arena)
                        .frame(width: 44, height: 44)
                    if let usuario = app.usuario {
                        Text(usuario.iniciales)
                            .font(Tema.texto(.subheadline, peso: .semibold))
                            .foregroundStyle(Tema.tinta)
                    } else {
                        Image(systemName: "person")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(Tema.tinta)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
    }

    private var hero: some View {
        NavigationLink {
            CatalogoView(titulo: "Todo el catálogo")
        } label: {
            ZStack(alignment: .bottomLeading) {
                ImagenRemota(url: categorias.first(where: { $0.slug == "mujer" })?.imagenUrl)
                    .frame(height: 400)
                    .frame(maxWidth: .infinity)
                    .clipped()

                LinearGradient(
                    colors: [.clear, .black.opacity(0.15), .black.opacity(0.72)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 12) {
                    Text("NUEVA TEMPORADA")
                        .font(Tema.texto(.caption2, peso: .bold))
                        .tracking(2.4)
                        .foregroundStyle(.white.opacity(0.85))

                    Text("Prendas que\nduran más")
                        .font(Tema.titulo(38))
                        .foregroundStyle(.white)
                        .lineSpacing(-2)

                    Text("Materiales nobles, cortes cuidados y colores que vuelven a estar bien.")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(maxWidth: 260, alignment: .leading)

                    HStack(spacing: 8) {
                        Text("Explorar colección")
                        Image(systemName: "arrow.right")
                    }
                    .font(Tema.texto(.footnote, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(Tema.crema, in: Capsule())
                    .padding(.top, 4)
                }
                .padding(22)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .padding(.horizontal, 20)
        }
        .buttonStyle(.plain)
    }

    private var beneficios: some View {
        HStack(spacing: 0) {
            beneficio(icono: "truck.box", titulo: "Envío gratis", detalle: "desde \(Formato.precio(AppConfig.envioGratisDesde))")
            Divider().frame(height: 32)
            beneficio(icono: "arrow.triangle.2.circlepath", titulo: "Cambios", detalle: "sin costo")
            Divider().frame(height: 32)
            beneficio(icono: "lock.shield", titulo: "Compra", detalle: "protegida")
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Tema.borde, lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }

    private func beneficio(icono: String, titulo: String, detalle: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icono)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Tema.terracota)
            Text(titulo)
                .font(Tema.texto(.caption, peso: .semibold))
                .foregroundStyle(Tema.tinta)
            Text(detalle)
                .font(Tema.texto(.caption2))
                .foregroundStyle(Tema.tintaSuave)
        }
        .frame(maxWidth: .infinity)
    }

    private var seccionCategorias: some View {
        VStack(alignment: .leading, spacing: 14) {
            EncabezadoSeccion(
                titulo: "Compra por categoría",
                subtitulo: "Todo lo que buscas, para toda la familia"
            )
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(categorias) { categoria in
                        NavigationLink {
                            CatalogoView(titulo: categoria.nombre, categoriaId: categoria.id)
                        } label: {
                            ZStack(alignment: .bottomLeading) {
                                ImagenRemota(url: categoria.imagenUrl)
                                    .frame(width: 152, height: 198)
                                    .clipped()

                                LinearGradient(
                                    colors: [.clear, .black.opacity(0.7)],
                                    startPoint: .center,
                                    endPoint: .bottom
                                )

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(categoria.nombre)
                                        .font(Tema.titulo(24))
                                        .foregroundStyle(.white)
                                    Text("Ver prendas")
                                        .font(Tema.texto(.caption2, peso: .medium))
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                                .padding(14)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var seccionDestacados: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Destacados")
                        .font(Tema.titulo(24))
                        .foregroundStyle(Tema.tinta)
                    Text("Los elegidos de la temporada")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                }
                Spacer()
                NavigationLink("Ver todo") {
                    CatalogoView(titulo: "Destacados")
                }
                .font(Tema.texto(.footnote, peso: .semibold))
                .foregroundStyle(Tema.terracota)
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(destacados) { producto in
                        ProductoCard(producto: producto, altoImagen: 210) {
                            productoSeleccionado = producto
                        }
                        .frame(width: 176)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var seccionNovedades: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recién llegados")
                        .font(Tema.titulo(24))
                        .foregroundStyle(Tema.tinta)
                    Text("Nuevas piezas en Mujer, Hombre e Infantil")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                }
                Spacer()
                NavigationLink("Ver todo") {
                    CatalogoView(titulo: "Novedades")
                }
                .font(Tema.texto(.footnote, peso: .semibold))
                .foregroundStyle(Tema.terracota)
            }
            .padding(.horizontal, 20)

            GrillaProductos(productos: novedades) { producto in
                productoSeleccionado = producto
            }
            .padding(.horizontal, 20)
        }
    }

    private var pie: some View {
        VStack(spacing: 8) {
            Text("ET")
                .font(Tema.tituloFuerte(22))
                .foregroundStyle(Tema.crema)
                .frame(width: 52, height: 52)
                .background(Tema.tinta, in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            Text("Estilo Tienda")
                .font(Tema.titulo(20))
                .foregroundStyle(Tema.tinta)
            Text("Ropa con identidad · Perú")
                .font(Tema.texto(.caption2))
                .foregroundStyle(Tema.tintaSuave)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
    }

    private func cargar() async {
        cargando = true
        error = nil

        async let categoriasRemotas = APIClient.shared.categorias()
        async let destacadosRemotos = APIClient.shared.destacados(limite: 8)
        async let novedadesRemotas = APIClient.shared.novedades(limite: 10)

        do {
            let (categoriasCargadas, destacadosCargados, novedadesCargadas) =
                try await (categoriasRemotas, destacadosRemotos, novedadesRemotas)

            categorias = categoriasCargadas
            destacados = destacadosCargados
            novedades = novedadesCargadas
        } catch {
            self.error = error.localizedDescription
        }

        cargando = false
    }
}
