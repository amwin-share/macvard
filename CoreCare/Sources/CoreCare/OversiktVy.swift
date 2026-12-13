import SwiftUI

// Startsidan. Visar bara sådant som appen faktiskt mäter.
struct OversiktVy: View {
    @ObservedObject var data: OversiktData
    let oppna: (Verktyg, Bool) -> Void

    private func verktyg(_ id: String) -> Verktyg {
        Verktyg.alla.first { $0.id == id } ?? Verktyg.alla[0]
    }

    private var rubrik: String {
        if data.skydd.isEmpty { return "Kollar Macen..." }
        return data.allaOK ? "Macen mår bra" : "Något behöver kollas"
    }

    private var cacheText: String {
        data.cacheKB.map { lasbar(kb: $0) } ?? "..."
    }

    private var senastText: String {
        guard let d = data.senast else { return "" }
        return "  ·  KOLLAD \(d.formatted(date: .omitted, time: .shortened))"
    }

    var body: some View {
        VStack(spacing: 24) {
            // --- Stora rutan överst ---
            Kort {
                HStack(alignment: .top, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("SYSTEM // ÖVERSIKT\(senastText)")
                            .font(Tema.mono(11))
                            .foregroundColor(Tema.gron)
                        Text(rubrik)
                            .font(Tema.rubrik(56))
                            .foregroundColor(Tema.beige)
                        Text("\(data.skyddOK) av \(data.skydd.count) skydd är påslagna. \(Int(data.ledigGB)) GB ledigt på disken. Cachen tar \(cacheText).")
                            .font(.system(size: 14))
                            .foregroundColor(Tema.text)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 14) {
                        HStack(spacing: 10) {
                            Text("SKYDD").font(Tema.mono(12)).foregroundColor(Tema.gra)
                            Text("\(data.skyddOK)/\(data.skydd.count)")
                                .font(Tema.mono(28, .bold))
                                .foregroundColor(data.allaOK ? Tema.gron : Tema.gul)
                        }
                        .padding(14)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Tema.kant, lineWidth: 1))
                        Button("Kör säkerhetskoll") { oppna(verktyg("sakerhet"), true) }
                            .buttonStyle(TemaKnapp(farg: Tema.gron))
                    }
                }
                Fargrand().padding(.top, 24)
            }

            // --- Tre små rutor ---
            HStack(alignment: .top, spacing: 24) {
                liten(nummer: "01 // CACHE", farg: Tema.gul, titel: "Cache", varde: cacheText, vardeFarg: Tema.gul,
                      text: "Tillfälliga filer från appar och webbläsare. De byggs upp igen av sig själva.") {
                    Button("Visa") { oppna(verktyg("cachevisa"), true) }
                        .buttonStyle(TemaKnapp(farg: Tema.gron))
                    Spacer()
                    Button("Rensa") { oppna(verktyg("cacherensa"), false) }
                        .buttonStyle(TemaKnapp(farg: Tema.gul))
                }
                liten(nummer: "02 // LAGRING", farg: Tema.bla, titel: "Ledigt", varde: "\(Int(data.ledigGB)) GB", vardeFarg: Tema.gron,
                      text: "av \(Int(data.totalGB)) GB på Macintosh HD.") {
                    Spacer()
                    Button("Stora filer") { oppna(verktyg("stora"), true) }
                        .buttonStyle(TemaKnapp(farg: Tema.gron))
                }
                liten(nummer: "03 // SKYDD", farg: Tema.rosa, titel: "Skydd", varde: "\(data.skyddOK)/\(data.skydd.count)",
                      vardeFarg: data.allaOK ? Tema.gron : Tema.gul,
                      text: "FileVault, brandvägg, SIP och Gatekeeper.") {
                    Spacer()
                    Button("Behörigheter") { oppna(verktyg("behorigheter"), true) }
                        .buttonStyle(TemaKnapp(farg: Tema.gron))
                }
            }

            // --- Lagring och skydd ---
            HStack(alignment: .top, spacing: 24) {
                lagring
                skyddsrutor
            }
        }
    }

    // En av de tre små rutorna.
    private func liten<Knappar: View>(nummer: String, farg: Color, titel: String, varde: String, vardeFarg: Color,
                                      text: String, @ViewBuilder knappar: () -> Knappar) -> some View {
        let knapprad = knappar()
        return Kort {
            Text(nummer).font(Tema.mono(11)).foregroundColor(farg)
            Text(titel).font(.system(size: 20)).foregroundColor(Tema.beige).padding(.top, 6)
            Text(varde).font(Tema.mono(28, .medium)).foregroundColor(vardeFarg).padding(.top, 8)
            Text(text).font(.system(size: 13)).foregroundColor(Tema.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            Spacer(minLength: 16)
            Rectangle().fill(Tema.kant).frame(height: 1)
            HStack { knapprad }.padding(.top, 12)
        }
        .frame(height: 260)
    }

    // Stapeln som visar hur disken används.
    private var lagring: some View {
        let total = max(data.totalGB, 1)
        let cacheGB = Double(data.cacheKB ?? 0) * 1024 / 1e9
        let anvant = max(total - data.ledigGB - cacheGB, 0)

        return Kort {
            Text("Macintosh HD: lagring").font(.system(size: 20)).foregroundColor(Tema.beige)
            Text("\(Int(total - data.ledigGB)) GB använt · \(Int(data.ledigGB)) GB ledigt")
                .font(Tema.mono(11)).foregroundColor(Tema.gra).padding(.top, 4)
            GeometryReader { geo in
                HStack(spacing: 0) {
                    Rectangle().fill(Tema.bla).frame(width: geo.size.width * anvant / total)
                    Rectangle().fill(Tema.gul).frame(width: geo.size.width * cacheGB / total)
                    Rectangle().fill(Tema.bakgrund)
                }
            }
            .frame(height: 24)
            .overlay(RoundedRectangle(cornerRadius: 3).stroke(Tema.kant, lineWidth: 1))
            .padding(.top, 20)
            HStack(spacing: 20) {
                etikett(Tema.bla, "Använt")
                etikett(Tema.gul, "Cache · \(cacheText)")
                etikett(Tema.kant, "Ledigt")
            }
            .padding(.top, 14)
        }
    }

    private func etikett(_ farg: Color, _ text: String) -> some View {
        HStack(spacing: 6) {
            Rectangle().fill(farg).frame(width: 10, height: 10)
            Text(text)
        }
        .font(Tema.mono(11))
        .foregroundColor(Tema.text)
    }

    // Fyra rutor: FileVault, brandvägg, SIP och Gatekeeper.
    private var skyddsrutor: some View {
        Kort {
            Text("Macens skydd").font(.system(size: 20)).foregroundColor(Tema.beige)
            Text("LÄSER BARA · ÄNDRAR INGET").font(Tema.mono(11)).foregroundColor(Tema.gra).padding(.top, 4)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 14) {
                ForEach(data.skydd) { s in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(s.namn).font(Tema.mono(12, .medium)).foregroundColor(Tema.text)
                            Spacer()
                            Text(s.ok == nil ? "OKÄNT" : (s.ok! ? "PÅ" : "AV"))
                                .font(Tema.mono(11))
                                .foregroundColor(s.ok == nil ? Tema.gra : (s.ok! ? Tema.gron : Tema.rod))
                        }
                        Text(s.text).font(.system(size: 12)).foregroundColor(Tema.gra)
                    }
                    .padding(14)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Tema.kant, lineWidth: 1))
                }
            }
            .padding(.top, 20)
        }
    }
}
