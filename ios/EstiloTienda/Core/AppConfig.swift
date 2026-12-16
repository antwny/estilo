// Configuración y formatos compartidos: URL de la API, fechas y moneda.
import Foundation

enum AppConfig {

    /// Valores de referencia para los textos de envío de la app.
    /// El carrito y los pedidos siempre usan los importes que devuelve la API.
    static let costoEnvio: Decimal = 12
    static let envioGratisDesde: Decimal = 199

    /// URL base de la API. Se puede cambiar aquí, en el Info.plist (API_BASE_URL)
    /// o con la variable de entorno API_BASE_URL del esquema de Xcode.
    static var baseURL: URL {
        if let valor = ProcessInfo.processInfo.environment["API_BASE_URL"],
           let url = URL(string: valor) {
            return url
        }
        if let valor = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
           let url = URL(string: valor) {
            return url
        }
        return URL(string: "http://localhost:8080/api")!
    }
}

enum FechasAPI {

    private static let isoConFraccion: ISO8601DateFormatter = {
        let formateador = ISO8601DateFormatter()
        formateador.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formateador
    }()

    private static let iso: ISO8601DateFormatter = {
        let formateador = ISO8601DateFormatter()
        formateador.formatOptions = [.withInternetDateTime]
        return formateador
    }()

    /// El backend envía LocalDateTime (UTC, sin zona horaria).
    private static let localConMicrosegundos: DateFormatter = {
        let formateador = DateFormatter()
        formateador.locale = Locale(identifier: "en_US_POSIX")
        formateador.timeZone = TimeZone(identifier: "UTC")
        formateador.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSS"
        return formateador
    }()

    private static let localConMilisegundos: DateFormatter = {
        let formateador = DateFormatter()
        formateador.locale = Locale(identifier: "en_US_POSIX")
        formateador.timeZone = TimeZone(identifier: "UTC")
        formateador.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS"
        return formateador
    }()

    private static let local: DateFormatter = {
        let formateador = DateFormatter()
        formateador.locale = Locale(identifier: "en_US_POSIX")
        formateador.timeZone = TimeZone(identifier: "UTC")
        formateador.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formateador
    }()

    static func parsear(_ texto: String) -> Date? {
        isoConFraccion.date(from: texto)
            ?? iso.date(from: texto)
            ?? localConMicrosegundos.date(from: texto)
            ?? localConMilisegundos.date(from: texto)
            ?? local.date(from: texto)
    }
}

extension JSONDecoder {

    static var estiloTienda: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let contenedor = try decoder.singleValueContainer()
            let texto = try contenedor.decode(String.self)
            guard let fecha = FechasAPI.parsear(texto) else {
                throw DecodingError.dataCorruptedError(
                    in: contenedor,
                    debugDescription: "Fecha inválida: \(texto)"
                )
            }
            return fecha
        }
        return decoder
    }
}

enum Formato {

    static let locale = Locale(identifier: "es_PE")

    private static let moneda: NumberFormatter = {
        let formateador = NumberFormatter()
        formateador.numberStyle = .currency
        formateador.locale = locale
        formateador.currencyCode = "PEN"
        formateador.currencySymbol = "S/"
        formateador.maximumFractionDigits = 0
        formateador.minimumFractionDigits = 0
        return formateador
    }()

    private static let fechaCorta: DateFormatter = {
        let formateador = DateFormatter()
        formateador.locale = locale
        formateador.dateFormat = "d MMM yyyy"
        return formateador
    }()

    private static let fechaHoraCorta: DateFormatter = {
        let formateador = DateFormatter()
        formateador.locale = locale
        formateador.dateFormat = "d MMM yyyy · HH:mm"
        return formateador
    }()

    static func precio(_ valor: Decimal) -> String {
        moneda.string(from: NSDecimalNumber(decimal: valor)) ?? "S/ \(valor)"
    }

    static func fecha(_ fecha: Date) -> String {
        fechaCorta.string(from: fecha)
    }

    static func fechaHora(_ fecha: Date) -> String {
        fechaHoraCorta.string(from: fecha)
    }
}

extension Decimal {
    var comoDouble: Double {
        NSDecimalNumber(decimal: self).doubleValue
    }
}
