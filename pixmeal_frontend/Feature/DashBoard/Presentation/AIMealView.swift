import SwiftUI
import Combine

#if canImport(UIKit)
import UIKit
#endif

struct AIMealSuggestion {
    let name: String
    let calories: Double
    let protein: Double
    let fat: Double
    let carbs: Double
    let ingredients: [String]
}

@MainActor
final class AIMealViewModel: ObservableObject {
    
    @Published var selectedImage: UIImage? = nil
    @Published var suggestion: AIMealSuggestion? = nil
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    func analyzeImage() async {
        guard selectedImage != nil else {
            errorMessage = "Take or choose a food picture first."
            return
        }
        
        isLoading = true
        errorMessage = nil
        suggestion = nil
        
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        
        suggestion = MockPictureMealAI.estimateMealFromImage()
        isLoading = false
    }
    
    func resetImage() {
        selectedImage = nil
        suggestion = nil
        errorMessage = nil
        isLoading = false
    }
}

enum MockPictureMealAI {
    
    static func estimateMealFromImage() -> AIMealSuggestion {
        AIMealSuggestion(
            name: "Chicken & rice",
            calories: 600,
            protein: 60,
            fat: 10,
            carbs: 20,
            ingredients: [
                "Chicken - estimated 100g",
                "Rice - estimated 200g",
                "Sauce - estimated portion",
                "Parsley / herbs"
            ]
        )
    }
}

struct AIMealView: View {
    
    @EnvironmentObject private var dashboardVM: DashboardViewModel
    @StateObject private var viewModel = AIMealViewModel()
    
    var onSaved: () -> Void
    
    @State private var showImageSourceDialog = false
    @State private var showImagePicker = false
    @State private var imageSource: UIImagePickerController.SourceType = .photoLibrary
    
    var body: some View {
        GeometryReader { geometry in
            let screenWidth = geometry.size.width
            let contentWidth = screenWidth - 40
            
            ZStack {
                Color.pixBackground
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        header(contentWidth: contentWidth)
                        
                        if let selectedImage = viewModel.selectedImage {
                            selectedImageSection(
                                image: selectedImage,
                                contentWidth: contentWidth
                            )
                        } else {
                            emptyCameraSection(contentWidth: contentWidth)
                        }
                        
                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(.pixMeal(.medium, size: 13))
                                .foregroundColor(.red)
                                .frame(width: contentWidth, alignment: .leading)
                        }
                        
                        Spacer(minLength: 30)
                    }
                    .frame(width: contentWidth)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .confirmationDialog("Choose image source", isPresented: $showImageSourceDialog, titleVisibility: .visible) {
            if canUseCamera {
                Button("Take photo") {
                    imageSource = .camera
                    showImagePicker = true
                }
            }
            
            Button("Choose from library") {
                imageSource = .photoLibrary
                showImagePicker = true
            }
            
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(
                sourceType: imageSource,
                selectedImage: $viewModel.selectedImage
            )
        }
    }
    
    private var canUseCamera: Bool {
        #if targetEnvironment(simulator)
        return false
        #else
        return UIImagePickerController.isSourceTypeAvailable(.camera)
        #endif
    }
    
    private func header(contentWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                BackCircleButton()
                
                Text("AI meal")
                    .font(.pixMeal(.bold, size: 32))
                    .foregroundColor(.pixTextDark)
                
                Spacer()
                
                if viewModel.selectedImage != nil {
                    Button {
                        showImageSourceDialog = true
                    } label: {
                        Image(systemName: "camera.rotate")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color.pixTextDark)
                            .frame(width: 42, height: 42)
                            .background(Color.white.opacity(0.9))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Text("For \(DateFormatter.aiMealDate.string(from: dashboardVM.selectedDate))")
                .font(.pixMeal(.medium, size: 14))
                .foregroundColor(.pixTextLight)
                .padding(.leading, 52)
        }
        .frame(width: contentWidth, alignment: .leading)
        .padding(.top, 38)
    }
    
