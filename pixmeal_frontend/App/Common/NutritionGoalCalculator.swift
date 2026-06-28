import Foundation

enum NutritionGoalCalculator {
    
    static func calculateDailyGoal(for user: UserDTO) -> DailyMacroGoal {
        let age = calculateAge(from: user.dateOfBirth)
        let bmr = calculateBMR(
            gender: user.gender,
            weight: user.weight,
            height: user.height,
            age: age
        )
        
        let maintenanceCalories = bmr * activityMultiplier(for: user.activityLevel)
        let adjustedCalories = applyGoalAdjustment(
            maintenanceCalories: maintenanceCalories,
            goalType: user.goalType
        )
        
        let protein = calculateProtein(
            weight: user.weight,
            goalType: user.goalType
        )
        
        let fatCalories = adjustedCalories * 0.25
        let fat = fatCalories / 9
        
        let proteinCalories = protein * 4
        let remainingCalories = max(adjustedCalories - proteinCalories - fatCalories, 0)
        let carbs = remainingCalories / 4
        
        return DailyMacroGoal(
            totalCalories: adjustedCalories.rounded(),
            protein: protein.rounded(),
            fat: fat.rounded(),
            carbs: carbs.rounded()
        )
    }
    
    private static func calculateAge(from dateOfBirth: Date) -> Int {
        Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year ?? 25
    }
    
    private static func calculateBMR(
        gender: Gender,
        weight: Double,
        height: Double,
        age: Int
    ) -> Double {
        let base = 10 * weight + 6.25 * height - 5 * Double(age)
        
        switch gender {
        case .male:
            return base + 5
        case .female:
            return base - 161
        case .other:
            return base - 78
        }
    }
    
    private static func activityMultiplier(for activityLevel: ActivityLevel) -> Double {
        switch activityLevel {
        case .sedentary:
            return 1.2
        case .light:
            return 1.375
        case .moderate:
            return 1.55
        case .active:
            return 1.725
        }
    }
    
    private static func applyGoalAdjustment(
        maintenanceCalories: Double,
        goalType: GoalType
    ) -> Double {
        switch goalType {
        case .loseWeight:
            return max(maintenanceCalories - 450, 1200)
        case .maintainWeight:
            return maintenanceCalories
        case .gainMuscle:
            return maintenanceCalories + 300
        case .improveNutrition:
            return maintenanceCalories
        }
    }
    
    private static func calculateProtein(
        weight: Double,
        goalType: GoalType
    ) -> Double {
        switch goalType {
        case .loseWeight:
            return weight * 2.0
        case .gainMuscle:
            return weight * 2.0
        case .maintainWeight:
            return weight * 1.6
        case .improveNutrition:
            return weight * 1.5
        }
    }
}
