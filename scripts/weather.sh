#!/usr/bin/env bash

## Author      : Eric Wartelle
## Description : Fetch current temperature for Polybar from wttr.in

LOCATION="Saint-Quentin-en-Yvelines"

# wttr.in weatherCode mapping to Nerd Font Material Design weather icons
# see: https://github.com/chubin/wttr.in/blob/master/lib/constants.py
get_icon() {
  case "$1" in
    113) echo "󰖙" ;; # Sunny/Clear
    116|119) echo "󰖐" ;; # Partly cloudy / Cloudy
    122) echo "󰖐" ;; # Overcast
    143|248|260) echo "󰖑" ;; # Fog / Mist
    176|263|266|293|296|299|302|305|308|353|356) echo "󰙾" ;; # Rain / drizzle
    185|281|284|311|314|317|320|350|359|362|365|374) echo "󰙿" ;; # Freezing rain / sleet
    179|182|227|230|323|324|326|327|331|332|335|338|368|371|377) echo "󰼶" ;; # Snow
    200|386|389|392|395) echo "󰙾" ;; # Thunderstorm
    *) echo "󰖐" ;;
  esac
}

# Fetch current condition as JSON
weather=$(curl -s --max-time 5 "wttr.in/${LOCATION}?format=j1")

if [ -z "$weather" ] || [ "$weather" = "ERROR" ]; then
  echo "󰖐  --°C"
  exit 0
fi

# Extract data using jq if available, fallback to grep/sed
code=$(echo "$weather" | jq -r '.current_condition[0].weatherCode' 2>/dev/null || echo "$weather" | grep -o '"weatherCode": "[^"]*"' | head -1 | sed 's/.*"\([^"]*\)".*/\1/')
temp=$(echo "$weather" | jq -r '.current_condition[0].temp_C' 2>/dev/null || echo "$weather" | grep -o '"temp_C": "[^"]*"' | head -1 | sed 's/.*"\([^"]*\)".*/\1/')

icon=$(get_icon "$code")
printf "%%{F#BD93F9}%s%%{F-} %s°C\n" "$icon" "$temp"
