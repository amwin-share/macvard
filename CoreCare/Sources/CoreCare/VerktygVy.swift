import SwiftUI

// Sidan för ett verktyg: rubrik, knapp och resultat.
struct VerktygVy: View {
    let verktyg: Verktyg
    @ObservedObject var korare: SkriptKorare
    @State private var svar = ""

    private var knapptext: String { verktyg.lage == .visar ? "KÖR" : "STARTA" }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Kort {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(verktyg.nummer) // \(verktyg.lage.etikett)")
                            .font(Tema.mono(11))
                            .foregroundColor(verktyg.lage.farg)
                        Text(verktyg.namn.uppercased())
                            .font(Tema.rubrik(48))
                            .foregroundColor(Tema.beige)
                        Text(verktyg.beskrivning)
                            .font(.system(size: 14))
                            .foregroundColor(Tema.text)
                    }
                    Spacer()
                    if korare.kor {
                        Button("STOPPA") { korare.stoppa() }
                            .buttonStyle(TemaKnapp(farg: Tema.rod))
                    } else {
                        Button(knapptext) { korare.starta(verktyg) }
                            .buttonStyle(TemaKnapp(farg: verktyg.lage.farg))
                    }
                }
                Fargrand().padding(.top, 20)
            }

            Kort(fyll: true) {
                HStack {
                    Text("RESULTAT").font(Tema.mono(11)).foregroundColor(Tema.gra)
                    Spacer()
                    if korare.kor {
                        ProgressView().controlSize(.small)
                        Text("KÖR...").font(Tema.mono(11)).foregroundColor(Tema.gron)
                    }
                }
                .padding(.bottom, 12)

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            if korare.utdata.isEmpty {
                                Text("Tryck på \(knapptext) för att börja.")
                                    .font(Tema.mono(13))
                                    .foregroundColor(Tema.gra)
                            } else {
                                Text(ansiTillText(korare.utdata))
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            Color.clear.frame(height: 1).id("slut")
                        }
                    }
                    .onChange(of: korare.utdata) {
                        proxy.scrollTo("slut", anchor: .bottom)
                    }
                }
                .frame(maxHeight: .infinity)

                if korare.kor {
                    HStack(spacing: 10) {
                        Text(">").font(Tema.mono(13, .bold)).foregroundColor(Tema.gron)
                        TextField("Skriv ditt svar och tryck Enter, t.ex. ja, 0 eller en siffra", text: $svar)
                            .textFieldStyle(.plain)
                            .font(Tema.mono(13))
                            .onSubmit(skicka)
                        Button("SKICKA", action: skicka)
                            .buttonStyle(TemaKnapp(farg: Tema.gron))
                    }
                    .padding(10)
                    .background(Tema.bakgrund)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Tema.kant, lineWidth: 1))
                    .padding(.top, 12)
                }
            }
        }
    }

    private func skicka() {
        korare.skicka(svar)
        svar = ""
    }
}
