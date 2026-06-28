import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingFailed
    case encodingFailed
    case serverError
    case notFound
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The URL is invalid."
        case .invalidResponse:
            return "The server response is invalid."
        case .decodingFailed:
            return "Failed to decode the server response."
        case .encodingFailed:
            return "Failed to encode the request."
        case .serverError:
            return "The server returned an error."
        case .notFound:
            return "The requested resource was not found."
        case .unknown:
            return "An unknown error occurred."
        }
    }
}
