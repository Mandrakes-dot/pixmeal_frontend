import SwiftUI

struct AddMealChoiceView: View {
    
    @EnvironmentObject private var dashboardVM: DashboardViewModel
    
    var onManualTapped: () -> Void
    var onAITapped: () -> Void
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 22) {
                header
                
                Text("How do you want to add your meal?")
                    .font(.pixMeal(.bold, size: 30))
                    .foregroundColor(.pixTextDark)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text("You can enter everything yourself, or let PixMeal estimate calories and macros from a simple description.")
                    .font(.pixMeal(.medium, size: 15))
                    .foregroundColor(.pixTextLight)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                
                VStack(spacing: 16) {
                    AddMealChoiceCard(
                        icon: "square.and.pencil",
                        title: "Manual entry",
                        description: "Type the calories, macros, and ingredients yourself.",
                        buttonText: "Choose manual",
                        action: onManualTapped
                    )
                    
                    AddMealChoiceCard(
                        icon: "sparkles",
                        title: "AI estimation",
                        description: "Describe your meal and PixMeal will suggest calories and macros.",
                        buttonText: "Try AI",
                        action: onAITapped
                    )
                }
                .padding(.top, 8)
                
                Spacer()
            }
            .padding(.horizontal, 24)
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private var header: some View {
        HStack {
            BackCircleButton()
            
            Spacer()
            
            Text(DateFormatter.addMealChoiceDate.string(from: dashboardVM.selectedDate))
                .font(.pixMeal(.medium, size: 13))
                .foregroundColor(.pixTextLight)
        }
        .padding(.top, 42)
    }
}

struct AddMealChoiceCard: View {
    
    let icon: String
    let title: String
    let description: String
    let buttonText: String
    let action: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(.pixTextDark)
                    .frame(width: 58, height: 58)
                    .background(Color.pixButtonGreen.opacity(0.75))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.pixMeal(.bold, size: 18))
                        .foregroundColor(.pixTextDark)
                    
                    Text(description)
                        .font(.pixMeal(.medium, size: 13))
                        .foregroundColor(.pixTextLight)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            
            Button {
                action()
            } label: {
                Text(buttonText)
                    .font(.pixMeal(.bold, size: 15))
                    .foregroundColor(.pixTextDark)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.pixButtonGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

private extension DateFormatter {
    static let addMealChoiceDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter
    }()
}
