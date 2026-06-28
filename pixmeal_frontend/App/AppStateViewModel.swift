import Foundation
import Combine

@MainActor
final class AppStateViewModel: ObservableObject {
    
    @Published private(set) var currentUser: UserDTO?
    @Published private(set) var hasCompletedOnboarding: Bool
    
    private let storage: LocalStorageService
    
    init(storage: LocalStorageService = .shared) {
        self.storage = storage
        self.currentUser = storage.loadUser()
        self.hasCompletedOnboarding = storage.hasCompletedOnboarding()
    }
    
    func completeOnboarding(with user: UserDTO) {
        currentUser = user
        hasCompletedOnboarding = true
        storage.saveUser(user)
    }
    
    func updateUser(_ user: UserDTO) {
        currentUser = user
        hasCompletedOnboarding = true
        storage.saveUser(user)
    }
    
    func resetApp() {
        currentUser = nil
        hasCompletedOnboarding = false
        storage.clearAll()
    }
}
