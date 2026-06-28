import SwiftUI

struct OnBoardingReadyToSmashYourGoalsView: View {
    
    @EnvironmentObject private var onboardingVM: OnboardingViewModel
    
    var onNext: () -> Void
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            VStack(spacing: 26) {
                Spacer()
                
                Text("Ready\nto\nsmash\nyour\nGoals?")
                    .font(.pixMeal(.bold, size: 48))
                    .foregroundColor(.pixTextDark)
                    .multilineTextAlignment(.center)
                    .lineSpacing(-4)
                
                ComonOnBoardingNextButton(text: "Start") {
                    let dto = onboardingVM.buildUserDTO()
                    print("Created user DTO:", dto)
                    onNext()
                }
                .padding(.top, 10)
                
                Spacer()
            }
            .padding(.horizontal, 30)
        }
        .navigationBarBackButtonHidden(true)
    }
}
