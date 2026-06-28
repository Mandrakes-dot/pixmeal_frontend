import Foundation
import Combine

struct WeeklyCalorieStat: Identifiable {
    let date: Date
    let day: String
    let calories: Double
    let progress: Double
    
    var id: Date {
        date
    }
    
    var consumedCalories: Double {
        calories
    }
}

@MainActor
final class DashboardViewModel: ObservableObject {
    
    @Published var selectedDate: Date = Date()
    
    @Published var dailyGoal = DailyMacroGoal(
        totalCalories: 3000,
        protein: 200,
        fat: 100,
        carbs: 300
    )
    
    @Published var meals: [MealEntryUI] = []
    @Published var isLoadingMeals = false
    @Published var mealErrorMessage: String?
    
    private let mealService: MealAPIServiceProtocol
    
    private static let weekdayLetterFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return formatter
    }()
    
    init(mealService: MealAPIServiceProtocol = MockMealAPIService()) {
        self.mealService = mealService
        
        Task {
            await loadMeals()
        }
    }
    
    // MARK: - Meals loading
    
    func loadMeals() async {
        isLoadingMeals = true
        mealErrorMessage = nil
        
        do {
            meals = try await mealService.getMeals()
        } catch {
            mealErrorMessage = error.localizedDescription
        }
        
        isLoadingMeals = false
    }
    
    // MARK: - Daily meals
    
    var mealsForSelectedDate: [MealEntryUI] {
        meals
            .filter {
                Calendar.current.isDate($0.loggedAt, inSameDayAs: selectedDate)
            }
            .sorted {
                $0.loggedAt > $1.loggedAt
            }
    }
    
    var consumedCalories: Double {
        mealsForSelectedDate.reduce(0) { $0 + $1.calories }
    }
    
    var consumedProtein: Double {
        mealsForSelectedDate.reduce(0) { $0 + $1.protein }
    }
    
    var consumedFat: Double {
        mealsForSelectedDate.reduce(0) { $0 + $1.fat }
    }
    
    var consumedCarbs: Double {
        mealsForSelectedDate.reduce(0) { $0 + $1.carbs }
    }
    
    var calorieProgress: Double {
        guard dailyGoal.totalCalories > 0 else {
            return 0
        }
        
        return min(consumedCalories / dailyGoal.totalCalories, 1)
    }
    
    // MARK: - Weekly stats
    
    var weeklyCalorieStats: [WeeklyCalorieStat] {
        let calendar = Calendar.current
        
        return (-6...0).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: selectedDate) else {
                return nil
            }
            
            let startOfDay = calendar.startOfDay(for: date)
            
            let dayMeals = meals.filter {
                calendar.isDate($0.loggedAt, inSameDayAs: date)
            }
            
            let calories = dayMeals.reduce(0) { $0 + $1.calories }
            
            let progress: Double
            
            if dailyGoal.totalCalories > 0 {
                progress = min(calories / dailyGoal.totalCalories, 1)
            } else {
                progress = 0
            }
            
            return WeeklyCalorieStat(
                date: startOfDay,
                day: Self.weekdayLetterFormatter.string(from: date),
                calories: calories,
                progress: progress
            )
        }
    }
    
    // MARK: - Achievements
    
    var achievements: [Achievement] {
        [
            Achievement(
                id: "first_meal",
                title: "First meal",
                description: "Log your first meal.",
                iconName: "fork.knife",
                earnedAt: firstMealDate
            ),
            Achievement(
                id: "meal_builder",
                title: "Meal builder",
                description: "Log 5 meals.",
                iconName: "plus.circle",
                earnedAt: fifthMealDate
            ),
            Achievement(
                id: "protein_hit",
                title: "Protein hit",
                description: "Reach your protein goal for the selected day.",
                iconName: "bolt.heart",
                earnedAt: proteinGoalReachedDate
            ),
            Achievement(
                id: "calorie_balance",
                title: "Balanced day",
                description: "Finish close to your calorie target.",
                iconName: "target",
                earnedAt: calorieBalanceReachedDate
            ),
            Achievement(
                id: "three_day_streak",
                title: "3-day streak",
                description: "Log meals 3 days in a row.",
                iconName: "flame.fill",
                earnedAt: threeDayStreakDate
            )
        ]
    }
    
    var unlockedAchievements: [Achievement] {
        achievements.filter { $0.isUnlocked }
    }
    
    private var firstMealDate: Date? {
        meals.map(\.loggedAt).min()
    }
    
    private var fifthMealDate: Date? {
        let sortedMealDates = meals.map(\.loggedAt).sorted()
        
        guard sortedMealDates.count >= 5 else {
            return nil
        }
        
        return sortedMealDates[4]
    }
    
    private var proteinGoalReachedDate: Date? {
        guard dailyGoal.protein > 0 else {
            return nil
        }
        
        return consumedProtein >= dailyGoal.protein ? selectedDate : nil
    }
    
    private var calorieBalanceReachedDate: Date? {
        guard dailyGoal.totalCalories > 0 else {
            return nil
        }
        
        guard consumedCalories > 0 else {
            return nil
        }
        
        let lowerBound = dailyGoal.totalCalories * 0.85
        let upperBound = dailyGoal.totalCalories * 1.15
        
        return consumedCalories >= lowerBound && consumedCalories <= upperBound ? selectedDate : nil
    }
    
    private var threeDayStreakDate: Date? {
        hasMealStreak(days: 3) ? selectedDate : nil
    }
    
    private func hasMealStreak(days: Int) -> Bool {
        let calendar = Calendar.current
        
        for offset in 0..<days {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: selectedDate) else {
                return false
            }
            
            let hasMealForDate = meals.contains {
                calendar.isDate($0.loggedAt, inSameDayAs: date)
            }
            
            if !hasMealForDate {
                return false
            }
        }
        
        return true
    }
    
    // MARK: - User goal
    
    func applyUser(_ user: UserDTO) {
        dailyGoal = NutritionGoalCalculator.calculateDailyGoal(for: user)
    }
    
    func resetDailyGoal() {
        dailyGoal = DailyMacroGoal(
            totalCalories: 3000,
            protein: 200,
            fat: 100,
            carbs: 300
        )
    }
    
    // MARK: - Date navigation
    
    func goToPreviousDay() {
        if let newDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) {
            selectedDate = newDate
        }
    }
    
    func goToNextDay() {
        if let newDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) {
            selectedDate = newDate
        }
    }
    
    func goToToday() {
        selectedDate = Date()
    }
    
    // MARK: - Meal operations
    
    func meal(with id: UUID) -> MealEntryUI? {
        meals.first { $0.id == id }
    }
    
    func addMeal(
        name: String,
        calories: Double,
        protein: Double,
        fat: Double,
        carbs: Double,
        imageName: String? = nil,
        ingredients: [String] = []
    ) {
        let newMeal = MealEntryUI(
            name: name,
            calories: calories,
            protein: protein,
            fat: fat,
            carbs: carbs,
            imageName: imageName,
            ingredients: ingredients,
            loggedAt: selectedDate
        )
        
        meals.insert(newMeal, at: 0)
        
        Task {
            do {
                let savedMeal = try await mealService.createMeal(newMeal)
                
                if let index = meals.firstIndex(where: { $0.id == savedMeal.id }) {
                    meals[index] = savedMeal
                }
            } catch {
                mealErrorMessage = error.localizedDescription
                meals.removeAll { $0.id == newMeal.id }
            }
        }
    }
    
    func updateMeal(
        id: UUID,
        name: String,
        calories: Double,
        protein: Double,
        fat: Double,
        carbs: Double,
        imageName: String? = nil,
        ingredients: [String] = []
    ) {
        guard let index = meals.firstIndex(where: { $0.id == id }) else {
            return
        }
        
        let oldMeal = meals[index]
        
        let updatedMeal = MealEntryUI(
            id: id,
            name: name,
            calories: calories,
            protein: protein,
            fat: fat,
            carbs: carbs,
            imageName: imageName,
            ingredients: ingredients,
            loggedAt: oldMeal.loggedAt
        )
        
        meals[index] = updatedMeal
        
        Task {
            do {
                let savedMeal = try await mealService.updateMeal(updatedMeal)
                
                if let savedIndex = meals.firstIndex(where: { $0.id == savedMeal.id }) {
                    meals[savedIndex] = savedMeal
                }
            } catch {
                mealErrorMessage = error.localizedDescription
                
                if let rollbackIndex = meals.firstIndex(where: { $0.id == oldMeal.id }) {
                    meals[rollbackIndex] = oldMeal
                }
            }
        }
    }
    
    func deleteMeal(_ meal: MealEntryUI) {
        let oldMeals = meals
        
        meals.removeAll { $0.id == meal.id }
        
        Task {
            do {
                try await mealService.deleteMeal(id: meal.id)
            } catch {
                mealErrorMessage = error.localizedDescription
                meals = oldMeals
            }
        }
    }
    
    func resetMeals() {
        let oldMeals = meals
        meals = []
        
        Task {
            do {
                for meal in oldMeals {
                    try await mealService.deleteMeal(id: meal.id)
                }
            } catch {
                mealErrorMessage = error.localizedDescription
                meals = oldMeals
            }
        }
    }
}
