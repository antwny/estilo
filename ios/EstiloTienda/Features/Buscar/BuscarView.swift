import SwiftUI

struct BuscarView: View {

    // @State almacena datos locales de la pantalla y la vuelve a dibujar al cambiarlos.
    @State private var texto = ""
    @State private var resultados: [Producto] = []
    @State private var recomendados: [Producto] = []
    @State private var buscando = false
    @State private var cargandoRecomendados = true
    @State private var error: String?
    @State private var productoSeleccionado: Producto?

    private let sugerencias = ["Vestido", "Camisa", "Jean", "Sudadera", "Blazer", "Casaca"]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    if texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        contenidoExplorar
                    } else {
                        contenidoResultados
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
            }
            .background(Tema.crema.ignoresSafeArea())
            .navigationTitle("Buscar")
            .searchable(
                text: $texto,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Vestidos, camisas, sudaderas..."
            )
            .task {
                if recomendados.isEmpty {
                    await cargarRecomendados()
                }
            }
            // Al cambiar texto, SwiftUI cancela la tarea anterior e inicia otra.
            .task(id: texto) {
                await buscarConDebounce()
            }
            .navigationDestination(item: $productoSeleccionado) { producto in
                ProductoDetalleView(productoId: producto.id)
            }
        }
    }

    // MARK: - Sin búsqueda

    private var contenidoExplorar: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Encuentra tu próximo favorito")
                    .font(Tema.titulo(30))
                    .foregroundStyle(Tema.tinta)
                Text("Busca por prenda, categoría o estilo.")
                    .font(Tema.texto(.subheadline))
                    .foregroundStyle(Tema.tintaSuave)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("BÚSQUEDAS FRECUENTES")
                    .font(Tema.texto(.caption2, peso: .semibold))
                    .tracking(1.8)
                    .foregroundStyle(Tema.tintaSuave)

                FlowLayoutSugerencias(textos: sugerencias) { sugerencia in
                    texto = sugerencia
                }
            }

            VStack(alignment: .leading, spacing: 14) {
                Text("Para inspirarte")
                    .font(Tema.titulo(24))
                    .foregroundStyle(Tema.tinta)

                if cargandoRecomendados {
                    CargandoView(texto: "Cargando ideas...")
                } else if let error {
                    AvisoError(mensaje: error) {
                        Task { await cargarRecomendados() }
                    }
                } else {
                    GrillaProductos(productos: recomendados) { producto in
                        productoSeleccionado = producto
                    }
                }
            }
        }
    }

    // MARK: - Con búsqueda

    @ViewBuilder
    private var contenidoResultados: some View {
        if buscando && resultados.isEmpty {
            CargandoView(texto: "Buscando coincidencias...")
        } else if let error {
            AvisoError(mensaje: error) {
                Task { await buscarConDebounce(espera: false) }
            }
        } else if resultados.isEmpty {
            EstadoVacioView(
                icono: "magnifyingglass",
                titulo: "Sin resultados",
                mensaje: "No encontramos prendas para \"\(texto)\". Prueba con otra palabra."
            )
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text("Resultados")
                    .font(Tema.titulo(26))
                    .foregroundStyle(Tema.tinta)
                Text("\(resultados.count) prendas para \"\(texto)\"")
                    .font(Tema.texto(.footnote))
                    .foregroundStyle(Tema.tintaSuave)
            }

            GrillaProductos(productos: resultados) { producto in
                productoSeleccionado = producto
            }
        }
    }

    // MARK: - Datos

    private func cargarRecomendados() async {
        cargandoRecomendados = true
        error = nil
        do {
            recomendados = try await APIClient.shared.destacados(limite: 6)
        } catch {
            self.error = error.localizedDescription
        }
        cargandoRecomendados = false
    }

    // Debounce evita una solicitud HTTP por cada tecla pulsada.
    private func buscarConDebounce(espera: Bool = true) async {
        let consulta = texto.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !consulta.isEmpty else {
            resultados = []
            buscando = false
            error = nil
            return
        }

        if espera {
            do {
                try await Task.sleep(for: .milliseconds(350))
            } catch {
                return
            }
        }

        // Una búsqueda cancelada no debe sobrescribir resultados más recientes.
        guard !Task.isCancelled else { return }

        buscando = true
        error = nil
        defer { buscando = false }

        do {
            let respuesta = try await APIClient.shared.productos(buscar: consulta, pagina: 0, tamano: 24)
            guard !Task.isCancelled else { return }
            resultados = respuesta.contenido
        } catch {
            if !Task.isCancelled {
                self.error = error.localizedDescription
            }
        }
    }
}

/// Layout simple de chips que se acomoda en varias líneas.
struct FlowLayoutSugerencias: View {
    let textos: [String]
    let alTocar: (String) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(textos, id: \.self) { texto in
                Button {
                    alTocar(texto)
                } label: {
                    Text(texto)
                        .font(Tema.texto(.footnote, peso: .medium))
                        .foregroundStyle(Tema.tinta)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(Tema.arena, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}
