import Foundation

final class RemoteUserAPIService: UserAPIServiceProtocol {
    
    private let client: APIClient
    private let tokenProvider: () -> String?
    
    init(
        client: APIClient = .shared,
        tokenProvider: @escaping () -> String? = { nil }
    ) {
        self.client = client
        self.tokenProvider = tokenProvider
    }
    
    func getCurrentUser() async throws -> UserDTO? {
        try await client.get(
            path: "/users/me",
            token: tokenProvider()
        )
    }
    
    func saveUser(_ user: UserDTO) async throws {
        let _: UserDTO = try await client.post(
            path: "/users/me",
            body: user,
            token: tokenProvider()
        )
    }
    
    func updateUser(_ user: UserDTO) async throws {
        let _: UserDTO = try await client.put(
            path: "/users/me",
            body: user,
            token: tokenProvider()
        )
    }
    
    func deleteCurrentUser() async throws {
        try await client.delete(
            path: "/users/me",
            token: tokenProvider()
        )
    }
}
