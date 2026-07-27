#!/usr/bin/env bash

## Author      : Eric Wartelle
## Description : Show disk usage in a rofi menu, launched from polybar

# Font used in polybar: 0x Proto Nerd Font
# Icon mapping:
#   SSD :   (nf-fa-hdd)
#   HDD :   (nf-fa-hdd-o)
#   EXT :   (nf-md-harddisk)
# Could also use 󰋊 for SSD, 󰋑 for HDD

# Output format:
#   <icon> <name>  <used> / <size>  (<percentage>)

build_menu() {
  while IFS= read -r line; do
    target=$(echo "$line" | awk '{print $1}')
    size=$(echo "$line" | awk '{print $2}')
    used=$(echo "$line" | awk '{print $3}')
    used_pct=$(echo "$line" | awk '{print $4}')

    case "$target" in
    /)
      name="SYS"
      icon=""
      ;;
    /home/tontonleric/Drives/Internal/SSD)
      name="INT SSD"
      icon=""
      ;;
    /home/tontonleric/Drives/Internal/HDD)
      name="INT HDD"
      icon=""
      ;;
    /home/tontonleric/Drives/External/HDD)
      name="EXT HDD"
      icon=""
      ;;
    *)
      continue
      ;;
    esac

    printf "%s  %-9s %8s / %-6s (%s)\n" "$icon" "$name" "$used" "$size" "$used_pct"
  done < <(findmnt -D -n -o TARGET,SIZE,USED,USE% | sort)
}

# Default to "SYS" label and percentage if no argument
if [ "$1" = "polybar" ]; then
  # Show only root usage on the bar
  root=$(findmnt -D -n -o TARGET,SIZE,USED,USE% /)
  read -r target size used used_pct <<<"$root"
  printf "%%{F#BD93F9} %%{F-} SYS %s\n" "$used_pct"
  exit 0
fi

# Open rofi menu below bar3 on DP-4
# bar3: height=36pt, offset-x=75%, offset-y=3pt
# location=3 (top-right), xoffset aligns right edge, yoffset clears bar height
rofi -dmenu -p "Disks" -no-custom \
  -m DP-4 \
  -location 3 \
  -xoffset -300 \
  -yoffset 48 \
  -theme-str 'window { width: 475px; }' \
  -theme-str 'listview { lines: 4; }' \
  < <(build_menu)
