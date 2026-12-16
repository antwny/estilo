// Muestra un producto, sus imágenes y acciones como carrito y favoritos.
import SwiftUI

struct ProductoDetalleView: View {

    let productoId: Int

    @Environment(AppState.self) private var app

    @State private var producto: ProductoDetalle?
    @State private var resenas: [Resena] = []
    @State private var cantidad = 1
    @State private var indiceImagen = 0
    @State private var cargando = true
    @State private var agregando = false
    @State private var error: String?
    @State private var mensaje: String?
    @State private var mostrarResena = false

    var body: some View {
        Group {
            if cargando && producto == nil {
                CargandoView(texto: "Cargando la prenda...")
                    .frame(maxHeight: .infinity)
            } else if let producto {
                contenido(producto)
            } else {
                EstadoVacioView(
                    icono: "exclamationmark.triangle",
                    titulo: "No pudimos cargar la prenda",
                    mensaje: error ?? "Intenta nuevamente en unos segundos.",
                    accionTitulo: "Reintentar"
                ) {
                    Task { await cargar() }
                }
                .frame(maxHeight: .infinity)
            }
        }
        .background(Tema.crema.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                BotonFavorito(productoId: productoId, sobreImagen: false)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if let producto {
                barraCompra(producto)
            }
        }
        .task { await cargar() }
        .sheet(isPresented: $mostrarResena) {
            EscribirResenaView(productoId: productoId) {
                await recargarDespuesDeResena()
            }
            .environment(app)
        }
        .overlay(alignment: .top) {
            if let mensaje {
                ToastView(mensaje: mensaje)
                    .padding(.top, 10)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.35), value: mensaje)
    }

    // MARK: - Contenido

    private func contenido(_ producto: ProductoDetalle) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                galeria(producto)

                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(producto.categoria.nombre.uppercased())
                            .font(Tema.texto(.caption2, peso: .semibold))
                            .tracking(2)
                            .foregroundStyle(Tema.terracota)

                        Text(producto.nombre)
                            .font(Tema.titulo(31))
                            .foregroundStyle(Tema.tinta)
                            .fixedSize(horizontal: false, vertical: true)

