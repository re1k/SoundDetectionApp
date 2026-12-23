import SwiftUI

struct WelcomeView: View {

    @State private var appeared = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                background

                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240)
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.456)
                    .scaleEffect(appeared ? 1 : 0.92)

                Text("مرحباً بك")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(Color(hex: "2B696D"))
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.667)
            }
            .opacity(appeared ? 1 : 0)
        }
        .ignoresSafeArea()
        .background(Color(hex: "E8F4F3").ignoresSafeArea())
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) { appeared = true }
        }
    }

    private var background: some View {
        ZStack {
            // White center with a blue ring around it
            RadialGradient(
                stops: [
                    .init(color: Color(hex: "F8FCFC"), location: 0.0),
                    .init(color: Color(hex: "F6FBFB"), location: 0.28),
                    .init(color: Color(hex: "CCE1E9"), location: 0.52),
                    .init(color: Color(hex: "B8D8EC"), location: 0.70),
                    .init(color: Color(hex: "E8F4F3"), location: 1.0)
                ],
                center: UnitPoint(x: 0.5, y: 0.456),
                startRadius: 0,
                endRadius: 360
            )

            // White fade at the top, light teal at the bottom
            LinearGradient(
                stops: [
                    .init(color: .white, location: 0.0),
                    .init(color: .white.opacity(0), location: 0.3),
                    .init(color: Color(hex: "D8F0F2").opacity(0), location: 0.82),
                    .init(color: Color(hex: "D8F0F2"), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

#Preview {
    WelcomeView()
}
