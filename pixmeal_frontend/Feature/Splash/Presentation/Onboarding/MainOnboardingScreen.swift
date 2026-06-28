import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let image: String
    let title: String
    let text: String
    let imageAlignment: Alignment
    let imageOffset: CGSize
}

let onboardingPages: [OnboardingPage] = [
    OnboardingPage(
        image: "onBoardingWave1",
        title: "Welcome\nTo PixMeal",
        text: "Your personal guide to smarter eating and healthier living. Track your meals, understand your nutrition, and reach your goals effortlessly.",
        imageAlignment: .topLeading,
        imageOffset: CGSize(width: 0, height: 0)
    ),
    OnboardingPage(
        image: "onBoardingWave2",
        title: "Snap. Log.\nDone.",
        text: "Quickly log your meals, count calories, and stay on top of your daily nutrition all in one place.",
        imageAlignment: .bottomLeading,
        imageOffset: CGSize(width: 0, height: 120)
    ),
    OnboardingPage(
        image: "onBoardingWave3.1",
        title: "Made Just for\nYou",
        text: "We’ll personalize your plan based on your weight, height, and activity level to help you reach your perfect balance.",
        imageAlignment: .topLeading,
        imageOffset: CGSize(width: 0, height: 0)
    )
]

struct MainOnboardingView: View {
    
    var onFinished: () -> Void
    
    @State private var currentIndex = 0
    
    var body: some View {
        let page = onboardingPages[currentIndex]
        
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            Image(page.image)
                .resizable()
                .scaledToFit()
                .ignoresSafeArea()
                .frame(width: 420)
                .offset(page.imageOffset)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: page.imageAlignment)
            
            VStack(alignment: .leading) {
                Spacer().frame(height: 120)
                
                Text(page.title)
                    .font(.pixMeal(.bold, size: 38))
                    .foregroundColor(.pixTextDark)
                    .padding(.horizontal, 44)
                
                Text(page.text)
                    .font(.pixMeal(.medium, size: 24))
                    .foregroundColor(.pixTextLight)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(1)
                    .frame(width: 285, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 44)
                    .padding(.top, 10)
                
                Spacer()
                
                HStack(spacing: 8) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        Circle()
                            .frame(width: 8, height: 8)
                            .foregroundColor(index == currentIndex ? .pixTextDark : .gray.opacity(0.35))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 22)
                
                ComonOnBoardingNextButton(
                    text: currentIndex == onboardingPages.count - 1 ? "Start" : "Next"
                ) {
                    goNext()
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 40)
            }
        }
        .navigationBarBackButtonHidden(true)
        .animation(.easeInOut, value: currentIndex)
    }
    
    private func goNext() {
        if currentIndex < onboardingPages.count - 1 {
            currentIndex += 1
        } else {
            onFinished()
        }
    }
}