    private func emptyCameraSection(contentWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 22) {
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(Color.pixButtonGreen.opacity(0.35))
                        .frame(width: 135, height: 135)
                    
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 58, weight: .semibold))
                        .foregroundColor(.pixTextDark)
                }
                
                VStack(spacing: 8) {
                    Text("Take a picture of your food")
                        .font(.pixMeal(.bold, size: 22))
                        .foregroundColor(.pixTextDark)
                        .multilineTextAlignment(.center)
                    
                    Text("PixMeal will estimate calories and macros from the image.")
                        .font(.pixMeal(.medium, size: 14))
                        .foregroundColor(.pixTextLight)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                
                Button {
                    showImageSourceDialog = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "camera.fill")
                        Text("Add food picture")
                    }
                    .font(.pixMeal(.bold, size: 16))
                    .foregroundColor(.pixTextDark)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.pixButtonGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            .padding(20)
            .frame(width: contentWidth, height: 430)
            .background(Color.white.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 28))
            
            Text("For now this is a mock AI result. Later, your backend will send the image to a real food recognition AI.")
                .font(.pixMeal(.medium, size: 13))
                .foregroundColor(.pixTextLight)
                .lineSpacing(4)
                .frame(width: contentWidth, alignment: .leading)
        }
    }
    
    private func selectedImageSection(image: UIImage, contentWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            foodImageCard(image: image, contentWidth: contentWidth)
            
            if viewModel.isLoading {
                loadingCard(contentWidth: contentWidth)
            } else if let suggestion = viewModel.suggestion {
                EditableAIPhotoResultCard(
                    suggestion: suggestion,
                    contentWidth: contentWidth,
                    onSave: { editedSuggestion in
                        saveSuggestion(editedSuggestion)
                    },
                    onRetake: {
                        viewModel.resetImage()
                    }
                )
            } else {
                analyzeCard(contentWidth: contentWidth)
            }
        }
    }
    
    private func foodImageCard(image: UIImage, contentWidth: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: contentWidth, height: 390)
                .clipped()
            
            LinearGradient(
                colors: [
                    .clear,
                    .black.opacity(0.45)
                ],
                startPoint: .center,
                endPoint: .bottom
            )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Food picture")
                    .font(.pixMeal(.bold, size: 20))
                    .foregroundColor(.white)
                
                Text("Ready to analyze")
                    .font(.pixMeal(.medium, size: 13))
                    .foregroundColor(.white.opacity(0.85))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .frame(width: contentWidth, height: 390)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
    
    private func analyzeCard(contentWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Analyze your meal")
                .font(.pixMeal(.bold, size: 24))
                .foregroundColor(.pixTextDark)
            
            Text("PixMeal will estimate the meal name, calories, macros, and possible ingredients from your picture.")
                .font(.pixMeal(.medium, size: 14))
                .foregroundColor(.pixTextLight)
                .lineSpacing(4)
            
            Button {
                Task {
                    await viewModel.analyzeImage()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                    Text("Analyze meal")
                }
                .font(.pixMeal(.bold, size: 16))
                .foregroundColor(.pixTextDark)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Color.pixButtonGreen)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .frame(width: contentWidth, alignment: .leading)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
    
    private func loadingCard(contentWidth: CGFloat) -> some View {
        HStack(spacing: 14) {
            ProgressView()
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Analyzing your meal...")
                    .font(.pixMeal(.bold, size: 17))
                    .foregroundColor(.pixTextDark)
                
                Text("Estimating calories and macros")
                    .font(.pixMeal(.medium, size: 13))
                    .foregroundColor(.pixTextLight)
            }
            
            Spacer()
        }
        .padding(20)
        .frame(width: contentWidth)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
    
    private func saveSuggestion(_ suggestion: AIMealSuggestion) {
        dashboardVM.addMeal(
            name: suggestion.name,
            calories: suggestion.calories,
            protein: suggestion.protein,
            fat: suggestion.fat,
            carbs: suggestion.carbs,
            ingredients: suggestion.ingredients
        )
        
        onSaved()
    }
}

struct EditableAIPhotoResultCard: View {
    
    let contentWidth: CGFloat
    let onSave: (AIMealSuggestion) -> Void
    let onRetake: () -> Void
    
    @State private var mealName: String
    @State private var calories: String
    @State private var protein: String
    @State private var carbs: String
    @State private var fat: String
    @State private var ingredients: String
    
    @State private var showValidationAlert = false
    
