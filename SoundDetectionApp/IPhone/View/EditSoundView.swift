import SwiftUI

// MARK: - Main Screen
struct EditSoundView: View {
    @State private var vibrationStrength = 0.4
    @State private var selectedPattern = 5
    @State private var selectedColor = 0
    @State private var selectedIcon = 4

    private let teal = Color(editSoundHex: "00777D")

    var body: some View {
        VStack(spacing: 0) {

            // Header
            HeaderView()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {

                    // Video Preview
                    VideoPreviewView()

                    // Settings
                    VStack(spacing: 0) {

                        StrengthSection(
                            value: $vibrationStrength
                        )

                        Divider().padding(.horizontal, 25)

                        PatternSection(
                            selected: $selectedPattern
                        )

                        Divider().padding(.horizontal, 25)

                        ColorSection(
                            selected: $selectedColor
                        )

                        Divider().padding(.horizontal, 25)

                        IconSection(
                            selected: $selectedIcon
                        )
                    }
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 25))

                    // Watch Preview
                    WatchPreviewView(
                        selectedColor: selectedColor
                    )

                    // Save Button
                    Button(action: {}) {
                        HStack(spacing: 8) {
                            Text("حفظ")
                                .font(.system(size: 20, weight: .bold))

                            Image(systemName: "checkmark")
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(teal)
                        .clipShape(Capsule())
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 25)
                .padding(.top, 15)
            }
        }
        .background(Color(editSoundHex: "F4FAFA"))
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - Header
struct HeaderView: View {
    var body: some View {
        HStack {
            Button(action: {}) {
                HStack {
                    Text("شرح")
                    Image(systemName: "play.fill")
                        .foregroundStyle(Color(editSoundHex: "00777D"))
                }
                .font(.system(size: 16, weight: .semibold))
                .padding(.horizontal, 22)
                .padding(.vertical, 15)
                .background(.white)
                .clipShape(Capsule())
            }
            .foregroundStyle(.black)

            Spacer()

            Text("تعديل تنبيه")
                .font(.system(size: 26, weight: .bold))

            Spacer()

            Button(action: {}) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(.black)
                    .frame(width: 60, height: 60)
                    .background(.white)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 30)
        .padding(.top, 15)
    }
}

// MARK: - Video Preview
struct VideoPreviewView: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "play.fill")
                .font(.system(size: 25))
                .foregroundStyle(Color(editSoundHex: "00777D"))
                .frame(width: 65, height: 65)
                .background(.white.opacity(0.7))
                .clipShape(Circle())

            Text("مقطع لغة الإشارة")
                .font(.system(size: 18))
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 190)
        .background(Color(editSoundHex: "D6F2F3"))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

// MARK: - Strength Section
struct StrengthSection: View {
    @Binding var value: Double

    var body: some View {
        VStack(alignment: .trailing, spacing: 15) {

            SectionTitle(
                title: "قوة الاهتزاز",
                icon: "iphone.radiowaves.left.and.right"
            )

            HStack {
                Text("قوي")
                    .foregroundStyle(.gray)

                Slider(value: $value, in: 0...1)
                    .tint(Color(editSoundHex: "00777D"))

                Text("ضعيف")
                    .foregroundStyle(.gray)
            }
            .font(.system(size: 15))
        }
        .padding(22)
    }
}

// MARK: - Pattern Section

struct PatternSection: View {
    @Binding var selected: Int

    private let patterns = [
        "waveform",
        "waveform.path",
        "waveform.path.ecg",
        "waveform",
        "waveform.path",
        "waveform"
    ]

    private let teal = Color(editSoundHex: "00777D")

    var body: some View {
        VStack(alignment: .trailing, spacing: 15) {

            SectionTitle(
                title: "نمط الاهتزاز",
                icon: "water.waves"
            )

            HStack(spacing: 0) {
                ForEach(0..<patterns.count, id: \.self) { index in
                    patternButton(index: index)
                }
            }

            PageDots()
        }
        .padding(22)
    }

