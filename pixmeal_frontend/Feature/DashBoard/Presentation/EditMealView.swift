import SwiftUI

struct EditMealView: View {
    
    @EnvironmentObject private var dashboardVM: DashboardViewModel
    
    let meal: MealEntryUI
    var onSaved: () -> Void
    
    @State private var mealName: String
    @State private var calories: String
    @State private var carbs: String
    @State private var protein: String
    @State private var fat: String
    @State private var ingredients: String
    
    @State private var showValidationAlert = false
    
    init(meal: MealEntryUI, onSaved: @escaping () -> Void) {
        self.meal = meal
        self.onSaved = onSaved
        
        _mealName = State(initialValue: meal.name)
        _calories = State(initialValue: "\(Int(meal.calories))")
        _carbs = State(initialValue: "\(Int(meal.carbs))")
        _protein = State(initialValue: "\(Int(meal.protein))")
        _fat = State(initialValue: "\(Int(meal.fat))")
        _ingredients = State(initialValue: meal.ingredients.joined(separator: "\n"))
    }
    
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
                    
                    Dashboardcard(cardHeight: 520, cardTitle: "Edit meal") {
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
        HStack {
            BackCircleButton()
            
            Text("Edit meal")
                .font(.pixMeal(.bold, size: 32))
                .foregroundColor(.pixTextDark)
            
            Spacer()
        }
        .padding(.top, 38)
    }
    
    private var saveButton: some View {
        Button {
            saveMeal()
        } label: {
            Text("Save changes")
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
        
        dashboardVM.updateMeal(
            id: meal.id,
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
