import SwiftUI

struct CheckoutView: View {

    @Environment(AppState.self) private var app

    // () -> Void es una función recibida como parámetro, parecida a un callback en Java.
    private let alConfirmarCompra: () -> Void

    // @escaping indica que el callback se conserva para ejecutarlo más adelante.
    init(alConfirmarCompra: @escaping () -> Void = {}) {
        self.alConfirmarCompra = alConfirmarCompra
    }

    // Los @State pertenecen solo a esta pantalla; los datos compartidos viven en AppState.
    @State private var carrito: Carrito?
    @State private var direcciones: [Direccion] = []
    @State private var direccionSeleccionada: Direccion?
    @State private var metodoPago: MetodoPago = .tarjeta
    @State private var notas = ""
    @State private var cargando = true
    @State private var confirmando = false
    @State private var error: String?
    @State private var mostrarFormDireccion = false
    @State private var pedidoCreado: Pedido?

    var body: some View {
        Group {
            // if let abre el Optional: muestra la confirmación solo si existe un pedido.
            if let pedidoCreado {
                PedidoConfirmadoView(pedido: pedidoCreado)
            } else if cargando && carrito == nil {
                CargandoView(texto: "Preparando el checkout...")
                    .frame(maxHeight: .infinity)
            } else if let carrito, carrito.items.isEmpty {
                EstadoVacioView(
                    icono: "bag",
                    titulo: "No hay nada para comprar",
                    mensaje: "Agrega prendas al carrito para finalizar tu compra.",
                    accionTitulo: "Ir a la tienda"
                ) {
                    app.tab = .inicio
                }
                .frame(maxHeight: .infinity)
            } else {
                formulario
            }
        }
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle("Finalizar compra")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(pedidoCreado != nil)
        .task {
            if carrito == nil && pedidoCreado == nil {
                await cargar()
            }
        }
        .sheet(isPresented: $mostrarFormDireccion) {
            DireccionFormView { _ in
                Task { await recargarDirecciones() }
            }
        }
    }

    // MARK: - Formulario

    private var formulario: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                seccionEnvio
                seccionPago
                seccionNotas

                if let error {
                    AvisoError(mensaje: error)
                }

