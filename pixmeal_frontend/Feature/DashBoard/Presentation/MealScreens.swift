import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

struct MealListView: View {
    
    @EnvironmentObject private var dashboardVM: DashboardViewModel
    
    var onMealSelected: (MealEntryUI) -> Void
    
    @State private var mealToDelete: MealEntryUI? = nil
    @State private var showDeleteAlert = false
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        BackCircleButton()
                        
                        Text("My meals")
                            .font(.pixMeal(.bold, size: 30))
                            .foregroundColor(.pixTextDark)
                        
                        Spacer()
                    }
                    .padding(.top, 38)
                    
                    Text(DateFormatter.mealListDate.string(from: dashboardVM.selectedDate))
                        .font(.pixMeal(.medium, size: 14))
                        .foregroundColor(.pixTextLight)
                    
                    if dashboardVM.mealsForSelectedDate.isEmpty {
                        EmptyMealsCard()
                    } else {
                        VStack(spacing: 12) {
                            ForEach(dashboardVM.mealsForSelectedDate) { meal in
                                MealRowCard(
                                    meal: meal,
                                    onTap: {
                                        onMealSelected(meal)
                                    },
                                    onDelete: {
                                        mealToDelete = meal
                                        showDeleteAlert = true
                                    }
                                )
                            }
                        }
                    }
                    
                    Text("Recommended meal")
                        .font(.pixMeal(.bold, size: 18))
                        .foregroundColor(.pixTextDark)
                        .padding(.top, 8)
                    
                    if let meal = dashboardVM.mealsForSelectedDate.first {
                        Button {
                            onMealSelected(meal)
                        } label: {
                            RecommendedMealCard(meal: meal)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text("Add a meal for this day to see recommendations.")
                            .font(.pixMeal(.medium, size: 13))
                            .foregroundColor(.pixTextLight)
                            .padding(.vertical, 12)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
        .alert("Delete meal?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {
                mealToDelete = nil
            }
            
            Button("Delete", role: .destructive) {
                if let mealToDelete {
                    dashboardVM.deleteMeal(mealToDelete)
                }
                mealToDelete = nil
            }
        } message: {
            Text("This meal will be removed from your dashboard and local storage.")
        }
    }
}

