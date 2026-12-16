// Listado y detalle de pedidos para la persona administradora.
import SwiftUI

struct AdminPedidosView: View {

    @State private var pedidos: [PedidoResumen] = []
    @State private var busqueda = ""
    @State private var estado = "todos"
    @State private var cargando = true
    @State private var error: String?
    @State private var total = 0
    @State private var pagina = 0
    @State private var seleccionado: PedidoResumen?

    private let filtros: [(valor: String, titulo: String)] = [
        ("todos", "Todos"),
        ("PENDIENTE", "Pendientes"),
        ("CONFIRMADO", "Confirmados"),
        ("ENVIADO", "Enviados"),
        ("ENTREGADO", "Entregados"),
        ("CANCELADO", "Cancelados")
    ]

    private var filtroID: String {
        "\(busqueda)|\(estado)"
    }

    var body: some View {
        Group {
            if cargando && pedidos.isEmpty && error == nil {
                CargandoView(texto: "Buscando pedidos...")
                    .frame(maxHeight: .infinity)
            } else {
                contenido
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle("Pedidos")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .searchable(
            text: $busqueda,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Número, cliente o correo"
        )
        .task(id: filtroID) {
            await cargarConDebounce()
        }
        .navigationDestination(item: $seleccionado) { pedido in
            AdminPedidoDetalleView(pedidoId: pedido.id) { actualizado in
                actualizarFila(actualizado)
            }
        }
    }

    // MARK: - Contenido

    private var contenido: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                if let error {
                    AvisoError(mensaje: error) {
                        Task { await cargar() }
                    }
                }

                HStack(spacing: 8) {
                    Text("\(total) \(total == 1 ? "pedido" : "pedidos")")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)

                    if cargando {
                        ProgressView()
                            .controlSize(.mini)
                            .tint(Tema.terracota)
                    }

                    Spacer()
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(filtros, id: \.valor) { filtro in
                            AdminChipFiltro(
                                titulo: filtro.titulo,
                                seleccionado: estado == filtro.valor
                            ) {
                                estado = filtro.valor
                            }
                        }
                    }
                    .padding(.vertical, 1)
                }

