#!/bin/bash
# ==========================================================
#  Amandas cachestädare för Mac
#
#  Cache = tillfälliga filer som appar och webbläsare sparar
#  för att gå snabbare. De byggs upp igen automatiskt,
#  så de är säkra att ta bort. Men de kan ta mycket plats
#  och innehålla spår av vad du gjort.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/cachestad.sh            (visar bara, raderar inget)
#     bash ~/Documents/07_Kodprojekt/MacVard/cachestad.sh --rensa    (frågar och raderar sedan)
# ==========================================================

# --- Färger ---
GRON="\033[32m"
GUL="\033[33m"
ROD="\033[31m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

RENSA=false
if [ "$1" = "--rensa" ]; then
  RENSA=true
fi

CACHE_MAPP="$HOME/Library/Caches"
APP_MAPP="$HOME/Library/Application Support"

# Gör om storlek i kilobyte till något läsbart (MB eller GB)
lasbar() {
  awk -v kb="$1" 'BEGIN {
    if (kb >= 1048576) printf "%.1f GB", kb/1048576;
    else if (kb >= 1024) printf "%.0f MB", kb/1024;
    else printf "%d KB", kb }'
}

# Storlek på en mapp i kilobyte
storlek_kb() {
  du -sk "$1" 2>/dev/null | awk '{print $1}'
}

printf "\n${FET}🧹 Cachestädare${NOLL}\n"
if [ "$RENSA" = true ]; then
  printf "${GUL}Läge: rensa (du får frågan innan något raderas)${NOLL}\n"
else
  printf "${GRA}Läge: bara visa. Inget raderas.${NOLL}\n"
fi

# ----------------------------------------------------------
printf "\n${FET}1. Appars cache${NOLL} ${GRA}(~/Library/Caches)${NOLL}\n"
# ----------------------------------------------------------
APP_TOTAL=$(storlek_kb "$CACHE_MAPP")
printf "  Totalt: ${FET}%s${NOLL}\n" "$(lasbar "${APP_TOTAL:-0}")"
printf "  ${GRA}De 10 största:${NOLL}\n"
du -sk "$CACHE_MAPP"/* 2>/dev/null | sort -rn | head -10 | while read -r KB MAPP; do
  printf "     %8s  %s\n" "$(lasbar "$KB")" "$(basename "$MAPP")"
done

# ----------------------------------------------------------
printf "\n${FET}2. Webbläsarnas cache${NOLL}\n"
# ----------------------------------------------------------
# Chromium-webbläsare (Dia, Chrome, Brave, Edge) sparar cache i mappar
# som heter "Cache", "Code Cache" och "GPUCache" inne i varje profil.
WEBB_LISTA=$(mktemp)
find "$APP_MAPP" -maxdepth 6 -type d \( -name "Cache" -o -name "Code Cache" -o -name "GPUCache" \) 2>/dev/null \
  | grep -E "Dia|Chrome|Brave|Edge|Arc" > "$WEBB_LISTA"

WEBB_TOTAL=0
if [ -s "$WEBB_LISTA" ]; then
  while read -r MAPP; do
    KB=$(storlek_kb "$MAPP")
    KB=${KB:-0}
    WEBB_TOTAL=$((WEBB_TOTAL + KB))
    # Visa en kortare sökväg, t.ex. "Dia/User Data/Default/Cache"
    KORT=${MAPP#"$APP_MAPP/"}
    printf "     %8s  %s\n" "$(lasbar "$KB")" "$KORT"
  done < "$WEBB_LISTA"
  printf "  Totalt: ${FET}%s${NOLL}\n" "$(lasbar "$WEBB_TOTAL")"
else
  printf "  ${GRA}Hittade ingen webbläsarcache.${NOLL}\n"
fi

# ----------------------------------------------------------
printf "\n${FET}3. Bra att veta${NOLL} ${GRA}(raderas inte av skriptet)${NOLL}\n"
# ----------------------------------------------------------
PAPPER=$(storlek_kb "$HOME/.Trash")
HAMTADE=$(storlek_kb "$HOME/Downloads")
printf "     %8s  Papperskorgen\n" "$(lasbar "${PAPPER:-0}")"
printf "     %8s  Hämtade filer\n" "$(lasbar "${HAMTADE:-0}")"

SUMMA=$(( ${APP_TOTAL:-0} + WEBB_TOTAL ))
printf "\n${FET}Cache som kan rensas: %s${NOLL}\n" "$(lasbar "$SUMMA")"

# ----------------------------------------------------------
#  Bara visa? Då är vi klara.
# ----------------------------------------------------------
if [ "$RENSA" = false ]; then
  printf "\n${GRA}Vill du rensa? Kör: bash %s --rensa${NOLL}\n\n" "$0"
  rm -f "$WEBB_LISTA"
  exit 0
fi

# ----------------------------------------------------------
#  Rensa
# ----------------------------------------------------------

# Varna om webbläsare är öppna (deras cache används just nu)
OPPNA=""
for APP in Dia "Google Chrome" "Brave Browser" "Microsoft Edge" Arc; do
  if pgrep -x "$APP" >/dev/null 2>&1; then
    OPPNA="$OPPNA $APP,"
  fi
done
if [ -n "$OPPNA" ]; then
  printf "\n${ROD}Stäng först:%s${NOLL}\n" "${OPPNA%,}"
  printf "${GRA}Webbläsare som är öppna använder sin cache. Stäng dem (Cmd + Q) och kör igen.${NOLL}\n\n"
  rm -f "$WEBB_LISTA"
  exit 1
fi

printf "\n${GUL}Tips: stäng gärna andra appar också innan du rensar.${NOLL}\n"
printf "Radera %s cache? Skriv ${FET}ja${NOLL} och tryck Enter: " "$(lasbar "$SUMMA")"
read -r SVAR
if [ "$SVAR" != "ja" ]; then
  printf "${GRA}Avbrutet. Inget raderades.${NOLL}\n\n"
  rm -f "$WEBB_LISTA"
  exit 0
fi

# Radera INNEHÅLLET i varje cachemapp, men låt mapparna finnas kvar.
# Vissa systemmappar är skyddade av macOS; de hoppas över tyst.
for MAPP in "$CACHE_MAPP"/*; do
  [ -d "$MAPP" ] && rm -rf "$MAPP"/* 2>/dev/null
done
while read -r MAPP; do
  [ -d "$MAPP" ] && rm -rf "$MAPP"/* 2>/dev/null
done < "$WEBB_LISTA"
rm -f "$WEBB_LISTA"

EFTER=$(( $(storlek_kb "$CACHE_MAPP") + 0 ))
FRIGJORT=$(( ${APP_TOTAL:-0} - EFTER + WEBB_TOTAL ))
[ "$FRIGJORT" -lt 0 ] && FRIGJORT=0

printf "\n${GRON}✔ Klart! Ungefär %s frigjort.${NOLL}\n" "$(lasbar "$FRIGJORT")"
printf "${GRA}Lite cache blir kvar: skyddade systemfiler och sådant som appar skapar direkt igen. Det är normalt.${NOLL}\n\n"
