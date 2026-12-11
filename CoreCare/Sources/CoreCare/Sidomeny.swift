import SwiftUI

// Menyn till vänster med alla 7 verktyg.
struct Sidomeny: View {
    let vald: Sida
    let valj: (Sida) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text("CORECARE 64")
                    .font(Tema.rubrik(32))
                    .foregroundColor(Tema.beige)
                Spacer()
                Text("V1").font(Tema.mono(11)).foregroundColor(Tema.gron)
            }
            .padding(.top, 24)
            Fargrand().padding(.top, 4)

            Rectangle().fill(Tema.kant).frame(height: 1).padding(.vertical, 20)

            Text("------- MENY -------")
                .font(Tema.mono(11))
                .foregroundColor(Tema.gra)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 8)

            rad(.oversikt, ikon: "square.grid.2x2", namn: "ÖVERSIKT", nummer: "00", farg: Tema.gron)
            ForEach(Verktyg.alla) { v in
                rad(.verktyg(v), ikon: v.ikon, namn: v.namn.uppercased(), nummer: v.nummer, farg: v.lage.farg)
            }

            Spacer()

            Rectangle().fill(Tema.kant).frame(height: 1)
            VStack(alignment: .leading, spacing: 8) {
                forklaring(Tema.gron, "GRÖN = VISAR BARA")
                forklaring(Tema.gul, "GUL = KAN ÄNDRA, FRÅGAR FÖRST")
            }
            .padding(.vertical, 16)
        }
        .padding(.horizontal, 24)
    }

    private func rad(_ sida: Sida, ikon: String, namn: String, nummer: String, farg: Color) -> some View {
        let aktiv = sida == vald
        return Button { valj(sida) } label: {
            HStack(spacing: 10) {
                Image(systemName: ikon).frame(width: 18)
                Text(namn).lineLimit(1)
                Spacer()
                Text(nummer)
            }
            .font(Tema.mono(12, .medium))
            .foregroundColor(aktiv ? .black : farg)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(aktiv ? farg : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func forklaring(_ farg: Color, _ text: String) -> some View {
        HStack(spacing: 8) {
            Circle().fill(farg).frame(width: 8, height: 8)
            Text(text)
        }
        .font(Tema.mono(10))
        .foregroundColor(Tema.gra)
    }
}
