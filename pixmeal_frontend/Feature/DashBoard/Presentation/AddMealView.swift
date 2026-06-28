import SwiftUI

struct AddMealView: View {
    
    @EnvironmentObject private var dashboardVM: DashboardViewModel
    
    var onSaved: () -> Void
    
    @State private var mealName = ""
    @State private var calories = ""
    @State private var carbs = ""
    @State private var protein = ""
    @State private var fat = ""
    @State private var ingredients = ""
    
    @State private var showValidationAlert = false
    
    private var canSave: Bool {
        !mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        Double(calories) != nil
    }
    
    var body: some View {
        ZStack {
            Color.pixBackground
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    
                    header
                    
                    Dashboardcard(cardHeight: 520, cardTitle: "Meal data") {
                        VStack(spacing: 14) {
                            PixMealTextField(
                                title: "Meal name",
                                placeholder: "Chicken & rice",
                                text: $mealName
                            )
                            
                            PixMealTextField(
                                title: "Calories",
                                placeholder: "600",
                                text: $calories,
                                keyboardType: .decimalPad
                            )
                            
                            HStack(spacing: 12) {
                                PixMealTextField(
                                    title: "Carbs",
                                    placeholder: "20",
                                    text: $carbs,
                                    keyboardType: .decimalPad
                                )
                                
                                PixMealTextField(
                                    title: "Protein",
                                    placeholder: "60",
                                    text: $protein,
                                    keyboardType: .decimalPad
                                )
                            }
                            
                            PixMealTextField(
                                title: "Fat",
                                placeholder: "10",
                                text: $fat,
                                keyboardType: .decimalPad
                            )
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Ingredients")
                                    .font(.pixMeal(.semiBold, size: 13))
                                    .foregroundColor(.pixTextDark)
                                
                                TextEditor(text: $ingredients)
                                    .font(.pixMeal(.medium, size: 14))
                                    .foregroundColor(.pixTextDark)
                                    .frame(height: 110)
                                    .padding(10)
                                    .scrollContentBackground(.hidden)
                                    .background(Color.white.opacity(0.9))
                                    .clipShape(RoundedRectangle(cornerRadius: 18))
                                    .overlay(alignment: .topLeading) {
                                        if ingredients.isEmpty {
                                            Text("Chicken - 100g\nRice - 200g\nSalt - 1 spoon")
                                                .font(.pixMeal(.medium, size: 14))
                                                .foregroundColor(.pixTextLight.opacity(0.65))
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 18)
                                                .allowsHitTesting(false)
                                        }
                                    }
                            }
                        }
                        .padding(.top, 10)
                    }
                    
                    saveButton
                    
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
        .alert("Missing information", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please add at least a meal name and calories.")
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                BackCircleButton()
                
                Text("Add meal")
                    .font(.pixMeal(.bold, size: 32))
                    .foregroundColor(.pixTextDark)
                
                Spacer()
            }
            
            Text("For \(DateFormatter.addMealDate.string(from: dashboardVM.selectedDate))")
                .font(.pixMeal(.medium, size: 14))
                .foregroundColor(.pixTextLight)
                .padding(.leading, 52)
        }
        .padding(.top, 38)
    }
    
    private var saveButton: some View {
        Button {
            saveMeal()
        } label: {
            Text("Save meal")
                .font(.pixMeal(.bold, size: 17))
                .foregroundColor(.pixTextDark)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(canSave ? Color.pixButtonGreen : Color.gray.opacity(0.25))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(color: .black.opacity(canSave ? 0.12 : 0), radius: 4, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
    
    private func saveMeal() {
        guard canSave else {
            showValidationAlert = true
            return
        }
        
        let ingredientList = ingredients
            .split(separator: "\n")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        dashboardVM.addMeal(
            name: mealName.trimmingCharacters(in: .whitespacesAndNewlines),
            calories: Double(calories) ?? 0,
            protein: Double(protein) ?? 0,
            fat: Double(fat) ?? 0,
            carbs: Double(carbs) ?? 0,
            ingredients: ingredientList
        )
        
        onSaved()
    }
}

struct PixMealTextField: View {
    
    let title: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.pixMeal(.semiBold, size: 13))
                .foregroundColor(.pixTextDark)
            
            TextField(placeholder, text: $text)
                .font(.pixMeal(.medium, size: 15))
                .foregroundColor(.pixTextDark)
                .keyboardType(keyboardType)
                .padding(.horizontal, 16)
                .frame(height: 52)
                .background(Color.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }
}

private extension DateFormatter {
    static let addMealDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter
    }()
}
