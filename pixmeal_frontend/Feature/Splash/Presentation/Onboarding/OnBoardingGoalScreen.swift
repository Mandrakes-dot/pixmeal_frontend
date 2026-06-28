import SwiftUI

struct OnBoardingGoalView: View {
    
    @EnvironmentObject private var onboardingVM: OnboardingViewModel
    
    var onNext: () -> Void
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.pixBackground
                .ignoresSafeArea()
            
            Image("onBoardingWaveGoal")
                .resizable()
                .scaledToFit()
                .frame(width: 420)
                .ignoresSafeArea()
            
            VStack(spacing: 18) {
                Text("What's your goal?")
                    .font(.pixMeal(.bold, size: 38))
                    .foregroundColor(.pixTextDark)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 40)
                    .padding(.top, 34)
                
                Text("Whether you want to lose weight, gain muscle, or simply eat better, we’ll guide you step by step.")
                    .font(.pixMeal(.medium, size: 14))
                    .foregroundColor(.pixTextLight)
                    .padding(.horizontal, 40)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(8)
                
                ForEach(GoalType.allCases) { goal in
                    ComonOnBoardingButton(
                        text: goal.rawValue,
                        isSelected: onboardingVM.selectedGoal == goal
                    ) {
                        onboardingVM.selectedGoal = goal
                    }
                }
                
                ComonOnBoardingNextButton(
                    isDisabled: !onboardingVM.canContinueGoal
                ) {
                    onNext()
                }
                .padding(.top, 14)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}
