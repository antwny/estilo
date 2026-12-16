// Presenta los datos de un pedido ya creado.
import SwiftUI

struct PedidoDetalleView: View {

    let pedidoId: Int

    @Environment(AppState.self) private var app

    @State private var pedido: Pedido?
    @State private var cargando = true
    @State private var error: String?
    @State private var cancelando = false
    @State private var confirmarCancelacion = false

    private let pasos: [EstadoPedido] = [.pendiente, .confirmado, .enviado, .entregado]

    var body: some View {
        Group {
            if cargando && pedido == nil {
                CargandoView(texto: "Cargando tu pedido...")
                    .frame(maxHeight: .infinity)
            } else if let pedido {
                contenido(pedido)
            } else {
                EstadoVacioView(
                    icono: "shippingbox",
                    titulo: "No pudimos cargar el pedido",
                    mensaje: error ?? "Intenta nuevamente.",
                    accionTitulo: "Reintentar"
                ) {
                    Task { await cargar() }
                }
                .frame(maxHeight: .infinity)
            }
        }
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle(pedido?.numeroPedido ?? "Pedido")
        .navigationBarTitleDisplayMode(.inline)
        .task { await cargar() }
        .refreshable { await cargar() }
        .confirmationDialog(
            "¿Cancelar este pedido?",
            isPresented: $confirmarCancelacion,
            titleVisibility: .visible
        ) {
            Button("Sí, cancelar pedido", role: .destructive) {
                Task { await cancelar() }
            }
            Button("Volver", role: .cancel) {}
        } message: {
            Text("Si el pago estaba aprobado, se procesará el reembolso y el stock volverá a la tienda.")
        }
    }

    private func contenido(_ pedido: Pedido) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                estadoCabecera(pedido)

                if let error {
                    AvisoError(mensaje: error)
                }

                if pedido.estado != .cancelado {
                    lineaDeTiempo(pedido)
                }

                detallesEntrega(pedido)
                articulos(pedido)
                resumen(pedido: pedido)