                        if producto.totalResenas > 0 {
                            HStack(spacing: 6) {
                                EstrellasView(calificacion: producto.calificacionPromedio, tamano: 12)
                                Text(String(format: "%.1f", producto.calificacionPromedio.comoDouble))
                                    .font(Tema.texto(.caption, peso: .semibold))
                                    .foregroundStyle(Tema.tinta)
                                Text("· \(producto.totalResenas) reseñas")
                                    .font(Tema.texto(.caption))
                                    .foregroundStyle(Tema.tintaSuave)
                            }
                        }
                    }

                    precios(producto)

                    disponibilidad(producto)

                    Text(producto.descripcion)
                        .font(Tema.texto(.subheadline))
                        .foregroundStyle(Tema.tintaSuave)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)

                    Divider().overlay(Tema.borde)

                    VStack(spacing: 12) {
                        TarjetaDato(
                            icono: "truck.box",
                            titulo: "Envío",
                            detalle: "Gratis a partir de \(Formato.precio(AppConfig.envioGratisDesde)). Despachamos en 24/48 hs hábiles."
                        )
                        TarjetaDato(
                            icono: "arrow.triangle.2.circlepath",
                            titulo: "Cambios",
                            detalle: "Tienes 30 días para cambiar la talla sin costo."
                        )
                        TarjetaDato(
                            icono: "lock.shield",
                            titulo: "Pago",
                            detalle: "Aceptamos tarjetas de crédito, débito y pago en efectivo al recibir."
                        )
                    }

                    Divider().overlay(Tema.borde)

                    seccionResenas
                }
                .padding(20)
            }
            .padding(.bottom, 12)
        }
    }

    private func galeria(_ producto: ProductoDetalle) -> some View {
        ZStack(alignment: .topLeading) {
            TabView(selection: $indiceImagen) {
                ForEach(Array(producto.imagenes.enumerated()), id: \.offset) { indice, imagen in
                    ImagenRemota(url: imagen.url)
                        .frame(maxWidth: .infinity)
                        .frame(height: 460)
                        .clipped()
                        .tag(indice)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 460)

            if producto.enOferta {
                Text("-\(producto.porcentajeDescuento)% OFF")
                    .font(Tema.texto(.caption2, peso: .heavy))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Tema.terracota, in: Capsule())
                    .padding(16)
            }

            if producto.imagenes.count > 1 {
                HStack(spacing: 5) {
                    ForEach(producto.imagenes.indices, id: \.self) { indice in
                        Capsule()
                            .fill(indice == indiceImagen ? Tema.tinta : Tema.tinta.opacity(0.22))
                            .frame(width: indice == indiceImagen ? 20 : 6, height: 6)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 14)
                .animation(.snappy(duration: 0.2), value: indiceImagen)
            }
        }
    }

    private func precios(_ producto: ProductoDetalle) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(Formato.precio(producto.precioEfectivo))
                .font(Tema.tituloFuerte(30))
                .foregroundStyle(Tema.tinta)

            if producto.enOferta {
                Text(Formato.precio(producto.precio))
                    .font(Tema.texto(.subheadline))
                    .strikethrough()
                    .foregroundStyle(Tema.tintaSuave)
            }

            Spacer()
        }
    }

    private func disponibilidad(_ producto: ProductoDetalle) -> some View {
        HStack(spacing: 7) {
            Circle()
                .fill(producto.stock > 0 ? Tema.exito : Tema.error)
                .frame(width: 7, height: 7)

            if producto.stock == 0 {
                Text("Sin stock")
            } else if producto.stock <= 5 {
                Text("Últimas \(producto.stock) unidades")
            } else {
                Text("Disponible · llega en 2 a 4 días hábiles")
            }
        }
        .font(Tema.texto(.caption, peso: .medium))
        .foregroundStyle(producto.stock == 0 ? Tema.error : Tema.tintaSuave)
    }

    private var seccionResenas: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Reseñas")
                        .font(Tema.titulo(24))
                        .foregroundStyle(Tema.tinta)
                    if let producto {
                        Text(producto.totalResenas > 0
                             ? "\(producto.totalResenas) opiniones de la comunidad"
                             : "Lo que dicen quienes ya lo compraron")
                            .font(Tema.texto(.caption))
                            .foregroundStyle(Tema.tintaSuave)
                    }
                }
                Spacer()
                Button {
                    if app.requiereSesion() {
                        mostrarResena = true
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "square.and.pencil")
                        Text("Escribir")
                    }
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.terracota)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 8)
                    .background(Tema.terracotaSuave.opacity(0.7), in: Capsule())
                }
                .buttonStyle(.plain)
            }

            if resenas.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 4) {
                        ForEach(0..<5, id: \.self) { _ in
                            Image(systemName: "star")
                                .font(Tema.texto(.caption))
                                .foregroundStyle(Tema.ambar)
                        }
                    }
                    Text("Todavía no hay reseñas. Si ya la tienes, cuéntanos cómo te quedó.")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Tema.arena.opacity(0.7), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                ForEach(resenas) { resena in
                    FilaResena(resena: resena)
                }
            }
        }
    }

    // MARK: - Barra de compra

    private func barraCompra(_ producto: ProductoDetalle) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 14) {
                SelectorCantidad(
                    cantidad: $cantidad,
                    maximo: max(1, min(producto.stock, 20))
                )

                Button {
                    Task { await agregar(producto) }
                } label: {
                    HStack(spacing: 8) {
                        if agregando {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "bag.badge.plus")
                        }
                        Text(agregando ? "Agregando..." : "Agregar al carrito")
                            .font(Tema.texto(.subheadline, peso: .semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(producto.stock > 0 ? Tema.tinta : Tema.tinta.opacity(0.35))
                    )
                }
                .buttonStyle(.plain)
                .disabled(agregando || producto.stock == 0)
            }

            HStack {
                Text("Total")
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
                Spacer()
                Text(Formato.precio(producto.precioEfectivo * Decimal(cantidad)))
                    .font(Tema.texto(.subheadline, peso: .bold))
                    .foregroundStyle(Tema.tinta)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Tema.borde)
                .frame(height: 1)
        }
    }

    // MARK: - Acciones

    private func agregar(_ producto: ProductoDetalle) async {
        guard app.requiereSesion() else { return }

        agregando = true
        do {
            let carrito = try await APIClient.shared.agregarAlCarrito(
                productoId: producto.id,
                cantidad: cantidad
            )
            app.actualizarCarrito(carrito)
            mostrarMensaje("Agregado al carrito")
        } catch {
            self.error = error.localizedDescription
            mostrarMensaje("No se pudo agregar. Intenta otra vez.")
        }
        agregando = false
    }

    private func mostrarMensaje(_ texto: String) {
        withAnimation {
            mensaje = texto
        }
        Task {
            try? await Task.sleep(for: .seconds(2.2))
            withAnimation {
                mensaje = nil
            }
        }
    }

    private func cargar() async {
        if producto == nil {
            cargando = true
        }
        error = nil

        async let detalle = APIClient.shared.producto(id: productoId)
        async let opiniones = APIClient.shared.resenas(productoId: productoId)

        do {
            let (productoCargado, resenasCargadas) = try await (detalle, opiniones)
            producto = productoCargado
            resenas = resenasCargadas
            cantidad = max(1, min(cantidad, max(1, min(productoCargado.stock, 20))))
        } catch {
            self.error = error.localizedDescription
        }

        cargando = false
    }

    private func recargarDespuesDeResena() async {
        if let actualizado = try? await APIClient.shared.producto(id: productoId) {
            producto = actualizado
        }
        if let opiniones = try? await APIClient.shared.resenas(productoId: productoId) {
            resenas = opiniones
        }
    }
}

