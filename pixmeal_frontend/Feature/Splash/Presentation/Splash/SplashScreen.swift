import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color("AppBackgroundColor")
            .ignoresSafeArea()

            VStack {
                Spacer()

                HStack {
                    Spacer()

                    Image("SplashWaves")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 420)
                }
            }
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: -16) {
                pixLogo
                Text("Meal")
                .font(.custom("Poppins-Bold", size: 64))
            }
            .padding(.top, 110)
            .padding(.leading, 28)
        }
    }

    private var pixLogo: some View {
        HStack(alignment: .bottom, spacing: 0) {
            Text("P")
                .font(.custom("Poppins-Bold", size: 64))

            ZStack(alignment: .top) {
                Text("i")
                .font(.custom("Poppins-Bold", size: 64))

                Circle()
                .fill(Color(red: 88/255, green: 110/255, blue: 78/255))
                .frame(width: 18, height: 18)
                .offset(y: +12)
            }

            Text("x")
                .font(.custom("Poppins-Bold", size: 64))
        }
        .foregroundStyle(.black)
    }
}

#Preview {
    SplashView()
}
