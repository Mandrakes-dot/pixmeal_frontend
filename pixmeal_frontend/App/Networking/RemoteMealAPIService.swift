import Foundation

final class RemoteMealAPIService: MealAPIServiceProtocol {
    
    private let client: APIClient
    private let tokenProvider: () -> String?
    
    init(
        client: APIClient = .shared,
        tokenProvider: @escaping () -> String? = { nil }
    ) {
        self.client = client
        self.tokenProvider = tokenProvider
    }
    
    func getMeals() async throws -> [MealEntryUI] {
        try await client.get(
            path: "/meals",
            token: tokenProvider()
        )
    }
    
    func createMeal(_ meal: MealEntryUI) async throws -> MealEntryUI {
        try await client.post(
            path: "/meals",
            body: meal,
            token: tokenProvider()
        )
    }
    
    func updateMeal(_ meal: MealEntryUI) async throws -> MealEntryUI {
        try await client.put(
            path: "/meals/\(meal.id.uuidString)",
            body: meal,
            token: tokenProvider()
        )
    }
    
    func deleteMeal(id: UUID) async throws {
        try await client.delete(
            path: "/meals/\(id.uuidString)",
            token: tokenProvider()
        )
    }
}