struct EmptyMealsCard: View {
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 36, weight: .semibold))
                .foregroundColor(.pixTextLight)
            
            Text("No meals for this day")
                .font(.pixMeal(.semiBold, size: 15))
                .foregroundColor(.pixTextDark)
            
            Text("Go back to the dashboard and tap Add meal.")
                .font(.pixMeal(.medium, size: 12))
                .foregroundColor(.pixTextLight)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct MealRowCard: View {
    
    let meal: MealEntryUI
    let onTap: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button {
                onTap()
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(meal.name)
                            .font(.pixMeal(.semiBold, size: 15))
                            .foregroundColor(.pixTextDark)
                        
                        Text("\(Int(meal.calories)) kcal")
                            .font(.pixMeal(.medium, size: 12))
                            .foregroundColor(.pixTextLight)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.pixTextLight)
                }
            }
            .buttonStyle(.plain)
            
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.red.opacity(0.85))
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.8))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .background(Color.white.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct RecommendedMealCard: View {
    
    let meal: MealEntryUI
    
    var body: some View {
        HStack(spacing: 14) {
            FoodImageView(imageName: meal.imageName)
                .frame(width: 86, height: 86)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            
            VStack(alignment: .leading, spacing: 6) {
                Text(meal.name)
                    .font(.pixMeal(.bold, size: 16))
                    .foregroundColor(.pixTextDark)
                
                Text("#\(Int(meal.calories)) Calories")
                    .font(.pixMeal(.semiBold, size: 12))
                    .foregroundColor(.pixTextLight)
                
                HStack(spacing: 12) {
                    SmallMacroText(title: "Carb", value: meal.carbs)
                    SmallMacroText(title: "Protein", value: meal.protein)
                    SmallMacroText(title: "Fat", value: meal.fat)
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.white.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct MealDetailView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    let meal: MealEntryUI
    var onEdit: () -> Void
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    FoodImageView(imageName: meal.imageName)
                        .frame(height: 420)
                        .clipShape(RoundedRectangle(cornerRadius: 0))
                        .ignoresSafeArea(edges: .top)
                    
                    HStack {
                        BackCircleButton()
                        
                        Spacer()
                        
                        Button {} label: {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(Color.pixTextDark)
                                .frame(width: 40, height: 40)
                                .background(Color.white.opacity(0.85))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 52)
                }
                
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(meal.name)
                                .font(.pixMeal(.bold, size: 24))
                                .foregroundColor(.pixTextDark)
                            
                            Text("#\(Int(meal.calories)) Calories")
                                .font(.pixMeal(.semiBold, size: 13))
                                .foregroundColor(.pixTextLight)
                        }
                        
                        Spacer()
                    }
                    
                    HStack {
                        MacroInfoBox(title: "Carb", value: meal.carbs)
                        MacroInfoBox(title: "Protein", value: meal.protein)
                        MacroInfoBox(title: "Fat", value: meal.fat)
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Ingredients")
                            .font(.pixMeal(.bold, size: 16))
                            .foregroundColor(.pixTextDark)
                        
                        if meal.ingredients.isEmpty {
                            Text("No ingredients added yet.")
                                .font(.pixMeal(.medium, size: 14))
                                .foregroundColor(.pixTextLight)
                                .padding(.vertical, 7)
                        } else {
                            ForEach(meal.ingredients, id: \.self) { ingredient in
                                HStack {
                                    Text(ingredient)
                                        .font(.pixMeal(.medium, size: 14))
                                        .foregroundColor(.pixTextDark)
                                    
                                    Spacer()
                                }
                                .padding(.vertical, 7)
                                .overlay(alignment: .bottom) {
                                    Rectangle()
                                        .fill(Color.pixTextLight.opacity(0.25))
                                        .frame(height: 1)
                                }
                            }
                        }
                    }
                    
                    HStack(spacing: 14) {
                        Button {
                            onEdit()
                        } label: {
                            Text("Edit")
                                .font(.pixMeal(.bold, size: 14))
                                .foregroundColor(.pixTextDark)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(Color.pixButtonGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 22))
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            dismiss()
                        } label: {
                            Text("Done")
                                .font(.pixMeal(.bold, size: 14))
                                .foregroundColor(.pixTextDark)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(Color.pixButtonGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 22))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 8)
                    
                    Spacer()
                }
                .padding(22)
                .background(Color.pixBackground)
                .clipShape(RoundedRectangle(cornerRadius: 28))
                .offset(y: -28)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

struct FoodImageView: View {
    
    let imageName: String?
    
    private var hasAsset: Bool {
        #if canImport(UIKit)
        if let imageName {
            return UIImage(named: imageName) != nil
        }
        return false
        #else
        return false
        #endif
    }
    
    var body: some View {
        ZStack {
            if let imageName, hasAsset {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
            } else {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.pixCardDark.opacity(0.75))
                
                Image(systemName: "fork.knife")
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundColor(.pixTextDark.opacity(0.55))
            }
        }
        .clipped()
    }
}

struct MacroInfoBox: View {
    
    let title: String
    let value: Double
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.pixMeal(.medium, size: 11))
                .foregroundColor(.pixTextLight)
            
            Text("\(Int(value))g")
                .font(.pixMeal(.bold, size: 14))
                .foregroundColor(.pixTextDark)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 58)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct SmallMacroText: View {
    
    let title: String
    let value: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.pixMeal(.medium, size: 9))
                .foregroundColor(.pixTextLight)
            
            Text("\(Int(value))g")
                .font(.pixMeal(.bold, size: 10))
                .foregroundColor(.pixTextDark)
        }
    }
}

private extension DateFormatter {
    static let mealListDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter
    }()
}
