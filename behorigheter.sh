#!/bin/bash
# ==========================================================
#  Amandas behörighetskoll för Mac  (version 2, december 2026)
#  Visar vilka appar som har tillgång till kamera, mikrofon,
#  skärmen, tangentbordet och hela disken.
#  Skriptet ÄNDRAR INGENTING; det bara läser och visar.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/behorigheter.sh
#
#  Nytt i version 2:
#   • Fungerar på nya macOS, där listan för kamera och mikrofon
#     har flyttats till en låst plats.
#   • Visar din macOS-version och det riktiga felet.
#   • Kan öppna rätt sida i Systeminställningar åt dig.
# ==========================================================

GRON="\033[32m"
GUL="\033[33m"
ROD="\033[31m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

# macOS sparar behörigheter i databaser som heter TCC.db
# (TCC = Transparency, Consent and Control).
ANVANDAR_DB="$HOME/Library/Application Support/com.apple.TCC/TCC.db"
SYSTEM_DB="/Library/Application Support/com.apple.TCC/TCC.db"

# Adresser till sidorna i Systeminställningar
INST="x-apple.systempreferences:com.apple.preference.security"

printf "\n${FET}🔐 Behörighetskoll${NOLL}\n"
printf "${GRA}macOS %s  ·  app: %s${NOLL}\n" "$(sw_vers -productVersion 2>/dev/null)" "${TERM_PROGRAM:-okänd}"

# --- Testa om en databas går att läsa. Sparar felet i FEL. ---
kan_lasa() {
  local DB="$1"
  if [ ! -e "$DB" ]; then
    FEL="finns inte på din macOS-version"
    return 1
  fi
  # Läser en riktig tabell. "SELECT 1" räcker inte, den läser inte filen.
  FEL=$(sqlite3 "$DB" "SELECT count(*) FROM access;" 2>&1 >/dev/null)
  [ -z "$FEL" ]
}

kan_lasa "$ANVANDAR_DB" && ANV_OK=1 || { ANV_OK=0; ANV_FEL="$FEL"; }
kan_lasa "$SYSTEM_DB"   && SYS_OK=1 || { SYS_OK=0; SYS_FEL="$FEL"; }

if [ $SYS_OK -eq 0 ]; then
  printf "\n${GUL}Terminalen kan inte läsa systemets lista.${NOLL}\n"
  printf "${GRA}Fel: %s${NOLL}\n\n" "$SYS_FEL"
  printf "Om du inte redan har gjort det (ca 2 min):\n"
  printf "  1. Öppna ${FET}Systeminställningar > Integritet och säkerhet > Full skivåtkomst${NOLL}\n"
  printf "  2. Slå på ${FET}Terminal${NOLL}\n"
  printf "  3. Stäng Terminalen helt (Cmd + Q), öppna den igen och kör skriptet igen\n"
  printf "${GRA}Skriptet fortsätter ändå och visar var du kan kolla själv.${NOLL}\n"
fi

