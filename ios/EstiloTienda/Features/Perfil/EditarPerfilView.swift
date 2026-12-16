// Edita los datos visibles del usuario y actualiza el perfil compartido.
import SwiftUI

struct EditarPerfilView: View {

    @Environment(AppState.self) private var app

    @State private var nombre = ""
    @State private var apellido = ""
    @State private var telefono = ""
    @State private var cargando = false
    @State private var error: String?
    @State private var guardado = false
    @State private var inicializado = false

    private var emailActual: String {
        app.usuario?.email ?? ""
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Tus datos personales")
                        .font(Tema.titulo(25))
                        .foregroundStyle(Tema.tinta)
                    Text("Los usamos solo para gestionar tu cuenta y tus entregas.")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                }

                VStack(spacing: 14) {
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

                    CampoTexto(
                        titulo: "Teléfono",
                        placeholder: "+51 987 654 321",
                        texto: $telefono,
                        icono: "phone",
                        teclado: .phonePad,
                        contentType: .telephoneNumber
                    )

                    correoLectura
                }

                if let error {
                    AvisoError(mensaje: error)
                }

                BotonPrincipal(
                    titulo: "Guardar cambios",
                    icono: "checkmark",
                    cargando: cargando,
                    habilitado: puedeGuardar
                ) {
                    Task { await guardar() }
                }

                Text("Tu correo electrónico no se puede modificar desde la app. Si necesitas cambiarlo, escríbenos a hola@estilotienda.com.")
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .padding(20)
        }
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle("Editar perfil")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .task {
            if !inicializado {
                cargarDatos()
                inicializado = true
            }
        }
        .alert("Perfil actualizado", isPresented: $guardado) {
            Button("Listo") {}
        } message: {
            Text("Tus datos se guardaron correctamente.")
        }
    }

    private var correoLectura: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Correo electrónico")
                .font(Tema.texto(.caption, peso: .semibold))
                .foregroundStyle(Tema.tintaSuave)

            HStack(spacing: 10) {
                Image(systemName: "envelope")
                    .font(.system(size: 15))
                    .foregroundStyle(Tema.tintaSuave)
                    .frame(width: 18)

                Text(emailActual)
                    .font(Tema.texto(.body))
                    .foregroundStyle(Tema.tintaSuave)
                    .lineLimit(1)
                    .truncationMode(.middle)

                Spacer()

                Image(systemName: "lock")
                    .font(Tema.texto(.caption2))
                    .foregroundStyle(Tema.tintaSuave.opacity(0.7))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Tema.arena.opacity(0.7), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Tema.borde, lineWidth: 1)
            )
        }
    }

    private var puedeGuardar: Bool {
        !nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !apellido.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func cargarDatos() {
        guard let usuario = app.usuario else { return }
        nombre = usuario.nombre
        apellido = usuario.apellido
        telefono = usuario.telefono ?? ""
    }

    private func guardar() async {
        error = nil

        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        let apellidoLimpio = apellido.trimmingCharacters(in: .whitespacesAndNewlines)
        let telefonoLimpio = telefono.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !nombreLimpio.isEmpty, !apellidoLimpio.isEmpty else {
            error = "Completa tu nombre y apellido."
            return
        }

        cargando = true
        defer { cargando = false }

        do {
            let actualizado = try await APIClient.shared.actualizarPerfil(
                nombre: nombreLimpio,
                apellido: apellidoLimpio,
                telefono: telefonoLimpio.isEmpty ? nil : telefonoLimpio
            )
            app.actualizarUsuario(actualizado)
            nombre = actualizado.nombre
            apellido = actualizado.apellido
            telefono = actualizado.telefono ?? ""
            guardado = true
        } catch {
            self.error = error.localizedDescription
        }
    }
}
