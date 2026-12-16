// Formulario de producto: el estado local reúne los campos antes de enviarlos a la API.
import SwiftUI

struct AdminProductoFormView: View {

    let producto: ProductoAdmin?
    let alGuardar: (ProductoAdmin) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var categorias: [Categoria]
    @State private var categoriaId: Int?
    @State private var nombre: String
    @State private var sku: String
    @State private var descripcion: String
    @State private var precioTexto: String
    @State private var ofertaTexto: String
    @State private var stockTexto: String
    @State private var destacado: Bool
    @State private var imagenesTexto: String
    @State private var guardando = false
    @State private var error: String?

    init(
        producto: ProductoAdmin?,
        categoriasIniciales: [Categoria],
        alGuardar: @escaping (ProductoAdmin) -> Void
    ) {
        self.producto = producto
        self.alGuardar = alGuardar
        _categorias = State(initialValue: categoriasIniciales)
        _categoriaId = State(initialValue: producto?.categoriaId ?? categoriasIniciales.first?.id)
        _nombre = State(initialValue: producto?.nombre ?? "")
        _sku = State(initialValue: producto?.sku ?? "")
        _descripcion = State(initialValue: producto?.descripcion ?? "")
        _precioTexto = State(initialValue: Self.textoDecimal(producto?.precio))
        _ofertaTexto = State(initialValue: Self.textoDecimal(producto?.precioOferta))
        _stockTexto = State(initialValue: producto.map { String($0.stock) } ?? "0")
        _destacado = State(initialValue: producto?.destacado ?? false)
        _imagenesTexto = State(initialValue: producto?.imagenes.joined(separator: "\n") ?? "")
    }

    private var categoriaSeleccionada: Categoria? {
        categorias.first(where: { $0.id == categoriaId })
    }

