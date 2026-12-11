#!/bin/bash
# bygg-app.sh: bygger CoreCare.app så att du kan starta appen utan Xcode.
# Kör så här i Terminalen, i CoreCare-mappen:  bash bygg-app.sh
# Skriptet ändrar inget utanför CoreCare-mappen.

set -euo pipefail

GRON="\033[32m"; GUL="\033[33m"; ROD="\033[31m"; GRA="\033[90m"; NOLL="\033[0m"

NAMN="CoreCare"
BUNDLE_ID="se.macvard.corecare"
VERSION="1.0"
MIN_MACOS="14.0"

# Gå till mappen där skriptet ligger (CoreCare-mappen).
cd "$(dirname "$0")"

if [ ! -f Package.swift ]; then
    echo -e "${ROD}Hittar inte Package.swift. Lägg skriptet i CoreCare-mappen.${NOLL}"
    exit 1
fi

if ! command -v swift >/dev/null 2>&1; then
    echo -e "${ROD}Kommandot swift saknas. Öppna Xcode en gång, eller kör: xcode-select --install${NOLL}"
    exit 1
fi

# 1. Bygg appen (release = snabb version).
echo -e "${GRA}Steg 1 av 3: bygger koden (1 till 3 min första gången)...${NOLL}"
swift build -c release
BIN_MAPP="$(swift build -c release --show-bin-path)"
BINAR="$BIN_MAPP/$NAMN"

if [ ! -f "$BINAR" ]; then
    echo -e "${ROD}Bygget gav ingen fil: $BINAR${NOLL}"
    exit 1
fi

# 2. Gör en .app-mapp runt programmet.
echo -e "${GRA}Steg 2 av 3: skapar $NAMN.app...${NOLL}"
APP="$NAMN.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BINAR" "$APP/Contents/MacOS/$NAMN"

# Ikon: gör AppIcon.icns av ikon.png (om den finns).
IKON_RAD=""
if [ -f ikon.png ]; then
    IKONSET="$(mktemp -d)/AppIcon.iconset"
    mkdir -p "$IKONSET"
    for storlek in 16 32 128 256 512; do
        dubbel=$((storlek * 2))
        sips -z $storlek $storlek ikon.png --out "$IKONSET/icon_${storlek}x${storlek}.png" >/dev/null
        sips -z $dubbel $dubbel ikon.png --out "$IKONSET/icon_${storlek}x${storlek}@2x.png" >/dev/null
    done
    if iconutil -c icns "$IKONSET" -o "$APP/Contents/Resources/AppIcon.icns"; then
        IKON_RAD="<key>CFBundleIconFile</key><string>AppIcon</string>"
        echo -e "${GRON}Ikonen är med.${NOLL}"
    else
        echo -e "${GUL}Kunde inte göra ikonen. Appen byggs ändå.${NOLL}"
    fi
    rm -rf "$(dirname "$IKONSET")"
else
    echo -e "${GUL}Hittar ingen ikon.png. Appen får standardikonen.${NOLL}"
fi

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>$NAMN</string>
    <key>CFBundleDisplayName</key>
    <string>$NAMN</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleExecutable</key>
    <string>$NAMN</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>LSMinimumSystemVersion</key>
    <string>$MIN_MACOS</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    $IKON_RAD
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

# Säg till Finder att appen är ny, så att ikonen syns.
touch "$APP"

# 3. Signera appen lokalt (ad hoc), så att macOS litar på den på din egen Mac.
echo -e "${GRA}Steg 3 av 3: signerar appen...${NOLL}"
if codesign --sign - --force --deep "$APP" 2>/dev/null; then
    echo -e "${GRON}Signerad.${NOLL}"
else
    echo -e "${GUL}Kunde inte signera. Appen kan ändå fungera.${NOLL}"
fi

echo ""
echo -e "${GRON}Klart! Appen finns här:${NOLL} $(pwd)/$APP"
echo ""
echo "Starta den nu:      open \"$APP\""
echo "Visa i Finder:      open -R \"$APP\""
echo ""
echo -e "${GRA}Vill du ha den i Program-mappen? Det gör skriptet inte själv. Kör då:${NOLL}"
echo "    cp -R \"$APP\" /Applications/"
echo ""
echo -e "${GRA}Syns gamla ikonen i Dock? Kör: killall Dock${NOLL}"