# Gör om ett app-id (t.ex. "us.zoom.xos") till ett namn (t.ex. "zoom.us")
appnamn() {
  local ID="$1"
  if [[ "$ID" == /* ]]; then
    basename "$ID"
    return
  fi
  local SOKVAG
  SOKVAG=$(mdfind "kMDItemCFBundleIdentifier == '$ID'" 2>/dev/null | head -1)
  if [ -n "$SOKVAG" ]; then
    printf "%s ${GRA}(%s)${NOLL}" "$(basename "$SOKVAG" .app)" "$ID"
  else
    echo "$ID"
  fi
}

# Skriver ut alla appar som har en viss behörighet
# $1 = databas, $2 = går den att läsa (1/0), $3 = tekniskt namn,
# $4 = rubrik, $5 = förklaring, $6 = sidnamn i Systeminställningar
visa() {
  local DB="$1" OK="$2" TJANST="$3" RUBRIK="$4" FORKLARING="$5" SIDA="$6"
  printf "\n${FET}%s${NOLL} ${GRA}%s${NOLL}\n" "$RUBRIK" "$FORKLARING"

  if [ "$OK" != "1" ]; then
    printf "  ${GUL}ℹ${NOLL}  Kan inte läsas på din Mac. Kolla själv: välj sidan i menyn längst ner.\n"
    return
  fi

  # auth_value = 2 betyder "tillåten"
  local APPAR
  APPAR=$(sqlite3 "$DB" "SELECT client FROM access WHERE service='$TJANST' AND auth_value=2 ORDER BY client;" 2>/dev/null)

  if [ -z "$APPAR" ]; then
    printf "  ${GRON}✔${NOLL}  Inga appar\n"
  else
    echo "$APPAR" | while read -r ID; do
      printf "  •  %b\n" "$(appnamn "$ID")"
    done
  fi
}

visa "$ANVANDAR_DB" $ANV_OK kTCCServiceCamera               "📷 Kamera"           "(kan filma dig)"
visa "$ANVANDAR_DB" $ANV_OK kTCCServiceMicrophone           "🎙️  Mikrofon"         "(kan höra dig)"
visa "$SYSTEM_DB"   $SYS_OK kTCCServiceScreenCapture        "🖥️  Skärminspelning"  "(kan se allt på skärmen)"
visa "$SYSTEM_DB"   $SYS_OK kTCCServiceListenEvent          "⌨️  Tangentbord"      "(Input Monitoring: kan se vad du skriver)"
visa "$SYSTEM_DB"   $SYS_OK kTCCServiceAccessibility        "🕹️  Hjälpmedel"       "(Accessibility: kan styra datorn)"
visa "$SYSTEM_DB"   $SYS_OK kTCCServiceSystemPolicyAllFiles "💾 Full skivåtkomst" "(kan läsa alla filer)"

printf "\n${FET}📍 Plats${NOLL}\n"
printf "  ${GUL}ℹ${NOLL}  Kan inte läsas av skriptet. Kolla själv: välj sidan i menyn nedan.\n"

if [ $ANV_OK -eq 0 ]; then
  printf "\n${GRA}Varför syns inte kamera och mikrofon? Nya macOS har flyttat den listan till en låst plats.\n"
  printf "Inte ens Full skivåtkomst räcker. Det är ett skydd från Apple, inget fel på din Mac.${NOLL}\n"
fi

printf "\n${FET}Vad gör jag nu?${NOLL}\n"
printf "  Gå igenom listan och fråga dig: ${FET}behöver appen det här?${NOLL}\n"
printf "  ${GRA}• Zoom och Teams behöver kamera och mikrofon. En kalkylator gör det inte.${NOLL}\n"
printf "  ${GRA}• Var extra noga med Tangentbord, Hjälpmedel och Full skivåtkomst.${NOLL}\n"
printf "  ${GRA}• Känner du inte igen ett namn: googla det innan du tar bort det.${NOLL}\n"

# --- Meny: öppna rätt sida i Systeminställningar (ändrar inget) ---
while true; do
  printf "\n${FET}Öppna en sida i Systeminställningar?${NOLL}\n"
  printf "  1 Kamera   2 Mikrofon   3 Skärminspelning   4 Tangentbord\n"
  printf "  5 Hjälpmedel   6 Full skivåtkomst   7 Plats   0 Avsluta\n"
  read -r -p "Välj en siffra: " VAL
  case "$VAL" in
    1) open "$INST?Privacy_Camera" ;;
    2) open "$INST?Privacy_Microphone" ;;
    3) open "$INST?Privacy_ScreenCapture" ;;
    4) open "$INST?Privacy_ListenEvent" ;;
    5) open "$INST?Privacy_Accessibility" ;;
    6) open "$INST?Privacy_AllFiles" ;;
    7) open "$INST?Privacy_LocationServices" ;;
    0|"") printf "\nHej då! 👋\n\n"; break ;;
    *) printf "${GUL}Skriv en siffra från 0 till 7.${NOLL}\n" ;;
  esac
done
