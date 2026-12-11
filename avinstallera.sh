#!/bin/bash
# ==========================================================
#  Amandas avinstallerare  (MacVård, Etapp 2)
#  Hittar en app och allt den lämnar efter sig:
#  inställningar, cache, bakgrundsprogram och behörigheter.
#
#  1. Skriptet VISAR först allt det hittar.
#  2. Det flyttar till papperskorgen BARA om du skriver ja.
#  3. Papperskorgen går att ångra (högerklick > Lägg tillbaka).
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/avinstallera.sh
#     bash ~/Documents/07_Kodprojekt/MacVard/avinstallera.sh cleanmymac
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

# Ställen där appar brukar lämna rester
STALLEN=(
  "/Applications"
  "$HOME/Applications"
  "$HOME/Library/Application Support"
  "$HOME/Library/Caches"
  "$HOME/Library/Preferences"
  "$HOME/Library/Containers"
  "$HOME/Library/Group Containers"
  "$HOME/Library/Saved Application State"
  "$HOME/Library/Logs"
  "$HOME/Library/LaunchAgents"
  "$HOME/Library/HTTPStorages"
  "$HOME/Library/WebKit"
  "$HOME/Library/Cookies"
  "/Library/Application Support"
  "/Library/Caches"
  "/Library/Preferences"
  "/Library/LaunchAgents"
  "/Library/LaunchDaemons"
  "/Library/PrivilegedHelperTools"
  "/Library/Logs"
)

printf "\n${FET}🧹 Avinstallera helt${NOLL}\n"

# --- 1. Vad ska bort? ---
SOK="$1"
if [ -z "$SOK" ]; then
  printf "\nSkriv namnet på appen, eller företaget. ${GRA}Exempel: cleanmymac, adobe, grammarly${NOLL}\n"
  read -r -p "Namn: " SOK
