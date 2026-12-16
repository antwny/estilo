// Lista los pedidos del usuario y abre su detalle.
import SwiftUI

struct PedidosView: View {

    @Environment(AppState.self) private var app

    @State private var pedidos: [PedidoResumen] = []
    @State private var cargando = true
    @State private var cargandoEnCurso = false
    @State private var error: String?
    @State private var seleccionado: PedidoResumen?

    var body: some View {
        Group {
            if cargando && pedidos.isEmpty {
                CargandoView(texto: "Buscando tus pedidos...")
                    .frame(maxHeight: .infinity)
            } else if pedidos.isEmpty {
                EstadoVacioView(
                    icono: "shippingbox",
                    titulo: "Todavía no hay pedidos",
                    mensaje: "Cuando compres algo, aquí podrás seguir el estado de cada pedido.",
                    accionTitulo: "Descubrir prendas"
                ) {
                    app.tab = .inicio
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        if let error {
                            AvisoError(mensaje: error) {
                                Task { await cargar() }
                            }
                        }

                        ForEach(pedidos) { pedido in
                            tarjeta(pedido)
                        }
                    }
                    .padding(20)
                }
            }
        }
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle("Mis pedidos")
        .navigationBarTitleDisplayMode(.inline)
        .task { await cargar() }
        .refreshable { await cargar() }
        .navigationDestination(item: $seleccionado) { pedido in
            PedidoDetalleView(pedidoId: pedido.id)
        }
    }

    private func tarjeta(_ pedido: PedidoResumen) -> some View {
        Button {
            seleccionado = pedido
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(pedido.numeroPedido)
                        .font(.system(.footnote, design: .monospaced).weight(.semibold))
                        .foregroundStyle(Tema.tinta)
                    Spacer()
                    EtiquetaEstado(estado: pedido.estado)
                }

                Divider().overlay(Tema.borde)

                HStack(alignment: .center, spacing: 13) {
                    ImagenRemota(url: pedido.imagenPrincipal)
                        .frame(width: 62, height: 78)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                    VStack(alignment: .leading, spacing: 5) {
                        Text("\(pedido.cantidadItems) \(pedido.cantidadItems == 1 ? "artículo" : "artículos")")
                            .font(Tema.texto(.subheadline, peso: .semibold))
                            .foregroundStyle(Tema.tinta)
                        Text(Formato.fecha(pedido.fechaCreacion))
                            .font(Tema.texto(.caption))
                            .foregroundStyle(Tema.tintaSuave)
                        EtiquetaPago(estado: pedido.estadoPago)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 6) {
                        Text(Formato.precio(pedido.total))
                            .font(Tema.texto(.subheadline, peso: .bold))
                            .foregroundStyle(Tema.tinta)
                        HStack(spacing: 3) {
                            Text("Detalle")
                            Image(systemName: "chevron.right")
                                .font(.system(size: 9, weight: .bold))
                        }
                        .font(Tema.texto(.caption2, peso: .semibold))
                        .foregroundStyle(Tema.terracota)
                    }
                }
            }
            .tarjetaBlanca()
        }
        .buttonStyle(.plain)
    }

    private func cargar() async {
        guard !cargandoEnCurso else { return }
        cargandoEnCurso = true
        cargando = true
        error = nil
        defer {
            cargando = false
            cargandoEnCurso = false
        }

        do {
            let pagina = try await APIClient.shared.pedidos(pagina: 0, tamano: 30)
            pedidos = pagina.contenido
        } catch {
            self.error = error.localizedDescription
        }
    }
}
