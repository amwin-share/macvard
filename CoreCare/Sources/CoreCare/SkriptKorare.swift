import SwiftUI

// Kör ett av skripten och samlar det skriptet skriver.
// Skriptet körs via "script", som låtsas vara en Terminal.
// Då syns frågorna från skripten (t.ex. "Skriv ja") i appen.
final class SkriptKorare: ObservableObject {
    @Published var utdata = ""
    @Published var kor = false

    private var process: Process?
    private var inmatning: Pipe?

    func starta(_ verktyg: Verktyg) {
        stoppa()
        utdata = ""

        let mapp = Installningar.skriptMapp
        let fil = mapp.appendingPathComponent(verktyg.skript).path
        guard FileManager.default.fileExists(atPath: fil) else {
            utdata = "\u{1b}[33mHittar inte \(verktyg.skript) i \(mapp.path)\u{1b}[0m\n"
            return
        }

        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/script")
        p.arguments = ["-q", "/dev/null", "/bin/bash", fil] + verktyg.argument
        p.currentDirectoryURL = mapp
        var miljo = ProcessInfo.processInfo.environment
        miljo["TERM"] = "xterm-256color"
        p.environment = miljo

        let ut = Pipe()
        let inn = Pipe()
        p.standardOutput = ut
        p.standardError = ut
        p.standardInput = inn

        // Text kan komma i bitar. Vänta tills en hel bokstav (UTF-8) har kommit.
        var buffert = Data()
        ut.fileHandleForReading.readabilityHandler = { [weak self] handtag in
            let data = handtag.availableData
            if data.isEmpty {
                handtag.readabilityHandler = nil
                return
            }
            buffert.append(data)
            var text = String(data: buffert, encoding: .utf8)
            if text == nil && buffert.count > 4096 {
                text = String(decoding: buffert, as: UTF8.self)
            }
            guard let klar = text else { return }
            buffert.removeAll()
            DispatchQueue.main.async { self?.utdata += klar }
        }

        p.terminationHandler = { [weak self] _ in
            DispatchQueue.main.async {
                self?.kor = false
                self?.utdata += "\n\u{1b}[90mKlart\u{1b}[0m\n"
            }
        }

        do {
            try p.run()
            process = p
            inmatning = inn
            kor = true
        } catch {
            utdata = "Kunde inte starta skriptet: \(error.localizedDescription)\n"
        }
    }

    // Skickar ett svar till skriptet, som om du skrev i Terminalen.
    func skicka(_ text: String) {
        guard kor, let inn = inmatning else { return }
        if let data = (text + "\n").data(using: .utf8) {
            inn.fileHandleForWriting.write(data)
        }
    }

    func stoppa() {
        if let p = process, p.isRunning { p.terminate() }
        process = nil
        inmatning = nil
        kor = false
    }
}

// Gör om skriptens färgkoder (t.ex. \033[32m) till färgad text.
func ansiTillText(_ radtext: String) -> AttributedString {
    var resultat = AttributedString()
    var farg = Tema.text
    var fet = false

    let rensad = radtext.replacingOccurrences(of: "\r", with: "")
    let delar = rensad.components(separatedBy: "\u{1b}[")

    for (i, del) in delar.enumerated() {
        var text = Substring(del)
        if i > 0 {
            guard let slut = del.firstIndex(where: { $0.isLetter }) else { continue }
            let koder = del[del.startIndex..<slut]
            let bokstav = del[slut]
            text = del[del.index(after: slut)...]
            if bokstav == "m" {
                if koder.isEmpty { farg = Tema.text; fet = false }
                for kod in koder.split(separator: ";") {
                    switch kod {
                    case "0":  farg = Tema.text; fet = false
                    case "1":  fet = true
                    case "31": farg = Tema.rod
                    case "32": farg = Tema.gron
                    case "33": farg = Tema.gul
                    case "90": farg = Tema.gra
                    default: break
                    }
                }
            }
        }
        guard !text.isEmpty else { continue }
        var bit = AttributedString(String(text))
        bit.foregroundColor = farg
        bit.font = Tema.mono(13, fet ? .bold : .regular)
        resultat += bit
    }
    return resultat
}
