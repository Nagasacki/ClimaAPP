import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int, message: String?)
    case decodingError
    case noInternet
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "La URL utilizada no es válida."
        case .invalidResponse:
            return "La respuesta del servidor no es válida."
        case let .serverError(statusCode, message):
            return message ?? "El servidor respondió con el código \(statusCode)."
        case .decodingError:
            return "No se pudo interpretar la respuesta del servidor."
        case .noInternet:
            return "No se pudo conectar. Revisa tu conexión a internet."
        case .unknown:
            return "Ocurrió un error inesperado."
        }
    }
}