                resumen
            }
            .padding(20)
            .padding(.bottom, 130)
        }
        .safeAreaInset(edge: .bottom) {
            barraConfirmar
        }
    }

    private var seccionEnvio: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                tituloSeccion(numero: "1", titulo: "Envío")
                Spacer()
                Button {
                    mostrarFormDireccion = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("Agregar")
                    }
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.terracota)
                }
            }

            if direcciones.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Necesitas una dirección de envío para continuar.")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                    BotonSecundario(titulo: "Agregar dirección", icono: "mappin.and.ellipse") {
                        mostrarFormDireccion = true
                    }
                }
                .tarjetaBlanca()
            } else {
                ForEach(direcciones) { direccion in
                    tarjetaDireccion(direccion)
                }
            }
        }
    }

    private func tarjetaDireccion(_ direccion: Direccion) -> some View {
        let seleccionada = direccionSeleccionada?.id == direccion.id

        return Button {
            withAnimation(.snappy(duration: 0.2)) {
                direccionSeleccionada = direccion
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: seleccionada ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 19))
                    .foregroundStyle(seleccionada ? Tema.terracota : Tema.borde)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(direccion.alias.uppercased())
                            .font(Tema.texto(.caption2, peso: .bold))
                            .tracking(1.2)
                            .foregroundStyle(Tema.tintaSuave)
                        if direccion.predeterminada {
                            Text("Principal")
                                .font(Tema.texto(.caption2, peso: .semibold))
                                .foregroundStyle(Tema.oliva)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(Tema.oliva.opacity(0.12), in: Capsule())
                        }
                    }

                    Text(direccion.destinatario)
                        .font(Tema.texto(.subheadline, peso: .semibold))
                        .foregroundStyle(Tema.tinta)
                    Text(direccion.lineaCalle)
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                    Text(direccion.lineaCiudad)
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                    Text(direccion.telefono)
                        .font(Tema.texto(.caption2))
                        .foregroundStyle(Tema.tintaSuave)
                }

                Spacer(minLength: 0)
            }
            .padding(15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(seleccionada ? Tema.terracotaSuave.opacity(0.45) : Tema.blanco)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(seleccionada ? Tema.terracota.opacity(0.5) : Tema.borde, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var seccionPago: some View {
        VStack(alignment: .leading, spacing: 12) {
            tituloSeccion(numero: "2", titulo: "Pago")

            ForEach(MetodoPago.allCases) { metodo in
                tarjetaPago(metodo)
            }

            if metodoPago == .tarjeta {
                tarjetaVisual
            }
        }
    }

    private func tarjetaPago(_ metodo: MetodoPago) -> some View {
        let seleccionado = metodoPago == metodo

        return Button {
            withAnimation(.snappy(duration: 0.2)) {
                metodoPago = metodo
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: seleccionado ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 19))
                    .foregroundStyle(seleccionado ? Tema.terracota : Tema.borde)

                Image(systemName: metodo.icono)
                    .font(.system(size: 17))
                    .foregroundStyle(Tema.tinta)
                    .frame(width: 34, height: 34)
                    .background(Tema.arena, in: RoundedRectangle(cornerRadius: 9, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(metodo.titulo)
                        .font(Tema.texto(.subheadline, peso: .semibold))
                        .foregroundStyle(Tema.tinta)
                    Text(metodo.subtitulo)
                        .font(Tema.texto(.caption))
                        .foregroundStyle(Tema.tintaSuave)
                }

                Spacer()
            }
            .padding(15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(seleccionado ? Tema.terracotaSuave.opacity(0.45) : Tema.blanco)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(seleccionado ? Tema.terracota.opacity(0.5) : Tema.borde, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var tarjetaVisual: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [Tema.tinta, Color(hex: 0x443A31)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Image(systemName: "simcard")
                        .foregroundStyle(Tema.crema.opacity(0.85))
                    Spacer()
                    Text("ESTILO TIENDA")
                        .font(Tema.texto(.caption2, peso: .bold))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.7))
                }

                Text("••••  ••••  ••••  4242")
                    .font(.system(.headline, design: .monospaced))
                    .foregroundStyle(.white)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("TITULAR")
                            .font(Tema.fija(8, peso: .bold))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.55))
                        Text("CLIENTE")
                            .font(Tema.texto(.caption2, peso: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("VENCE")
                            .font(Tema.fija(8, peso: .bold))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.55))
                        Text("12/30")
                            .font(Tema.texto(.caption2, peso: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }
            }
            .padding(20)
        }
        .frame(height: 188)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Tema.tinta.opacity(0.16), radius: 16, y: 8)
    }

    private var seccionNotas: some View {
        VStack(alignment: .leading, spacing: 12) {
            tituloSeccion(numero: "3", titulo: "Notas")

            TextField(
                "Ej: entregar por la tarde, tocar timbre B...",
                text: $notas,
                axis: .vertical
            )
            .font(Tema.texto(.subheadline))
            .lineLimit(3...5)
            .padding(14)
            .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Tema.borde, lineWidth: 1)
            )
            .onChange(of: notas) { _, nuevo in
                if nuevo.count > 500 {
                    notas = String(nuevo.prefix(500))
                }
            }
        }
    }

    private var resumen: some View {
        VStack(spacing: 14) {
            tituloSeccion(numero: "4", titulo: "Tu pedido")

            if let carrito {
                VStack(spacing: 10) {
                    ForEach(carrito.items) { item in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(item.cantidad)×")
                                .font(Tema.texto(.caption, peso: .bold))
                                .foregroundStyle(Tema.terracota)
                                .frame(width: 28, alignment: .leading)
                            Text(item.nombre)
                                .font(Tema.texto(.footnote))
                                .foregroundStyle(Tema.tinta)
                                .lineLimit(2)
                            Spacer()
                            Text(Formato.precio(item.subtotal))
                                .font(Tema.texto(.caption, peso: .semibold))
                                .foregroundStyle(Tema.tinta)
                        }
                    }
                }

                Divider().overlay(Tema.borde)

                VStack(spacing: 10) {
                    FilaResumen(titulo: "Subtotal", valor: Formato.precio(carrito.subtotal))
                    FilaResumen(
                        titulo: "Envío",
                        valor: carrito.costoEnvio <= 0 ? "Gratis" : Formato.precio(carrito.costoEnvio),
                        color: carrito.costoEnvio <= 0 ? Tema.exito : Tema.tinta
                    )
                    FilaResumen(titulo: "Total", valor: Formato.precio(carrito.total), destacada: true)
                }
            }
        }
        .tarjetaBlanca()
    }

    private var barraConfirmar: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Total a pagar")
                        .font(Tema.texto(.caption2))
                        .foregroundStyle(Tema.tintaSuave)
                    Text(Formato.precio(carrito?.total ?? 0))
                        .font(Tema.texto(.title3, peso: .bold))
                        .foregroundStyle(Tema.tinta)
                }
                Spacer()
                Text("\(carrito?.cantidadItems ?? 0) artículos")
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
            }

            BotonPrincipal(
                titulo: "Confirmar compra",
                icono: "lock",
                cargando: confirmando,
                habilitado: direccionSeleccionada != nil && (carrito?.items.isEmpty == false)
            ) {
                Task { await confirmar() }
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

    private func cargar() async {
        cargando = true
        error = nil

        async let carritoRemoto = APIClient.shared.carrito()
        async let direccionesRemotas = APIClient.shared.direcciones()

        do {
            let (carritoCargado, direccionesCargadas) = try await (carritoRemoto, direccionesRemotas)
            carrito = carritoCargado
            direcciones = direccionesCargadas
            if direccionSeleccionada == nil {
                direccionSeleccionada = direccionesCargadas.first(where: { $0.predeterminada })
                    ?? direccionesCargadas.first
            }
        } catch {
            self.error = error.localizedDescription
        }

        cargando = false
    }

    private func recargarDirecciones() async {
        do {
            let cargadas = try await APIClient.shared.direcciones()
            direcciones = cargadas
            direccionSeleccionada = cargadas.first(where: { $0.predeterminada }) ?? cargadas.first
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func confirmar() async {
        guard let direccionSeleccionada else {
            error = "Elige una dirección de envío para continuar."
            return
        }

        confirmando = true
        error = nil
        defer { confirmando = false }

        do {
            let pedido = try await APIClient.shared.crearPedido(
                direccionId: direccionSeleccionada.id,
                metodoPago: metodoPago,
                notas: notas.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            carrito = nil
            app.carritoCantidad = 0
            alConfirmarCompra()
            withAnimation(.spring(duration: 0.4)) {
                pedidoCreado = pedido
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func tituloSeccion(numero: String, titulo: String) -> some View {
        HStack(spacing: 9) {
            Text(numero)
                .font(Tema.texto(.caption2, peso: .bold))
                .foregroundStyle(Tema.crema)
                .frame(width: 22, height: 22)
                .background(Tema.tinta, in: Circle())
            Text(titulo)
                .font(Tema.titulo(22))
                .foregroundStyle(Tema.tinta)
        }
    }
}

struct PedidoConfirmadoView: View {

    let pedido: Pedido

    @Environment(AppState.self) private var app

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 20)

                ZStack {
                    Circle()
                        .fill(Tema.exito.opacity(0.1))
                        .frame(width: 112, height: 112)
                    Circle()
                        .fill(Tema.exito.opacity(0.16))
                        .frame(width: 82, height: 82)
                    Image(systemName: "checkmark")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(Tema.exito)
                }

                VStack(spacing: 8) {
                    Text("¡Gracias por tu compra!")
                        .font(Tema.titulo(32))
                        .foregroundStyle(Tema.tinta)
                        .multilineTextAlignment(.center)
                    Text("Recibimos tu pedido y ya lo estamos preparando.")
                        .font(Tema.texto(.subheadline))
                        .foregroundStyle(Tema.tintaSuave)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 14) {
                    HStack {
                        Text("Número de pedido")
                            .font(Tema.texto(.caption))
                            .foregroundStyle(Tema.tintaSuave)
                        Spacer()
                        Text(pedido.numeroPedido)
                            .font(.system(.footnote, design: .monospaced).weight(.semibold))
                            .foregroundStyle(Tema.tinta)
                    }

                    Divider().overlay(Tema.borde)

                    HStack {
                        Text("Estado")
                            .font(Tema.texto(.caption))
                            .foregroundStyle(Tema.tintaSuave)
                        Spacer()
                        EtiquetaEstado(estado: pedido.estado)
                    }

                    HStack {
                        Text("Total")
                            .font(Tema.texto(.caption))
                            .foregroundStyle(Tema.tintaSuave)
                        Spacer()
                        Text(Formato.precio(pedido.total))
                            .font(Tema.texto(.headline, peso: .bold))
                            .foregroundStyle(Tema.tinta)
                    }
                }
                .tarjetaBlanca()

                VStack(spacing: 6) {
                    Image(systemName: "shippingbox")
                        .foregroundStyle(Tema.terracota)
                    Text("Puedes seguir el estado desde Perfil › Mis pedidos.")
                        .font(Tema.texto(.caption))
                        .foregroundStyle(Tema.tintaSuave)
                        .multilineTextAlignment(.center)
                }

                NavigationLink {
                    PedidoDetalleView(pedidoId: pedido.id)
                } label: {
                    HStack {
                        Image(systemName: "doc.text.magnifyingglass")
                        Text("Ver detalle del pedido")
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

                BotonPrincipal(titulo: "Seguir comprando", icono: "arrow.left") {
                    app.compraCompletada = false
                    app.mostrarCheckout = false
                    app.tab = .inicio
                }

                Text(pedido.estadoPago == .aprobado
                     ? "Pago aprobado · Gracias por elegirnos"
                     : "Pago pendiente al recibir · Gracias por elegirnos")
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)
                    .multilineTextAlignment(.center)
            }
            .padding(22)
        }
    }
}
