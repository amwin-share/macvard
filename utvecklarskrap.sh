#!/bin/bash
# ==========================================================
#  Amandas utvecklarskräp  (MacVård, Etapp 5)
#  Utvecklarskräp = filer som programmeringsverktyg lämnar
#  efter sig: Xcode-byggen, simulatorer och liknande.
#  De byggs upp igen av sig själva när de behövs.
#
#  1. Skriptet VISAR först vad det hittar och hur stort det är.
#  2. Det rensar BARA om du skriver ja (eller väljer nummer).
#  3. Saker märkta "visar bara" rör skriptet aldrig.
#  Obs: rensade filer raderas direkt, inte till papperskorgen,
#  precis som i cachestädaren. De byggs upp igen.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/utvecklarskrap.sh
# ==========================================================

GRON="\033[32m"
GUL="\033[33m"
ROD="\033[31m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

# Visar hemmappen som ~ så att sökvägen blir kortare
kort() { case "$1" in "$HOME"*) printf "~%s" "${1#"$HOME"}" ;; *) printf "%s" "$1" ;; esac; }

lasbar() {
  awk -v kb="$1" 'BEGIN {
    if (kb >= 1048576) printf "%.1f GB", kb/1048576;
    else if (kb >= 1024) printf "%.0f MB", kb/1024;
    else printf "%d KB", kb }'
}

storlek_kb() { du -sk "$1" 2>/dev/null | awk '{print $1}'; }

DEV="$HOME/Library/Developer"
KOD="$HOME/Documents"          # här letar skriptet efter dina kodprojekt

# Listan med allt som hittas. Samma nummer i alla fyra listor.
NAMN=()      # vad det är
VAG=()       # mappen (eller "SIM" för simulatorer)
KB=()        # storlek i kilobyte
SAKER=()     # 1 = säkert att rensa, 0 = visar bara

# Lägger till en mapp i listan om den finns och inte är tom
lagg_till() {
  local namn="$1" vag="$2" saker="$3"
  [ -d "$vag" ] || return
  local kb
  kb=$(storlek_kb "$vag")
  [ "${kb:-0}" -gt 0 ] || return
  NAMN+=("$namn"); VAG+=("$vag"); KB+=("$kb"); SAKER+=("$saker")
}

printf "\n${FET}🧰 Utvecklarskräp${NOLL}\n"
printf "${GRA}Letar efter filer som programmeringsverktyg lämnar efter sig...${NOLL}\n"

# --- 1. Xcode ---
lagg_till "Xcode: byggfiler (DerivedData)"          "$DEV/Xcode/DerivedData" 1
for SYS in iOS watchOS tvOS visionOS macOS; do
  lagg_till "Xcode: stöd för $SYS-enheter"           "$DEV/Xcode/$SYS DeviceSupport" 1
done
lagg_till "Simulatorer: cache"                       "$DEV/CoreSimulator/Caches" 1
lagg_till "Xcode: arkiv (färdiga appversioner)"      "$DEV/Xcode/Archives" 0

# --- 2. Simulatorer som inte går att använda längre ---
# Det är simulatorer för gamla iOS-versioner som inte finns kvar i Xcode.
# Vi frågar bara xcrun om Xcode-verktygen redan finns, annars kan macOS
# vilja installera dem.
if xcode-select -p >/dev/null 2>&1 && [ -d "$DEV/CoreSimulator/Devices" ]; then
  SIM_KB=0
  for ID in $(xcrun simctl list devices unavailable 2>/dev/null | grep -oE '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}'); do
    S=$(storlek_kb "$DEV/CoreSimulator/Devices/$ID")
    SIM_KB=$((SIM_KB + ${S:-0}))
  done
  if [ "$SIM_KB" -gt 0 ]; then
    NAMN+=("Simulatorer som inte går att använda längre"); VAG+=("SIM"); KB+=("$SIM_KB"); SAKER+=(1)
  fi
fi

# --- 3. Andra verktyg ---
lagg_till "npm: cache för JavaScript-paket"          "$HOME/.npm/_cacache" 1
lagg_till "Gradle: cache (Java och Android)"         "$HOME/.gradle/caches" 1

# --- 4. Dina kodprojekt ---
# .build = Swift-byggen (som CoreCare/.build). Säkra; byggs om nästa gång.
# node_modules = JavaScript-paket. Visas bara: de måste installeras om.
while IFS= read -r MAPP; do
  lagg_till "Swift-bygge i $(basename "$(dirname "$MAPP")")" "$MAPP" 1
done < <(find "$KOD" -maxdepth 5 -type d -name ".build" -prune 2>/dev/null)
while IFS= read -r MAPP; do
  lagg_till "JavaScript-paket i $(basename "$(dirname "$MAPP")")" "$MAPP" 0
done < <(find "$KOD" -maxdepth 5 -type d -name "node_modules" -prune 2>/dev/null)