    private var imagenesValidas: [String] {
        imagenesTexto
            .split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    encabezado
                    seccionInformacion
                    seccionPrecios
                    seccionImagenes

                    if let error {
                        AvisoError(mensaje: error)
                    }

                    BotonPrincipal(
                        titulo: producto == nil ? "Crear prenda" : "Guardar cambios",
                        icono: "checkmark",
                        cargando: guardando
                    ) {
                        Task { await guardar() }
                    }
                }
                .padding(20)
                .padding(.bottom, 20)
            }
            .background(Tema.crema.ignoresSafeArea())
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(producto == nil ? "Nueva prenda" : "Editar prenda")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(Tema.tintaSuave)
                }
            }
            .task {
                await cargarCategoriasSiHaceFalta()
            }
        }
    }

    // MARK: - Secciones

    private var encabezado: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(producto == nil ? "Agrega una prenda al catálogo" : "Actualiza la ficha de la prenda")
                .font(Tema.titulo(26))
                .foregroundStyle(Tema.tinta)
            Text("Los cambios se reflejan en la tienda apenas guardas.")
                .font(Tema.texto(.footnote))
                .foregroundStyle(Tema.tintaSuave)
        }
    }

    private var seccionInformacion: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("INFORMACIÓN")
                .font(Tema.texto(.caption2, peso: .bold))
                .tracking(1.4)
                .foregroundStyle(Tema.tintaSuave)

            VStack(alignment: .leading, spacing: 7) {
                Text("Categoría")
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.tintaSuave)

                Menu {
                    ForEach(categorias) { categoria in
                        Button {
                            categoriaId = categoria.id
                        } label: {
                            if categoriaId == categoria.id {
                                Label(categoria.nombre, systemImage: "checkmark")
                            } else {
                                Text(categoria.nombre)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "tag")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Tema.terracota)
                            .frame(width: 18)
                        Text(categoriaSeleccionada?.nombre ?? "Selecciona una categoría")
                            .font(Tema.texto(.subheadline))
                            .foregroundStyle(categoriaSeleccionada == nil ? Tema.tintaSuave.opacity(0.7) : Tema.tinta)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Tema.tintaSuave)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)
                    .background(Tema.arena.opacity(0.55), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Tema.borde, lineWidth: 1)
                    )
                }
            }

            CampoTexto(
                titulo: "Nombre",
                placeholder: "Vestido floral midi",
                texto: $nombre,
                icono: "tshirt",
                autocapitalizacion: .sentences
            )

            CampoTexto(
                titulo: "SKU",
                placeholder: "MUJ-VES-016",
                texto: $sku,
                icono: "barcode",
                autocapitalizacion: .characters
            )

            VStack(alignment: .leading, spacing: 7) {
                Text("Descripción")
                    .font(Tema.texto(.caption, peso: .semibold))
                    .foregroundStyle(Tema.tintaSuave)

                ZStack(alignment: .topLeading) {
                    if descripcion.isEmpty {
                        Text("Describe el material, el corte y los detalles de la prenda...")
                            .font(Tema.texto(.subheadline))
                            .foregroundStyle(Tema.tintaSuave.opacity(0.6))
                            .padding(.horizontal, 15)
                            .padding(.vertical, 17)
                    }

                    TextEditor(text: $descripcion)
                        .font(Tema.texto(.subheadline))
                        .frame(minHeight: 112)
                        .padding(9)
                        .scrollContentBackground(.hidden)
                }
                .background(Tema.arena.opacity(0.55), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Tema.borde, lineWidth: 1)
                )
                .onChange(of: descripcion) { _, nuevo in
                    if nuevo.count > 2000 {
                        descripcion = String(nuevo.prefix(2000))
                    }
                }
            }
        }
        .tarjetaBlanca(radio: 20)
    }

    private var seccionPrecios: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("PRECIO E INVENTARIO")
                .font(Tema.texto(.caption2, peso: .bold))
                .tracking(1.4)
                .foregroundStyle(Tema.tintaSuave)

            HStack(alignment: .top, spacing: 12) {
                CampoTexto(
                    titulo: "Precio (S/)",
                    placeholder: "179.00",
                    texto: $precioTexto,
                    icono: "banknote",
                    teclado: .decimalPad,
                    autocapitalizacion: .never
                )

                CampoTexto(
                    titulo: "Oferta (S/)",
                    placeholder: "Opcional",
                    texto: $ofertaTexto,
                    icono: "tag",
                    teclado: .decimalPad,
                    autocapitalizacion: .never
                )
            }

            CampoTexto(
                titulo: "Stock",
                placeholder: "0",
                texto: $stockTexto,
                icono: "shippingbox",
                teclado: .numberPad,
                autocapitalizacion: .never
            )

            Toggle(isOn: $destacado) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Destacar en la tienda")
                        .font(Tema.texto(.subheadline, peso: .semibold))
                        .foregroundStyle(Tema.tinta)
                    Text("Aparece en la sección de destacados del inicio.")
                        .font(Tema.texto(.caption2))
                        .foregroundStyle(Tema.tintaSuave)
                }
            }
            .tint(Tema.terracota)
        }
        .tarjetaBlanca(radio: 20)
    }

    private var seccionImagenes: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("IMÁGENES")
                .font(Tema.texto(.caption2, peso: .bold))
                .tracking(1.4)
                .foregroundStyle(Tema.tintaSuave)

            Text("Una URL por línea. La primera imagen será la principal en el catálogo.")
                .font(Tema.texto(.caption))
                .foregroundStyle(Tema.tintaSuave)
                .fixedSize(horizontal: false, vertical: true)

            TextEditor(text: $imagenesTexto)
                .font(.system(.caption, design: .monospaced))
                .frame(minHeight: 96)
                .padding(9)
                .scrollContentBackground(.hidden)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
                .background(Tema.arena.opacity(0.55), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Tema.borde, lineWidth: 1)
                )

            if !imagenesValidas.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(imagenesValidas.enumerated()), id: \.offset) { indice, url in
                            ImagenRemota(url: url)
                                .frame(width: 86, height: 108)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(alignment: .topLeading) {
                                    if indice == 0 {
                                        Text("Principal")
                                            .font(Tema.texto(.caption2, peso: .bold))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 3)
                                            .background(Tema.tinta.opacity(0.82), in: Capsule())
                                            .padding(6)
                                    }
                                }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .tarjetaBlanca(radio: 20)
    }

    // MARK: - Acciones

    private func cargarCategoriasSiHaceFalta() async {
        guard categorias.isEmpty else { return }
        if let cargadas = try? await APIClient.shared.categorias() {
            categorias = cargadas
            if categoriaId == nil {
                categoriaId = cargadas.first?.id
            }
        }
    }

    private func guardar() async {
        error = nil

        guard let categoriaId else {
            error = "Selecciona una categoría."
            return
        }

        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        let skuLimpio = sku.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let descripcionLimpia = descripcion.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !nombreLimpio.isEmpty else {
            error = "Escribe el nombre de la prenda."
            return
        }
        guard !skuLimpio.isEmpty else {
            error = "Escribe el SKU de la prenda."
            return
        }
        guard !descripcionLimpia.isEmpty else {
            error = "Escribe una descripción."
            return
        }
        guard let precio = Self.decimal(precioTexto), precio > 0 else {
            error = "Ingresa un precio mayor a cero."
            return
        }

        var oferta: Decimal?
        if !ofertaTexto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            guard let valorOferta = Self.decimal(ofertaTexto), valorOferta > 0 else {
                error = "El precio de oferta debe ser mayor a cero."
                return
            }
            guard valorOferta < precio else {
                error = "El precio de oferta debe ser menor al precio normal."
                return
            }
            oferta = valorOferta
        }

        guard let stock = Int(stockTexto.trimmingCharacters(in: .whitespacesAndNewlines)), stock >= 0 else {
            error = "Ingresa un stock válido."
            return
        }
        guard !imagenesValidas.isEmpty else {
            error = "Agrega al menos una URL de imagen."
            return
        }
        guard imagenesValidas.allSatisfy({ $0.hasPrefix("http://") || $0.hasPrefix("https://") }) else {
            error = "Cada imagen debe empezar con http:// o https://."
            return
        }

        guardando = true
        defer { guardando = false }

        let datos = ProductoAdminInput(
            categoriaId: categoriaId,
            nombre: nombreLimpio,
            descripcion: descripcionLimpia,
            sku: skuLimpio,
            precio: precio,
            precioOferta: oferta,
            stock: stock,
            destacado: destacado,
            imagenes: imagenesValidas
        )

        do {
            let resultado: ProductoAdmin
            if let producto {
                resultado = try await APIClient.shared.actualizarProductoAdmin(id: producto.id, datos: datos)
            } else {
                resultado = try await APIClient.shared.crearProductoAdmin(datos)
            }
            alGuardar(resultado)
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }

    // MARK: - Formatos

    private static func textoDecimal(_ valor: Decimal?) -> String {
        guard let valor else { return "" }
        let formateador = NumberFormatter()
        formateador.locale = Locale(identifier: "en_US_POSIX")
        formateador.numberStyle = .decimal
        formateador.usesGroupingSeparator = false
        formateador.minimumFractionDigits = 0
        formateador.maximumFractionDigits = 2
        return formateador.string(from: NSDecimalNumber(decimal: valor)) ?? ""
    }

    private static func decimal(_ texto: String) -> Decimal? {
        let limpio = texto
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        return Decimal(string: limpio, locale: Locale(identifier: "en_US_POSIX"))
    }
}
