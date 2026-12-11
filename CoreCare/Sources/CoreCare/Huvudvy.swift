import SwiftUI

// Hela fönstret: toppfält, meny till vänster, innehåll till höger.
struct Huvudvy: View {
    @StateObject private var korare = SkriptKorare()
    @StateObject private var oversikt = OversiktData()
    @State private var sida: Sida = .oversikt

    var body: some View {
        VStack(spacing: 0) {
            Toppfalt(data: oversikt)
            Rectangle().fill(Tema.kant).frame(height: 1)
            HStack(spacing: 0) {
                Sidomeny(vald: sida, valj: valj)
                    .frame(width: 260)
                Rectangle().fill(Tema.kant).frame(width: 1)
                innehall
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Tema.bakgrund)
        .ignoresSafeArea()
        .onAppear { oversikt.las() }
    }

    @ViewBuilder
    private var innehall: some View {
        switch sida {
        case .oversikt:
            ScrollView {
                OversiktVy(data: oversikt, oppna: oppna)
                    .padding(32)
            }
        case .verktyg(let verktyg):
            VerktygVy(verktyg: verktyg, korare: korare)
                .padding(32)
        }
    }

    // Byter sida. Ett skript som körs stoppas först.
    private func valj(_ ny: Sida) {
        korare.stoppa()
        korare.utdata = ""
        if ny == .oversikt { oversikt.las() }
        sida = ny
    }

    // Öppnar ett verktyg från översikten, och startar det om du vill.
    private func oppna(_ verktyg: Verktyg, starta: Bool) {
        valj(.verktyg(verktyg))
        if starta { korare.starta(verktyg) }
    }
}

// Raden högst upp med datorns namn och macOS-version.
struct Toppfalt: View {
    @ObservedObject var data: OversiktData

    var body: some View {
        HStack(spacing: 12) {
            Rectangle().fill(Tema.kant).frame(width: 1, height: 16)
            Text("CORECARE 64 // \(data.datornamn.uppercased())")
                .foregroundColor(Tema.beige)
            Spacer()
            Text("\(data.chip.uppercased()) · \(data.minneGB) GB · macOS \(data.macos)")
                .foregroundColor(Tema.gra)
            HStack(spacing: 6) {
                Circle().fill(data.allaOK ? Tema.gron : Tema.gul).frame(width: 7, height: 7)
                Text(data.allaOK ? "SKYDD OK" : "KOLLA SKYDD")
            }
            .foregroundColor(data.allaOK ? Tema.gron : Tema.gul)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .overlay(RoundedRectangle(cornerRadius: 3).stroke(data.allaOK ? Tema.gron : Tema.gul, lineWidth: 1))
        }
        .font(Tema.mono(11))
        .padding(.leading, 84)      // plats för de tre fönsterknapparna
        .padding(.trailing, 20)
        .frame(height: 40)
    }
}