                if pedidos.isEmpty && !cargando {
                    EstadoVacioView(
                        icono: "shippingbox",
                        titulo: "Sin pedidos con estos filtros",
                        mensaje: "Prueba con otro estado o limpia la búsqueda."
                    )
                } else {
                    ForEach(pedidos) { pedido in
                        Button {
                            seleccionado = pedido
                        } label: {
                            AdminFilaPedido(pedido: pedido)
                        }
                        .buttonStyle(.plain)
                    }

                    if pedidos.count < total {
                        Button {
                            Task { await cargarMas() }
                        } label: {
                            HStack(spacing: 7) {
                                if cargando {
                                    ProgressView()
                                        .controlSize(.mini)
                                }
                                Text("Cargar más pedidos")
                                    .font(Tema.texto(.footnote, peso: .semibold))
                            }
                            .foregroundStyle(Tema.terracota)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Tema.borde, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(cargando)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .refreshable {
            await cargar()
        }
    }

    // MARK: - Datos

    private func cargarConDebounce() async {
        if !busqueda.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            do {
                try await Task.sleep(for: .milliseconds(320))
            } catch {
                return
            }
        }
        guard !Task.isCancelled else { return }
        await cargar()
    }

    private func cargar() async {
        if pedidos.isEmpty {
            cargando = true
        }
        error = nil
        pagina = 0
        defer { cargando = false }

        do {
            let resultado = try await APIClient.shared.pedidosAdmin(
                estado: estado,
                buscar: busqueda.trimmingCharacters(in: .whitespacesAndNewlines),
                pagina: 0
            )
            guard !Task.isCancelled else { return }
            pedidos = resultado.contenido
            total = resultado.totalElementos
        } catch {
            if !Task.isCancelled {
                self.error = error.localizedDescription
            }
        }
    }

    private func cargarMas() async {
        cargando = true
        error = nil
        defer { cargando = false }

        do {
            let siguiente = pagina + 1
            let resultado = try await APIClient.shared.pedidosAdmin(
                estado: estado,
                buscar: busqueda.trimmingCharacters(in: .whitespacesAndNewlines),
                pagina: siguiente
            )
            let existentes = Set(pedidos.map(\.id))
            pedidos.append(contentsOf: resultado.contenido.filter { !existentes.contains($0.id) })
            total = resultado.totalElementos
            pagina = siguiente
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func actualizarFila(_ pedido: Pedido) {
        guard let indice = pedidos.firstIndex(where: { $0.id == pedido.id }) else { return }

        if estado != "todos" && pedido.estado.rawValue != estado {
            pedidos.remove(at: indice)
            total = max(total - 1, 0)
            return
        }

        pedidos[indice] = PedidoResumen(
            id: pedido.id,
            numeroPedido: pedido.numeroPedido,
            estado: pedido.estado,
            estadoPago: pedido.estadoPago,
            metodoPago: pedido.metodoPago,
            fechaCreacion: pedido.fechaCreacion,
            cantidadItems: pedido.items.reduce(0) { $0 + $1.cantidad },
            total: pedido.total,
            imagenPrincipal: pedidos[indice].imagenPrincipal,
            clienteNombre: pedido.clienteNombre
        )
    }
}

// MARK: - Detalle

struct AdminPedidoDetalleView: View {

    let pedidoId: Int
    var alActualizar: ((Pedido) -> Void)?

    @Environment(\.dismiss) private var dismiss

    @State private var pedido: Pedido?
    @State private var cargando = true
    @State private var error: String?
    @State private var actualizando = false
    @State private var confirmarCancelacion = false

    private let pasos: [EstadoPedido] = [.pendiente, .confirmado, .enviado, .entregado]

    var body: some View {
        Group {
            if cargando && pedido == nil {
                CargandoView(texto: "Cargando el pedido...")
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle(pedido?.numeroPedido ?? "Pedido")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .task {
            if pedido == nil {
                await cargar()
            }
        }
        .refreshable {
            await cargar()
        }
        .confirmationDialog(
            "¿Cancelar este pedido?",
            isPresented: $confirmarCancelacion,
            titleVisibility: .visible
        ) {
            Button("Cancelar pedido", role: .destructive) {
                Task { await cambiarEstado(.cancelado) }
            }
            Button("Volver", role: .cancel) {}
        } message: {
            Text("Se devolverá el stock de las prendas y, si el pago estaba aprobado, se marcará como reembolsado. Esta acción no se puede deshacer.")
        }
    }

    // MARK: - Contenido

    private func contenido(_ pedido: Pedido) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let error {
                    AvisoError(mensaje: error) {
                        Task { await cargar() }
                    }
                }

                cabecera(pedido)

                if pedido.estado != .cancelado {
                    lineaEstados(pedido)
                }

                cliente(pedido)
                prendas(pedido)
                envio(pedido)
                pago(pedido)

                if let notas = pedido.notas, !notas.isEmpty {
                    bloque(titulo: "Notas del cliente", icono: "text.bubble") {
                        Text(notas)
                            .font(Tema.texto(.footnote))
                            .foregroundStyle(Tema.tinta)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                totales(pedido)
                acciones(pedido)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 30)
        }
    }

    private func cabecera(_ pedido: Pedido) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(pedido.numeroPedido)
                        .font(.system(.title3, design: .monospaced).weight(.bold))
                        .foregroundStyle(Tema.tinta)
                    Text(Formato.fecha(pedido.fechaCreacion))
                        .font(Tema.texto(.caption))
                        .foregroundStyle(Tema.tintaSuave)
                }

                Spacer(minLength: 0)

                EtiquetaEstado(estado: pedido.estado)
            }

            Divider().overlay(Tema.borde)

            HStack(spacing: 0) {
                dato(icono: "shippingbox", titulo: "Artículos", valor: "\(pedido.items.reduce(0) { $0 + $1.cantidad })")
                Divider().frame(height: 30)
                dato(icono: "creditcard", titulo: "Pago", valor: pedido.metodoPago.tituloAdmin)
                Divider().frame(height: 30)
                dato(icono: "banknote", titulo: "Total", valor: Formato.precio(pedido.total))
            }
        }
        .tarjetaBlanca(radio: 22)
    }

