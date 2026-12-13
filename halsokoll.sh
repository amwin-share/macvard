#!/bin/bash
# ==========================================================
#  Amandas hälsokoll  (MacVård, Etapp 5)
#  Kollar hur Macen mår: batteriet, disken, säkerhetskopian
#  (Time Machine) och hur länge sedan Macen startades om.
#  Skriptet ÄNDRAR INGENTING; det bara läser och visar.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/halsokoll.sh
# ==========================================================

GRON="\033[32m"
GUL="\033[33m"
ROD="\033[31m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

TM_INST="x-apple.systempreferences:com.apple.Time-Machine-Settings.extension"
BATT_INST="x-apple.systempreferences:com.apple.Battery-Settings.extension"

bra()  { printf "  ${GRON}✔${NOLL} %b\n" "$1"; }
kolla(){ printf "  ${GUL}!${NOLL} %b\n" "$1"; }
fel()  { printf "  ${ROD}✘${NOLL} %b\n" "$1"; }
info() { printf "    ${GRA}%b${NOLL}\n" "$1"; }

# Hur många dagar sedan ett datum (ÅÅÅÅ-MM-DD) var
dagar_sedan() {
  local d
  d=$(date -j -f "%Y-%m-%d" "$1" +%s 2>/dev/null) || return 1
  echo $(( ( $(date +%s) - d ) / 86400 ))
}

printf "\n${FET}🩺 Hälsokoll${NOLL}\n"
printf "${GRA}Läser bara. Inget ändras.${NOLL}\n"

# ----------------------------------------------------------
printf "\n${FET}1. Batteri${NOLL}\n"
# ----------------------------------------------------------
BATT=$(system_profiler SPPowerDataType 2>/dev/null)
CYKLER=$(echo "$BATT" | awk -F': ' '/Cycle Count/ {print $2; exit}')
SKICK=$(echo "$BATT"  | awk -F': ' '/Condition/ {print $2; exit}')
KAPACITET=$(echo "$BATT" | awk -F': ' '/Maximum Capacity/ {gsub("%","",$2); print $2; exit}')

if [ -z "$CYKLER" ] && [ -z "$SKICK" ]; then
  info "Hittade inget batteri. Det är normalt på en stationär Mac."
else
  NU=$(pmset -g batt 2>/dev/null | grep -oE '[0-9]+%' | head -1)
  [ -n "$NU" ] && info "Laddat just nu: $NU"

  if [ -n "$KAPACITET" ]; then
    if [ "$KAPACITET" -ge 80 ]; then
      bra "Maxkapacitet: ${FET}$KAPACITET %${NOLL} ${GRA}(som ny = 100 %)${NOLL}"
    else
      kolla "Maxkapacitet: ${FET}$KAPACITET %${NOLL}. Under 80 % räknar Apple batteriet som slitet."
    fi
  fi

  if [ -n "$CYKLER" ]; then
    if [ "$CYKLER" -lt 1000 ]; then
      bra "Laddcykler: ${FET}$CYKLER${NOLL} ${GRA}(Apple räknar med minst 1000)${NOLL}"
    else
      kolla "Laddcykler: ${FET}$CYKLER${NOLL}. Över 1000: batteriet kan börja bli slitet."
    fi
  fi

  case "$SKICK" in
    "")      ;;
    Normal)  bra "Skick: Normalt" ;;
    *)       kolla "Skick: ${FET}$SKICK${NOLL}. Apple föreslår service. Se Systeminställningar > Batteri." ;;
  esac
  info "En laddcykel = 100 % totalt, till exempel två gånger 50 %."
fi

# ----------------------------------------------------------
printf "\n${FET}2. Disken${NOLL}\n"
# ----------------------------------------------------------
SMART=$(diskutil info disk0 2>/dev/null | awk -F': *' '/SMART Status/ {print $2; exit}')
case "$SMART" in
  Verified) bra "Diskens självtest (SMART): OK" ;;
  "")       info "Kunde inte läsa diskens självtest." ;;
  *)        fel "Diskens självtest (SMART): ${FET}$SMART${NOLL}. Gör en säkerhetskopia nu och kontakta Apple." ;;
esac

LEDIG=$(df -k / 2>/dev/null | awk 'NR==2 {print int($4/1048576)}')
TOTAL=$(df -k / 2>/dev/null | awk 'NR==2 {print int($2/1048576)}')
if [ -n "$LEDIG" ] && [ -n "$TOTAL" ] && [ "$TOTAL" -gt 0 ]; then
  PROCENT=$(( LEDIG * 100 / TOTAL ))
  if [ "$PROCENT" -ge 15 ]; then
    bra "Ledigt: ${FET}$LEDIG GB${NOLL} av $TOTAL GB ($PROCENT %)"
  else
    kolla "Ledigt: ${FET}$LEDIG GB${NOLL} av $TOTAL GB ($PROCENT %). Under 15 % kan Macen bli seg."
  fi
fi

# ----------------------------------------------------------
printf "\n${FET}3. Säkerhetskopia (Time Machine)${NOLL}\n"
# ----------------------------------------------------------
if tmutil destinationinfo 2>/dev/null | grep -q "No destinations configured"; then
  fel "Time Machine är inte inställt. Du har ingen säkerhetskopia."
  info "Koppla in en extern disk och välj den i Time Machine-inställningarna."
else
  SENAST=$(tmutil latestbackup 2>/dev/null | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | tail -1)
  if [ -n "$SENAST" ]; then
    DAGAR=$(dagar_sedan "$SENAST")
    if [ -z "$DAGAR" ]; then
      info "Senaste säkerhetskopian: $SENAST"
    elif [ "$DAGAR" -le 7 ]; then
      bra "Senaste säkerhetskopian: ${FET}$SENAST${NOLL} ${GRA}($DAGAR dagar sedan)${NOLL}"
    else
      kolla "Senaste säkerhetskopian: ${FET}$SENAST${NOLL}, för ${FET}$DAGAR dagar${NOLL} sedan. Koppla in disken snart."
    fi
  else
    kolla "Hittar inte senaste säkerhetskopian."
    info "Disken är kanske inte inkopplad, eller så behöver Terminal (eller CoreCare) Full skivåtkomst."
    info "Datumet syns också i Time Machine-inställningarna (val 1 nedan)."
  fi
fi

# ----------------------------------------------------------
printf "\n${FET}4. Omstart${NOLL}\n"
# ----------------------------------------------------------
START=$(sysctl -n kern.boottime 2>/dev/null | awk -F'[ ,]+' '{print $4}')
if [ -n "$START" ]; then
  DAGAR=$(( ( $(date +%s) - START ) / 86400 ))
  if [ "$DAGAR" -le 14 ]; then
    bra "Omstartad för ${FET}$DAGAR dagar${NOLL} sedan."
  else
    kolla "Omstartad för ${FET}$DAGAR dagar${NOLL} sedan. Starta om ibland: då blir uppdateringar klara och minnet rensas."
  fi
fi

# ----------------------------------------------------------
#  Meny: öppna rätt sida i Systeminställningar (ändrar inget)
# ----------------------------------------------------------
while true; do
  printf "\n${FET}Öppna en sida i Systeminställningar?${NOLL}\n"
  printf "  1 Time Machine   2 Batteri   0 Klar\n"
  read -r -p "Välj en siffra: " VAL
  case "$VAL" in
    1) open "$TM_INST" ;;
    2) open "$BATT_INST" ;;
    0|"") printf "\n"; exit 0 ;;
    *) printf "${GUL}Skriv 1, 2 eller 0.${NOLL}\n" ;;
  esac
done
