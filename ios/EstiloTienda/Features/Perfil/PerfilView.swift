// Muestra el perfil o la entrada a autenticación según AppState.
import SwiftUI

struct PerfilView: View {

    @Environment(AppState.self) private var app

    @State private var ruta = NavigationPath()
    @State private var confirmarCierre = false

    var body: some View {
        NavigationStack(path: $ruta) {
            Group {
                if let usuario = app.usuario {
                    contenido(usuario)
                } else {
                    invitado
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Tema.crema.ignoresSafeArea())
            .navigationTitle("Mi perfil")
            .navigationBarTitleDisplayMode(.inline)
            .confirmationDialog(
                "¿Quieres cerrar sesión?",
                isPresented: $confirmarCierre,
                titleVisibility: .visible
            ) {
                Button("Cerrar sesión", role: .destructive) {
                    ruta = NavigationPath()
                    app.cerrarSesion()
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Vas a poder volver a ingresar cuando quieras.")
            }
        }
    }

    // MARK: - Con sesión

    private func contenido(_ usuario: Usuario) -> some View {
        ScrollView {
            VStack(spacing: 22) {
                cabecera(usuario)
                indicadores
                seccionCompras
                seccionCuenta
                botonCerrarSesion
                pie
            }
            .padding(20)
            .padding(.bottom, 10)
        }
    }

    private func cabecera(_ usuario: Usuario) -> some View {
        VStack(spacing: 12) {
            Text(usuario.iniciales)
                .font(Tema.tituloFuerte(30))
                .foregroundStyle(Tema.crema)
                .frame(width: 86, height: 86)
                .background(
                    LinearGradient(
                        colors: [Tema.tinta, Color(hex: 0x4A3F34)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: Circle()
                )

            VStack(spacing: 4) {
                Text(usuario.nombreCompleto)
                    .font(Tema.titulo(28))
                    .foregroundStyle(Tema.tinta)
                    .multilineTextAlignment(.center)

                Text(usuario.email)
                    .font(Tema.texto(.footnote))
                    .foregroundStyle(Tema.tintaSuave)
            }

            if usuario.rol == "ADMIN" {
                Text("ADMINISTRADOR")
                    .font(Tema.texto(.caption2, peso: .bold))
                    .tracking(1.4)
                    .foregroundStyle(Tema.terracota)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Tema.terracotaSuave, in: Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var indicadores: some View {
        HStack(spacing: 0) {
            indicador(valor: "\(app.favoritos.count)", titulo: "Favoritos", icono: "heart")
            Divider().frame(height: 34)
            indicador(valor: "\(app.carritoCantidad)", titulo: "En carrito", icono: "bag")
            Divider().frame(height: 34)
            indicador(valor: app.usuario?.telefono?.isEmpty == false ? "Sí" : "—", titulo: "Teléfono", icono: "phone")
        }
        .padding(.vertical, 14)
        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Tema.borde, lineWidth: 1)
        )
    }

    private func indicador(valor: String, titulo: String, icono: String) -> some View {
        VStack(spacing: 3) {
            HStack(spacing: 5) {
                Image(systemName: icono)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Tema.terracota)
                Text(valor)
                    .font(Tema.texto(.subheadline, peso: .bold))
                    .foregroundStyle(Tema.tinta)
            }
            Text(titulo)
                .font(Tema.texto(.caption2))
                .foregroundStyle(Tema.tintaSuave)
        }
        .frame(maxWidth: .infinity)
    }

    private var seccionCompras: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("COMPRAS")
                .font(Tema.texto(.caption2, peso: .bold))
                .tracking(1.8)
                .foregroundStyle(Tema.tintaSuave)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                NavigationLink {
                    PedidosView()
                } label: {
                    FilaPerfil(
                        icono: "shippingbox",
                        titulo: "Mis pedidos",
                        detalle: "Sigue el estado de tus compras"
                    )
                }
                .buttonStyle(.plain)

                Divider().overlay(Tema.borde).padding(.leading, 58)

                NavigationLink {
                    MisDireccionesView()
                } label: {
                    FilaPerfil(
                        icono: "mappin.and.ellipse",
                        titulo: "Mis direcciones",
                        detalle: "Administra tus lugares de entrega"
                    )
                }
                .buttonStyle(.plain)
            }
            .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Tema.borde, lineWidth: 1)
            )
        }
    }

    private var seccionCuenta: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("MI CUENTA")
                .font(Tema.texto(.caption2, peso: .bold))
                .tracking(1.8)
                .foregroundStyle(Tema.tintaSuave)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                NavigationLink {
                    EditarPerfilView()
                } label: {
                    FilaPerfil(
                        icono: "person.text.rectangle",
                        titulo: "Editar perfil",
                        detalle: "Nombre, apellido y teléfono"
                    )
                }
                .buttonStyle(.plain)

                Divider().overlay(Tema.borde).padding(.leading, 58)

                NavigationLink {
                    CambiarContrasenaView()
                } label: {
                    FilaPerfil(
                        icono: "lock.rotation",
                        titulo: "Cambiar contraseña",
                        detalle: "Actualiza tu clave de acceso"
                    )
                }
                .buttonStyle(.plain)
            }
            .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Tema.borde, lineWidth: 1)
            )
        }
    }

    private var botonCerrarSesion: some View {
        Button {
            confirmarCierre = true
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Cerrar sesión")
            }
            .font(Tema.texto(.footnote, peso: .semibold))
            .foregroundStyle(Tema.error)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Tema.error.opacity(0.06), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(Tema.error.opacity(0.18), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var pie: some View {
        VStack(spacing: 4) {
            Text("Estilo Tienda · v1.0")
                .font(Tema.texto(.caption2))
                .foregroundStyle(Tema.tintaSuave)
            Text("Ropa con identidad · Perú")
                .font(Tema.texto(.caption2))
                .foregroundStyle(Tema.tintaSuave.opacity(0.7))
        }
        .padding(.top, 6)
    }

    // MARK: - Invitado

    private var invitado: some View {
        ScrollView {
            VStack(spacing: 24) {
                EstadoVacioView(
                    icono: "person.crop.circle",
                    titulo: "Tu cuenta Estilo Tienda",
                    mensaje: "Inicia sesión para seguir tus pedidos, guardar direcciones y mantener tus favoritos en todos tus dispositivos.",
                    accionTitulo: "Ingresar o crear cuenta"
                ) {
                    app.abrirAuth()
                }

                VStack(spacing: 14) {
                    beneficio(
                        icono: "heart",
                        titulo: "Favoritos sincronizados",
                        detalle: "Guarda prendas y encuéntralas cuando vuelvas."
                    )
                    beneficio(
                        icono: "shippingbox",
                        titulo: "Pedidos en un solo lugar",
                        detalle: "Consulta el estado y cancela si hace falta."
                    )
                    beneficio(
                        icono: "mappin.and.ellipse",
                        titulo: "Checkout más rápido",
                        detalle: "Tus direcciones listas para la próxima compra."
                    )
                }
                .padding(16)
                .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Tema.borde, lineWidth: 1)
                )

                Button {
                    app.abrirAuth(modo: .registrar)
                } label: {
                    Text("¿No tienes cuenta? Créala en un minuto")
                        .font(Tema.texto(.footnote, peso: .semibold))
                        .foregroundStyle(Tema.terracota)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .padding(.top, 8)
        }
    }

    private func beneficio(icono: String, titulo: String, detalle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icono)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Tema.terracota)
                .frame(width: 32, height: 32)
                .background(Tema.terracotaSuave, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(titulo)
                    .font(Tema.texto(.footnote, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                Text(detalle)
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
    }
}

private struct FilaPerfil: View {
    let icono: String
    let titulo: String
    let detalle: String

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: icono)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Tema.terracota)
                .frame(width: 34, height: 34)
                .background(Tema.terracotaSuave, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(titulo)
                    .font(Tema.texto(.subheadline, peso: .semibold))
                    .foregroundStyle(Tema.tinta)
                Text(detalle)
                    .font(Tema.texto(.caption))
                    .foregroundStyle(Tema.tintaSuave)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Tema.tintaSuave.opacity(0.6))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }
}
