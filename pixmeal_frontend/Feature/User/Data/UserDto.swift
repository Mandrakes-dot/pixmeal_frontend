import Foundation

struct UserDTO: Codable, Equatable {
    let firstName: String
    let lastName: String
    let email: String
    let dateOfBirth: Date
    let weight: Double
    let height: Double
    let goalType: GoalType
    let gender: Gender
    let activityLevel: ActivityLevel
    let healthIssues: [HealthIssue]
}

struct DailyMacroGoal: Codable, Equatable {
    let totalCalories: Double
    let protein: Double
    let fat: Double
    let carbs: Double
}

enum Gender: String, Codable, CaseIterable, Identifiable {
    case male = "Male"
    case female = "Female"
    case other = "Other"
    
    var id: String { rawValue }
}

enum GoalType: String, Codable, CaseIterable, Identifiable {
    case loseWeight = "Lose weight"
    case maintainWeight = "Maintain weight"
    case gainMuscle = "Gain muscle"
    case improveNutrition = "Improve nutrition"
    
    var id: String { rawValue }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary = "Little or no exercise"
    case light = "Light: 1 to 3 times a week"
    case moderate = "Moderate: 4 to 5 times a week"
    case active = "Active: daily exercise"
    
    var id: String { rawValue }
}

enum HealthIssue: String, Codable, CaseIterable, Identifiable {
    case diabetes = "Diabetes"
    case pregnancy = "Pregnancy"
    case highBloodPressure = "High blood pressure"
    case underweightRecovery = "Underweight / recovery"
    case chronicKidneyDisease = "Chronic Kidney Disease"
    
    var id: String { rawValue }
}

struct Achievement: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    let earnedAt: Date?
    
    var isUnlocked: Bool {
        earnedAt != nil
    }
    
    init(
        id: String = UUID().uuidString,
        title: String,
        description: String,
        iconName: String,
        earnedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.iconName = iconName
        self.earnedAt = earnedAt
    }
}

struct MealEntryUI: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let calories: Double
    let protein: Double
    let fat: Double
    let carbs: Double
    let imageName: String?
    let ingredients: [String]
    let loggedAt: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        calories: Double,
        protein: Double,
        fat: Double,
        carbs: Double,
        imageName: String? = nil,
        ingredients: [String] = [],
        loggedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.calories = calories
        self.protein = protein
        self.fat = fat
        self.carbs = carbs
        self.imageName = imageName
        self.ingredients = ingredients
        self.loggedAt = loggedAt
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case calories
        case protein
        case fat
        case carbs
        case imageName
        case ingredients
        case loggedAt
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        calories = try container.decode(Double.self, forKey: .calories)
        protein = try container.decode(Double.self, forKey: .protein)
        fat = try container.decode(Double.self, forKey: .fat)
        carbs = try container.decode(Double.self, forKey: .carbs)
        imageName = try container.decodeIfPresent(String.self, forKey: .imageName)
        ingredients = try container.decodeIfPresent([String].self, forKey: .ingredients) ?? []
        loggedAt = try container.decodeIfPresent(Date.self, forKey: .loggedAt) ?? Date()
    }
}