    init(
        suggestion: AIMealSuggestion,
        contentWidth: CGFloat,
        onSave: @escaping (AIMealSuggestion) -> Void,
        onRetake: @escaping () -> Void
    ) {
        self.contentWidth = contentWidth
        self.onSave = onSave
        self.onRetake = onRetake
        
        _mealName = State(initialValue: suggestion.name)
        _calories = State(initialValue: "\(Int(suggestion.calories))")
        _protein = State(initialValue: "\(Int(suggestion.protein))")
        _carbs = State(initialValue: "\(Int(suggestion.carbs))")
        _fat = State(initialValue: "\(Int(suggestion.fat))")
        _ingredients = State(initialValue: suggestion.ingredients.joined(separator: "\n"))
    }
    
    private var canSave: Bool {
        !mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        Double(calories) != nil
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("AI estimate")
                        .font(.pixMeal(.bold, size: 24))
                        .foregroundColor(.pixTextDark)
                    
                    Text("Check and adjust before saving.")
                        .font(.pixMeal(.medium, size: 13))
                        .foregroundColor(.pixTextLight)
                }
                
                Spacer()
                
                Button {
                    onRetake()
                } label: {
                    Image(systemName: "camera.rotate")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.pixTextDark)
                        .frame(width: 38, height: 38)
                        .background(Color.white.opacity(0.75))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            
            EditableAITextField(
                title: "Meal name",
                placeholder: "Chicken & rice",
                text: $mealName
            )
            
            EditableAITextField(
                title: "Calories",
                placeholder: "600",
                text: $calories,
                keyboardType: .decimalPad
            )
            
            HStack(spacing: 12) {
                EditableAITextField(
                    title: "Protein",
                    placeholder: "60",
                    text: $protein,
                    keyboardType: .decimalPad
                )
                
                EditableAITextField(
                    title: "Carbs",
                    placeholder: "20",
                    text: $carbs,
                    keyboardType: .decimalPad
                )
            }
            
            EditableAITextField(
                title: "Fat",
                placeholder: "10",
                text: $fat,
                keyboardType: .decimalPad
            )
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Detected ingredients")
                    .font(.pixMeal(.semiBold, size: 13))
                    .foregroundColor(.pixTextDark)
                
                TextEditor(text: $ingredients)
                    .font(.pixMeal(.medium, size: 14))
                    .foregroundColor(.pixTextDark)
                    .frame(height: 105)
                    .padding(10)
                    .scrollContentBackground(.hidden)
                    .background(Color.white.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
            }
            
            Text("AI estimates can be inaccurate. Edit the values if needed.")
                .font(.pixMeal(.medium, size: 12))
                .foregroundColor(.pixTextLight)
            
            HStack(spacing: 14) {
                Button {
                    saveEditedSuggestion()
                } label: {
                    Text("Save meal")
                        .font(.pixMeal(.bold, size: 15))
                        .foregroundColor(.pixTextDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(canSave ? Color.pixButtonGreen : Color.gray.opacity(0.25))
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                }
                .buttonStyle(.plain)
                
                Button {
                    onRetake()
                } label: {
                    Text("Retake")
                        .font(.pixMeal(.bold, size: 15))
                        .foregroundColor(.pixTextDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.pixCardDark)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(22)
        .frame(width: contentWidth, alignment: .leading)
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .alert("Missing information", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please add at least a meal name and calories.")
        }
    }
    
    private func saveEditedSuggestion() {
        guard canSave else {
            showValidationAlert = true
            return
        }
        
        let ingredientList = ingredients
            .split(separator: "\n")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        let editedSuggestion = AIMealSuggestion(
            name: mealName.trimmingCharacters(in: .whitespacesAndNewlines),
            calories: Double(calories) ?? 0,
            protein: Double(protein) ?? 0,
            fat: Double(fat) ?? 0,
            carbs: Double(carbs) ?? 0,
            ingredients: ingredientList
        )
        
        onSave(editedSuggestion)
    }
}

struct EditableAITextField: View {
    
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

struct PhotoMacroColumn: View {
    
    let title: String
    let value: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.pixMeal(.medium, size: 11))
                .foregroundColor(.pixTextLight)
            
            Text("\(Int(value))g")
                .font(.pixMeal(.bold, size: 15))
                .foregroundColor(.pixTextDark)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    
    let sourceType: UIImagePickerController.SourceType
    @Binding var selectedImage: UIImage?
    
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.allowsEditing = false
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

private extension DateFormatter {
    static let aiMealDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter
    }()
}
