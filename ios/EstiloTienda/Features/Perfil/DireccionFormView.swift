// Formulario de dirección que entrega el resultado mediante un closure.
import SwiftUI

struct DireccionFormView: View {

    var direccion: Direccion?
    var alGuardar: ((Direccion) -> Void)?

    @Environment(\.dismiss) private var dismiss

    @State private var alias: String
    @State private var destinatario: String
    @State private var telefono: String
    @State private var calle: String
    @State private var numero: String
    @State private var pisoDepartamento: String
    @State private var ciudad: String
    @State private var provincia: String
    @State private var codigoPostal: String
    @State private var pais: String
    @State private var predeterminada: Bool
    @State private var guardando = false
    @State private var error: String?

    init(direccion: Direccion? = nil, alGuardar: ((Direccion) -> Void)? = nil) {
        self.direccion = direccion
        self.alGuardar = alGuardar
        _alias = State(initialValue: direccion?.alias ?? "Casa")
        _destinatario = State(initialValue: direccion?.destinatario ?? "")
        _telefono = State(initialValue: direccion?.telefono ?? "")
        _calle = State(initialValue: direccion?.calle ?? "")
        _numero = State(initialValue: direccion?.numero ?? "")
        _pisoDepartamento = State(initialValue: direccion?.pisoDepartamento ?? "")
        _ciudad = State(initialValue: direccion?.ciudad ?? "")
        _provincia = State(initialValue: direccion?.provincia ?? "")
        _codigoPostal = State(initialValue: direccion?.codigoPostal ?? "")
        _pais = State(initialValue: direccion?.pais ?? "Perú")
        _predeterminada = State(initialValue: direccion?.predeterminada ?? false)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(spacing: 14) {
                        CampoTexto(
                            titulo: "Alias",
                            placeholder: "Casa, Trabajo...",
                            texto: $alias,
                            icono: "tag",
                            autocapitalizacion: .words
                        )

                        CampoTexto(
                            titulo: "Destinatario",
                            placeholder: "Nombre y apellido",
                            texto: $destinatario,
                            icono: "person",
                            contentType: .name,
                            autocapitalizacion: .words
                        )

                        CampoTexto(
                            titulo: "Teléfono",
                            placeholder: "+51 987 654 321",
                            texto: $telefono,
                            icono: "phone",
                            teclado: .phonePad,
                            contentType: .telephoneNumber
                        )

                        CampoTexto(
                            titulo: "Calle",
                            placeholder: "Av. Larco",
                            texto: $calle,
                            icono: "mappin",
                            contentType: .streetAddressLine1,
                            autocapitalizacion: .words
                        )

                        HStack(spacing: 12) {
                            CampoTexto(
                                titulo: "Número",
                                placeholder: "1234",
                                texto: $numero,
                                icono: "number",
                                autocapitalizacion: .never
                            )

                            CampoTexto(
                                titulo: "Piso / Depto",
                                placeholder: "4° B",
                                texto: $pisoDepartamento,
                                icono: "building.2",
                                autocapitalizacion: .never
                            )
                        }

                        CampoTexto(
                            titulo: "Ciudad",
                            placeholder: "Lima",
                            texto: $ciudad,
                            icono: "building",
                            contentType: .addressCity,
                            autocapitalizacion: .words
                        )

                        CampoTexto(
                            titulo: "Provincia",
                            placeholder: "Lima",
                            texto: $provincia,
                            icono: "map",
                            contentType: .addressState,
                            autocapitalizacion: .words
                        )

                        HStack(spacing: 12) {
                            CampoTexto(
                                titulo: "Código postal",
                                placeholder: "15074",
                                texto: $codigoPostal,
                                icono: "envelope",
                                contentType: .postalCode,
                                autocapitalizacion: .characters
                            )

                            CampoTexto(
                                titulo: "País",
                                placeholder: "Perú",
                                texto: $pais,
                                icono: "globe",
                                contentType: .countryName,
                                autocapitalizacion: .words
                            )
                        }
                    }

                    Toggle(isOn: $predeterminada) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Dirección predeterminada")
                                .font(Tema.texto(.subheadline, peso: .semibold))
                                .foregroundStyle(Tema.tinta)
                            Text("La seleccionamos primero al comprar.")
                                .font(Tema.texto(.caption))
                                .foregroundStyle(Tema.tintaSuave)
                        }
                    }
                    .tint(Tema.terracota)
                    .padding(15)
                    .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Tema.borde, lineWidth: 1)
                    )

                    if let error {
                        AvisoError(mensaje: error)
                    }

                    BotonPrincipal(
                        titulo: direccion == nil ? "Guardar dirección" : "Actualizar dirección",
                        icono: "mappin.and.ellipse",
                        cargando: guardando
                    ) {
                        Task { await guardar() }
                    }
                }
                .padding(20)
            }
            .background(Tema.crema.ignoresSafeArea())
            .navigationTitle(direccion == nil ? "Nueva dirección" : "Editar dirección")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(Tema.tintaSuave)
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func guardar() async {
        error = nil

        let camposObligatorios = [alias, destinatario, telefono, calle, numero, ciudad, provincia, codigoPostal, pais]
        guard camposObligatorios.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
            error = "Completa todos los campos obligatorios."
            return
        }

        guardando = true
        defer { guardando = false }

        let entrada = DireccionInput(
            alias: alias.trimmingCharacters(in: .whitespacesAndNewlines),
            destinatario: destinatario.trimmingCharacters(in: .whitespacesAndNewlines),
            telefono: telefono.trimmingCharacters(in: .whitespacesAndNewlines),
            calle: calle.trimmingCharacters(in: .whitespacesAndNewlines),
            numero: numero.trimmingCharacters(in: .whitespacesAndNewlines),
            pisoDepartamento: pisoDepartamento.trimmingCharacters(in: .whitespacesAndNewlines),
            ciudad: ciudad.trimmingCharacters(in: .whitespacesAndNewlines),
            provincia: provincia.trimmingCharacters(in: .whitespacesAndNewlines),
            codigoPostal: codigoPostal.trimmingCharacters(in: .whitespacesAndNewlines),
            pais: pais.trimmingCharacters(in: .whitespacesAndNewlines),
            predeterminada: predeterminada
        )

        do {
            let resultado: Direccion
            if let direccion {
                resultado = try await APIClient.shared.actualizarDireccion(id: direccion.id, direccion: entrada)
            } else {
                resultado = try await APIClient.shared.crearDireccion(entrada)
            }
            alGuardar?(resultado)
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
