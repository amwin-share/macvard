# CoreCare for Mac

En Mac-app i SwiftUI som kör MacVård-skripten i ett eget fönster.
Se [README i huvudmappen](../README.md) för alla verktyg och hur de fungerar.

*A SwiftUI macOS app that runs the MacVård scripts in its own window. See the [main README](../README.md#english).*

## Bygg och starta

**Utan Xcode** (i den här mappen):

```bash
bash bygg-app.sh
open CoreCare.app
```

**Med Xcode:** dubbelklicka på **Package.swift** och tryck på ▶ (Cmd + R).
Första gången tar det ungefär en minut.

## Bra att veta

* Kräver macOS 14 eller nyare.
* Skripten måste ligga i `~/Documents/07_Kodprojekt/MacVard`.
* Grön knapp = visar bara. Gul knapp = kan ändra något, frågar först.
* För Behörigheter: ge **CoreCare** (eller Xcode, om du kör därifrån) Full skivåtkomst i Systeminställningar > Integritet och säkerhet.
* Bygger du om appen kan macOS behöva få Full skivåtkomst igen.

## Filer

| Fil | Vad den gör |
|-----|-------------|
| `CoreCareApp.swift` | Startar appen och fönstret |
| `Huvudvy.swift` | Hela fönstret: toppfält, sidomeny och innehåll |
| `Oversikt.swift` | Läser skydd, disk, cache, chip och minne (ändrar inget) |
| `OversiktVy.swift` | Startsidan |
| `Sidomeny.swift` | Menyn till vänster |
| `Verktyg.swift` | Listan med de sju verktygen och var skripten ligger |
| `VerktygVy.swift` | Sidan för ett verktyg, med resultat och svarsruta |
| `SkriptKorare.swift` | Kör ett skript i en låtsas-terminal och visar färgerna |
| `Tema.swift` | Färger, typsnitt och knappar |
