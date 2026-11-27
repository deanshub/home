#!/bin/bash

declare -A seen

# Show a duplicate and ask whether to delete it
ask_delete() {
  local dir="$1" basename="$2" found="$3"
  [ -n "${seen[$dir]}" ] && return   # already asked about this one
  [ -d "$dir" ] || return            # already gone
  seen[$dir]=1

  echo "DUP: $basename"
  echo "  → $found"
  while true; do
    read -r -p "  Delete \"$dir\"? [y/n] " answer < /dev/tty
    case "$answer" in
      [Yy]) rm -rf "$dir" && echo "  deleted"; break ;;
      [Nn]) echo "  skipped"; break ;;
      *) echo "  please answer y or n" ;;
    esac
  done
  echo ""
}

# Movies: check if downloads exist in movies library
for dir in /media/external/library/downloads/*/; do
  basename=$(basename "$dir")
  name=$(echo "$basename" | tr '.' ' ' | awk '{print $1, $2}')
  if [ -n "$name" ] && [ "$name" != " " ]; then
    found=$(find /media/external/library/movies -maxdepth 1 -iname "*${name}*" 2>/dev/null)
    if [ -n "$found" ]; then
      ask_delete "$dir" "$basename" "$found"
    fi
  fi
done

# TV: check if download folders match TV shows
for dir in /media/external/library/downloads/*/; do
  basename=$(basename "$dir")
  name=$(echo "$basename" | grep -oP '^[A-Za-z0-9\.]+(?=\.S\d+)' | tr '.' ' ')
  if [ -n "$name" ]; then
    found=$(find /media/external/library/tv -maxdepth 1 -iname "*${name}*" 2>/dev/null)
    if [ -n "$found" ]; then
      ask_delete "$dir" "$basename" "$found"
    fi
  fi
done
