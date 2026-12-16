// Listado administrativo de productos y entrada a sus acciones de edición.
import SwiftUI

struct AdminProductosView: View {

    private let estadoInicial: String

    @State private var productos: [ProductoAdmin] = []
    @State private var categorias: [Categoria] = []
    @State private var busqueda = ""
    @State private var estado: String
    @State private var categoriaId: Int?
    @State private var cargando = true
    @State private var error: String?
    @State private var total = 0
    @State private var formulario: FormularioProducto?
    @State private var actualizandoId: Int?

    init(estadoInicial: String = "todos") {
        self.estadoInicial = estadoInicial
        _estado = State(initialValue: estadoInicial)
    }

    private enum FormularioProducto: Identifiable {
        case nuevo
        case editar(ProductoAdmin)

        var id: String {
            switch self {
            case .nuevo: return "nuevo"
            case .editar(let producto): return "editar-\(producto.id)"
            }
        }

        var producto: ProductoAdmin? {
            if case .editar(let producto) = self { return producto }
            return nil
        }
    }

    private let filtros: [(valor: String, titulo: String)] = [
        ("todos", "Todos"),
        ("activos", "Activos"),
        ("inactivos", "Inactivos"),
        ("bajo_stock", "Stock bajo")
    ]

    private var filtroID: String {
        "\(busqueda)|\(estado)|\(categoriaId ?? 0)"
    }

    private var categoriaSeleccionada: Categoria? {
        categorias.first(where: { $0.id == categoriaId })
    }

    var body: some View {
        Group {
            if cargando && productos.isEmpty && error == nil {
                CargandoView(texto: "Cargando el catálogo...")
                    .frame(maxHeight: .infinity)
            } else {
                contenido
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle("Catálogo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    formulario = .nuevo
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Tema.terracota)
                }
                .accessibilityLabel("Nueva prenda")
            }
        }
        .searchable(
            text: $busqueda,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Buscar por nombre o SKU"
        )
        .task {
            await cargarCategorias()
        }
        .task(id: filtroID) {
            await cargarConDebounce()
        }
        .sheet(item: $formulario) { item in
            AdminProductoFormView(
                producto: item.producto,
                categoriasIniciales: categorias
            ) { _ in
                Task { await cargar() }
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
                    Text("\(total) \(total == 1 ? "prenda" : "prendas")")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)

                    if cargando {
                        ProgressView()
                            .controlSize(.mini)
                            .tint(Tema.terracota)
                    }

                    Spacer()

                    Menu {
                        Button {
                            categoriaId = nil
                        } label: {
                            if categoriaId == nil {
                                Label("Todas las categorías", systemImage: "checkmark")
                            } else {
                                Text("Todas las categorías")
                            }
                        }

                        ForEach(categorias) { categoria in
                            Button {
                                categoriaId = categoria.id
                            } label: {
                                if categoriaId == categoria.id {
                                    Label(categoria.nombre, systemImage: "checkmark")
                                } else {
                                    Text(categoria.nombre)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "line.3.horizontal.decrease")
                                .font(.system(size: 10, weight: .semibold))
                            Text(categoriaSeleccionada?.nombre ?? "Categoría")
                                .font(Tema.texto(.caption, peso: .semibold))
                        }
                        .foregroundStyle(Tema.tinta)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(Tema.blanco, in: Capsule())
                        .overlay(
                            Capsule()
                                .stroke(Tema.borde, lineWidth: 1)
                        )
                    }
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

                if productos.isEmpty && !cargando {
                    EstadoVacioView(
                        icono: "tshirt",
                        titulo: "Sin prendas con estos filtros",
                        mensaje: "Prueba con otra búsqueda o agrega una prenda nueva al catálogo.",
                        accionTitulo: "Nueva prenda"
                    ) {
                        formulario = .nuevo
                    }
                } else {
                    ForEach(productos) { producto in
                        fila(producto)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
    }

    private func fila(_ producto: ProductoAdmin) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Button {
                formulario = .editar(producto)
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    ImagenRemota(url: producto.imagenPrincipal)
                        .frame(width: 68, height: 84)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 5) {
                        HStack(alignment: .top, spacing: 6) {
                            Text(producto.nombre)
                                .font(Tema.texto(.subheadline, peso: .semibold))
                                .foregroundStyle(Tema.tinta)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)

                            Spacer(minLength: 0)

                            AdminEtiquetaActivo(activo: producto.activo)
                        }

                        Text("\(producto.categoriaNombre) · SKU \(producto.sku)")
                            .font(Tema.texto(.caption2))
                            .foregroundStyle(Tema.tintaSuave)
                            .lineLimit(1)

                        HStack(spacing: 6) {
                            Text(Formato.precio(producto.precioEfectivo))
                                .font(Tema.texto(.footnote, peso: .bold))
                                .foregroundStyle(Tema.tinta)

                            if producto.enOferta {
                                Text(Formato.precio(producto.precio))
                                    .font(Tema.texto(.caption2))
                                    .strikethrough()
                                    .foregroundStyle(Tema.tintaSuave)
                            }

                            Spacer()

                            Text(producto.stock == 0 ? "Agotado" : "Stock \(producto.stock)")
                                .font(Tema.texto(.caption2, peso: .bold))
                                .foregroundStyle(producto.stockBajo ? Tema.error : Tema.tintaSuave)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Menu {
                Button {
                    formulario = .editar(producto)
                } label: {
                    Label("Editar prenda", systemImage: "pencil")
                }

                Button {
                    Task { await cambiarEstado(producto) }
                } label: {
                    Label(
                        producto.activo ? "Desactivar del catálogo" : "Activar en el catálogo",
                        systemImage: producto.activo ? "eye.slash" : "eye"
                    )
                }
            } label: {
                Group {
                    if actualizandoId == producto.id {
                        ProgressView()
                            .controlSize(.mini)
                    } else {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Tema.tintaSuave)
                    }
                }
                .frame(width: 30, height: 30)
                .background(Tema.arena, in: Circle())
            }
        }
        .padding(12)
        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(Tema.borde, lineWidth: 1)
        )
        .opacity(actualizandoId == producto.id ? 0.6 : 1)
    }

    // MARK: - Datos

    private func cargarCategorias() async {
        guard categorias.isEmpty else { return }
        if let cargadas = try? await APIClient.shared.categorias() {
            categorias = cargadas
        }
    }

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
        if productos.isEmpty {
            cargando = true
        }
        error = nil
        defer { cargando = false }

        do {
            let pagina = try await APIClient.shared.productosAdmin(
                buscar: busqueda.trimmingCharacters(in: .whitespacesAndNewlines),
                categoriaId: categoriaId,
                estado: estado,
                pagina: 0,
                tamano: 60
            )
            guard !Task.isCancelled else { return }
            productos = pagina.contenido
            total = pagina.totalElementos
        } catch {
            if !Task.isCancelled {
                self.error = error.localizedDescription
            }
        }
    }

    private func cambiarEstado(_ producto: ProductoAdmin) async {
        actualizandoId = producto.id
        error = nil
        defer { actualizandoId = nil }

        do {
            _ = try await APIClient.shared.cambiarEstadoProductoAdmin(
                id: producto.id,
                activo: !producto.activo
            )
            await cargar()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
