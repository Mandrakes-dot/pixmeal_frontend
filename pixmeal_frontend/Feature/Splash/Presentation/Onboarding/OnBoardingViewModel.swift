import Foundation
import Combine

@MainActor
final class OnboardingViewModel: ObservableObject {
    
    @Published var selectedGoal: GoalType? = nil
    @Published var selectedGender: Gender? = nil
    @Published var selectedAge: Int? = nil
    @Published var selectedWeight: Int? = nil
    @Published var selectedHeight: Int? = nil
    @Published var selectedActivityLevel: ActivityLevel? = nil
    @Published var selectedHealthIssues: Set<HealthIssue> = []
    @Published var otherHealthIssue: String = ""
    
    var canContinueGoal: Bool {
        selectedGoal != nil
    }
    
    var canContinueUserData: Bool {
        selectedGender != nil &&
        selectedAge != nil &&
        selectedWeight != nil &&
        selectedHeight != nil
    }
    
    var canContinueActivity: Bool {
        selectedActivityLevel != nil
    }
    
    func toggleHealthIssue(_ issue: HealthIssue) {
        if selectedHealthIssues.contains(issue) {
            selectedHealthIssues.remove(issue)
        } else {
            selectedHealthIssues.insert(issue)
        }
    }
    
    func buildUserDTO() -> UserDTO {
        let age = selectedAge ?? 25
        let birthDate = Calendar.current.date(byAdding: .year, value: -age, to: Date()) ?? Date()
        
        return UserDTO(
            firstName: "Tom",
            lastName: "Kaczmarek",
            email: "tomtomkazc@hotmail.com",
            dateOfBirth: birthDate,
            weight: Double(selectedWeight ?? 70),
            height: Double(selectedHeight ?? 175),
            goalType: selectedGoal ?? .maintainWeight,
            gender: selectedGender ?? .other,
            activityLevel: selectedActivityLevel ?? .moderate,
            healthIssues: Array(selectedHealthIssues)
        )
    }
}
