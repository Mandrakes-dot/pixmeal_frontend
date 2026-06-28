import SwiftUI

struct EditProfileView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @EnvironmentObject private var appStateVM: AppStateViewModel
    
    @State private var selectedGender: Gender? = nil
    @State private var selectedAge: Int? = nil
    @State private var selectedWeight: Int? = nil
    @State private var selectedHeight: Int? = nil
    @State private var selectedGoal: GoalType? = nil
    @State private var selectedActivityLevel: ActivityLevel? = nil
    @State private var selectedHealthIssues: Set<HealthIssue> = []
    
    @State private var showGenderPicker = false
    @State private var showAgePicker = false
    @State private var showWeightPicker = false
    @State private var showHeightPicker = false
    @State private var showGoalPicker = false
    @State private var showActivityPicker = false
    
    @State private var showMissingDataAlert = false
    @State private var didLoadUser = false
    
    private var canSave: Bool {
        selectedGender != nil &&
        selectedAge != nil &&
        selectedWeight != nil &&
        selectedHeight != nil &&
        selectedGoal != nil &&
        selectedActivityLevel != nil
    }
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    
                    Dashboardcard(cardHeight: 390, cardTitle: "Body data") {
                        VStack(spacing: 14) {
                            EditProfileSelectField(
                                title: "Gender",
                                value: selectedGender?.rawValue ?? "Select gender"
                            ) {
                                showGenderPicker = true
                            }
                            
                            EditProfileSelectField(
                                title: "Age",
                                value: selectedAge != nil ? "\(selectedAge!) years" : "Select age"
                            ) {
                                showAgePicker = true
                            }
                            
                            EditProfileSelectField(
                                title: "Weight",
                                value: selectedWeight != nil ? "\(selectedWeight!) kg" : "Select weight"
                            ) {
                                showWeightPicker = true
                            }
                            
                            EditProfileSelectField(
                                title: "Height",
                                value: selectedHeight != nil ? "\(selectedHeight!) cm" : "Select height"
                            ) {
                                showHeightPicker = true
                            }
                        }
                        .padding(.top, 8)
                    }
                    
                    Dashboardcard(cardHeight: 220, cardTitle: "Goal") {
                        VStack(spacing: 14) {
                            EditProfileSelectField(
                                title: "Goal",
                                value: selectedGoal?.rawValue ?? "Select goal"
                            ) {
                                showGoalPicker = true
                            }
                            
                            EditProfileSelectField(
                                title: "Activity level",
                                value: selectedActivityLevel?.rawValue ?? "Select activity"
                            ) {
                                showActivityPicker = true
                            }
                        }
                        .padding(.top, 8)
                    }
                    
                    Dashboardcard(cardHeight: 385, cardTitle: "Health issues") {
                        VStack(spacing: 10) {
                            ForEach(HealthIssue.allCases) { issue in
                                EditHealthIssueRow(
                                    title: issue.rawValue,
                                    isSelected: selectedHealthIssues.contains(issue)
                                ) {
                                    toggleHealthIssue(issue)
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                    
                    saveButton
                    
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            loadCurrentUserIfNeeded()
        }
        .confirmationDialog("Select gender", isPresented: $showGenderPicker, titleVisibility: .visible) {
            ForEach(Gender.allCases) { gender in
                Button(gender.rawValue) {
                    selectedGender = gender
                }
            }
        }
        .confirmationDialog("Select age", isPresented: $showAgePicker, titleVisibility: .visible) {
            ForEach(13...100, id: \.self) { age in
                Button("\(age) years") {
                    selectedAge = age
                }
            }
        }
        .confirmationDialog("Select weight", isPresented: $showWeightPicker, titleVisibility: .visible) {
            ForEach(30...200, id: \.self) { weight in
                Button("\(weight) kg") {
                    selectedWeight = weight
                }
            }
        }
        .confirmationDialog("Select height", isPresented: $showHeightPicker, titleVisibility: .visible) {
            ForEach(100...230, id: \.self) { height in
                Button("\(height) cm") {
                    selectedHeight = height
                }
            }
        }
        .confirmationDialog("Select goal", isPresented: $showGoalPicker, titleVisibility: .visible) {
            ForEach(GoalType.allCases) { goal in
                Button(goal.rawValue) {
                    selectedGoal = goal
                }
            }
        }
        .confirmationDialog("Select activity level", isPresented: $showActivityPicker, titleVisibility: .visible) {
            ForEach(ActivityLevel.allCases) { level in
                Button(level.rawValue) {
                    selectedActivityLevel = level
                }
            }
        }
        .alert("Missing data", isPresented: $showMissingDataAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please complete all profile fields before saving.")
        }
    }
    
    private var header: some View {
        HStack {
            BackCircleButton()
            
            Text("Edit profile")
                .font(.pixMeal(.bold, size: 32))
                .foregroundColor(.pixTextDark)
            
            Spacer()
        }
        .padding(.top, 38)
    }
    
    private var saveButton: some View {
        Button {
            saveProfile()
        } label: {
            Text("Save changes")
                .font(.pixMeal(.bold, size: 17))
                .foregroundColor(.pixTextDark)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(canSave ? Color.pixButtonGreen : Color.gray.opacity(0.25))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(color: .black.opacity(canSave ? 0.12 : 0), radius: 4, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
    
    private func loadCurrentUserIfNeeded() {
        guard !didLoadUser else { return }
        guard let user = appStateVM.currentUser else { return }
        
        selectedGender = user.gender
        selectedAge = calculateAge(from: user.dateOfBirth)
        selectedWeight = Int(user.weight)
        selectedHeight = Int(user.height)
        selectedGoal = user.goalType
        selectedActivityLevel = user.activityLevel
        selectedHealthIssues = Set(user.healthIssues)
        
        didLoadUser = true
    }
    
    private func saveProfile() {
        guard
            let currentUser = appStateVM.currentUser,
            let selectedGender,
            let selectedAge,
            let selectedWeight,
            let selectedHeight,
            let selectedGoal,
            let selectedActivityLevel
        else {
            showMissingDataAlert = true
            return
        }
        
        let dateOfBirth = Calendar.current.date(
            byAdding: .year,
            value: -selectedAge,
            to: Date()
        ) ?? currentUser.dateOfBirth
        
        let updatedUser = UserDTO(
            firstName: currentUser.firstName,
            lastName: currentUser.lastName,
            email: currentUser.email,
            dateOfBirth: dateOfBirth,
            weight: Double(selectedWeight),
            height: Double(selectedHeight),
            goalType: selectedGoal,
            gender: selectedGender,
            activityLevel: selectedActivityLevel,
            healthIssues: Array(selectedHealthIssues)
        )
        
        appStateVM.updateUser(updatedUser)
        dismiss()
    }
    
    private func toggleHealthIssue(_ issue: HealthIssue) {
        if selectedHealthIssues.contains(issue) {
            selectedHealthIssues.remove(issue)
        } else {
            selectedHealthIssues.insert(issue)
        }
    }
    
    private func calculateAge(from dateOfBirth: Date) -> Int {
        Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year ?? 25
    }
}

struct EditProfileSelectField: View {
    
    let title: String
    let value: String
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.pixMeal(.medium, size: 12))
                    .foregroundColor(.pixTextLight)
                
                HStack {
                    Text(value)
                        .font(.pixMeal(.semiBold, size: 15))
                        .foregroundColor(.pixTextDark)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.pixTextLight)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 70)
            .background(Color.white.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }
}

struct EditHealthIssueRow: View {
    
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(isSelected ? .pixButtonGreen : .pixTextLight)
                
                Text(title)
                    .font(.pixMeal(.medium, size: 14))
                    .foregroundColor(.pixTextDark)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(Color.white.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