    private func patternButton(index: Int) -> some View {
        let isSelected = selected == index

        return Button {
            selected = index
        } label: {
            Image(systemName: patterns[index])
                .font(.system(size: 23, weight: .bold))
                .foregroundColor(isSelected ? .white : .black)
                .frame(width: 52, height: 52)
                .background(isSelected ? teal : Color.clear)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Color Section
struct ColorSection: View {
    @Binding var selected: Int
    
        private let colors: [Color] = [
            Color(editSoundHex: "A8E0F5"),
            Color(editSoundHex: "FFC9AC"),
            Color(editSoundHex: "DFC3FF"),
            Color(editSoundHex: "B6E4BBƒ")
        ]


    var body: some View {
        VStack(alignment: .trailing, spacing: 15) {

            SectionTitle(
                title: "لون التنبيه",
                icon: "paintpalette.fill"
            )

            HStack(spacing: 30) {
                ForEach(colors.indices, id: \.self) { index in
                    Button {
                        selected = index
                    } label: {
                        Circle()
                            .fill(colors[index])
                            .frame(width: 38, height: 38)
                            .overlay {
                                Circle()
                                    .stroke(
                                        Color(editSoundHex: "00777D"),
                                        lineWidth: selected == index ? 3 : 0
                                    )

                                if selected == index {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(
                                            Color(editSoundHex: "00777D")
                                        )
                                }
                            }
                    }
                }
            }

            PageDots()
        }
        .padding(22)
    }
}

// MARK: - Icon Section
struct IconSection: View {
    @Binding var selected: Int

    private let icons = [
        "shippingbox.fill",
        "tram.fill",
        "airplane",
        "airplane.departure",
        "questionmark.square"
    ]

    var body: some View {
        VStack(alignment: .trailing, spacing: 15) {

            SectionTitle(
                title: "الأيقونة",
                icon: "photo"
            )

            HStack(spacing: 0) {
                ForEach(icons.indices, id: \.self) { index in
                    Button {
                        selected = index
                    } label: {
                        Image(systemName: icons[index])
                            .font(.system(size: 27))
                            .foregroundStyle(
                                selected == index ? .white : .black
                            )
                            .frame(width: 52, height: 52)
                            .background(
                                selected == index
                                ? Color(editSoundHex: "00777D")
                                : .clear
                            )
                            .clipShape(Circle())
                    }
                }
            }

            PageDots()
        }
        .padding(22)
    }
}

// MARK: - Section Title
struct SectionTitle: View {
    let title: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 21))

            Text(title)
                .font(.system(size: 18, weight: .medium))

            Spacer()
        }
        .foregroundStyle(Color(editSoundHex: "444444"))
    }
}

// MARK: - Page Dots
struct PageDots: View {
    var body: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(Color(editSoundHex: "D6E9E9"))
                .frame(width: 7, height: 7)

            Circle()
                .fill(Color(editSoundHex: "00777D"))
                .frame(width: 7, height: 7)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Watch Preview
struct WatchPreviewView: View {
    let selectedColor: Int

    private let colors: [Color] = [
        Color(editSoundHex: "A8E0F5"),
        Color(editSoundHex: "FFC9AC"),
        Color(editSoundHex: "DFC3FF"),
        Color(editSoundHex: "B6E4BB")
    ]

    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "questionmark.square")
                .font(.system(size: 48, weight: .medium))

            Text("شخص يناديك")
                .font(.system(size: 19, weight: .bold))
        }
        .foregroundStyle(Color(editSoundHex: "00568A"))
        .frame(width: 155, height: 175)
        .background(colors[selectedColor])
        .clipShape(RoundedRectangle(cornerRadius: 35))
        .overlay {
            RoundedRectangle(cornerRadius: 35)
                .stroke(.black, lineWidth: 6)
        }
    }
}

// MARK: - EditSound Color Extension
extension Color {
    init(editSoundHex hex: String) {
        let hex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        let value = UInt64(hex, radix: 16) ?? 0

        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: 1
        )
    }
}

#Preview {
    EditSoundView()
}


