import Foundation

protocol UserAPIServiceProtocol {
    func getCurrentUser() async throws -> UserDTO?
    func saveUser(_ user: UserDTO) async throws
    func updateUser(_ user: UserDTO) async throws
    func deleteCurrentUser() async throws
}

final class MockUserAPIService: UserAPIServiceProtocol {
    
    private let storage: LocalStorageService
    
    init(storage: LocalStorageService = .shared) {
        self.storage = storage
    }
    
    func getCurrentUser() async throws -> UserDTO? {
        try await simulateDelay()
        return storage.loadUser()
    }
    
    func saveUser(_ user: UserDTO) async throws {
        try await simulateDelay()
        storage.saveUser(user)
    }
    
    func updateUser(_ user: UserDTO) async throws {
        try await simulateDelay()
        storage.saveUser(user)
    }
    
    func deleteCurrentUser() async throws {
        try await simulateDelay()
        storage.clearUser()
    }
    
    private func simulateDelay() async throws {
        try await Task.sleep(nanoseconds: 250_000_000)
    }
}
