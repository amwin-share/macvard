#!/bin/bash
# ==========================================================
#  Amandas autostart-koll  (MacVård, Etapp 2)
#  Visar program som startar automatiskt när Macen startar
#  eller när du loggar in. Apples egna program visas inte.
#
#  Det enda skriptet kan ändra: stänga av dina egna
#  bakgrundsprogram (LaunchAgents i din hemmapp). Det frågar
#  först, och filen flyttas bara undan. Den går att få tillbaka.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/autostart.sh
# ==========================================================

# Visar hemmappen som ~ så att sökvägen blir kortare
kort() { case "$1" in "$HOME"*) printf "~%s" "${1#"$HOME"}" ;; *) printf "%s" "$1" ;; esac; }

GRON="\033[32m"
GUL="\033[33m"
ROD="\033[31m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

MINA="$HOME/Library/LaunchAgents"
AVSTANGDA="$HOME/Library/LaunchAgents-avstangda"
INLOGG="x-apple.systempreferences:com.apple.LoginItems-Settings.extension"

# Kollar om ett bakgrundsprogram är igång just nu
igang() {
  launchctl list 2>/dev/null | awk '{print $3}' | grep -qx "$1"
}

printf "\n${FET}🚀 Autostart${NOLL}\n"

# ----------------------------------------------------------
printf "\n${FET}1. Inloggningsobjekt${NOLL} ${GRA}(appar som öppnas när du loggar in)${NOLL}\n"
APPAR=$(osascript -e 'tell application "System Events" to get the name of every login item' 2>/dev/null)
if [ -z "$APPAR" ]; then
  printf "  ${GRA}Inga hittades, eller Terminalen fick inte fråga System Events.${NOLL}\n"
else
  echo "$APPAR" | tr ',' '\n' | sed 's/^ *//' | while read -r NAMN; do
    printf "  •  %s\n" "$NAMN"
  done
fi

# ----------------------------------------------------------
# Bakgrundsprogram: .plist-filer i tre mappar. com.apple.* hoppas över.
MINA_LISTA=()
visa_mapp() {
  local MAPP="$1" RUBRIK="$2" FORKLARING="$3" EGEN="$4"
  printf "\n${FET}%s${NOLL} ${GRA}%s${NOLL}\n" "$RUBRIK" "$FORKLARING"
  local HITTADE=0
  for FIL in "$MAPP"/*.plist; do
    [ -e "$FIL" ] || continue
    local NAMN
    NAMN=$(basename "$FIL" .plist)
    [[ "$NAMN" == com.apple.* ]] && continue
    HITTADE=1
    local STATUS="${GRA}av${NOLL}"
    igang "$NAMN" && STATUS="${GRON}igång${NOLL}"
    if [ "$EGEN" = "1" ]; then
      MINA_LISTA+=("$FIL")
      printf "  ${FET}%2d${NOLL}  %-45s %b\n" "${#MINA_LISTA[@]}" "$NAMN" "$STATUS"
    else
      printf "  •   %-45s\n" "$NAMN"
    fi
  done
  [ $HITTADE -eq 0 ] && printf "  ${GRON}✔${NOLL}  Inga\n"
}

visa_mapp "$MINA"                 "2. Dina bakgrundsprogram"  "(bara för dig, går att stänga av här)" 1
visa_mapp "/Library/LaunchAgents"  "3. Bakgrundsprogram för alla användare" "(kräver lösenord, stäng av i Systeminställningar)" 0
visa_mapp "/Library/LaunchDaemons" "4. Systemtjänster"        "(körs innan du loggar in, kräver lösenord)" 0

printf "\n${FET}Vad gör jag nu?${NOLL}\n"
printf "  ${GRA}• Känner du inte igen ett namn: googla det innan du gör något.${NOLL}\n"
printf "  ${GRA}• Namnet börjar ofta med företaget, t.ex. com.adobe eller com.google.${NOLL}\n"
printf "  ${GRA}• Rester från appar du har tagit bort kan stängas av.${NOLL}\n"

# --- Meny ---
while true; do
  printf "\n${FET}Vad vill du göra?${NOLL}\n"
  printf "  1  Öppna Inloggningsobjekt i Systeminställningar\n"
  [ ${#MINA_LISTA[@]} -gt 0 ] && printf "  2  Stänga av ett av dina bakgrundsprogram\n"
  printf "  0  Klar\n"
  read -r -p "Välj en siffra: " VAL
  case "$VAL" in
    1) open "$INLOGG" ;;
    2)
      [ ${#MINA_LISTA[@]} -eq 0 ] && continue
      read -r -p "Vilket nummer i listan 2? " NR
      if ! [[ "$NR" =~ ^[0-9]+$ ]] || [ "$NR" -lt 1 ] || [ "$NR" -gt ${#MINA_LISTA[@]} ]; then
        printf "  ${GUL}Det numret finns inte.${NOLL}\n"; continue
      fi
      FIL="${MINA_LISTA[$((NR-1))]}"
      NAMN=$(basename "$FIL" .plist)
      printf "\n  Stänga av ${FET}%s${NOLL}?\n" "$NAMN"
      printf "  ${GRA}Filen flyttas till %s. Den går att flytta tillbaka.${NOLL}\n" "$(kort "$AVSTANGDA")"
      read -r -p "  Skriv ja för att stänga av: " SVAR
      if [ "$SVAR" = "ja" ]; then
        launchctl bootout "gui/$(id -u)" "$FIL" 2>/dev/null
        mkdir -p "$AVSTANGDA"
        if mv "$FIL" "$AVSTANGDA/"; then
          printf "  ${GRON}✔ Avstängd.${NOLL} Ångra: flytta tillbaka filen och starta om Macen.\n"
        else
          printf "  ${ROD}Kunde inte flytta filen.${NOLL}\n"
        fi
      else
        printf "  ${GRA}Inget ändrat.${NOLL}\n"
      fi
      ;;
    0|"") break ;;
    *) printf "  ${GUL}Skriv en siffra från menyn.${NOLL}\n" ;;
  esac
done
