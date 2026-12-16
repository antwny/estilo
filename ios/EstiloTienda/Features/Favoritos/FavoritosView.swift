// Consulta y presenta los productos guardados como favoritos.
import SwiftUI

struct FavoritosView: View {

    @Environment(AppState.self) private var app

    @State private var productos: [Producto] = []
    @State private var cargando = false
    @State private var error: String?
    @State private var productoSeleccionado: Producto?

    private var visibles: [Producto] {
        productos.filter { app.favoritos.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if !app.autenticado {
                    invitado
                } else if cargando && productos.isEmpty {
                    CargandoView(texto: "Buscando tus favoritos...")
                } else if let error, productos.isEmpty {
                    AvisoError(mensaje: error) {
                        Task { await cargar() }
                    }
                    .padding(20)
                } else if visibles.isEmpty {
                    EstadoVacioView(
                        icono: "heart",
                        titulo: "Todavía no tienes favoritos",
                        mensaje: "Toca el corazón en cualquier prenda para guardarla aquí y encontrarla fácil.",
                        accionTitulo: "Descubrir prendas"
                    ) {
                        app.tab = .inicio
                    }
                } else {
                    contenido
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Tema.crema.ignoresSafeArea())
            .navigationTitle("Favoritos")
            .task(id: app.usuario?.id) {
                if app.autenticado {
                    await cargar()
                }
            }
            .refreshable {
                await cargar()
            }
            .navigationDestination(item: $productoSeleccionado) { producto in
                ProductoDetalleView(productoId: producto.id)
            }
        }
    }

    private var invitado: some View {
        EstadoVacioView(
            icono: "heart",
            titulo: "Guarda lo que te gusta",
            mensaje: "Inicia sesión para armar tu lista de deseos y retomar la compra cuando quieras.",
            accionTitulo: "Ingresar o crear cuenta"
        ) {
            app.abrirAuth()
        }
    }

    private var contenido: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("\(visibles.count) \(visibles.count == 1 ? "prenda guardada" : "prendas guardadas")")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                    Spacer()
                    Button {
                        Task { await cargar() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(Tema.texto(.footnote, peso: .semibold))
                            .foregroundStyle(Tema.terracota)
                    }
                }

                GrillaProductos(productos: visibles) { producto in
                    productoSeleccionado = producto
                }
            }
            .padding(20)
        }
    }

    private func cargar() async {
        guard app.autenticado, !cargando else { return }

        cargando = true
        error = nil
        defer { cargando = false }

        do {
            let respuesta = try await APIClient.shared.favoritos()
            productos = respuesta.productos
            app.actualizarFavoritos(respuesta)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
