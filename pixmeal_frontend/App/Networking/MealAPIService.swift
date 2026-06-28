import Foundation

protocol MealAPIServiceProtocol {
    func getMeals() async throws -> [MealEntryUI]
    func createMeal(_ meal: MealEntryUI) async throws -> MealEntryUI
    func updateMeal(_ meal: MealEntryUI) async throws -> MealEntryUI
    func deleteMeal(id: UUID) async throws
}

final class MockMealAPIService: MealAPIServiceProtocol {
    
    private let storage: LocalStorageService
    
    init(storage: LocalStorageService = .shared) {
        self.storage = storage
    }
    
    func getMeals() async throws -> [MealEntryUI] {
        try await simulateDelay()
        return storage.loadMeals() ?? []
    }
    
    func createMeal(_ meal: MealEntryUI) async throws -> MealEntryUI {
        try await simulateDelay()
        
        var meals = storage.loadMeals() ?? []
        meals.insert(meal, at: 0)
        storage.saveMeals(meals)
        
        return meal
    }
    
    func updateMeal(_ meal: MealEntryUI) async throws -> MealEntryUI {
        try await simulateDelay()
        
        var meals = storage.loadMeals() ?? []
        
        guard let index = meals.firstIndex(where: { $0.id == meal.id }) else {
            throw APIError.notFound
        }
        
        meals[index] = meal
        storage.saveMeals(meals)
        
        return meal
    }
    
    func deleteMeal(id: UUID) async throws {
        try await simulateDelay()
        
        var meals = storage.loadMeals() ?? []
        meals.removeAll { $0.id == id }
        storage.saveMeals(meals)
    }
    
    private func simulateDelay() async throws {
        try await Task.sleep(nanoseconds: 250_000_000)
    }
}
