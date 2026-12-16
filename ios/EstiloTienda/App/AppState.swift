import Foundation
import Observation

enum TabPrincipal: Hashable {
    case inicio
    case buscar
    case favoritos
    case admin
    case carrito
    case perfil
}

// @MainActor obliga a modificar este estado en el hilo de la interfaz.
// @Observable cumple un papel parecido a un modelo con notificación de cambios:
// SwiftUI vuelve a evaluar las vistas que leen una propiedad modificada.
@MainActor
@Observable
final class AppState {

    var usuario: Usuario?
    var mostrarAuth = false
    var carritoCantidad = 0
    var favoritos: Set<Int> = []
    var tab: TabPrincipal = .inicio
    var mostrarCheckout = false
    var compraCompletada = false
    var cargandoSesion = true
    var modoAuth: ModoAuth = .ingresar

    // private(set): otras clases pueden leer el token, pero solo AppState lo cambia.
    // didSet sincroniza el cliente HTTP cada vez que cambia, incluso al cerrar sesión.
    private(set) var token: String? {
        didSet {
            APIClient.shared.token = token
        }
    }

    private let claveToken = "jwt"
    private let claveUsuario = "usuario.estilotienda"

    var autenticado: Bool {
        token != nil && usuario != nil
    }

    var esAdmin: Bool {
        usuario?.rol == "ADMIN"
    }

    init() {
        // El JWT va en Keychain; el perfil visible se cachea aparte en UserDefaults.
        // El perfil cacheado no reemplaza la validación posterior contra la API.
        token = Llavero.leer(claveToken)
        APIClient.shared.token = token

        if let datos = UserDefaults.standard.data(forKey: claveUsuario),
           let guardado = try? JSONDecoder().decode(Usuario.self, from: datos) {
            usuario = guardado
        }
    }

    // MARK: - Sesión

    func restaurarSesion() async {
        // defer se ejecuta al salir de la función, también ante un return temprano.
        defer { cargandoSesion = false }

        guard token != nil else { return }

        do {
            let perfil: Usuario = try await APIClient.shared.perfil()
            usuario = perfil
            persistirUsuario()
            await refrescarIndicadores()
        // Un 401 invalida la sesión; una falla de red conserva el perfil cacheado.
        } catch let error as APIError where error.esNoAutorizado {
            cerrarSesion()
        } catch {
            // Sin conexión: mantenemos la sesión cacheada.
        }
    }

    func iniciarSesion(email: String, contrasena: String) async throws {
        let respuesta = try await APIClient.shared.iniciarSesion(email: email, contrasena: contrasena)
        aplicar(respuesta)
    }

    func registrarse(nombre: String, apellido: String, email: String, contrasena: String) async throws {
        let respuesta = try await APIClient.shared.registrarse(
            nombre: nombre,
            apellido: apellido,
            email: email,
            contrasena: contrasena
        )
        aplicar(respuesta)
    }

    func cerrarSesion() {
        token = nil
        usuario = nil
        carritoCantidad = 0
        favoritos = []
        mostrarCheckout = false
        compraCompletada = false
        tab = .inicio
        Llavero.eliminar(claveToken)
        UserDefaults.standard.removeObject(forKey: claveUsuario)
    }

    func actualizarUsuario(_ nuevo: Usuario) {
        usuario = nuevo
        persistirUsuario()
    }

    func abrirAuth(modo: ModoAuth = .ingresar) {
        modoAuth = modo
        mostrarAuth = true
    }

    @discardableResult
    func requiereSesion() -> Bool {
        // La vista puede llamar este método sin usar el Bool; por eso @discardableResult.
        if !autenticado {
            abrirAuth()
            return false
        }
        return true
    }

    private func aplicar(_ respuesta: AuthRespuesta) {
        token = respuesta.token
        Llavero.guardar(respuesta.token, clave: claveToken)
        usuario = respuesta.usuario
        persistirUsuario()
        mostrarAuth = false

        Task {
            // Task inicia trabajo asíncrono desde esta función sincrónica.
            await refrescarIndicadores()
        }
    }

    private func persistirUsuario() {
        // guard let extrae el valor de Usuario?; try? convierte un error en nil.
        guard let usuario, let datos = try? JSONEncoder().encode(usuario) else { return }
        UserDefaults.standard.set(datos, forKey: claveUsuario)
    }

    // MARK: - Indicadores

    func refrescarIndicadores() async {
        guard autenticado else {
            carritoCantidad = 0
            favoritos = []
            return
        }

        if let carrito: Carrito = try? await APIClient.shared.carrito() {
            carritoCantidad = carrito.cantidadItems
        }
        if let respuesta: FavoritosRespuesta = try? await APIClient.shared.favoritos() {
            favoritos = Set(respuesta.ids)
        }
    }

    func actualizarCarrito(_ carrito: Carrito) {
        carritoCantidad = carrito.cantidadItems
    }

    func actualizarFavoritos(_ respuesta: FavoritosRespuesta) {
        favoritos = Set(respuesta.ids)
    }

    func alternarFavorito(_ productoId: Int) async {
        guard requiereSesion() else { return }

        do {
            let respuesta = try await APIClient.shared.alternarFavorito(productoId: productoId)
            actualizarFavoritos(respuesta)
        } catch {
            // Se puede reintentar tocando nuevamente el corazón.
        }
    }
}

enum ModoAuth: Hashable {
    case ingresar
    case registrar
}
