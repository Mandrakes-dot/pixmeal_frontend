import SwiftUI

struct OnBoardingUserDataView: View {
    
    @EnvironmentObject private var onboardingVM: OnboardingViewModel
    
    var onNext: () -> Void
    
    @State private var showGenderPicker = false
    @State private var showAgePicker = false
    @State private var showWeightPicker = false
    @State private var showHeightPicker = false
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.pixBackground
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    Spacer()
                    Image("onBoardingWaveUserData")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 400)
                }
                Spacer()
            }
            .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                Text("Let’s\npersonalize your plan")
                    .font(.pixMeal(.bold, size: 38))
                    .foregroundColor(.pixTextDark)
                    .multilineTextAlignment(.leading)
                    .padding(.top, 40)
                    .fixedSize(horizontal: false, vertical: true)
                
                CustomSelectField(
                    text: onboardingVM.selectedGender?.rawValue ?? "Gender",
                    width: nil
                ) {
                    showGenderPicker = true
                }
                
                CustomSelectField(
                    text: onboardingVM.selectedAge != nil ? "\(onboardingVM.selectedAge!) years" : "Age",
                    width: nil
                ) {
                    showAgePicker = true
                }
                
                CustomSelectField(
                    text: onboardingVM.selectedWeight != nil ? "\(onboardingVM.selectedWeight!) kg" : "Weight",
                    width: nil
                ) {
                    showWeightPicker = true
                }
                
                CustomSelectField(
                    text: onboardingVM.selectedHeight != nil ? "\(onboardingVM.selectedHeight!) cm" : "Height",
                    width: nil
                ) {
                    showHeightPicker = true
                }
                
                ComonOnBoardingNextButton(
                    isDisabled: !onboardingVM.canContinueUserData
                ) {
                    onNext()
                }
                .padding(.top, 12)
                .frame(maxWidth: .infinity, alignment: .center)
                
                Spacer()
            }
            .padding(.horizontal, 34)
        }
        .navigationBarBackButtonHidden(true)
        .confirmationDialog("Select gender", isPresented: $showGenderPicker, titleVisibility: .visible) {
            ForEach(Gender.allCases) { gender in
                Button(gender.rawValue) {
                    onboardingVM.selectedGender = gender
                }
            }
        }
        .confirmationDialog("Select age", isPresented: $showAgePicker, titleVisibility: .visible) {
            ForEach(13...100, id: \.self) { age in
                Button("\(age) years") {
                    onboardingVM.selectedAge = age
                }
            }
        }
        .confirmationDialog("Select weight", isPresented: $showWeightPicker, titleVisibility: .visible) {
            ForEach(30...200, id: \.self) { weight in
                Button("\(weight) kg") {
                    onboardingVM.selectedWeight = weight
                }
            }
        }
        .confirmationDialog("Select height", isPresented: $showHeightPicker, titleVisibility: .visible) {
            ForEach(100...230, id: \.self) { height in
                Button("\(height) cm") {
                    onboardingVM.selectedHeight = height
                }
            }
        }
    }
}

struct CustomSelectField: View {
    
    let text: String
    let width: CGFloat?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.pixMeal(.semiBold, size: 17))
                    .foregroundColor(Color.black.opacity(0.65))
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.black.opacity(0.75))
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: width == nil ? .infinity : nil)
            .frame(width: width, height: 72)
            .background(Color.white.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
