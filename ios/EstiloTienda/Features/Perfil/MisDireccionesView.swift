// Gestiona las direcciones de envío del usuario.
import SwiftUI

struct MisDireccionesView: View {

    @State private var direcciones: [Direccion] = []
    @State private var cargando = true
    @State private var error: String?
    @State private var edicion: EdicionDireccion?
    @State private var aEliminar: Direccion?
    @State private var confirmarEliminar = false
    @State private var eliminando = false

    private enum EdicionDireccion: Identifiable {
        case nueva
        case existente(Direccion)

        var id: String {
            switch self {
            case .nueva:
                return "nueva"
            case .existente(let direccion):
                return "editar-\(direccion.id)"
            }
        }

        var direccion: Direccion? {
            if case .existente(let direccion) = self {
                return direccion
            }
            return nil
        }
    }

    var body: some View {
        Group {
            if cargando && direcciones.isEmpty {
                CargandoView(texto: "Cargando tus direcciones...")
                    .frame(maxHeight: .infinity)
            } else if direcciones.isEmpty {
                VStack(spacing: 12) {
                    if let error {
                        AvisoError(mensaje: error) {
                            Task { await cargar() }
                        }
                        .padding(.horizontal, 20)
                    }

                    EstadoVacioView(
                        icono: "mappin.and.ellipse",
                        titulo: "Todavía no tienes direcciones",
                        mensaje: "Agrega tu casa, tu trabajo o donde prefieras recibir tus compras.",
                        accionTitulo: "Agregar dirección"
                    ) {
                        edicion = .nueva
                    }
                    .frame(maxHeight: .infinity)
                }
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        if let error {
                            AvisoError(mensaje: error) {
                                Task { await cargar() }
                            }
                        }

                        ForEach(direcciones) { direccion in
                            tarjeta(direccion)
                        }

                        Button {
                            edicion = .nueva
                        } label: {
                            HStack(spacing: 7) {
                                Image(systemName: "plus")
                                Text("Agregar otra dirección")
                            }
                            .font(Tema.texto(.footnote, peso: .semibold))
                            .foregroundStyle(Tema.tinta)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Tema.arena, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                    }
                    .padding(20)
                }
            }
        }
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle("Mis direcciones")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    edicion = .nueva
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Tema.terracota)
                }
                .accessibilityLabel("Agregar dirección")
            }
        }
        .task { await cargar() }
        .refreshable { await cargar() }
        .sheet(item: $edicion) { edicion in
            DireccionFormView(direccion: edicion.direccion) { _ in
                Task { await cargar() }
            }
        }
        .confirmationDialog(
            "¿Eliminar esta dirección?",
            isPresented: $confirmarEliminar,
            titleVisibility: .visible,
            presenting: aEliminar
        ) { direccion in
            Button("Eliminar dirección", role: .destructive) {
                Task { await eliminar(direccion) }
            }
            Button("Cancelar", role: .cancel) {}
        } message: { direccion in
            Text("Se quitará «\(direccion.alias)» de tu cuenta. Esta acción no se puede deshacer.")
        }
    }

    private func tarjeta(_ direccion: Direccion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(direccion.alias.uppercased())
                    .font(Tema.texto(.caption2, peso: .bold))
                    .tracking(1.4)
                    .foregroundStyle(Tema.tintaSuave)

                if direccion.predeterminada {
                    Text("PRINCIPAL")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(Tema.oliva)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Tema.oliva.opacity(0.12), in: Capsule())
                }

                Spacer()

                if eliminando {
                    ProgressView()
                        .tint(Tema.terracota)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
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
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
            }

            Divider().overlay(Tema.borde)

            HStack(spacing: 10) {
                Button {
                    edicion = .existente(direccion)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "pencil")
                        Text("Editar")
                    }
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Tema.arena, in: Capsule())
                }
                .buttonStyle(.plain)

                Button {
                    aEliminar = direccion
                    confirmarEliminar = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "trash")
                        Text("Eliminar")
                    }
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.error)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Tema.error.opacity(0.07), in: Capsule())
                }
                .buttonStyle(.plain)

                Spacer()
            }
        }
        .tarjetaBlanca()
    }

    private func cargar() async {
        guard !cargando || direcciones.isEmpty else { return }
        cargando = true
        error = nil
        defer { cargando = false }

        do {
            direcciones = try await APIClient.shared.direcciones()
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func eliminar(_ direccion: Direccion) async {
        eliminando = true
        error = nil
        defer { eliminando = false }

        do {
            _ = try await APIClient.shared.eliminarDireccion(id: direccion.id)
            await cargar()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
