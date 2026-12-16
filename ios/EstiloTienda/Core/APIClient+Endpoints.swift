// Traduce operaciones del negocio a rutas HTTP usando los métodos genéricos de APIClient.
import Foundation

extension APIClient {

    // MARK: - Autenticación

    func iniciarSesion(email: String, contrasena: String) async throws -> AuthRespuesta {
        try await enviar("auth/login", cuerpo: LoginRequest(email: email, contrasena: contrasena))
    }

    func registrarse(nombre: String, apellido: String, email: String, contrasena: String) async throws -> AuthRespuesta {
        try await enviar("auth/registro", cuerpo: RegistroRequest(
            nombre: nombre,
            apellido: apellido,
            email: email,
            contrasena: contrasena
        ))
    }

    func perfil() async throws -> Usuario {
        try await obtener("auth/perfil")
    }

    func actualizarPerfil(nombre: String, apellido: String, telefono: String?) async throws -> Usuario {
        try await enviar("auth/perfil", metodo: .put, cuerpo: PerfilRequest(
            nombre: nombre,
            apellido: apellido,
            telefono: telefono
        ))
    }

    func cambiarContrasena(actual: String, nueva: String) async throws -> MensajeRespuesta {
        try await enviar("auth/contrasena", metodo: .put, cuerpo: CambioContrasenaRequest(
            contrasenaActual: actual,
            contrasenaNueva: nueva
        ))
    }

    // MARK: - Catálogo

    func categorias() async throws -> [Categoria] {
        try await obtener("categorias")
    }

    func productos(
        categoriaId: Int? = nil,
        buscar: String? = nil,
        orden: String = "relevancia",
        pagina: Int = 0,
        tamano: Int = 12
    ) async throws -> Pagina<Producto> {
        var parametros = [
            URLQueryItem(name: "orden", value: orden),
            URLQueryItem(name: "pagina", value: String(pagina)),
            URLQueryItem(name: "tamano", value: String(tamano))
        ]
        if let categoriaId {
            parametros.append(URLQueryItem(name: "categoriaId", value: String(categoriaId)))
        }
        if let buscar, !buscar.isEmpty {
            parametros.append(URLQueryItem(name: "buscar", value: buscar))
        }
        return try await obtener("productos", parametros: parametros)
    }

    func destacados(limite: Int = 8) async throws -> [Producto] {
        try await obtener("productos/destacados", parametros: [
            URLQueryItem(name: "limite", value: String(limite))
        ])
    }

    func novedades(limite: Int = 8) async throws -> [Producto] {
        try await obtener("productos/novedades", parametros: [
            URLQueryItem(name: "limite", value: String(limite))
        ])
    }

    func producto(id: Int) async throws -> ProductoDetalle {
        try await obtener("productos/\(id)")
    }

    func resenas(productoId: Int) async throws -> [Resena] {
        try await obtener("productos/\(productoId)/resenas")
    }

    func crearResena(productoId: Int, calificacion: Int, comentario: String?) async throws -> Resena {
        try await enviar("productos/\(productoId)/resenas", cuerpo: CrearResenaRequest(
            calificacion: calificacion,
            comentario: comentario
        ))
    }

    // MARK: - Favoritos

    func favoritos() async throws -> FavoritosRespuesta {
        try await obtener("favoritos")
    }

    func alternarFavorito(productoId: Int) async throws -> FavoritosRespuesta {
        try await enviarSinCuerpo("favoritos/\(productoId)", metodo: .post)
    }

    // MARK: - Carrito

    func carrito() async throws -> Carrito {
        try await obtener("carrito")
    }

    func agregarAlCarrito(productoId: Int, cantidad: Int) async throws -> Carrito {
        try await enviar("carrito/items", cuerpo: AgregarItemRequest(
            productoId: productoId,
            cantidad: cantidad
        ))
    }

    func actualizarCantidad(itemId: Int, cantidad: Int) async throws -> Carrito {
        try await enviar("carrito/items/\(itemId)", metodo: .put, cuerpo: CantidadRequest(cantidad: cantidad))
    }

    func eliminarDelCarrito(itemId: Int) async throws -> Carrito {
        try await eliminar("carrito/items/\(itemId)")
    }

    func vaciarCarrito() async throws -> Carrito {
        try await eliminar("carrito")
    }

    // MARK: - Direcciones

