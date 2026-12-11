import SwiftUI

// Färger och typsnitt från Amandas design.
enum Tema {
    static let bakgrund = Color(hex: 0x121212)
    static let kort     = Color(hex: 0x1A1A1A)
    static let kant     = Color(hex: 0x3A3A3A)
    static let text     = Color(hex: 0xD8D8D8)
    static let gra      = Color(hex: 0x8A8A8A)
    static let beige    = Color(hex: 0xE9DDB5)
    static let gron     = Color(hex: 0x3DDC6A)   // visar bara
    static let gul      = Color(hex: 0xF5B445)   // kan ändra något
    static let rod      = Color(hex: 0xE5484D)
    static let bla      = Color(hex: 0x3B8EEA)
    static let rosa     = Color(hex: 0xF0567A)

    static let rand: [Color] = [bla, gron, gul, rosa, rod]

    static func mono(_ storlek: CGFloat, _ vikt: Font.Weight = .regular) -> Font {
        .system(size: storlek, weight: vikt, design: .monospaced)
    }

    static func rubrik(_ storlek: CGFloat) -> Font {
        .system(size: storlek, weight: .regular).width(.compressed)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

// Färgranden med fem färger.
struct Fargrand: View {
    var hojd: CGFloat = 4
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Tema.rand.indices, id: \.self) { i in
                Rectangle().fill(Tema.rand[i])
            }
        }
        .frame(height: hojd)
    }
}

// En ruta med mörk bakgrund och tunn kant.
struct Kort<Innehall: View>: View {
    var fyll = false
    @ViewBuilder var innehall: () -> Innehall

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            innehall()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: fyll ? .infinity : nil, alignment: .topLeading)
        .background(Tema.kort)
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Tema.kant, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// Knapp i designens stil. Grön = visar bara, gul = kan ändra.
struct TemaKnapp: ButtonStyle {
    let farg: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Tema.mono(13, .semibold))
            .foregroundColor(.black)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(farg.opacity(configuration.isPressed ? 0.7 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}

// Gör om kilobyte till läsbar storlek.
func lasbar(kb: Int) -> String {
    let gb = Double(kb) / 1_048_576
    if gb >= 1 { return String(format: "%.1f GB", gb) }
    return String(format: "%.0f MB", Double(kb) / 1024)
}
