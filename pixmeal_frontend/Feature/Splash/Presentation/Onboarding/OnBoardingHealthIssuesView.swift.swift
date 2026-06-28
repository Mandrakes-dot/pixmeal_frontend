import SwiftUI

struct OnBoardingHealthIssuesView: View {
    
    @EnvironmentObject private var onboardingVM: OnboardingViewModel
    
    var onNext: () -> Void
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.pixBackground
                .ignoresSafeArea()
            
            Image("onBoardingWaveUserData")
                .resizable()
                .scaledToFit()
                .frame(width: 390)
                .frame(maxWidth: .infinity, alignment: .topTrailing)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 18) {
                Text("Anything that affects your nutrition needs?")
                    .font(.pixMeal(.bold, size: 34))
                    .foregroundColor(.pixTextDark)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 48)
                
                Text("This helps PixMeal personalize your recommendations.")
                    .font(.pixMeal(.medium, size: 15))
                    .foregroundColor(.pixTextLight)
                    .fixedSize(horizontal: false, vertical: true)
                
                VStack(spacing: 14) {
                    ForEach(HealthIssue.allCases) { issue in
                        HealthIssueRow(
                            title: issue.rawValue,
                            isSelected: onboardingVM.selectedHealthIssues.contains(issue)
                        ) {
                            onboardingVM.toggleHealthIssue(issue)
                        }
                    }
                }
                .padding(.top, 8)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Other")
                        .font(.pixMeal(.semiBold, size: 14))
                        .foregroundColor(.pixTextDark)
                    
                    TextField("Optional", text: $onboardingVM.otherHealthIssue)
                        .font(.pixMeal(.medium, size: 14))
                        .padding(.horizontal, 16)
                        .frame(height: 48)
                        .background(Color.white.opacity(0.9))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.top, 4)
                
                Spacer()
                
                ComonOnBoardingNextButton {
                    onNext()
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 36)
        }
        .navigationBarBackButtonHidden(true)
    }
}

struct HealthIssueRow: View {
    
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(isSelected ? .pixButtonGreen : .pixTextLight)
                
                Text(title)
                    .font(.pixMeal(.medium, size: 15))
                    .foregroundColor(.pixTextDark)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(Color.white.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
