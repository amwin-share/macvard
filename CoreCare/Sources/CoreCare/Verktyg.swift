import SwiftUI

// Var skripten ligger.
enum Installningar {
    static let skriptMapp = URL(fileURLWithPath: NSHomeDirectory())
        .appendingPathComponent("Documents/07_Kodprojekt/MacVard")
}

// Grön eller gul, enligt Amandas färgregel.
enum Lage: Hashable {
    case visar      // visar bara, ändrar inget
    case andrar     // kan ändra något, frågar först

    var farg: Color { self == .visar ? Tema.gron : Tema.gul }
    var etikett: String { self == .visar ? "VISAR BARA" : "KAN ÄNDRA, FRÅGAR FÖRST" }
}

// Ett verktyg = ett av skripten i MacVard-mappen.
struct Verktyg: Identifiable, Hashable {
    let id: String
    let nummer: String
    let namn: String
    let ikon: String
    let skript: String
    let argument: [String]
    let lage: Lage
    let beskrivning: String

    static let alla: [Verktyg] = [
        Verktyg(id: "sakerhet", nummer: "01", namn: "Säkerhetskoll", ikon: "checkmark.shield",
                skript: "sakerhetskoll.sh", argument: [], lage: .visar,
                beskrivning: "Kollar att Macens inbyggda skydd är påslaget."),
        Verktyg(id: "behorigheter", nummer: "02", namn: "Behörigheter", ikon: "hand.raised",
                skript: "behorigheter.sh", argument: [], lage: .visar,
                beskrivning: "Visar vilka appar som får använda kamera, mikrofon, skärm och hela disken."),
        Verktyg(id: "cachevisa", nummer: "03", namn: "Cache: visa", ikon: "internaldrive",
                skript: "cachestad.sh", argument: [], lage: .visar,
                beskrivning: "Visar hur mycket plats tillfälliga filer tar."),
        Verktyg(id: "cacherensa", nummer: "04", namn: "Cache: rensa", ikon: "trash",
                skript: "cachestad.sh", argument: ["--rensa"], lage: .andrar,
                beskrivning: "Rensar tillfälliga filer. Frågar dig innan något raderas."),
        Verktyg(id: "stora", nummer: "05", namn: "Stora filer", ikon: "doc.text.magnifyingglass",
                skript: "storafiler.sh", argument: [], lage: .visar,
                beskrivning: "Visar de 20 största filerna och gamla saker i Hämtade filer."),
        Verktyg(id: "autostart", nummer: "06", namn: "Autostart", ikon: "power",
                skript: "autostart.sh", argument: [], lage: .andrar,
                beskrivning: "Visar program som startar själva. Kan stänga av dina egna, om du skriver ja."),
        Verktyg(id: "avinstallera", nummer: "07", namn: "Avinstallera helt", ikon: "xmark.bin",
                skript: "avinstallera.sh", argument: [], lage: .andrar,
                beskrivning: "Hittar en app och dess rester. Flyttar till papperskorgen bara om du skriver ja."),
        Verktyg(id: "utvecklarskrap", nummer: "08", namn: "Utvecklarskräp", ikon: "hammer",
                skript: "utvecklarskrap.sh", argument: [], lage: .andrar,
                beskrivning: "Visar filer som Xcode och andra kodverktyg lämnar efter sig. Rensar bara om du svarar ja."),
        Verktyg(id: "halsokoll", nummer: "09", namn: "Hälsokoll", ikon: "stethoscope",
                skript: "halsokoll.sh", argument: [], lage: .visar,
                beskrivning: "Kollar batteriet, disken, Time Machine och när Macen startades om senast."),
        Verktyg(id: "papperskorg", nummer: "10", namn: "Papperskorgen", ikon: "trash.circle",
                skript: "papperskorg.sh", argument: [], lage: .andrar,
                beskrivning: "Visar hur mycket papperskorgen tar. Tömmer bara om du svarar ja två gånger."),
    ]
}

// Vilken sida som visas.
enum Sida: Hashable {
    case oversikt
    case verktyg(Verktyg)
}
