#!/bin/bash
# ==========================================================
#  Amandas papperskorgskoll  (MacVård, Etapp 5)
#  Visar hur mycket plats papperskorgen tar och vad som är
#  störst där. Kan tömma den, men BARA om du skriver ja två
#  gånger. Obs: en tömd papperskorg går INTE att ångra.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/papperskorg.sh
# ==========================================================

GRON="\033[32m"
GUL="\033[33m"
ROD="\033[31m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

PAPPER="$HOME/.Trash"

lasbar() {
  awk -v kb="$1" 'BEGIN {
    if (kb >= 1048576) printf "%.1f GB", kb/1048576;
    else if (kb >= 1024) printf "%.0f MB", kb/1024;
    else printf "%d KB", kb }'
}

storlek_kb() { du -sk "$1" 2>/dev/null | awk '{print $1}'; }

printf "\n${FET}🗑️  Papperskorgen${NOLL}\n"

# --- Kan vi läsa papperskorgen? ---
# macOS skyddar papperskorgen. Utan Full skivåtkomst går den inte att läsa.
if ! ls -A "$PAPPER" >/dev/null 2>&1; then
  printf "\n${GUL}Kan inte läsa papperskorgen.${NOLL}\n"
  printf "${GRA}Ge Terminal (eller CoreCare) Full skivåtkomst:${NOLL}\n"
  printf "${GRA}Systeminställningar > Integritet och säkerhet > Full skivåtkomst.${NOLL}\n\n"
  exit 1
fi

ANTAL=$(ls -A "$PAPPER" 2>/dev/null | grep -vc '^\.DS_Store$')
if [ "$ANTAL" -eq 0 ]; then
  printf "\n${GRON}✔ Papperskorgen är redan tom.${NOLL}\n\n"
  exit 0
fi

TOTAL=$(storlek_kb "$PAPPER")
printf "\n  Saker i papperskorgen: ${FET}%s${NOLL}\n" "$ANTAL"
printf "  Tar plats:             ${FET}%s${NOLL}\n" "$(lasbar "${TOTAL:-0}")"

printf "\n${FET}De 10 största:${NOLL}\n"
du -sk "$PAPPER"/* "$PAPPER"/.[!.]* 2>/dev/null | grep -v '/\.DS_Store$' | sort -rn | head -10 |
while read -r KB FIL; do
  printf "  %8s  %s\n" "$(lasbar "$KB")" "$(basename "$FIL")"
done

# Papperskorgar på externa diskar (till exempel ett USB-minne)
for KORG in /Volumes/*/.Trashes/"$(id -u)"; do
  [ -d "$KORG" ] || continue
  KB=$(storlek_kb "$KORG")
  [ "${KB:-0}" -gt 0 ] || continue
  DISK=$(echo "$KORG" | cut -d/ -f3)
  printf "\n  ${GRA}På disken %s ligger också %s i papperskorgen.${NOLL}\n" "$DISK" "$(lasbar "$KB")"
done

printf "\n${GRA}Ångra en sak: öppna papperskorgen i Finder, högerklicka > Lägg tillbaka.${NOLL}\n"
printf "${GRA}Tips: Finder > Inställningar > Avancerat > \"Ta bort objekt från papperskorgen efter 30 dagar\".${NOLL}\n"

# --- Fråga ---
printf "\n${GUL}Töm papperskorgen? Det går INTE att ångra.${NOLL}\n"
printf "  ${FET}ja${NOLL}   töm hela papperskorgen\n"
printf "  ${FET}0${NOLL}    avbryt, ändra inget\n"
read -r -p "Ditt val: " SVAR
if [ "$SVAR" != "ja" ]; then
  printf "\n${GRA}Inget ändrat.${NOLL}\n\n"
  exit 0
fi

printf "\n${ROD}Säker? %s försvinner för alltid.${NOLL} Skriv ${FET}ja${NOLL} igen: " "$(lasbar "${TOTAL:-0}")"
read -r SVAR2
if [ "$SVAR2" != "ja" ]; then
  printf "\n${GRA}Inget ändrat.${NOLL}\n\n"
  exit 0
fi

# Låt Finder tömma, precis som när du väljer Töm papperskorgen själv.
# Macen kan fråga om Terminal (eller CoreCare) får styra Finder: klicka OK.
if osascript -e 'tell application "Finder" to empty trash' >/dev/null 2>&1; then
  printf "\n${GRON}✔ Klart! Ungefär %s frigjort.${NOLL}\n\n" "$(lasbar "${TOTAL:-0}")"
else
  printf "\n${GUL}Kunde inte tömma. Fick Finder styras? Töm annars själv: högerklicka på papperskorgen i Dock.${NOLL}\n\n"
  exit 1
fi