    func direcciones() async throws -> [Direccion] {
        try await obtener("direcciones")
    }

    func crearDireccion(_ direccion: DireccionInput) async throws -> Direccion {
        try await enviar("direcciones", cuerpo: direccion)
    }

    func actualizarDireccion(id: Int, direccion: DireccionInput) async throws -> Direccion {
        try await enviar("direcciones/\(id)", metodo: .put, cuerpo: direccion)
    }

    func eliminarDireccion(id: Int) async throws -> MensajeRespuesta {
        try await eliminar("direcciones/\(id)")
    }

    // MARK: - Pedidos

    func crearPedido(direccionId: Int, metodoPago: MetodoPago, notas: String?) async throws -> Pedido {
        try await enviar("pedidos", cuerpo: CrearPedidoRequest(
            direccionId: direccionId,
            metodoPago: metodoPago.rawValue,
            notas: notas?.isEmpty == true ? nil : notas
        ))
    }

    func pedidos(pagina: Int = 0, tamano: Int = 20) async throws -> Pagina<PedidoResumen> {
        try await obtener("pedidos", parametros: [
            URLQueryItem(name: "pagina", value: String(pagina)),
            URLQueryItem(name: "tamano", value: String(tamano))
        ])
    }

    func pedido(id: Int) async throws -> Pedido {
        try await obtener("pedidos/\(id)")
    }

    func cancelarPedido(id: Int) async throws -> Pedido {
        try await enviarSinCuerpo("pedidos/\(id)/cancelar", metodo: .post)
    }

    // MARK: - Administración

    func resumenAdmin() async throws -> ResumenAdmin {
        try await obtener("admin/resumen")
    }

    func productosAdmin(
        buscar: String? = nil,
        categoriaId: Int? = nil,
        estado: String = "todos",
        pagina: Int = 0,
        tamano: Int = 40
    ) async throws -> Pagina<ProductoAdmin> {
        var parametros = [
            URLQueryItem(name: "estado", value: estado),
            URLQueryItem(name: "pagina", value: String(pagina)),
            URLQueryItem(name: "tamano", value: String(tamano))
        ]
        if let categoriaId {
            parametros.append(URLQueryItem(name: "categoriaId", value: String(categoriaId)))
        }
        if let buscar, !buscar.isEmpty {
            parametros.append(URLQueryItem(name: "buscar", value: buscar))
        }
        return try await obtener("admin/productos", parametros: parametros)
    }

    func productoAdmin(id: Int) async throws -> ProductoAdmin {
        try await obtener("admin/productos/\(id)")
    }

    func crearProductoAdmin(_ datos: ProductoAdminInput) async throws -> ProductoAdmin {
        try await enviar("admin/productos", cuerpo: datos)
    }

    func actualizarProductoAdmin(id: Int, datos: ProductoAdminInput) async throws -> ProductoAdmin {
        try await enviar("admin/productos/\(id)", metodo: .put, cuerpo: datos)
    }

    func cambiarEstadoProductoAdmin(id: Int, activo: Bool) async throws -> ProductoAdmin {
        try await enviar("admin/productos/\(id)/estado", metodo: .patch, cuerpo: ProductoEstadoInput(activo: activo))
    }

    func pedidosAdmin(
        estado: String = "todos",
        buscar: String? = nil,
        pagina: Int = 0,
        tamano: Int = 30
    ) async throws -> Pagina<PedidoResumen> {
        var parametros = [
            URLQueryItem(name: "estado", value: estado),
            URLQueryItem(name: "pagina", value: String(pagina)),
            URLQueryItem(name: "tamano", value: String(tamano))
        ]
        if let buscar, !buscar.isEmpty {
            parametros.append(URLQueryItem(name: "buscar", value: buscar))
        }
        return try await obtener("admin/pedidos", parametros: parametros)
    }

    func pedidoAdmin(id: Int) async throws -> Pedido {
        try await obtener("admin/pedidos/\(id)")
    }

    func actualizarEstadoPedidoAdmin(id: Int, estado: EstadoPedido) async throws -> Pedido {
        try await enviar(
            "admin/pedidos/\(id)/estado",
            metodo: .patch,
            cuerpo: EstadoPedidoInput(estado: estado.rawValue)
        )
    }
}

struct EstadoPedidoInput: Encodable {
    let estado: String
}
