import SwiftUI

struct ProfileView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @EnvironmentObject private var appStateVM: AppStateViewModel
    @EnvironmentObject private var onboardingVM: OnboardingViewModel
    @EnvironmentObject private var dashboardVM: DashboardViewModel
    
    var onEditProfileTapped: () -> Void
    var onNotificationsTapped: () -> Void
    
    @State private var showLogoutAlert = false
    @State private var showDeleteAccountAlert = false
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        BackCircleButton()
                        Spacer()
                    }
                    .padding(.top, 38)
                    
                    profileHeader
                    
                    editProfileButton
                    
                    dailyTargetCard
                    
                    bodyDataCard
                    
                    Dashboardcard(cardHeight: 150, cardTitle: "App") {
                        VStack(spacing: 8) {
                            Button {
                                onNotificationsTapped()
                            } label: {
                                SettingsRow(icon: "bell", title: "Notifications")
                            }
                            .buttonStyle(.plain)
                            
                            SettingsRow(icon: "lock", title: "Privacy")
                            SettingsRow(icon: "questionmark.circle", title: "Help")
                        }
                    }
                    
                    Dashboardcard(cardHeight: 120, cardTitle: "Account") {
                        VStack(spacing: 8) {
                            Button {
                                showLogoutAlert = true
                            } label: {
                                SettingsRow(
                                    icon: "rectangle.portrait.and.arrow.right",
                                    title: "Log out"
                                )
                            }
                            .buttonStyle(.plain)
                            
                            Button {
                                showDeleteAccountAlert = true
                            } label: {
                                SettingsRow(
                                    icon: "trash",
                                    title: "Delete account",
                                    isDestructive: true
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
        .alert("Log out?", isPresented: $showLogoutAlert) {
            Button("Cancel", role: .cancel) {}
            
            Button("Log out", role: .destructive) {
                appStateVM.resetApp()
                dismiss()
            }
        } message: {
            Text("You will return to the onboarding flow.")
        }
        .alert("Delete account?", isPresented: $showDeleteAccountAlert) {
            Button("Cancel", role: .cancel) {}
            
            Button("Delete", role: .destructive) {
                appStateVM.resetApp()
                dismiss()
            }
        } message: {
            Text("For now this clears the local user data from the app. Later, we will connect this to your backend.")
        }
    }
    
    private var editProfileButton: some View {
        Button {
            onEditProfileTapped()
        } label: {
            HStack {
                Image(systemName: "pencil")
                    .font(.system(size: 15, weight: .semibold))
                
                Text("Edit profile & goals")
                    .font(.pixMeal(.bold, size: 16))
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
            }
            .foregroundColor(.pixTextDark)
            .padding(.horizontal, 18)
            .frame(height: 58)
            .background(Color.pixButtonGreen)
            .clipShape(RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(.plain)
    }
    
    private var dailyTargetCard: some View {
        Dashboardcard(cardHeight: 205, cardTitle: "Daily target") {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    ProfileMetricCard(
                        title: "Calories",
                        value: "\(Int(dashboardVM.dailyGoal.totalCalories))",
                        unit: "kcal"
                    )
                    
                    ProfileMetricCard(
                        title: "Protein",
                        value: "\(Int(dashboardVM.dailyGoal.protein))",
                        unit: "g"
                    )
                }
                
                HStack(spacing: 12) {
                    ProfileMetricCard(
                        title: "Carbs",
                        value: "\(Int(dashboardVM.dailyGoal.carbs))",
                        unit: "g"
                    )
                    
                    ProfileMetricCard(
                        title: "Fat",
                        value: "\(Int(dashboardVM.dailyGoal.fat))",
                        unit: "g"
                    )
                }
            }
            .padding(.top, 10)
        }
    }
    
    private var bodyDataCard: some View {
        Dashboardcard(cardHeight: 138, cardTitle: "Body data") {
            VStack(spacing: 12) {
                if let user = appStateVM.currentUser {
                    ProfileDataRow(
                        title: "Weight",
                        value: "\(Int(user.weight)) kg"
                    )
                    
                    ProfileDataRow(
                        title: "Height",
                        value: "\(Int(user.height)) cm"
                    )
                    
                    ProfileDataRow(
                        title: "Goal",
                        value: user.goalType.rawValue
                    )
                }
            }
            .padding(.top, 8)
        }
    }
    
    private var profileHeader: some View {
        let user = appStateVM.currentUser
        let firstName = user?.firstName ?? "Tom"
        let lastName = user?.lastName ?? "Kaczmarek"
        let email = user?.email ?? "tomtomkazc@hotmail.com"
        let goal = user?.goalType.rawValue ?? onboardingVM.selectedGoal?.rawValue ?? "Maintain weight"
        let activity = user?.activityLevel.rawValue ?? onboardingVM.selectedActivityLevel?.rawValue ?? "Moderate activity"
        let initial = String(firstName.prefix(1)).uppercased()
        
        return HStack(spacing: 14) {
            Circle()
                .fill(Color.pixTextDark.opacity(0.72))
                .frame(width: 72, height: 72)
                .overlay {
                    Text(initial)
                        .font(.pixMeal(.bold, size: 28))
                        .foregroundColor(.white)
                }
            
            VStack(alignment: .leading, spacing: 5) {
                Text("\(firstName) \(lastName)")
                    .font(.pixMeal(.semiBold, size: 15))
                    .foregroundColor(.pixTextDark)
                
                Text(email)
                    .font(.pixMeal(.medium, size: 12))
                    .foregroundColor(.pixTextLight)
                    .lineLimit(1)
                
                Text("Goal: \(goal)")
                    .font(.pixMeal(.medium, size: 12))
                    .foregroundColor(.pixTextLight)
                    .lineLimit(1)
                
                Text(activity)
                    .font(.pixMeal(.medium, size: 12))
                    .foregroundColor(.pixTextLight)
                    .lineLimit(1)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

struct ProfileMetricCard: View {
    
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.pixMeal(.medium, size: 11))
                .foregroundColor(.pixTextLight)
            
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.pixMeal(.bold, size: 19))
                    .foregroundColor(.pixTextDark)
                
                Text(unit)
                    .font(.pixMeal(.semiBold, size: 12))
                    .foregroundColor(.pixTextLight)
            }
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 58)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct ProfileDataRow: View {
    
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.pixMeal(.medium, size: 14))
                .foregroundColor(.pixTextDark)
            
            Spacer()
            
            Text(value)
                .font(.pixMeal(.semiBold, size: 14))
                .foregroundColor(.pixTextDark)
                .lineLimit(1)
        }
    }
}

struct SettingsRow: View {
    
    let icon: String
    let title: String
    var isDestructive: Bool = false
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .frame(width: 22)
            
            Text(title)
                .font(.pixMeal(.medium, size: 13))
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .bold))
        }
        .foregroundColor(isDestructive ? .red : .pixTextDark)
    }
}

#Preview {
    ProfileView(
        onEditProfileTapped: {},
        onNotificationsTapped: {}
    )
    .environmentObject(AppStateViewModel())
    .environmentObject(OnboardingViewModel())
    .environmentObject(DashboardViewModel())
}