    private func dato(icono: String, titulo: String, valor: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: icono)
                    .font(.system(size: 9, weight: .semibold))
                Text(titulo)
                    .font(Tema.texto(.caption2))
            }
            .foregroundStyle(Tema.tintaSuave)

            Text(valor)
                .font(Tema.texto(.caption, peso: .bold))
                .foregroundStyle(Tema.tinta)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
    }

    private func lineaEstados(_ pedido: Pedido) -> some View {
        let indiceActual = pasos.firstIndex(of: pedido.estado) ?? 0

        return VStack(alignment: .leading, spacing: 14) {
            AdminTituloBloque(titulo: "Seguimiento", subtitulo: pedido.estado.descripcionAdmin)

            HStack(spacing: 0) {
                ForEach(Array(pasos.enumerated()), id: \.element) { indice, paso in
                    HStack(spacing: 0) {
                        VStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(indice <= indiceActual ? colorEstadoAdmin(pedido.estado) : Tema.arena)
                                    .frame(width: 24, height: 24)
                                if indice < indiceActual {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundStyle(.white)
                                } else if indice == indiceActual {
                                    Circle()
                                        .fill(.white)
                                        .frame(width: 7, height: 7)
                                }
                            }

                            Text(paso.titulo)
                                .font(Tema.texto(.caption2, peso: indice == indiceActual ? .bold : .regular))
                                .foregroundStyle(indice <= indiceActual ? Tema.tinta : Tema.tintaSuave)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity)

                        if indice < pasos.count - 1 {
                            Rectangle()
                                .fill(indice < indiceActual ? colorEstadoAdmin(pedido.estado) : Tema.borde)
                                .frame(height: 2)
                                .frame(maxWidth: .infinity)
                                .offset(y: -9)
                        }
                    }
                }
            }
        }
        .tarjetaBlanca(radio: 20)
    }

    private func cliente(_ pedido: Pedido) -> some View {
        bloque(titulo: "Cliente", icono: "person.crop.circle") {
            VStack(alignment: .leading, spacing: 3) {
                Text(pedido.clienteNombre ?? pedido.envio.destinatario)
                    .font(Tema.texto(.subheadline, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                if let correo = pedido.clienteEmail {
                    Text(correo)
                        .font(Tema.texto(.caption))
                        .foregroundStyle(Tema.tintaSuave)
                }
                Text(pedido.envio.telefono)
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
            }
        }
    }

    private func prendas(_ pedido: Pedido) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            AdminTituloBloque(titulo: "Prendas", subtitulo: "\(pedido.items.count) \(pedido.items.count == 1 ? "producto" : "productos")")

            ForEach(pedido.items) { item in
                HStack(spacing: 12) {
                    ImagenRemota(url: item.imagen)
                        .frame(width: 52, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.nombreProducto)
                            .font(Tema.texto(.footnote, peso: .semibold))
                            .foregroundStyle(Tema.tinta)
                            .lineLimit(2)
                        Text("SKU \(item.sku) · \(item.cantidad) \(item.cantidad == 1 ? "unidad" : "unidades")")
                            .font(Tema.texto(.caption2))
                            .foregroundStyle(Tema.tintaSuave)
                        Text(Formato.precio(item.precioUnitario) + " c/u")
                            .font(Tema.texto(.caption2))
                            .foregroundStyle(Tema.tintaSuave)
                    }

                    Spacer(minLength: 6)

                    Text(Formato.precio(item.subtotal))
                        .font(Tema.texto(.footnote, peso: .bold))
                        .foregroundStyle(Tema.tinta)
                }
                .padding(11)
                .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .stroke(Tema.borde, lineWidth: 1)
                )
            }
        }
    }

    private func envio(_ pedido: Pedido) -> some View {
        bloque(titulo: "Envío", icono: "mappin.and.ellipse") {
            VStack(alignment: .leading, spacing: 3) {
                Text(pedido.envio.destinatario)
                    .font(Tema.texto(.subheadline, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                Text(pedido.envio.lineaCalle)
                    .font(Tema.texto(.footnote))
                    .foregroundStyle(Tema.tinta)
                Text(pedido.envio.lineaCiudad)
                    .font(Tema.texto(.footnote))
                    .foregroundStyle(Tema.tintaSuave)
                Text(pedido.envio.pais)
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
                Text(pedido.envio.telefono)
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
                    .padding(.top, 3)
            }
        }
    }

    private func pago(_ pedido: Pedido) -> some View {
        bloque(titulo: "Pago", icono: "creditcard") {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(pedido.metodoPago.tituloAdmin)
                        .font(Tema.texto(.subheadline, peso: .semibold))
                        .foregroundStyle(Tema.tinta)
                    Spacer()
                    EtiquetaPago(estado: pedido.estadoPago)
                }

                if let pago = pedido.pago {
                    HStack {
                        Text("Referencia")
                            .font(Tema.texto(.caption))
                            .foregroundStyle(Tema.tintaSuave)
                        Spacer()
                        Text(pago.referencia)
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundStyle(Tema.tinta)
                    }

                    if let mensaje = pago.mensaje, !mensaje.isEmpty {
                        Text(mensaje)
                            .font(Tema.texto(.caption2))
                            .foregroundStyle(Tema.tintaSuave)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private func totales(_ pedido: Pedido) -> some View {
        VStack(spacing: 9) {
            filaTotal(titulo: "Subtotal", valor: Formato.precio(pedido.subtotal))
            filaTotal(titulo: "Envío", valor: pedido.costoEnvio == 0 ? "Gratis" : Formato.precio(pedido.costoEnvio))
            Divider().overlay(Tema.borde)
            HStack {
                Text("Total")
                    .font(Tema.texto(.subheadline, peso: .bold))
                    .foregroundStyle(Tema.tinta)
                Spacer()
                Text(Formato.precio(pedido.total))
                    .font(Tema.tituloFuerte(20))
                    .foregroundStyle(Tema.tinta)
            }
        }
        .tarjetaBlanca(radio: 20)
    }

    private func filaTotal(titulo: String, valor: String) -> some View {
        HStack {
            Text(titulo)
                .font(Tema.texto(.footnote))
                .foregroundStyle(Tema.tintaSuave)
            Spacer()
            Text(valor)
                .font(Tema.texto(.footnote, peso: .semibold))
                .foregroundStyle(Tema.tinta)
        }
    }

    private func acciones(_ pedido: Pedido) -> some View {
        VStack(spacing: 10) {
            if pedido.estado == .cancelado {
                HStack(spacing: 8) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Tema.error)
                    Text("Este pedido está cancelado y ya no puede cambiar de estado.")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .tarjetaBlanca(radio: 16)
            } else {
                Menu {
                    ForEach(estadosDisponibles(pedido: pedido), id: \.self) { estado in
                        Button {
                            Task { await cambiarEstado(estado) }
                        } label: {
                            Label(estado.titulo, systemImage: estado.icono)
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        if actualizando {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "arrow.triangle.2.circlepath")
                        }
                        Text("Actualizar estado")
                            .font(Tema.texto(.headline, peso: .semibold))
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Tema.tinta)
                    )
                }
                .disabled(actualizando)

                if pedido.puedeCancelarse {
                    Button {
                        confirmarCancelacion = true
                    } label: {
                        Text("Cancelar pedido")
                            .font(Tema.texto(.subheadline, peso: .semibold))
                            .foregroundStyle(Tema.error)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(Tema.error.opacity(0.35), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(actualizando)
                }
            }
        }
    }

    private func bloque<Contenido: View>(
        titulo: String,
        icono: String,
        @ViewBuilder contenido: () -> Contenido
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 7) {
                Image(systemName: icono)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Tema.terracota)
                Text(titulo)
                    .font(Tema.texto(.caption2, peso: .bold))
                    .tracking(1.1)
                    .foregroundStyle(Tema.tintaSuave)
            }
            contenido()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarjetaBlanca(radio: 20)
    }

    // MARK: - Datos

    private func estadosDisponibles(pedido: Pedido) -> [EstadoPedido] {
        EstadoPedido.allCases.filter { estado in
            estado != pedido.estado && estado != .cancelado
        }
    }

    private func cargar() async {
        if pedido == nil {
            cargando = true
        }
        error = nil
        defer { cargando = false }

        do {
            pedido = try await APIClient.shared.pedidoAdmin(id: pedidoId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func cambiarEstado(_ estado: EstadoPedido) async {
        guard estado != .cancelado || pedido?.puedeCancelarse == true else { return }

        actualizando = true
        error = nil
        defer { actualizando = false }

        do {
            let actualizado = try await APIClient.shared.actualizarEstadoPedidoAdmin(
                id: pedidoId,
                estado: estado
            )
            pedido = actualizado
            alActualizar?(actualizado)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
