#!/bin/bash
# ==========================================================
#  Amandas MacVård  (meny)
#  Samlar alla MacVård-verktyg i en meny.
#  Du väljer med en siffra och trycker Enter.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/macvard.sh
#
#  Menyn själv ändrar ingenting. Bara val 4, 6, 7, 8 och 10 kan ändra
#  något, och då frågar skriptet dig först.
# ==========================================================

GRON="\033[32m"
GUL="\033[33m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

# Mappen där macvard.sh ligger. Där ska de andra skripten också ligga.
MAPP="$(cd "$(dirname "$0")" && pwd)"

# Kör ett skript i samma mapp. Säger till om filen saknas.
kor() {
  local FIL="$MAPP/$1"
  shift
  if [ ! -f "$FIL" ]; then
    printf "\n${GUL}Hittar inte %s i %s${NOLL}\n" "$(basename "$FIL")" "$MAPP"
    return
  fi
  bash "$FIL" "$@"
}

# Väntar på Enter så att du hinner läsa innan menyn kommer tillbaka
vanta() {
  printf "\n${GRA}Tryck Enter för att gå tillbaka till menyn.${NOLL}"
  read -r _
}

while true; do
  clear
  printf "${FET}🛠️  Amandas MacVård${NOLL}\n"
  printf "${GRA}macOS %s${NOLL}\n\n" "$(sw_vers -productVersion 2>/dev/null)"
  printf "  ${FET}1${NOLL}  Säkerhetskoll        ${GRA}(visar bara)${NOLL}\n"
  printf "  ${FET}2${NOLL}  Behörighetskoll      ${GRA}(visar bara)${NOLL}\n"
  printf "  ${FET}3${NOLL}  Cache: visa storlek  ${GRA}(visar bara)${NOLL}\n"
  printf "  ${FET}4${NOLL}  Cache: rensa         ${GUL}(frågar innan något raderas)${NOLL}\n"
  printf "  ${FET}5${NOLL}  Stora filer          ${GRA}(visar bara)${NOLL}\n"
  printf "  ${FET}6${NOLL}  Autostart            ${GUL}(frågar innan något stängs av)${NOLL}\n"
  printf "  ${FET}7${NOLL}  Avinstallera helt    ${GUL}(visar först, frågar innan något flyttas)${NOLL}\n"
  printf "  ${FET}8${NOLL}  Utvecklarskräp       ${GUL}(visar först, frågar innan något rensas)${NOLL}\n"
  printf "  ${FET}9${NOLL}  Hälsokoll            ${GRA}(visar bara)${NOLL}\n"
  printf " ${FET}10${NOLL}  Papperskorgen        ${GUL}(visar först, frågar två gånger innan den töms)${NOLL}\n"
  printf "  ${FET}0${NOLL}  Avsluta\n\n"
  read -r -p "Välj en siffra: " VAL

  case "$VAL" in
    1) kor sakerhetskoll.sh; vanta ;;
    2) kor behorigheter.sh ;;          # har en egen meny som avslutas med 0
    3) kor cachestad.sh; vanta ;;
    4) kor cachestad.sh --rensa; vanta ;;
    5) kor storafiler.sh; vanta ;;
    6) kor autostart.sh; vanta ;;
    7) kor avinstallera.sh; vanta ;;
    8) kor utvecklarskrap.sh; vanta ;;
    9) kor halsokoll.sh ;;             # har en egen meny som avslutas med 0
    10) kor papperskorg.sh; vanta ;;
    0|q|Q) printf "\n${GRON}Hej då! Bra jobbat med Macen. 👋${NOLL}\n\n"; exit 0 ;;
    *) printf "\n${GUL}Skriv en siffra från 0 till 10.${NOLL}\n"; sleep 1.5 ;;
  esac
done
