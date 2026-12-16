// Vista de indicadores del administrador; carga datos y muestra estados de espera o error.
import Charts
import SwiftUI

struct AdminPanelView: View {

    @Environment(AppState.self) private var app

    @State private var resumen: ResumenAdmin?
    @State private var cargando = true
    @State private var error: String?
    @State private var pedidoSeleccionado: PedidoResumen?

    var body: some View {
        NavigationStack {
            Group {
                if cargando && resumen == nil {
                    CargandoView(texto: "Preparando el panel...")
                        .frame(maxHeight: .infinity)
                } else if let resumen {
                    contenido(resumen)
                } else {
                    EstadoVacioView(
                        icono: "chart.bar.xaxis",
                        titulo: "No pudimos cargar el panel",
                        mensaje: error ?? "Revisa tu conexión e intenta nuevamente.",
                        accionTitulo: "Reintentar"
                    ) {
                        Task { await cargar() }
                    }
                    .frame(maxHeight: .infinity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Tema.crema.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .task {
                if resumen == nil {
                    await cargar()
                }
            }
            .refreshable {
                await cargar()
            }
            .navigationDestination(item: $pedidoSeleccionado) { pedido in
                AdminPedidoDetalleView(pedidoId: pedido.id) { _ in
                    Task { await cargar() }
                }
            }
        }
    }

    // MARK: - Contenido

    private func contenido(_ resumen: ResumenAdmin) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                cabecera

                if let error {
                    AvisoError(mensaje: error) {
                        Task { await cargar() }
                    }
                }

                indicadores(resumen)
                tarjetaVentas(resumen)
                accionesRapidas

                pedidosRecientes(resumen)
                stockBajo(resumen)

                pie
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 32)
        }
    }