# --- Visa listan ---
if [ ${#NAMN[@]} -eq 0 ]; then
  printf "\n${GRON}Hittade inget utvecklarskräp. Snyggt!${NOLL}\n\n"
  exit 0
fi

printf "\n${FET}Det här hittade jag:${NOLL}\n\n"
SUMMA=0
for i in "${!NAMN[@]}"; do
  N=$((i + 1))
  if [ "${SAKER[$i]}" = 1 ]; then
    MARK="${GRON}säker att rensa${NOLL}"
    SUMMA=$((SUMMA + KB[i]))
  else
    MARK="${GRA}visar bara${NOLL}"
  fi
  printf "  ${FET}%2d${NOLL}  %8s  %s  ${GRA}·${NOLL} %b\n" "$N" "$(lasbar "${KB[$i]}")" "${NAMN[$i]}" "$MARK"
  if [ "${VAG[$i]}" = "SIM" ]; then
    printf "                ${GRA}%s${NOLL}\n" "rensas med: xcrun simctl delete unavailable"
  else
    printf "                ${GRA}%s${NOLL}\n" "$(kort "${VAG[$i]}")"
  fi
done

printf "\n${FET}Kan rensas säkert: %s${NOLL}\n" "$(lasbar "$SUMMA")"
printf "${GRA}Arkiv och JavaScript-paket rör jag inte. Ta bort dem själv i Finder om du vill.${NOLL}\n"

if [ "$SUMMA" -eq 0 ]; then
  printf "\n${GRA}Inget att rensa. Inget ändrat.${NOLL}\n\n"
  exit 0
fi

# --- Fråga ---
printf "\n  ${FET}ja${NOLL}       rensa ALLT som är säkert\n"
printf "  ${FET}1 3${NOLL}      rensa bara de numren\n"
printf "  ${FET}0${NOLL}        avbryt, ändra inget\n"
read -r -p "Ditt val: " SVAR

VALDA=()
if [ "$SVAR" = "ja" ]; then
  for i in "${!NAMN[@]}"; do
    [ "${SAKER[$i]}" = 1 ] && VALDA+=("$i")
  done
elif [ -z "$SVAR" ] || [ "$SVAR" = "0" ]; then
  printf "\n${GRA}Inget ändrat.${NOLL}\n\n"
  exit 0
else
  for N in $SVAR; do
    if [[ "$N" =~ ^[0-9]+$ ]] && [ "$N" -ge 1 ] && [ "$N" -le ${#NAMN[@]} ]; then
      if [ "${SAKER[$((N-1))]}" = 1 ]; then
        VALDA+=("$((N-1))")
      else
        printf "${GUL}Hoppar över %s: den visar jag bara.${NOLL}\n" "$N"
      fi
    else
      printf "${GUL}Hoppar över \"%s\": det numret finns inte.${NOLL}\n" "$N"
    fi
  done
  [ ${#VALDA[@]} -eq 0 ] && { printf "\n${GRA}Inget ändrat.${NOLL}\n\n"; exit 0; }
  printf "\nDu valde %d saker. Skriv ${FET}ja${NOLL} för att rensa dem.\n" "${#VALDA[@]}"
  read -r -p "Säker? " SAKER_SVAR
  [ "$SAKER_SVAR" = "ja" ] || { printf "\n${GRA}Inget ändrat.${NOLL}\n\n"; exit 0; }
fi

# --- Stoppa om Xcode eller Simulator är öppna ---
OPPNA=""
for APP in Xcode Simulator; do
  pgrep -x "$APP" >/dev/null 2>&1 && OPPNA="$OPPNA $APP,"
done
if [ -n "$OPPNA" ]; then
  printf "\n${ROD}Stäng först:%s${NOLL}\n" "${OPPNA%,}"
  printf "${GRA}De använder filerna just nu. Stäng (Cmd + Q) och kör igen. Inget ändrat.${NOLL}\n\n"
  exit 1
fi

# --- Rensa ---
FRIGJORT=0
for i in "${VALDA[@]}"; do
  if [ "${VAG[$i]}" = "SIM" ]; then
    xcrun simctl delete unavailable 2>/dev/null
  else
    # Radera innehållet, men låt själva mappen finnas kvar
    rm -rf "${VAG[$i]:?}"/* "${VAG[$i]:?}"/.[!.]* 2>/dev/null
  fi
  FRIGJORT=$((FRIGJORT + KB[i]))
  printf "  ${GRON}✔${NOLL} %s\n" "${NAMN[$i]}"
done

printf "\n${GRON}✔ Klart! Ungefär %s frigjort.${NOLL}\n" "$(lasbar "$FRIGJORT")"
printf "${GRA}Nästa gång du bygger i Xcode eller Swift tar det lite längre tid. Det är normalt.${NOLL}\n\n"
