import SwiftUI
import Darwin

// Ett av Macens skydd, t.ex. FileVault.
struct Skydd: Identifiable {
    var id: String { namn }
    let namn: String
    let text: String
    let ok: Bool?      // nil = kunde inte läsas
}

// Hämtar riktiga uppgifter om Macen. Allt här bara läser.
final class OversiktData: ObservableObject {
    @Published var macos = ""
    @Published var chip = ""
    @Published var minneGB = 0
    @Published var datornamn = ""
    @Published var totalGB: Double = 0
    @Published var ledigGB: Double = 0
    @Published var cacheKB: Int?
    @Published var skydd: [Skydd] = []
    @Published var senast: Date?

    var skyddOK: Int { skydd.filter { $0.ok == true }.count }
    var allaOK: Bool { !skydd.isEmpty && skyddOK == skydd.count }

    func las() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        macos = "\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
        chip = sysctlText("machdep.cpu.brand_string")
        minneGB = Int(ProcessInfo.processInfo.physicalMemory / 1_073_741_824)
        datornamn = Host.current().localizedName ?? "Mac"

        let nycklar: Set<URLResourceKey> = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        if let varden = try? URL(fileURLWithPath: "/").resourceValues(forKeys: nycklar) {
            totalGB = Double(varden.volumeTotalCapacity ?? 0) / 1e9
            ledigGB = Double(varden.volumeAvailableCapacityForImportantUsage ?? 0) / 1e9
        }

        DispatchQueue.global(qos: .userInitiated).async {
            let fv  = kommando("/usr/bin/fdesetup", ["status"])
            let bv  = kommando("/usr/libexec/ApplicationFirewall/socketfilterfw", ["--getglobalstate"])
            let sip = kommando("/usr/bin/csrutil", ["status"])
            let gk  = kommando("/usr/sbin/spctl", ["--status"])

            func status(_ svar: String, _ ja: String) -> Bool? {
                if svar.isEmpty { return nil }
                return svar.contains(ja)
            }

            let lista = [
                Skydd(namn: "FILEVAULT", text: "Krypterar hela disken", ok: status(fv, "is On")),
                Skydd(namn: "BRANDVÄGG", text: "Stoppar okända anslutningar", ok: status(bv, "is enabled")),
                Skydd(namn: "SIP", text: "Skyddar systemfilerna", ok: status(sip, "status: enabled")),
                Skydd(namn: "GATEKEEPER", text: "Kollar appar innan de öppnas", ok: status(gk, "assessments enabled")),
            ]

            let du = kommando("/usr/bin/du", ["-sk", NSHomeDirectory() + "/Library/Caches"])
            let kb = du.split(separator: "\t").first.flatMap { Int($0.trimmingCharacters(in: .whitespacesAndNewlines)) }

            DispatchQueue.main.async {
                self.skydd = lista
                self.cacheKB = kb
                self.senast = Date()
            }
        }
    }
}

// Kör ett kommando och returnerar det som skrivs ut.
func kommando(_ sokvag: String, _ argument: [String]) -> String {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: sokvag)
    p.arguments = argument
    let ror = Pipe()
    p.standardOutput = ror
    p.standardError = FileHandle.nullDevice
    do { try p.run() } catch { return "" }
    let data = ror.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    return String(decoding: data, as: UTF8.self)
}

// Läser en systemuppgift, t.ex. vilket chip Macen har.
func sysctlText(_ namn: String) -> String {
    var storlek = 0
    guard sysctlbyname(namn, nil, &storlek, nil, 0) == 0, storlek > 0 else { return "" }
    var buffert = [CChar](repeating: 0, count: storlek)
    guard sysctlbyname(namn, &buffert, &storlek, nil, 0) == 0 else { return "" }
    return String(cString: buffert)
}