struct FilaResena: View {
    let resena: Resena

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text(String(resena.autor.prefix(1)))
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.crema)
                    .frame(width: 30, height: 30)
                    .background(Tema.tinta, in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(resena.autor)
                        .font(Tema.texto(.footnote, peso: .semibold))
                        .foregroundStyle(Tema.tinta)
                    Text(Formato.fecha(resena.fechaCreacion))
                        .font(Tema.texto(.caption2))
                        .foregroundStyle(Tema.tintaSuave)
                }

                Spacer()

                EstrellasView(calificacion: Decimal(resena.calificacion), tamano: 10)
            }

            if let comentario = resena.comentario {
                Text(comentario)
                    .font(Tema.texto(.footnote))
                    .foregroundStyle(Tema.tintaSuave)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.bottom, 12)
    }
}

struct EscribirResenaView: View {

    let productoId: Int
    let alPublicar: () async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var calificacion = 5
    @State private var comentario = ""
    @State private var cargando = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("¿Cómo te quedó?")
                            .font(Tema.titulo(28))
                            .foregroundStyle(Tema.tinta)
                        Text("Tu opinión ayuda a otras personas a elegir mejor.")
                            .font(Tema.texto(.subheadline))
                            .foregroundStyle(Tema.tintaSuave)
                    }

                    HStack(spacing: 10) {
                        ForEach(1...5, id: \.self) { estrella in
                            Button {
                                calificacion = estrella
                            } label: {
                                Image(systemName: estrella <= calificacion ? "star.fill" : "star")
                                    .font(.system(size: 30))
                                    .foregroundStyle(estrella <= calificacion ? Tema.ambar : Tema.borde)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 7) {
                        Text("Comentario (opcional)")
                            .font(Tema.texto(.caption, peso: .semibold))
                            .foregroundStyle(Tema.tintaSuave)

                        ZStack(alignment: .topLeading) {
                            if comentario.isEmpty {
                                Text("Cuéntanos sobre la talla, la tela y el color...")
                                    .font(Tema.texto(.subheadline))
                                    .foregroundStyle(Tema.tintaSuave.opacity(0.65))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 16)
                            }

                            TextEditor(text: $comentario)
                                .font(Tema.texto(.subheadline))
                                .frame(minHeight: 130)
                                .padding(10)
                                .scrollContentBackground(.hidden)
                        }
                        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Tema.borde, lineWidth: 1)
                        )

                        Text("\(min(comentario.count, 1000))/1000")
                            .font(Tema.texto(.caption2))
                            .foregroundStyle(Tema.tintaSuave)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }

                    if let error {
                        AvisoError(mensaje: error)
                    }

                    BotonPrincipal(titulo: "Publicar reseña", icono: "paperplane", cargando: cargando) {
                        Task { await publicar() }
                    }
                }
                .padding(22)
            }
            .background(Tema.crema.ignoresSafeArea())
            .navigationTitle("Nueva reseña")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(Tema.tintaSuave)
                }
            }
            .onChange(of: comentario) { _, nuevo in
                if nuevo.count > 1000 {
                    comentario = String(nuevo.prefix(1000))
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func publicar() async {
        cargando = true
        error = nil
        defer { cargando = false }

        do {
            _ = try await APIClient.shared.crearResena(
                productoId: productoId,
                calificacion: calificacion,
                comentario: comentario.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            await alPublicar()
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
