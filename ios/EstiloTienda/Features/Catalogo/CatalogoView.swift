// Explora productos de una categoría y navega hacia el detalle.
import SwiftUI

struct CatalogoView: View {

    let titulo: String
    var categoriaId: Int?

    @State private var productos: [Producto] = []
    @State private var pagina = 0
    @State private var ultima = false
    @State private var cargando = false
    @State private var cargandoMas = false
    @State private var error: String?
    @State private var orden = "relevancia"
    @State private var productoSeleccionado: Producto?
    @State private var yaCargo = false

    private struct OpcionOrden: Identifiable {
        let valor: String
        let titulo: String
        var id: String { valor }
    }

    private let opcionesOrden: [OpcionOrden] = [
        .init(valor: "relevancia", titulo: "Destacados"),
        .init(valor: "nuevos", titulo: "Más nuevos"),
        .init(valor: "precio_asc", titulo: "Menor precio"),
        .init(valor: "precio_desc", titulo: "Mayor precio"),
        .init(valor: "mejor_valorados", titulo: "Mejor valorados")
    ]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                barraFiltros

                if let error {
                    AvisoError(mensaje: error) {
                        Task { await reiniciar() }
                    }
                }

                if cargando && productos.isEmpty {
                    CargandoView(texto: "Buscando prendas...")
                } else if productos.isEmpty {
                    EstadoVacioView(
                        icono: "hanger",
                        titulo: "No encontramos prendas",
                        mensaje: "Prueba con otra categoría o vuelve más tarde."
                    )
                } else {
                    GrillaProductos(productos: productos) { producto in
                        productoSeleccionado = producto
                    }

                    if !ultima {
                        Button {
                            Task { await cargarMas() }
                        } label: {
                            HStack(spacing: 8) {
                                if cargandoMas {
                                    ProgressView()
                                        .tint(Tema.tinta)
                                }
                                Text(cargandoMas ? "Cargando..." : "Cargar más prendas")
                                    .font(Tema.texto(.footnote, peso: .semibold))
                            }
                            .foregroundStyle(Tema.tinta)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Tema.arena, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(cargandoMas)
                        .padding(.top, 6)
                    } else {
                        Text("Estás viendo todas las prendas de esta selección")
                            .font(Tema.texto(.caption))
                            .foregroundStyle(Tema.tintaSuave)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle(titulo)
        .navigationBarTitleDisplayMode(.large)
        .refreshable { await reiniciar() }
        .task {
            if !yaCargo {
                yaCargo = true
                await reiniciar()
            }
        }
        .onChange(of: orden) { _, _ in
            Task { await reiniciar() }
        }
        .navigationDestination(item: $productoSeleccionado) { producto in
            ProductoDetalleView(productoId: producto.id)
        }
    }

    private var barraFiltros: some View {
        HStack {
            Text(cargando ? "Cargando..." : "\(productos.count) prendas")
                .font(Tema.texto(.footnote))
                .foregroundStyle(Tema.tintaSuave)

            Spacer()

            Menu {
                ForEach(opcionesOrden) { opcion in
                    Button {
                        orden = opcion.valor
                    } label: {
                        if orden == opcion.valor {
                            Label(opcion.titulo, systemImage: "checkmark")
                        } else {
                            Text(opcion.titulo)
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.arrow.down")
                    Text(opcionesOrden.first(where: { $0.valor == orden })?.titulo ?? "Ordenar")
                    Image(systemName: "chevron.down")
                        .font(Tema.texto(.caption2))
                }
                .font(Tema.texto(.footnote, peso: .semibold))
                .foregroundStyle(Tema.tinta)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Tema.arena, in: Capsule())
            }
        }
    }

    private func reiniciar() async {
        cargando = true
        error = nil
        pagina = 0
        ultima = false

        do {
            let respuesta = try await APIClient.shared.productos(
                categoriaId: categoriaId,
                orden: orden,
                pagina: 0,
                tamano: 12
            )
            productos = respuesta.contenido
            pagina = respuesta.pagina
            ultima = respuesta.ultima
        } catch {
            self.error = error.localizedDescription
        }

        cargando = false
    }

    private func cargarMas() async {
        guard !ultima, !cargandoMas, !cargando else { return }
        cargandoMas = true

        do {
            let respuesta = try await APIClient.shared.productos(
                categoriaId: categoriaId,
                orden: orden,
                pagina: pagina + 1,
                tamano: 12
            )
            productos.append(contentsOf: respuesta.contenido)
            pagina = respuesta.pagina
            ultima = respuesta.ultima
        } catch {
            self.error = error.localizedDescription
        }

        cargandoMas = false
    }
}