    private var cabecera: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Tema.exito)
                        .frame(width: 6, height: 6)
                    Text("MODO ADMIN")
                        .font(Tema.texto(.caption2, peso: .bold))
                        .tracking(1.6)
                        .foregroundStyle(Tema.terracota)
                }

                Text("Hola, \(app.usuario?.nombre ?? "equipo")")
                    .font(Tema.titulo(30))
                    .foregroundStyle(Tema.tinta)

                Text("Este es el pulso de la tienda hoy.")
                    .font(Tema.texto(.footnote))
                    .foregroundStyle(Tema.tintaSuave)
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 8) {
                Text(app.usuario?.iniciales ?? "ET")
                    .font(Tema.tituloFuerte(18))
                    .foregroundStyle(Tema.crema)
                    .frame(width: 48, height: 48)
                    .background(Tema.tinta, in: Circle())

                Text(Formato.fecha(Date()))
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)
            }
        }
    }

    private func indicadores(_ resumen: ResumenAdmin) -> some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
            spacing: 12
        ) {
            AdminTarjetaMetrica(
                icono: "banknote",
                titulo: "Ventas de la semana",
                valor: Formato.precio(resumen.ventasSemana),
                detalle: detalleVariacion(resumen)
            )

            AdminTarjetaMetrica(
                icono: "clock.badge.checkmark",
                titulo: "Por atender",
                valor: "\(resumen.pedidosPorAtender)",
                detalle: "\(resumen.pedidosHoy) pedidos hoy",
                color: Tema.ambar
            )

            AdminTarjetaMetrica(
                icono: "person.2",
                titulo: "Clientes",
                valor: "\(resumen.clientes)",
                detalle: "\(resumen.pedidosTotales) pedidos registrados",
                color: Tema.oliva
            )

            AdminTarjetaMetrica(
                icono: "tshirt",
                titulo: "Catálogo activo",
                valor: "\(resumen.productosActivos)",
                detalle: "\(resumen.productosStockBajo) con stock bajo",
                color: Color(hex: 0x3C6E8F)
            )
        }
    }

    private func tarjetaVentas(_ resumen: ResumenAdmin) -> some View {
        let pedidosSemana = resumen.ventasUltimos7Dias.reduce(0) { $0 + $1.pedidos }
        let ticketPromedio: Decimal = pedidosSemana > 0
            ? resumen.ventasSemana / Decimal(pedidosSemana)
            : 0

        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                AdminTituloBloque(
                    titulo: "Ventas de la semana",
                    subtitulo: "Últimos 7 días"
                )

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(Formato.precio(resumen.ventasSemana))
                        .font(Tema.tituloFuerte(24))
                        .foregroundStyle(Tema.tinta)
                    Text("en total")
                        .font(Tema.texto(.caption2))
                        .foregroundStyle(Tema.tintaSuave)
                }
            }

            Chart(resumen.ventasUltimos7Dias) { dia in
                BarMark(
                    x: .value("Día", dia.etiqueta),
                    y: .value("Ventas", dia.total.comoDouble)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Tema.terracota, Tema.terracota.opacity(0.55)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(6)
            }
            .chartYScale(domain: 0...(resumen.ventaMaximaSemana * 1.18))
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks { valor in
                    AxisValueLabel {
                        if let etiqueta = valor.as(String.self) {
                            Text(etiqueta)
                                .font(Tema.texto(.caption2, peso: .medium))
                                .foregroundStyle(Tema.tintaSuave)
                        }
                    }
                }
            }
            .frame(height: 148)

            Divider().overlay(Tema.borde)

            HStack(spacing: 0) {
                datoRapido(titulo: "Ticket promedio", valor: Formato.precio(ticketPromedio))
                Divider().frame(height: 28)
                datoRapido(titulo: "Pedidos", valor: "\(pedidosSemana)")
                Divider().frame(height: 28)
                datoRapido(titulo: "Ventas históricas", valor: Formato.precio(resumen.ventasTotales))
            }
        }
        .tarjetaBlanca(radio: 22)
    }

    private func datoRapido(titulo: String, valor: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(valor)
                .font(Tema.texto(.footnote, peso: .bold))
                .foregroundStyle(Tema.tinta)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(titulo)
                .font(Tema.texto(.caption2))
                .foregroundStyle(Tema.tintaSuave)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 2)
    }

    private var accionesRapidas: some View {
        VStack(alignment: .leading, spacing: 12) {
            AdminTituloBloque(
                titulo: "Acciones rápidas",
                subtitulo: "Lo que necesitas, a un toque"
            )

            HStack(spacing: 12) {
                NavigationLink {
                    AdminProductosView()
                } label: {
                    AdminAccionRapida(
                        icono: "plus",
                        titulo: "Gestionar catálogo",
                        detalle: "Crea, edita y activa prendas"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    AdminPedidosView()
                } label: {
                    AdminAccionRapida(
                        icono: "shippingbox",
                        titulo: "Revisar pedidos",
                        detalle: "Estados, pagos y entregas",
                        color: Tema.oliva
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func pedidosRecientes(_ resumen: ResumenAdmin) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .lastTextBaseline) {
                AdminTituloBloque(titulo: "Pedidos recientes")
                Spacer()
                NavigationLink("Ver todos") {
                    AdminPedidosView()
                }
                .font(Tema.texto(.caption, peso: .semibold))
                .foregroundStyle(Tema.terracota)
            }

            if resumen.pedidosRecientes.isEmpty {
                Text("Todavía no hay pedidos registrados.")
                    .font(Tema.texto(.footnote))
                    .foregroundStyle(Tema.tintaSuave)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .tarjetaBlanca(radio: 16)
            } else {
                VStack(spacing: 8) {
                    ForEach(resumen.pedidosRecientes) { pedido in
                        Button {
                            pedidoSeleccionado = pedido
                        } label: {
                            AdminFilaPedido(pedido: pedido, compacta: true)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func stockBajo(_ resumen: ResumenAdmin) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .lastTextBaseline) {
                AdminTituloBloque(
                    titulo: "Reponer stock",
                    subtitulo: "Prendas con 5 unidades o menos"
                )
                Spacer()
                NavigationLink("Ver catálogo") {
                    AdminProductosView(estadoInicial: "bajo_stock")
                }
                .font(Tema.texto(.caption, peso: .semibold))
                .foregroundStyle(Tema.terracota)
            }

            if resumen.stockBajo.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Tema.exito)
                    Text("Todo el inventario está en buen nivel.")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .tarjetaBlanca(radio: 16)
            } else {
                VStack(spacing: 8) {
                    ForEach(resumen.stockBajo) { producto in
                        NavigationLink {
                            AdminProductosView(estadoInicial: "bajo_stock")
                        } label: {
                            AdminFilaStock(producto: producto)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var pie: some View {
        VStack(spacing: 3) {
            Text("Estilo Tienda · Panel administrativo")
                .font(Tema.texto(.caption2, peso: .medium))
                .foregroundStyle(Tema.tintaSuave)
            Text("Los datos se actualizan al deslizar hacia abajo.")
                .font(Tema.texto(.caption2))
                .foregroundStyle(Tema.tintaSuave.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - Datos

    private func detalleVariacion(_ resumen: ResumenAdmin) -> String {
        guard let variacion = resumen.variacionSemanal else {
            return "Aún no hay comparación semanal"
        }
        let signo = variacion >= 0 ? "+" : "−"
        let numero = String(format: "%.1f", abs(variacion))
            .replacingOccurrences(of: ".", with: ",")
        return "\(signo)\(numero) % vs. semana anterior"
    }

    private func cargar() async {
        if resumen == nil {
            cargando = true
        }
        error = nil
        defer { cargando = false }

        do {
            resumen = try await APIClient.shared.resumenAdmin()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
