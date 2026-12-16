// Controles de formulario reutilizables: las pantallas les pasan valores y acciones.
import SwiftUI
import UIKit

struct CampoTexto: View {
    let titulo: String
    let placeholder: String
    @Binding var texto: String
    var icono: String?
    var esSeguro = false
    var teclado: UIKeyboardType = .default
    var contentType: UITextContentType?
    var autocapitalizacion: TextInputAutocapitalization = .sentences

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(titulo)
                .font(Tema.texto(.caption, peso: .semibold))
                .foregroundStyle(Tema.tintaSuave)

            HStack(spacing: 10) {
                if let icono {
                    Image(systemName: icono)
                        .font(.system(size: 15))
                        .foregroundStyle(Tema.terracota)
                        .frame(width: 18)
                }

                Group {
                    if esSeguro {
                        SecureField(placeholder, text: $texto)
                    } else {
                        TextField(placeholder, text: $texto)
                    }
                }
                .font(Tema.texto(.body))
                .foregroundStyle(Tema.tinta)
                .textInputAutocapitalization(autocapitalizacion)
                .keyboardType(teclado)
                .textContentType(contentType)
                .autocorrectionDisabled()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Tema.blanco, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Tema.borde, lineWidth: 1)
            )
        }
    }
}

struct SelectorCantidad: View {
    @Binding var cantidad: Int
    let maximo: Int
    var compacto = false

    var body: some View {
        HStack(spacing: compacto ? 10 : 16) {
            boton(icono: "minus") {
                if cantidad > 1 { cantidad -= 1 }
            }
            .disabled(cantidad <= 1)

            Text("\(cantidad)")
                .font(Tema.texto(compacto ? .subheadline : .headline, peso: .semibold))
                .foregroundStyle(Tema.tinta)
                .frame(minWidth: 24)
                .contentTransition(.numericText())

            boton(icono: "plus") {
                if cantidad < maximo { cantidad += 1 }
            }
            .disabled(cantidad >= maximo)
        }
        .animation(.snappy(duration: 0.2), value: cantidad)
    }

    private func boton(icono: String, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Image(systemName: icono)
                .font(.system(size: compacto ? 10 : 12, weight: .bold))
                .foregroundStyle(Tema.tinta)
                .frame(width: compacto ? 24 : 30, height: compacto ? 24 : 30)
                .background(Tema.arena, in: Circle())
        }
        .buttonStyle(.plain)
    }
}

struct TarjetaDato: View {
    let icono: String
    let titulo: String
    let detalle: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icono)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Tema.terracota)
                .frame(width: 34, height: 34)
                .background(Tema.terracotaSuave, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(titulo)
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.tintaSuave)
                Text(detalle)
                    .font(Tema.texto(.subheadline))
                    .foregroundStyle(Tema.tinta)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }
}

struct FilaResumen: View {
    let titulo: String
    let valor: String
    var destacada = false
    var color: Color = Tema.tinta

    var body: some View {
        HStack {
            Text(titulo)
                .font(destacada ? Tema.texto(.headline) : Tema.texto(.subheadline))
                .foregroundStyle(destacada ? Tema.tinta : Tema.tintaSuave)
            Spacer()
            Text(valor)
                .font(destacada ? Tema.texto(.headline, peso: .bold) : Tema.texto(.subheadline))
                .foregroundStyle(color)
        }
    }
}
