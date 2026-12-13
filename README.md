# MacVård + CoreCare for Mac

**Svenska** · [English below](#english)

Egna verktyg för att hålla en Mac säker och ren, utan att köpa ett städprogram.
MacVård är tio verktyg för Terminalen. CoreCare for Mac är en Mac-app (SwiftUI) som kör samma skript i ett eget fönster.

<!-- SKÄRMBILD: lägg en bild av CoreCare i docs/skarmbild.png och ta bort den här kommentaren. -->
![CoreCare for Mac: översikten](docs/skarmbild.png)

## Varför jag byggde det

Jag ville sluta använda CleanMyMac och förstå vad som faktiskt händer på min Mac.
Därför skrev jag egna verktyg som visar allt först och aldrig tar bort något utan att fråga.

Projektet är designat och byggt med hjälp av AI (Claude). Jag bestämde vad verktygen skulle göra och hur de skulle se ut, testade allt på min egen Mac och lärde mig koden på vägen.

## Säkerhetsprincipen

* **Visa först.** Alla verktyg visar vad de hittar innan något händer.
* **Fråga innan.** Inget tas bort eller stängs av förrän du skriver `ja`.
* **Gå att ångra.** Appar och rester flyttas till papperskorgen, inte raderas direkt. Avstängda bakgrundsprogram flyttas till en egen mapp och går att flytta tillbaka.
* **Rör aldrig Apple.** Filer som börjar med `com.apple` hoppas över.
* **Färgregel:** grönt = visar bara. Gult = kan ändra något, frågar först.

## Verktygen

| Nr | Skript | Vad det gör | Ändrar något? |
|----|--------|-------------|---------------|
| 1 | `sakerhetskoll.sh` | Kollar brandvägg, smygläge, FileVault, Gatekeeper, SIP, automatisk inloggning, gästkonto och uppdateringar. Visar XProtect-version och program som startar automatiskt. | Nej |
| 2 | `behorigheter.sh` | Visar vilka appar som har tillgång till kamera, mikrofon, skärminspelning, tangentbord, hjälpmedel och full skivåtkomst. Läser macOS behörighetsdatabas (TCC). Kan öppna rätt sida i Systeminställningar. | Nej |
| 10 | `papperskorg.sh` | Papperskorgen: visar storlek, antal och de 10 största sakerna. Tömmer via Finder, men bara efter `ja` två gånger. Obs: en tömd papperskorg går inte att ångra. | Ja, efter `ja` två gånger |
| 3 | `cachestad.sh` | Visar hur mycket plats cache tar: appar och webbläsare (Chrome, Brave, Edge, Arc, Dia). | Nej |
| 4 | `cachestad.sh --rensa` | Rensar samma cache. Stoppar om en webbläsare är öppen. Frågar först. Obs: cache raderas direkt, inte till papperskorgen. Den byggs upp igen av sig själv. | Ja, efter `ja` |
| 5 | `storafiler.sh` | Visar de 20 största filerna i hemmappen (över 50 MB) och gamla saker i Hämtade filer (över 90 dagar). Kan visa en fil i Finder. | Nej |
| 6 | `autostart.sh` | Visar inloggningsobjekt och bakgrundsprogram (LaunchAgents och LaunchDaemons). Kan stänga av dina egna bakgrundsprogram. | Ja, efter `ja` |
| 7 | `avinstallera.sh` | Hittar en app och allt den lämnar efter sig på 20 ställen (inställningar, cache, bakgrundsprogram). Visar storlek. Du väljer allt eller vissa nummer. Kan också ta bort appens behörigheter. | Ja, efter `ja` |
| 8 | `utvecklarskrap.sh` | Utvecklarskräp: filer som Xcode och andra kodverktyg lämnar efter sig (byggfiler, gamla simulatorer, npm-cache, Swift-byggen). Visar storlek och vad som är säkert. Arkiv och node_modules visas bara. | Ja, efter `ja` |
| 9 | `halsokoll.sh` | Hälsokoll: batteriets skick och laddcykler, diskens självtest (SMART) och lediga plats, senaste Time Machine-kopian och dagar sedan omstart. Kan öppna rätt sida i Systeminställningar. | Nej |
| 10 | `papperskorg.sh` | Papperskorgen: visar storlek, antal och de 10 största sakerna. Tömmer via Finder, men bara efter `ja` två gånger. Obs: en tömd papperskorg går inte att ångra. | Ja, efter `ja` två gånger |

`macvard.sh` är menyn som samlar alla tio.

## Krav

* macOS. CoreCare kräver macOS 14 eller nyare.
* Skripten använder bara verktyg som redan finns i macOS (bash, sqlite3, osascript, launchctl med flera).
* **Full skivåtkomst** behövs för Behörighetskollen. Ge den till Terminal, eller till CoreCare om du kör appen:
  Systeminställningar > Integritet och säkerhet > Full skivåtkomst.
* På nyare macOS går listan för kamera och mikrofon inte att läsa ens med full skivåtkomst. Skriptet säger då till och visar var du kollar själv.
* För att bygga CoreCare: Xcode eller Command Line Tools (`xcode-select --install`).

## Kom igång: menyn i Terminalen

```bash
cd ~/Documents/07_Kodprojekt/MacVard
bash macvard.sh
```

Välj en siffra och tryck Enter. Menyn hittar skripten i sin egen mapp, så den fungerar var mappen än ligger.
Varje skript går också att köra för sig, till exempel `bash sakerhetskoll.sh`.

## Kom igång: appen CoreCare

**Viktigt:** appen letar efter skripten i `~/Documents/07_Kodprojekt/MacVard`. Lägg mappen där.

### Bygg appen utan Xcode

```bash
cd ~/Documents/07_Kodprojekt/MacVard/CoreCare
bash bygg-app.sh
open CoreCare.app
```

`bygg-app.sh` gör tre saker:
1. Bygger koden med `swift build`.
2. Gör en `CoreCare.app` med ikon (från `ikon.png`) och Info.plist.
3. Signerar appen lokalt (ad hoc), så att den går att starta på din egen Mac.

Skriptet ändrar inget utanför CoreCare-mappen. Vill du ha appen i Program-mappen: `cp -R CoreCare.app /Applications/`.

### Eller kör i Xcode

Dubbelklicka på `CoreCare/Package.swift` och tryck på ▶ (Cmd + R).

### Så fungerar appen

* **Översikt:** visar om FileVault, brandvägg, SIP och Gatekeeper är på, ledigt diskutrymme och hur stor cachen är. Läser bara.
* **Sidomeny** med de tio verktygen, gröna eller gula efter färgregeln.
* Appen kör skripten i en låtsas-terminal (`/usr/bin/script`). Därför syns skriptens frågor i appen, och du svarar i en textruta.
* Skriptens färgkoder visas som färgad text. Ett skript kan stoppas med STOPPA.

## Det här visar projektet

* Bash: menyer, inmatning som kontrolleras, felhantering.
* macOS säkerhet: FileVault, Gatekeeper, SIP, brandvägg, XProtect, behörigheter (TCC).
* macOS felsökning: launchd (LaunchAgents och LaunchDaemons), inloggningsobjekt, avinstallation av rester.
* Swift och SwiftUI: en app som startar processer och läser deras utdata.
* Att bygga verktyg som är säkra för användaren: visa först, fråga, gå att ångra.

## Mappar

```
MacVard/
├── macvard.sh          meny
├── sakerhetskoll.sh
├── behorigheter.sh
├── cachestad.sh
├── storafiler.sh
├── autostart.sh
├── avinstallera.sh
├── utvecklarskrap.sh
├── halsokoll.sh
├── papperskorg.sh
└── CoreCare/           Mac-appen (Swift Package)
    ├── Package.swift
    ├── bygg-app.sh
    ├── ikon.png
    └── Sources/CoreCare/
```

## Begränsningar

* Gjort för och testat på min egen Mac. Testa själv försiktigt och ha en säkerhetskopia (Time Machine).
* Texterna i skripten och appen är på svenska.
* Sökvägen till skripten är fast i appen (`Verktyg.swift`).

---

<a id="english"></a>
# English

My own tools for keeping a Mac secure and clean, instead of buying a cleaner app.
MacVård ("Mac care") is ten Terminal tools. CoreCare for Mac is a macOS app (SwiftUI) that runs the same scripts in its own window.

![CoreCare for Mac: overview](docs/skarmbild.png)

## Why I built it

I wanted to stop using CleanMyMac and understand what actually happens on my Mac.
So I wrote my own tools that always show everything first and never remove anything without asking.

The project was designed and built with the help of AI (Claude). I decided what the tools should do and how they should look, tested everything on my own Mac and learned the code along the way.

## Safety principle

* **Show first.** Every tool shows what it finds before anything happens.
* **Ask before.** Nothing is removed or disabled until you type `ja` (Swedish for "yes").
* **Undoable.** Apps and leftovers go to the Trash, not deleted right away. Disabled background items are moved to a separate folder and can be moved back.
* **Never touch Apple.** Files starting with `com.apple` are skipped.
* **Colour rule:** green = read only. Yellow = can change something, asks first.

## The tools

| No | Script | What it does | Changes anything? |
|----|--------|--------------|-------------------|
| 1 | `sakerhetskoll.sh` | Security check: firewall, stealth mode, FileVault, Gatekeeper, SIP, automatic login, guest account and updates. Shows XProtect version and items that start automatically. | No |
| 2 | `behorigheter.sh` | Permissions check: which apps can use camera, microphone, screen recording, input monitoring, accessibility and Full Disk Access. Reads the macOS TCC database. Can open the right System Settings page. | No |
| 10 | `papperskorg.sh` | Trash: shows size, item count and the 10 largest items. Empties via Finder, but only after `ja` twice. Note: emptying the Trash cannot be undone. | Yes, after `ja` twice |
| 3 | `cachestad.sh` | Shows how much space caches use: apps and browsers (Chrome, Brave, Edge, Arc, Dia). | No |
| 4 | `cachestad.sh --rensa` | Clears the same caches. Stops if a browser is open. Asks first. Note: caches are deleted directly, not moved to the Trash. They rebuild by themselves. | Yes, after `ja` |
| 5 | `storafiler.sh` | Large files: the 20 biggest files in your home folder (over 50 MB) and old items in Downloads (over 90 days). Can reveal a file in Finder. | No |
| 6 | `autostart.sh` | Lists login items and background items (LaunchAgents and LaunchDaemons). Can disable your own LaunchAgents. | Yes, after `ja` |
| 7 | `avinstallera.sh` | Full uninstall: finds an app and its leftovers in 20 locations (preferences, caches, background items). Shows sizes. You pick all or specific numbers. Can also reset the app's privacy permissions. | Yes, after `ja` |
| 8 | `utvecklarskrap.sh` | Developer junk: files left by Xcode and other coding tools (build files, old simulators, npm cache, Swift builds). Shows sizes and what is safe. Archives and node_modules are only shown. | Yes, after `ja` |
| 9 | `halsokoll.sh` | Health check: battery condition and cycle count, disk self-test (SMART) and free space, latest Time Machine backup and days since restart. Can open the right System Settings page. | No |
| 10 | `papperskorg.sh` | Trash: shows size, item count and the 10 largest items. Empties via Finder, but only after `ja` twice. Note: emptying the Trash cannot be undone. | Yes, after `ja` twice |

`macvard.sh` is the menu that ties all ten together.

## Requirements

* macOS. CoreCare needs macOS 14 or later.
* The scripts only use tools built into macOS (bash, sqlite3, osascript, launchctl and so on).
* **Full Disk Access** is needed for the permissions check. Give it to Terminal, or to CoreCare if you use the app:
  System Settings > Privacy & Security > Full Disk Access.
* On newer macOS the camera and microphone list cannot be read even with Full Disk Access. The script says so and shows where to check manually.
* To build CoreCare: Xcode or the Command Line Tools (`xcode-select --install`).

## Getting started: the Terminal menu

```bash
cd ~/Documents/07_Kodprojekt/MacVard
bash macvard.sh
```

Pick a number and press Enter. The menu finds the scripts in its own folder, so it works wherever the folder is.
Each script can also run on its own, for example `bash sakerhetskoll.sh`.

## Getting started: the CoreCare app

**Important:** the app looks for the scripts in `~/Documents/07_Kodprojekt/MacVard`. Put the folder there.

### Build the app without Xcode

```bash
cd ~/Documents/07_Kodprojekt/MacVard/CoreCare
bash bygg-app.sh
open CoreCare.app
```

`bygg-app.sh` does three things:
1. Builds the code with `swift build`.
2. Wraps it in `CoreCare.app` with an icon (from `ikon.png`) and an Info.plist.
3. Signs the app locally (ad hoc) so it can run on your own Mac.

The script changes nothing outside the CoreCare folder. To put the app in Applications: `cp -R CoreCare.app /Applications/`.

### Or run it in Xcode

Double-click `CoreCare/Package.swift` and press ▶ (Cmd + R).

### How the app works

* **Overview:** shows whether FileVault, firewall, SIP and Gatekeeper are on, free disk space and cache size. Read only.
* **Sidebar** with the ten tools, green or yellow by the colour rule.
* The app runs the scripts in a pseudo-terminal (`/usr/bin/script`), so the scripts' questions appear in the app and you answer in a text field.
* The scripts' ANSI colour codes are shown as coloured text. A running script can be stopped.

## Skills this project shows

* Bash: menus, validated input, error handling.
* macOS security: FileVault, Gatekeeper, SIP, firewall, XProtect, privacy permissions (TCC).
* macOS troubleshooting: launchd (LaunchAgents and LaunchDaemons), login items, removing app leftovers.
* Swift and SwiftUI: an app that starts processes and reads their output.
* Building tools that are safe for the user: show first, ask, make it undoable.

## Limitations

* Made for and tested on my own Mac. Test carefully and keep a backup (Time Machine).
* The scripts and the app are in Swedish.
* The script path is fixed in the app (`Verktyg.swift`).
