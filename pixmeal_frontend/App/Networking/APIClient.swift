import Foundation

final class APIClient {
    
    static let shared = APIClient()
    
    private init() {}
    
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
    
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
    
    func get<Response: Decodable>(
        path: String,
        token: String? = nil
    ) async throws -> Response {
        guard let url = URL(string: APIConfiguration.apiBaseURL + path) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        addCommonHeaders(to: &request, token: token)
        
        return try await perform(request)
    }
    
    func post<Body: Encodable, Response: Decodable>(
        path: String,
        body: Body,
        token: String? = nil
    ) async throws -> Response {
        guard let url = URL(string: APIConfiguration.apiBaseURL + path) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        addCommonHeaders(to: &request, token: token)
        request.httpBody = try encoder.encode(body)
        
        return try await perform(request)
    }
    
    func put<Body: Encodable, Response: Decodable>(
        path: String,
        body: Body,
        token: String? = nil
    ) async throws -> Response {
        guard let url = URL(string: APIConfiguration.apiBaseURL + path) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        addCommonHeaders(to: &request, token: token)
        request.httpBody = try encoder.encode(body)
        
        return try await perform(request)
    }
    
    func delete(
        path: String,
        token: String? = nil
    ) async throws {
        guard let url = URL(string: APIConfiguration.apiBaseURL + path) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        addCommonHeaders(to: &request, token: token)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError
        }
    }
    
    private func perform<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 404 {
                throw APIError.notFound
            }
            
            throw APIError.serverError
        }
        
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }
    
    private func addCommonHeaders(
        to request: inout URLRequest,
        token: String?
    ) {
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }
}