fi
SOK=$(echo "$SOK" | tr -d '/*?"')
if [ ${#SOK} -lt 4 ]; then
  printf "${GUL}Skriv minst 4 bokstäver, annars hittar skriptet för mycket.${NOLL}\n\n"
  exit 1
fi

# --- 2. Hitta appens id (t.ex. com.macpaw.CleanMyMac5) ---
ORD=("$SOK")
APP_IDN=()
while IFS= read -r APP; do
  ID=$(defaults read "$APP/Contents/Info" CFBundleIdentifier 2>/dev/null)
  if [ -n "$ID" ]; then
    APP_IDN+=("$ID")
    ORD+=("$ID")
  fi
done < <(find /Applications "$HOME/Applications" -maxdepth 1 -iname "*$SOK*.app" 2>/dev/null)

# --- 3. Leta efter rester ---
printf "\n${GRA}Letar efter \"%s\"...${NOLL}\n" "$SOK"
HITTAT=()
for STALLE in "${STALLEN[@]}"; do
  [ -d "$STALLE" ] || continue
  for O in "${ORD[@]}"; do
    while IFS= read -r FIL; do
      NAMN=$(basename "$FIL")
      [[ "$NAMN" == com.apple.* ]] && continue      # rör aldrig Apples egna filer
      # Hoppa över dubbletter
      DUBBEL=0
      for F in "${HITTAT[@]}"; do [ "$F" = "$FIL" ] && DUBBEL=1 && break; done
      [ $DUBBEL -eq 0 ] && HITTAT+=("$FIL")
    done < <(find "$STALLE" -mindepth 1 -maxdepth 1 -iname "*$O*" 2>/dev/null)
  done
done

if [ ${#HITTAT[@]} -eq 0 ]; then
  printf "  ${GRON}✔${NOLL}  Hittade inget som heter \"%s\". Macen är redan ren.\n\n" "$SOK"
  exit 0
fi

# --- 4. Visa allt ---
printf "\n${FET}Det här hittade jag:${NOLL}\n"
SUMMA=0
NR=0
for FIL in "${HITTAT[@]}"; do
  NR=$((NR+1))
  KB=$(du -sk "$FIL" 2>/dev/null | awk '{print $1}')
  KB=${KB:-0}
  SUMMA=$((SUMMA+KB))
  printf "  ${FET}%2d${NOLL}  %-8s  %s\n" "$NR" "$(lasbar "$KB")" "$(kort "$FIL")"
done
printf "  ${GRA}Totalt: %s${NOLL}\n" "$(lasbar "$SUMMA")"
if [ ${#APP_IDN[@]} -gt 0 ]; then
  printf "\n${GRA}Appens id: %s${NOLL}\n" "${APP_IDN[*]}"
fi

printf "\n${GUL}Kolla listan noga.${NOLL} Ser du något som inte hör till appen? Hoppa över det numret.\n"
printf "${GRA}Filer i /Library kräver ditt lösenord. Macen kan fråga om Finder får styras: klicka OK.${NOLL}\n"

# --- 5. Fråga ---
printf "\n  ${FET}ja${NOLL}       flytta ALLT till papperskorgen\n"
printf "  ${FET}1 3 5${NOLL}    flytta bara de numren\n"
printf "  ${FET}0${NOLL}        avbryt, ändra inget\n"
read -r -p "Ditt val: " SVAR

VALDA=()
if [ "$SVAR" = "ja" ]; then
  VALDA=("${HITTAT[@]}")
elif [ -z "$SVAR" ] || [ "$SVAR" = "0" ]; then
  printf "\n${GRA}Inget ändrat.${NOLL}\n\n"
  exit 0
else
  for N in $SVAR; do
    if [[ "$N" =~ ^[0-9]+$ ]] && [ "$N" -ge 1 ] && [ "$N" -le ${#HITTAT[@]} ]; then
      VALDA+=("${HITTAT[$((N-1))]}")
    else
      printf "${GUL}Hoppar över \"%s\": det numret finns inte.${NOLL}\n" "$N"
    fi
  done
  [ ${#VALDA[@]} -eq 0 ] && { printf "\n${GRA}Inget ändrat.${NOLL}\n\n"; exit 0; }
  printf "\nDu valde %d saker. Skriv ${FET}ja${NOLL} för att flytta dem till papperskorgen.\n" "${#VALDA[@]}"
  read -r -p "Säker? " SAKER
  [ "$SAKER" = "ja" ] || { printf "\n${GRA}Inget ändrat.${NOLL}\n\n"; exit 0; }
fi

# --- 6. Stäng appen om den är igång ---
for APP in "${VALDA[@]}"; do
  if [[ "$APP" == *.app ]]; then
    osascript -e "quit app \"$(basename "$APP" .app)\"" 2>/dev/null
  fi
done

# --- 7. Flytta till papperskorgen via Finder (då går det att ångra) ---
OK=0; MISS=0
for FIL in "${VALDA[@]}"; do
  # Stoppa bakgrundsprogram först
  if [[ "$FIL" == *"/LaunchAgents/"*.plist ]]; then
    launchctl bootout "gui/$(id -u)" "$FIL" 2>/dev/null
  fi
  if osascript -e 'on run argv' \
               -e 'tell application "Finder" to delete (POSIX file (item 1 of argv) as alias)' \
               -e 'end run' "$FIL" >/dev/null 2>&1; then
    OK=$((OK+1))
    printf "  ${GRON}✔${NOLL}  %s\n" "$(kort "$FIL")"
  else
    MISS=$((MISS+1))
    printf "  ${ROD}✘${NOLL}  %s ${GRA}(gick inte, ta bort i Finder)${NOLL}\n" "$(kort "$FIL")"
  fi
done

# --- 8. Rensa appens behörigheter (kamera, mikrofon och så vidare) ---
if [ ${#APP_IDN[@]} -gt 0 ]; then
  printf "\nVill du också ta bort appens behörigheter? ${GRA}(kamera, mikrofon, hela disken...)${NOLL}\n"
  read -r -p "Skriv ja: " TCC
  if [ "$TCC" = "ja" ]; then
    for ID in "${APP_IDN[@]}"; do
      tccutil reset All "$ID" >/dev/null 2>&1 \
        && printf "  ${GRON}✔${NOLL}  Behörigheter borttagna för %s\n" "$ID" \
        || printf "  ${GUL}ℹ${NOLL}  Kunde inte ta bort för %s. Gör det i Systeminställningar > Integritet och säkerhet.\n" "$ID"
    done
  fi
fi

printf "\n${FET}Klart:${NOLL} %d flyttade till papperskorgen" "$OK"
[ $MISS -gt 0 ] && printf ", %d gick inte" "$MISS"
printf ".\n${GRA}Ångra: öppna papperskorgen, högerklicka och välj Lägg tillbaka.\n"
printf "Töm papperskorgen först när allt fungerar som vanligt. Starta gärna om Macen.${NOLL}\n\n"
