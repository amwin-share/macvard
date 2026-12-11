#!/bin/bash
# ==========================================================
#  Amandas stora filer  (MacVård, Etapp 2)
#  Visar de 20 största filerna i hemmappen och gamla saker
#  i Hämtade filer. Skriptet RADERAR INGENTING.
#  Du kan öppna en fil i Finder och själv dra den till papperskorgen.
#
#  Kör så här i Terminalen:
#     bash ~/Documents/07_Kodprojekt/MacVard/storafiler.sh
# ==========================================================

# Visar hemmappen som ~ så att sökvägen blir kortare
kort() { case "$1" in "$HOME"*) printf "~%s" "${1#"$HOME"}" ;; *) printf "%s" "$1" ;; esac; }

GRON="\033[32m"
GUL="\033[33m"
GRA="\033[90m"
FET="\033[1m"
NOLL="\033[0m"

HAMTADE="$HOME/Downloads"
DAGAR=90          # "gammal" = inte ändrad på 90 dagar
MINSTA_MB=50      # letar bara efter filer större än detta

# Gör om kilobyte till läsbar storlek, t.ex. 1.2 GB
lasbar() {
  awk -v kb="$1" 'BEGIN {
    if (kb >= 1048576) printf "%.1f GB", kb/1048576;
    else if (kb >= 1024) printf "%.0f MB", kb/1024;
    else printf "%d KB", kb }'
}

LISTA=()   # sparar sökvägarna så du kan välja med siffra

visa_lista() {
  # Läser "kb<TAB>sökväg" och skriver ut med nummer
  while IFS=$'\t' read -r KB FIL; do
    [ -z "$FIL" ] && continue
    LISTA+=("$FIL")
    printf "  ${FET}%2d${NOLL}  %-8s  %s\n" "${#LISTA[@]}" "$(lasbar "$KB")" "$(kort "$FIL")"
  done
}

printf "\n${FET}📦 Stora filer${NOLL}\n"

# ----------------------------------------------------------
printf "\n${FET}De 20 största filerna i hemmappen${NOLL} ${GRA}(större än $MINSTA_MB MB)${NOLL}\n"
printf "${GRA}Letar... det kan ta en minut.${NOLL}\n"
# Hoppar över Library (systemfiler) och papperskorgen.
STORA=$(find "$HOME" \( -path "$HOME/Library" -o -path "$HOME/.Trash" \) -prune \
          -o -type f -size +${MINSTA_MB}M -print0 2>/dev/null \
        | xargs -0 du -k 2>/dev/null | sort -rn | head -20)
if [ -z "$STORA" ]; then
  printf "  ${GRON}✔${NOLL}  Inga filer större än $MINSTA_MB MB\n"
else
  visa_lista <<< "$STORA"
fi

# ----------------------------------------------------------
printf "\n${FET}Gamla saker i Hämtade filer${NOLL} ${GRA}(inte ändrade på $DAGAR dagar, största först)${NOLL}\n"
if [ -d "$HAMTADE" ]; then
  GAMLA=$(find "$HAMTADE" -mindepth 1 -maxdepth 1 -mtime +$DAGAR -print0 2>/dev/null \
          | xargs -0 du -sk 2>/dev/null | sort -rn | head -20)
  if [ -z "$GAMLA" ]; then
    printf "  ${GRON}✔${NOLL}  Inget gammalt här\n"
  else
    SUMMA=$(echo "$GAMLA" | awk -F'\t' '{s+=$1} END {print s}')
    visa_lista <<< "$GAMLA"
    printf "  ${GRA}Totalt: %s${NOLL}\n" "$(lasbar "$SUMMA")"
  fi
fi

printf "\n${FET}Vad gör jag nu?${NOLL}\n"
printf "  ${GRA}• Fråga dig: behöver jag filen? Finns den någon annanstans, t.ex. i molnet?${NOLL}\n"
printf "  ${GRA}• Installationsfiler (.dmg, .pkg, .zip) behövs oftast inte efter installationen.${NOLL}\n"
printf "  ${GRA}• Papperskorgen går att ångra. Töm den först när du är säker.${NOLL}\n"

# --- Visa en fil i Finder (ändrar inget) ---
[ ${#LISTA[@]} -eq 0 ] && exit 0
while true; do
  printf "\n"
  read -r -p "Skriv ett nummer för att visa filen i Finder (0 = klar): " VAL
  if [ -z "$VAL" ] || [ "$VAL" = "0" ]; then
    break
  elif [[ "$VAL" =~ ^[0-9]+$ ]] && [ "$VAL" -le ${#LISTA[@]} ]; then
    open -R "${LISTA[$((VAL-1))]}"
    printf "  ${GRON}Finder visar filen.${NOLL} Dra den till papperskorgen om du inte behöver den.\n"
  else
    printf "  ${GUL}Skriv ett nummer från listan, eller 0.${NOLL}\n"
  fi
done
