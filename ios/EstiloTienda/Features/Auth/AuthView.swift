// Formulario de inicio de sesión y registro; delega la sesión compartida a AppState.
import SwiftUI

struct AuthView: View {

    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    @State private var modo: ModoAuth
    @State private var nombre = ""
    @State private var apellido = ""
    @State private var email = ""
    @State private var contrasena = ""
    @State private var cargando = false
    @State private var error: String?

    init(modoInicial: ModoAuth = .ingresar) {
        _modo = State(initialValue: modoInicial)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    cabecera
                    selectorModo
                    formulario
                    if let error {
                        AvisoError(mensaje: error)
                    }
                    botonEnviar
                    textoLegal
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
                .padding(.bottom, 34)
            }
            .background(Tema.crema.ignoresSafeArea())
            .scrollDismissesKeyboard(.interactively)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Tema.tinta)
                            .frame(width: 32, height: 32)
                            .background(Tema.arena, in: Circle())
                    }
                }
            }
        }
        .presentationDragIndicator(.visible)
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ET")
                .font(Tema.tituloFuerte(20))
                .foregroundStyle(Tema.crema)
                .frame(width: 48, height: 48)
                .background(Tema.tinta, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 7) {
                Text(modo == .ingresar ? "Qué bueno verte" : "Creamos tu cuenta")
                    .font(Tema.titulo(32))
                    .foregroundStyle(Tema.tinta)
                Text(modo == .ingresar
                     ? "Inicia sesión para guardar tus favoritos, armar tu carrito y seguir tus pedidos."
                     : "Únete a Estilo Tienda y disfruta una experiencia de compra simple y cuidada.")
                    .font(Tema.texto(.subheadline))
                    .foregroundStyle(Tema.tintaSuave)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var selectorModo: some View {
        HStack(spacing: 4) {
            botonModo(.ingresar, titulo: "Ingresar")
            botonModo(.registrar, titulo: "Crear cuenta")
        }
        .padding(4)
        .background(Tema.arena, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func botonModo(_ valor: ModoAuth, titulo: String) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.25)) {
                modo = valor
                error = nil
            }
        } label: {
            Text(titulo)
                .font(Tema.texto(.footnote, peso: .semibold))
                .foregroundStyle(modo == valor ? .white : Tema.tintaSuave)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(modo == valor ? Tema.tinta : .clear)
                )
        }
        .buttonStyle(.plain)
    }

    private var formulario: some View {
        VStack(spacing: 16) {
            if modo == .registrar {
                HStack(spacing: 12) {
                    CampoTexto(
                        titulo: "Nombre",
                        placeholder: "Lucía",
                        texto: $nombre,
                        icono: "person",
                        contentType: .givenName,
                        autocapitalizacion: .words
                    )
                    CampoTexto(
                        titulo: "Apellido",
                        placeholder: "Martínez",
                        texto: $apellido,
                        icono: "person",
                        contentType: .familyName,
                        autocapitalizacion: .words
                    )
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            CampoTexto(
                titulo: "Correo electrónico",
                placeholder: "tu@correo.com",
                texto: $email,
                icono: "envelope",
                teclado: .emailAddress,
                contentType: .emailAddress,
                autocapitalizacion: .never
            )

            CampoTexto(
                titulo: "Contraseña",
                placeholder: modo == .registrar ? "Mínimo 8 caracteres" : "Tu contraseña",
                texto: $contrasena,
                icono: "lock",
                esSeguro: true,
                contentType: modo == .registrar ? .newPassword : .password,
                autocapitalizacion: .never
            )
        }
        .animation(.snappy(duration: 0.25), value: modo)
    }

    private var botonEnviar: some View {
        BotonPrincipal(
            titulo: modo == .ingresar ? "Ingresar" : "Crear mi cuenta",
            icono: modo == .ingresar ? "arrow.right" : "sparkles",
            cargando: cargando
        ) {
            Task { await enviar() }
        }
    }

    private var textoLegal: some View {
        Text("Al continuar aceptas los términos de uso y la política de privacidad de Estilo Tienda. Tus datos se usan solo para gestionar tu cuenta y tus pedidos.")
            .font(Tema.texto(.caption2))
            .foregroundStyle(Tema.tintaSuave.opacity(0.8))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }

    private func enviar() async {
        error = nil

        if let mensajeValidacion = validar() {
            error = mensajeValidacion
            return
        }

        cargando = true
        defer { cargando = false }

        do {
            if modo == .ingresar {
                try await app.iniciarSesion(
                    email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                    contrasena: contrasena
                )
            } else {
                try await app.registrarse(
                    nombre: nombre.trimmingCharacters(in: .whitespacesAndNewlines),
                    apellido: apellido.trimmingCharacters(in: .whitespacesAndNewlines),
                    email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                    contrasena: contrasena
                )
            }
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func validar() -> String? {
        let correo = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard correo.contains("@"), correo.contains(".") else {
            return "Ingresa un correo electrónico válido."
        }
        guard contrasena.count >= 8 else {
            return "La contraseña debe tener al menos 8 caracteres."
        }
        if modo == .registrar {
            guard !nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  !apellido.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                return "Completa tu nombre y apellido."
            }
        }
        return nil
    }
}
