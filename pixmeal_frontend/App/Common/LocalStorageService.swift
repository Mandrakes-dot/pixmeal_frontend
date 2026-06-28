import Foundation

final class LocalStorageService {
    
    static let shared = LocalStorageService()
    
    private let userKey = "pixmeal_current_user"
    private let onboardingCompletedKey = "pixmeal_onboarding_completed"
    private let mealsKey = "pixmeal_meals"
    
    private init() {}
    
    // MARK: - User
    
    func saveUser(_ user: UserDTO) {
        do {
            let data = try JSONEncoder().encode(user)
            UserDefaults.standard.set(data, forKey: userKey)
            UserDefaults.standard.set(true, forKey: onboardingCompletedKey)
        } catch {
            print("Failed to save user:", error.localizedDescription)
        }
    }
    
    func loadUser() -> UserDTO? {
        guard let data = UserDefaults.standard.data(forKey: userKey) else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(UserDTO.self, from: data)
        } catch {
            print("Failed to load user:", error.localizedDescription)
            return nil
        }
    }
    
    func hasCompletedOnboarding() -> Bool {
        UserDefaults.standard.bool(forKey: onboardingCompletedKey)
    }
    
    func clearUser() {
        UserDefaults.standard.removeObject(forKey: userKey)
        UserDefaults.standard.set(false, forKey: onboardingCompletedKey)
    }
    
    // MARK: - Meals
    
    func saveMeals(_ meals: [MealEntryUI]) {
        do {
            let data = try JSONEncoder().encode(meals)
            UserDefaults.standard.set(data, forKey: mealsKey)
        } catch {
            print("Failed to save meals:", error.localizedDescription)
        }
    }
    
    func loadMeals() -> [MealEntryUI]? {
        guard let data = UserDefaults.standard.data(forKey: mealsKey) else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode([MealEntryUI].self, from: data)
        } catch {
            print("Failed to load meals:", error.localizedDescription)
            return nil
        }
    }
    
    func clearMeals() {
        UserDefaults.standard.removeObject(forKey: mealsKey)
    }
    
    func clearAll() {
        clearUser()
        clearMeals()
    }
}
