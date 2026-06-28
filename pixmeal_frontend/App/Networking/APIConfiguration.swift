import Foundation

enum APIConfiguration {
    
    // Local backend URL
    static let baseURL = "http://localhost:3001"
    
    // Later, when deployed:
    // static let baseURL = "https://your-api-domain.com"
    
    static let apiPrefix = "/api"
    
    static var apiBaseURL: String {
        baseURL + apiPrefix
    }
}
