#!/bin/bash
# ==========================================================
#  Amandas säkerhetskoll för Mac
#  Kollar att Macens inbyggda skydd är påslaget.
#  Skriptet ÄNDRAR INGENTING; det bara läser och rapporterar.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/sakerhetskoll.sh
# ==========================================================

# --- Färger för snyggare utskrift ---
GRON="\033[32m"
GUL="\033[33m"
ROD="\033[31m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

# --- Räknare ---
OK_ANTAL=0
VARNING_ANTAL=0

# --- Hjälpfunktioner: skriver ut en rad med symbol ---
ok() {
  printf "  ${GRON}✔${NOLL}  %s\n" "$1"
  OK_ANTAL=$((OK_ANTAL + 1))
}
varning() {
  printf "  ${ROD}✘${NOLL}  %s\n" "$1"
  printf "     ${GRA}Tips: %s${NOLL}\n" "$2"
  VARNING_ANTAL=$((VARNING_ANTAL + 1))
}
info() {
  printf "  ${GUL}ℹ${NOLL}  %s\n" "$1"
}
rubrik() {
  printf "\n${FET}%s${NOLL}\n" "$1"
}

# --- Rubrik ---
printf "\n${FET}🔒 Säkerhetskoll för %s${NOLL}\n" "$(scutil --get ComputerName 2>/dev/null || hostname)"
printf "${GRA}%s${NOLL}\n" "$(date '+%Y-%m-%d %H:%M')"

# ----------------------------------------------------------
rubrik "1. System"
# ----------------------------------------------------------
MACOS=$(sw_vers -productVersion)
info "macOS-version: $MACOS"

XPROTECT=$(defaults read /Library/Apple/System/Library/CoreServices/XProtect.bundle/Contents/Info.plist CFBundleShortVersionString 2>/dev/null)
if [ -n "$XPROTECT" ]; then
  info "XProtect (Apples inbyggda antivirus): version $XPROTECT"
fi

# ----------------------------------------------------------
rubrik "2. Inbyggda skydd"
# ----------------------------------------------------------

# Brandvägg: stoppar okända anslutningar in till datorn
BRANDVAGG=$(/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null)
if echo "$BRANDVAGG" | grep -q "State = [12]"; then
  ok "Brandväggen är på"
else
  varning "Brandväggen är av" "System Settings > Network > Firewall"
fi

# Smygläge: datorn svarar inte på "ping" från okända
SMYG=$(/usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode 2>/dev/null)
if echo "$SMYG" | grep -qi "enabled\|on"; then
  ok "Smygläge (stealth mode) är på"
else
  info "Smygläge är av (frivilligt, men bra på öppna wifi). Finns under System Settings > Network > Firewall > Options…"
fi

# FileVault: krypterar hela disken om datorn blir stulen
FILEVAULT=$(fdesetup status 2>/dev/null)
if echo "$FILEVAULT" | grep -q "On"; then
  ok "FileVault (diskkryptering) är på"
else
  varning "FileVault (diskkryptering) är av" "System Settings > Privacy & Security > FileVault"
fi

# Gatekeeper: stoppar appar från okända utvecklare
GATEKEEPER=$(spctl --status 2>/dev/null)
if echo "$GATEKEEPER" | grep -q "enabled"; then
  ok "Gatekeeper (stoppar okända appar) är på"
else
  varning "Gatekeeper är av" "Kör i Terminalen: sudo spctl --master-enable"
fi

# SIP: skyddar macOS systemfiler från att ändras
SIP=$(csrutil status 2>/dev/null)
if echo "$SIP" | grep -q "enabled"; then
  ok "Systemskyddet (SIP) är på"
else
  varning "Systemskyddet (SIP) är av" "Måste slås på från återställningsläget. Fråga om hjälp!"
fi

# ----------------------------------------------------------
rubrik "3. Inloggning"
# ----------------------------------------------------------

# Automatisk inloggning: då behövs inget lösenord vid start
AUTOLOGIN=$(defaults read /Library/Preferences/com.apple.loginwindow autoLoginUser 2>/dev/null)
if [ -n "$AUTOLOGIN" ]; then
  varning "Automatisk inloggning är på (användare: $AUTOLOGIN)" "System Settings > Users & Groups > Automatically log in as"
else
  ok "Automatisk inloggning är av"
fi

# Gästkonto: vem som helst kan logga in utan lösenord
GAST=$(defaults read /Library/Preferences/com.apple.loginwindow GuestEnabled 2>/dev/null)
if [ "$GAST" = "1" ]; then
  varning "Gästkontot är på" "System Settings > Users & Groups > Guest User"
else
  ok "Gästkontot är av"
fi

# ----------------------------------------------------------
rubrik "4. Program som startar automatiskt"
# ----------------------------------------------------------
# Skadlig kod gömmer sig ofta här. Känner du inte igen något: googla namnet.
for MAPP in "$HOME/Library/LaunchAgents" "/Library/LaunchAgents" "/Library/LaunchDaemons"; do
  if [ -d "$MAPP" ]; then
    ANTAL=$(ls -1 "$MAPP" 2>/dev/null | grep -c "\.plist$")
    info "$MAPP ($ANTAL st)"
    ls -1 "$MAPP" 2>/dev/null | grep "\.plist$" | sed 's/\.plist$//' | while read -r NAMN; do
      printf "     ${GRA}• %s${NOLL}\n" "$NAMN"
    done
  fi
done

# ----------------------------------------------------------
rubrik "5. Uppdateringar"
# ----------------------------------------------------------
printf "  ${GRA}Letar efter uppdateringar, kan ta upp till en minut...${NOLL}\n"
UPPDATERINGAR=$(softwareupdate -l 2>&1)
if echo "$UPPDATERINGAR" | grep -q "No new software available"; then
  ok "macOS är uppdaterat"
elif echo "$UPPDATERINGAR" | grep -q "\*"; then
  varning "Det finns uppdateringar som väntar" "System Settings > General > Software Update"
  echo "$UPPDATERINGAR" | grep "Label:" | sed 's/.*Label: /     • /'
else
  info "Kunde inte kolla uppdateringar (är du ansluten till internet?)"
fi

# ----------------------------------------------------------
#  Sammanfattning
# ----------------------------------------------------------
printf "\n${FET}Resultat${NOLL}\n"
printf "  ${GRON}%s OK${NOLL}   ${ROD}%s att åtgärda${NOLL}\n" "$OK_ANTAL" "$VARNING_ANTAL"
if [ "$VARNING_ANTAL" -eq 0 ]; then
  printf "\n  🎉 Snyggt! Macens skydd ser bra ut.\n\n"
else
  printf "\n  Fixa de röda punkterna, en i taget. Tipsen visar var.\n\n"
fi
