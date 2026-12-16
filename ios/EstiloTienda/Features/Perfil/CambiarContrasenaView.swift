// Formulario de cambio de contraseña para la sesión autenticada.
import SwiftUI

struct CambiarContrasenaView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var actual = ""
    @State private var nueva = ""
    @State private var confirmacion = ""
    @State private var cargando = false
    @State private var error: String?
    @State private var exito = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Actualiza tu clave")
                        .font(Tema.titulo(25))
                        .foregroundStyle(Tema.tinta)
                    Text("Elige una contraseña de al menos 8 caracteres que no uses en otros sitios.")
                        .font(Tema.texto(.footnote))
                        .foregroundStyle(Tema.tintaSuave)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: 14) {
                    CampoTexto(
                        titulo: "Contraseña actual",
                        placeholder: "Tu contraseña actual",
                        texto: $actual,
                        icono: "lock",
                        esSeguro: true,
                        contentType: .password,
                        autocapitalizacion: .never
                    )

                    CampoTexto(
                        titulo: "Nueva contraseña",
                        placeholder: "Mínimo 8 caracteres",
                        texto: $nueva,
                        icono: "lock.rotation",
                        esSeguro: true,
                        contentType: .newPassword,
                        autocapitalizacion: .never
                    )

                    CampoTexto(
                        titulo: "Repetir nueva contraseña",
                        placeholder: "Escribila de nuevo",
                        texto: $confirmacion,
                        icono: "checkmark.shield",
                        esSeguro: true,
                        contentType: .newPassword,
                        autocapitalizacion: .never
                    )
                }

                seguridad

                if let error {
                    AvisoError(mensaje: error)
                }

                BotonPrincipal(
                    titulo: "Cambiar contraseña",
                    icono: "lock.rotation",
                    cargando: cargando,
                    habilitado: puedeEnviar
                ) {
                    Task { await cambiar() }
                }
            }
            .padding(20)
        }
        .background(Tema.crema.ignoresSafeArea())
        .navigationTitle("Cambiar contraseña")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .alert("Contraseña actualizada", isPresented: $exito) {
            Button("Listo") {
                dismiss()
            }
        } message: {
            Text("La próxima vez que inicies sesión, usa tu nueva contraseña.")
        }
    }

    private var seguridad: some View {
        VStack(alignment: .leading, spacing: 9) {
            requisito("Mínimo 8 caracteres", cumplido: nueva.count >= 8)
            requisito("Distinta a tu contraseña actual", cumplido: !nueva.isEmpty && nueva != actual)
            requisito("Coincide con la confirmación", cumplido: !nueva.isEmpty && nueva == confirmacion)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Tema.borde, lineWidth: 1)
        )
    }

    private func requisito(_ texto: String, cumplido: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: cumplido ? "checkmark.circle.fill" : "circle")
                .font(Tema.texto(.caption))
                .foregroundStyle(cumplido ? Tema.exito : Tema.tintaSuave.opacity(0.55))
            Text(texto)
                .font(Tema.texto(.caption))
                .foregroundStyle(cumplido ? Tema.tinta : Tema.tintaSuave)
        }
    }

    private var puedeEnviar: Bool {
        !actual.isEmpty
            && nueva.count >= 8
            && nueva != actual
            && nueva == confirmacion
    }

    private func cambiar() async {
        error = nil

        guard puedeEnviar else {
            error = "Revisa los requisitos de la nueva contraseña."
            return
        }

        cargando = true
        defer { cargando = false }

        do {
            _ = try await APIClient.shared.cambiarContrasena(actual: actual, nueva: nueva)
            actual = ""
            nueva = ""
            confirmacion = ""
            exito = true
        } catch {
            self.error = error.localizedDescription
        }
    }
}
