import SwiftUI

struct OnBoardingActivityView: View {
    
    @EnvironmentObject private var onboardingVM: OnboardingViewModel
    
    var onNext: () -> Void
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.pixBackground
                .ignoresSafeArea()
            
            Image("onBoardingWaveActivityLevel")
                .resizable()
                .scaledToFit()
                .frame(width: 420)
                .ignoresSafeArea()
            
            VStack(spacing: 18) {
                Text("How active are you day to day?")
                    .font(.pixMeal(.bold, size: 38))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundColor(.pixTextDark)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 45)
                    .padding(.top, 52)
                    .padding(.bottom, 12)
                
                ForEach(ActivityLevel.allCases) { level in
                    ComonOnBoardingButton(
                        text: level.rawValue,
                        isSelected: onboardingVM.selectedActivityLevel == level
                    ) {
                        onboardingVM.selectedActivityLevel = level
                    }
                }
                
                ComonOnBoardingNextButton(
                    isDisabled: !onboardingVM.canContinueActivity
                ) {
                    onNext()
                }
                .padding(.top, 16)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}
