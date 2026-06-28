
import SwiftUI

enum PixMealFontWeight: String {
    case bold = "Bold"
    case semiBold = "SemiBold"
    case medium = "Medium"
    case regular = "Regular"
}

extension Font {
    static func pixMeal(_ weight: PixMealFontWeight = .medium, size: CGFloat) -> Font {
        .custom("Poppins-\(weight.rawValue)", size: size)
    }
}

extension Color {
    static let pixBackground = Color("AppBackgroundColor")
    static let pixTextDark = Color("AppTextColorDark")
    static let pixTextLight = Color("AppTextColorLight")
    static let pixCardLight = Color("CardLightColor")
    static let pixCardDark = Color("CardDarkColor")
    static let pixButtonGreen = Color("LightGreenButton")
}
