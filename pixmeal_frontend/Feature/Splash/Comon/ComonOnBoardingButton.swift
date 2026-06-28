import SwiftUI

struct ComonOnBoardingButton: View {
    
    var text: String
    var isSelected: Bool = false
    var action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            Text(text)
                .font(.pixMeal(.semiBold, size: 16))
                .foregroundColor(.pixTextDark)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(isSelected ? Color.pixButtonGreen : Color.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(isSelected ? Color.pixTextDark.opacity(0.35) : Color.clear, lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 40)
    }
}

struct ComonOnBoardingNextButton: View {
    
    var text: String = "Next"
    var isDisabled: Bool = false
    var action: () -> Void
    
    var body: some View {
        Button {
            if !isDisabled {
                action()
            }
        } label: {
            Text(text)
                .font(.pixMeal(.bold, size: 16))
                .frame(width: 140, height: 48)
                .background(isDisabled ? Color.gray.opacity(0.25) : Color.pixButtonGreen)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .foregroundStyle(Color.pixTextDark)
                .shadow(color: .black.opacity(isDisabled ? 0 : 0.18), radius: 4, x: 0, y: 3)
        }
        .disabled(isDisabled)
    }
}

struct BackCircleButton: View {
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.pixTextDark)
                .frame(width: 40, height: 40)
                .background(Color.white.opacity(0.85))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}