                if let notas = pedido.notas, !notas.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("NOTAS")
                            .font(Tema.texto(.caption2, peso: .bold))
                            .tracking(1.4)
                            .foregroundStyle(Tema.tintaSuave)
                        Text(notas)
                            .font(Tema.texto(.footnote))
                            .foregroundStyle(Tema.tinta)
                    }
                    .tarjetaBlanca()
                }

                if pedido.puedeCancelarse {
                    Button {
                        confirmarCancelacion = true
                    } label: {
                        HStack(spacing: 6) {
                            if cancelando {
                                ProgressView().tint(Tema.error)
                            } else {
                                Image(systemName: "xmark.circle")
                            }
                            Text(cancelando ? "Cancelando..." : "Cancelar pedido")
                        }
                        .font(Tema.texto(.footnote, peso: .semibold))
                        .foregroundStyle(Tema.error)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Tema.error.opacity(0.07), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(cancelando)
                }

            }
            .padding(20)
            .padding(.bottom, 10)
        }
    }

    private func estadoCabecera(_ pedido: Pedido) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                ZStack {
                    Circle()
                        .fill(colorEstado(pedido.estado).opacity(0.12))
                        .frame(width: 50, height: 50)
                    Image(systemName: iconoEstado(pedido.estado))
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(colorEstado(pedido.estado))
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(tituloEstado(pedido.estado))
                        .font(Tema.titulo(22))
                        .foregroundStyle(Tema.tinta)
                    Text(Formato.fechaHora(pedido.fechaCreacion))
                        .font(Tema.texto(.caption))
                        .foregroundStyle(Tema.tintaSuave)
                }

                Spacer()

                EtiquetaEstado(estado: pedido.estado)
            }

            Text(mensajeEstado(pedido.estado))
                .font(Tema.texto(.footnote))
                .foregroundStyle(Tema.tintaSuave)
        }
        .tarjetaBlanca()
    }

    private func lineaDeTiempo(_ pedido: Pedido) -> some View {
        let indiceActual = pasos.firstIndex(of: pedido.estado) ?? 0

        return HStack(spacing: 0) {
            ForEach(Array(pasos.enumerated()), id: \.offset) { indice, paso in
                VStack(spacing: 7) {
                    ZStack {
                        Circle()
                            .fill(indice <= indiceActual ? Tema.terracota : Tema.arena)
                            .frame(width: 26, height: 26)
                        Image(systemName: iconoEstado(paso))
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(indice <= indiceActual ? .white : Tema.tintaSuave)
                    }
                    Text(paso.titulo)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(indice <= indiceActual ? Tema.tinta : Tema.tintaSuave)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .tarjetaBlanca(relleno: 0)
    }

    private func detallesEntrega(_ pedido: Pedido) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Entrega")
                    .font(Tema.titulo(22))
                    .foregroundStyle(Tema.tinta)
                Spacer()
                EtiquetaPago(estado: pedido.estadoPago)
            }

            Divider().overlay(Tema.borde)

            TarjetaDato(
                icono: "mappin.and.ellipse",
                titulo: pedido.envio.destinatario,
                detalle: "\(pedido.envio.lineaCalle)\n\(pedido.envio.lineaCiudad)\n\(pedido.envio.telefono)"
            )

            TarjetaDato(
                icono: pedido.metodoPago.icono,
                titulo: pedido.metodoPago.titulo,
                detalle: pedido.pago?.referencia ?? "Sin referencia de pago"
            )

        }
        .tarjetaBlanca()
    }

    private func articulos(_ pedido: Pedido) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Artículos")
                .font(Tema.titulo(22))
                .foregroundStyle(Tema.tinta)

            ForEach(Array(pedido.items.enumerated()), id: \.element.id) { indice, item in
                HStack(alignment: .center, spacing: 12) {
                    ImagenRemota(url: item.imagen)
                        .frame(width: 58, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.nombreProducto)
                            .font(Tema.texto(.footnote, peso: .semibold))
                            .foregroundStyle(Tema.tinta)
                            .lineLimit(2)
                        Text("SKU \(item.sku) · \(item.cantidad) × \(Formato.precio(item.precioUnitario))")
                            .font(Tema.texto(.caption2))
                            .foregroundStyle(Tema.tintaSuave)
                    }

                    Spacer()

                    Text(Formato.precio(item.subtotal))
                        .font(Tema.texto(.footnote, peso: .semibold))
                        .foregroundStyle(Tema.tinta)
                }

                if indice < pedido.items.count - 1 {
                    Divider().overlay(Tema.borde)
                }
            }
        }
        .tarjetaBlanca()
    }

    private func resumen(pedido: Pedido) -> some View {
        VStack(spacing: 10) {
            FilaResumen(titulo: "Subtotal", valor: Formato.precio(pedido.subtotal))
            FilaResumen(
                titulo: "Envío",
                valor: pedido.costoEnvio <= 0 ? "Gratis" : Formato.precio(pedido.costoEnvio),
                color: pedido.costoEnvio <= 0 ? Tema.exito : Tema.tinta
            )
            Divider().overlay(Tema.borde)
            FilaResumen(titulo: "Total", valor: Formato.precio(pedido.total), destacada: true)
        }
        .tarjetaBlanca()
    }

    private func cargar() async {
        if pedido == nil { cargando = true }
        error = nil
        defer { cargando = false }

        do {
            pedido = try await APIClient.shared.pedido(id: pedidoId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func cancelar() async {
        cancelando = true
        error = nil
        defer { cancelando = false }

        do {
            pedido = try await APIClient.shared.cancelarPedido(id: pedidoId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func tituloEstado(_ estado: EstadoPedido) -> String {
        switch estado {
        case .pendiente: return "Pedido recibido"
        case .confirmado: return "Pedido confirmado"
        case .enviado: return "En camino"
        case .entregado: return "Entregado"
        case .cancelado: return "Pedido cancelado"
        }
    }

    private func mensajeEstado(_ estado: EstadoPedido) -> String {
        switch estado {
        case .pendiente: return "Estamos esperando la confirmación del pago."
        case .confirmado: return "Ya estamos preparando tus prendas. Te avisamos cuando salga el envío."
        case .enviado: return "Tu pedido salió del depósito y está en camino."
        case .entregado: return "Esperamos que disfrutes tu compra. ¡Gracias por elegirnos!"
        case .cancelado: return "El pedido fue cancelado y el stock volvió a la tienda."
        }
    }

    private func iconoEstado(_ estado: EstadoPedido) -> String {
        switch estado {
        case .pendiente: return "clock"
        case .confirmado: return "checkmark"
        case .enviado: return "truck.box"
        case .entregado: return "hand.thumbsup"
        case .cancelado: return "xmark"
        }
    }

    private func colorEstado(_ estado: EstadoPedido) -> Color {
        switch estado {
        case .pendiente: return Tema.ambar
        case .confirmado: return Tema.terracota
        case .enviado: return Color(hex: 0x3C6E8F)
        case .entregado: return Tema.exito
        case .cancelado: return Tema.error
        }
    }
}
