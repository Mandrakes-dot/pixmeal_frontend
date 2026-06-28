import SwiftUI

struct AppNavigationView: View {
    
    @StateObject private var appStateVM = AppStateViewModel()
    @StateObject private var onboardingVM = OnboardingViewModel()
    @StateObject private var dashboardVM = DashboardViewModel()
    
    @State private var path = NavigationPath()
    @State private var showSplash = true
    
    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if showSplash {
                    SplashView()
                        .task {
                            try? await Task.sleep(nanoseconds: 1_300_000_000)
                            showSplash = false
                        }
                } else if appStateVM.hasCompletedOnboarding {
                    DashBoardView(
                        onMealsTapped: {
                            path.append(AppRoute.meals)
                        },
                        onAddMealTapped: {
                            path.append(AppRoute.addMealChoice)
                        },
                        onProfileTapped: {
                            path.append(AppRoute.profile)
                        }
                    )
                } else {
                    MainOnboardingView {
                        path.append(AppRoute.onboardingGoal)
                    }
                }
            }
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                    
                case .onboardingGoal:
                    OnBoardingGoalView {
                        path.append(AppRoute.onboardingUserData)
                    }
                    
                case .onboardingUserData:
                    OnBoardingUserDataView {
                        path.append(AppRoute.onboardingActivity)
                    }
                    
                case .onboardingActivity:
                    OnBoardingActivityView {
                        path.append(AppRoute.onboardingHealth)
                    }
                    
                case .onboardingHealth:
                    OnBoardingHealthIssuesView {
                        path.append(AppRoute.onboardingReady)
                    }
                    
                case .onboardingReady:
                    OnBoardingReadyToSmashYourGoalsView {
                        let user = onboardingVM.buildUserDTO()
                        appStateVM.completeOnboarding(with: user)
                        dashboardVM.applyUser(user)
                        path = NavigationPath()
                    }
                    
                case .dashboard:
                    DashBoardView(
                        onMealsTapped: {
                            path.append(AppRoute.meals)
                        },
                        onAddMealTapped: {
                            path.append(AppRoute.addMealChoice)
                        },
                        onProfileTapped: {
                            path.append(AppRoute.profile)
                        }
                    )
                    
                case .meals:
                    MealListView { meal in
                        path.append(AppRoute.mealDetail(meal.id))
                    }
                    
                case .addMealChoice:
                    AddMealChoiceView(
                        onManualTapped: {
                            path.append(AppRoute.addMeal)
                        },
                        onAITapped: {
                            path.append(AppRoute.aiMeal)
                        }
                    )
                    
                case .addMeal:
                    AddMealView {
                        if !path.isEmpty {
                            path.removeLast()
                        }
                    }
                    
                case .aiMeal:
                    AIMealView {
                        if !path.isEmpty {
                            path.removeLast()
                        }
                    }
                    
                case .mealDetail(let id):
                    if let meal = dashboardVM.meal(with: id) {
                        MealDetailView(meal: meal) {
                            path.append(AppRoute.editMeal(id))
                        }
                    } else {
                        Text("Meal not found")
                    }
                    
                case .editMeal(let id):
                    if let meal = dashboardVM.meal(with: id) {
                        EditMealView(meal: meal) {
                            if !path.isEmpty {
                                path.removeLast()
                            }
                        }
                    } else {
                        Text("Meal not found")
                    }
                    
                case .profile:
                    ProfileView(
                        onEditProfileTapped: {
                            path.append(AppRoute.editProfile)
                        },
                        onNotificationsTapped: {
                            path.append(AppRoute.notifications)
                        }
                    )

                case .notifications:
                    NotificationsView()
                    
                case .editProfile:
                    EditProfileView()
                }
            }
        }
        .environmentObject(appStateVM)
        .environmentObject(onboardingVM)
        .environmentObject(dashboardVM)
        .onAppear {
            if let user = appStateVM.currentUser {
                dashboardVM.applyUser(user)
            }
        }
        .onChange(of: appStateVM.currentUser) { _, newUser in
            if let newUser {
                dashboardVM.applyUser(newUser)
            } else {
                dashboardVM.resetDailyGoal()
            }
        }
    }
}
