import SwiftUI

struct Dashboardcard<Content: View>: View {
    
    let cardTitle: String?
    let content: Content
    let cardHeight: CGFloat
    let cardColor: Color
    
    init(
        cardColor: Color = .pixCardLight,
        cardHeight: CGFloat = 157,
        cardTitle: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.cardTitle = cardTitle
        self.content = content()
        self.cardHeight = cardHeight
        self.cardColor = cardColor
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let cardTitle {
                Text(cardTitle)
                    .font(.pixMeal(.bold, size: 17))
                    .foregroundColor(.pixTextDark)
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.pixTextLight.opacity(0.35))
            }
            
            content
            
            Spacer(minLength: 0)
        }
        .padding(.top, 12)
        .padding(.horizontal, 12)
        .frame(height: cardHeight)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
