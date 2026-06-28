import Foundation

enum AppRoute: Hashable {
    case onboardingGoal
    case onboardingUserData
    case onboardingActivity
    case onboardingHealth
    case onboardingReady
    case dashboard
    case meals
    case addMealChoice
    case addMeal
    case aiMeal
    case editMeal(UUID)
    case mealDetail(UUID)
    case profile
    case editProfile
    case notifications
}
