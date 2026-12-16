import Foundation

enum MetodoHTTP: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

struct ErrorServidor: Decodable {
    let estado: Int?
    let mensaje: String?
    let detalles: [String]?
}

enum APIError: LocalizedError {
    case red(Error)
    case urlInvalida
    case respuestaInvalida
    case decodificacion(Error)
    case noAutorizado(String)
    case servidor(codigo: Int, mensaje: String, detalles: [String])

    var errorDescription: String? {
        switch self {
        case .red:
            return "No pudimos conectarnos con la tienda. Verifica que el servidor esté en ejecución."
        case .urlInvalida:
            return "La dirección del servidor no es válida."
        case .respuestaInvalida:
            return "El servidor devolvió una respuesta inválida."
        case .decodificacion:
            return "No pudimos interpretar la respuesta del servidor."
        case .noAutorizado(let mensaje):
            return mensaje
        case .servidor(_, let mensaje, let detalles):
            return ([mensaje] + detalles).joined(separator: "\n")
        }
    }

    var esNoAutorizado: Bool {
        if case .noAutorizado = self { return true }
        return false
    }
}

// Equivale al cliente REST compartido: concentra URLSession, JSON y errores HTTP.
final class APIClient {

    static let shared = APIClient()

    var token: String?

    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder = JSONEncoder()

    init(baseURL: URL = AppConfig.baseURL) {
        self.baseURL = baseURL
        let configuracion = URLSessionConfiguration.default
        configuracion.timeoutIntervalForRequest = 20
        configuracion.timeoutIntervalForResource = 30
        configuracion.waitsForConnectivity = false
        self.session = URLSession(configuration: configuracion)
        self.decoder = JSONDecoder.estiloTienda
        self.encoder.keyEncodingStrategy = .useDefaultKeys
    }

    // MARK: - Solicitudes

    func obtener<T: Decodable>(_ ruta: String, parametros: [URLQueryItem] = []) async throws -> T {
        // T es el tipo esperado por la llamada; Decodable permite crear T desde JSON.
        try await solicitar(ruta: ruta, metodo: .get, parametros: parametros, cuerpo: nil)
    }

    func enviar<Cuerpo: Encodable, T: Decodable>(
        _ ruta: String,
        metodo: MetodoHTTP = .post,
        cuerpo: Cuerpo
    ) async throws -> T {
        // Encodable convierte el DTO de solicitud a JSON; throws propaga errores.
        let datos = try encoder.encode(cuerpo)
        return try await solicitar(ruta: ruta, metodo: metodo, parametros: [], cuerpo: datos)
    }

    func enviarSinCuerpo<T: Decodable>(_ ruta: String, metodo: MetodoHTTP) async throws -> T {
        try await solicitar(ruta: ruta, metodo: metodo, parametros: [], cuerpo: nil)
    }

    func eliminar<T: Decodable>(_ ruta: String) async throws -> T {
        try await solicitar(ruta: ruta, metodo: .delete, parametros: [], cuerpo: nil)
    }

    private func solicitar<T: Decodable>(
        ruta: String,
        metodo: MetodoHTTP,
        parametros: [URLQueryItem],
        cuerpo: Data?
    ) async throws -> T {
        var componentes = URLComponents(
            url: baseURL.appendingPathComponent(ruta),
            resolvingAgainstBaseURL: false
        )
        if !parametros.isEmpty {
            componentes?.queryItems = parametros
        }

        // guard corta la ejecución si falla; después de él, url ya no es Optional.
        guard let url = componentes?.url else {
            throw APIError.urlInvalida
        }

        var solicitud = URLRequest(url: url)
        solicitud.httpMethod = metodo.rawValue
        solicitud.setValue("application/json", forHTTPHeaderField: "Accept")

        // if let abre el Optional solo cuando hay cuerpo para enviar.
        if let cuerpo {
            solicitud.setValue("application/json", forHTTPHeaderField: "Content-Type")
            solicitud.httpBody = cuerpo
        }
        if let token, !token.isEmpty {
            solicitud.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let datos: Data
        let respuesta: URLResponse
        // await suspende esta tarea mientras llega la respuesta, sin bloquear la UI.
        do {
            (datos, respuesta) = try await session.data(for: solicitud)
        } catch {
            throw APIError.red(error)
        }

        guard let http = respuesta as? HTTPURLResponse else {
            throw APIError.respuestaInvalida
        }

        // Primero se comprueba el estado HTTP; solo una respuesta 2xx se decodifica como T.
        if (200...299).contains(http.statusCode) {
            if datos.isEmpty, let vacio = Vacio() as? T {
                return vacio
            }
            do {
                return try decoder.decode(T.self, from: datos)
            } catch {
                throw APIError.decodificacion(error)
            }
        }

        let error = try? decoder.decode(ErrorServidor.self, from: datos)
        let mensaje = error?.mensaje ?? "Ocurrió un error inesperado"

        if http.statusCode == 401 {
            throw APIError.noAutorizado(error?.mensaje ?? "Tu sesión venció. Inicia sesión nuevamente.")
        }

        throw APIError.servidor(
            codigo: http.statusCode,
            mensaje: mensaje,
            detalles: error?.detalles ?? []
        )
    }
}

struct Vacio: Codable {}
