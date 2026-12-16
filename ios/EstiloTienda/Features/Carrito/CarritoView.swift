// Presenta el carrito obtenido de la API y conecta sus acciones con el checkout.
import SwiftUI

struct CarritoView: View {

    @Environment(AppState.self) private var app

    @State private var carrito: Carrito?
    @State private var cargando = false
    @State private var error: String?
    @State private var itemActualizando: Int?
    @State private var confirmarVaciado = false

    var body: some View {
        @Bindable var estado = app

        return NavigationStack {
            Group {
                if !app.autenticado {
                    invitado
                } else if cargando && carrito == nil {
                    CargandoView(texto: "Preparando tu carrito...")
                } else if let carrito, carrito.items.isEmpty {
                    vacio
                } else if let carrito {
                    contenido(carrito)
                } else if let error {
                    AvisoError(mensaje: error) {
                        Task { await cargar() }
                    }
                    .padding(20)
                } else {
                    CargandoView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Tema.crema.ignoresSafeArea())
            .navigationTitle("Carrito")
            .toolbar {
                if let carrito, !carrito.items.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            confirmarVaciado = true
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(Tema.tintaSuave)
                        }
                    }
                }
            }
            .onAppear {
                if app.autenticado {
                    Task { await cargar() }
                }
            }
            .task(id: app.usuario?.id) {
                if app.autenticado {
                    await cargar()
                }
            }
            .refreshable {
                await cargar()
            }
            .confirmationDialog(
                "¿Vaciar el carrito?",
                isPresented: $confirmarVaciado,
                titleVisibility: .visible
            ) {
                Button("Vaciar carrito", role: .destructive) {
                    Task { await vaciar() }
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Se quitarán todas las prendas que agregaste.")
            }
            .navigationDestination(isPresented: $estado.mostrarCheckout) {
                CheckoutView {
                    app.compraCompletada = true
                    carrito = nil
                    Task { await cargar() }
                }
            }
            .onChange(of: app.tab) { _, nuevo in
                if nuevo == .carrito, app.autenticado, !app.mostrarCheckout {
                    Task { await cargar() }
                }
            }
        }
    }

    // MARK: - Estados

    private var invitado: some View {
        EstadoVacioView(
            icono: "bag",
            titulo: "Tu carrito te espera",
            mensaje: "Inicia sesión para agregar prendas, guardar direcciones y finalizar tu compra.",
            accionTitulo: "Ingresar o crear cuenta"
        ) {
            app.abrirAuth()
        }
    }

    private var vacio: some View {
        EstadoVacioView(
            icono: "bag",
            titulo: "Tu carrito está vacío",
            mensaje: "Explora la colección y suma tus prendas favoritas.",
            accionTitulo: "Descubrir prendas"
        ) {
            app.tab = .inicio
        }
    }

    // MARK: - Contenido

    private func contenido(_ carrito: Carrito) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                HStack {
                    Text("\(carrito.cantidadItems) \(carrito.cantidadItems == 1 ? "artículo" : "artículos")")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                    Spacer()
                    Button {
                        app.tab = .inicio
                    } label: {
                        Text("Seguir comprando")
                            .font(Tema.texto(.footnote, peso: .semibold))
                            .foregroundStyle(Tema.terracota)
                    }
                }

                VStack(spacing: 0) {
                    ForEach(Array(carrito.items.enumerated()), id: \.element.id) { indice, item in
                        filaItem(item)
                        if indice < carrito.items.count - 1 {
                            Divider()
                                .overlay(Tema.borde)
                                .padding(.vertical, 14)
                        }
                    }
                }
                .padding(16)
                .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Tema.borde, lineWidth: 1)
                )

                tarjetaEnvio(carrito)
                resumen(carrito)

                if let error {
                    AvisoError(mensaje: error)
                }

                BotonPrincipal(titulo: "Finalizar compra", icono: "lock") {
                    app.mostrarCheckout = true
                }

                Text("Envío gratis en compras desde \(Formato.precio(carrito.envioGratisDesde)). Los precios incluyen impuestos.")
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .padding(20)
            .padding(.bottom, 16)
        }
    }

    private func filaItem(_ item: ItemCarrito) -> some View {
        HStack(alignment: .top, spacing: 13) {
            ImagenRemota(url: item.imagen)
                .frame(width: 82, height: 104)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top) {
                    Text(item.nombre)
                        .font(Tema.texto(.subheadline, peso: .semibold))
                        .foregroundStyle(Tema.tinta)
                        .lineLimit(2)

                    Spacer(minLength: 8)

                    Button {
                        Task { await eliminar(item: item) }
                    } label: {
                        Image(systemName: "xmark")
                            .font(Tema.texto(.caption2, peso: .bold))
                            .foregroundStyle(Tema.tintaSuave)
                            .frame(width: 26, height: 26)
                            .background(Tema.arena, in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                Text(item.sku)
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)

                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Formato.precio(item.precioUnitario))
                            .font(Tema.texto(.subheadline, peso: .bold))
                            .foregroundStyle(Tema.tinta)
                        if let anterior = item.precioAnterior {
                            Text(Formato.precio(anterior))
                                .font(Tema.texto(.caption2))
                                .strikethrough()
                                .foregroundStyle(Tema.tintaSuave)
                        }
                    }

                    Spacer()

                    SelectorCantidad(
                        cantidad: Binding(
                            get: { item.cantidad },
                            set: { nueva in
                                Task { await actualizar(item: item, cantidad: nueva) }
                            }
                        ),
                        maximo: max(1, min(item.stockDisponible, 20)),
                        compacto: true
                    )
                    .allowsHitTesting(itemActualizando != item.id)
                    .opacity(itemActualizando == item.id ? 0.45 : 1)
                }

                Text("Subtotal \(Formato.precio(item.subtotal))")
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)
            }
        }
    }

    private func tarjetaEnvio(_ carrito: Carrito) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Image(systemName: carrito.tieneEnvioGratis ? "checkmark.circle.fill" : "truck.box")
                    .foregroundStyle(carrito.tieneEnvioGratis ? Tema.exito : Tema.terracota)
                Text(carrito.tieneEnvioGratis
                     ? "¡Tienes envío gratis!"
                     : "Te faltan \(Formato.precio(carrito.montoParaEnvioGratis)) para el envío gratis")
                    .font(Tema.texto(.footnote, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
            }

            ProgressView(value: carrito.progresoEnvioGratis)
                .tint(Tema.terracota)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.terracotaSuave.opacity(0.65), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func resumen(_ carrito: Carrito) -> some View {
        VStack(spacing: 12) {
            FilaResumen(titulo: "Subtotal", valor: Formato.precio(carrito.subtotal))
            FilaResumen(
                titulo: "Envío",
                valor: carrito.costoEnvio <= 0 ? "Gratis" : Formato.precio(carrito.costoEnvio),
                color: carrito.costoEnvio <= 0 ? Tema.exito : Tema.tinta
            )
            Divider().overlay(Tema.borde)
            FilaResumen(titulo: "Total", valor: Formato.precio(carrito.total), destacada: true)
        }
        .tarjetaBlanca()
    }

    // MARK: - Acciones

    private func cargar() async {
        guard app.autenticado, !cargando else { return }

        cargando = true
        error = nil
        defer { cargando = false }

        do {
            let carritoCargado = try await APIClient.shared.carrito()
            carrito = carritoCargado
            app.actualizarCarrito(carritoCargado)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func actualizar(item: ItemCarrito, cantidad: Int) async {
        guard cantidad != item.cantidad else { return }
        itemActualizando = item.id
        error = nil
        defer { itemActualizando = nil }

        do {
            let carritoActualizado = try await APIClient.shared.actualizarCantidad(
                itemId: item.id,
                cantidad: cantidad
            )
            carrito = carritoActualizado
            app.actualizarCarrito(carritoActualizado)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func eliminar(item: ItemCarrito) async {
        itemActualizando = item.id
        error = nil
        defer { itemActualizando = nil }

        do {
            let carritoActualizado = try await APIClient.shared.eliminarDelCarrito(itemId: item.id)
            carrito = carritoActualizado
            app.actualizarCarrito(carritoActualizado)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func vaciar() async {
        cargando = true
        error = nil
        defer { cargando = false }

        do {
            let carritoVacio = try await APIClient.shared.vaciarCarrito()
            carrito = carritoVacio
            app.actualizarCarrito(carritoVacio)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
