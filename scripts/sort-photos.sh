#!/usr/bin/env zsh
set -euo pipefail

if [[ -z "${MY_PERSONAL_DRIVE:-}" ]]; then
  echo "MY_PERSONAL_DRIVE is not set" >&2
  exit 1
fi

if ! command -v exiftool >/dev/null; then
  echo "exiftool is required" >&2
  exit 1
fi

pictures="$MY_PERSONAL_DRIVE/2_Areas/Photography/Pictures"
import_dir="$pictures/import"

if [[ ! -d "$import_dir" ]]; then
  echo "Import directory not found: $import_dir" >&2
  exit 1
fi

typeset -A files_by_date
typeset -a dates files
skipped=0

files=()
for file in "$import_dir"/*(N.); do
  [[ "${file:t}" == .* ]] && continue
  files+=("$file")
done

if [[ ${#files[@]} -eq 0 ]]; then
  echo "No photos to sort in $import_dir"
  exit 0
fi

while IFS=$'\t' read -r filename date; do
  [[ -z "$filename" || "$filename" == .* ]] && continue
  file="$import_dir/$filename"
  if [[ ! "$date" =~ '^[0-9]{8}$' ]]; then
    echo "Skipping $filename: no DateTimeOriginal" >&2
    skipped=$((skipped + 1))
    continue
  fi

  if [[ -z "${files_by_date[$date]:-}" ]]; then
    dates+=("$date")
    files_by_date[$date]="$file"
  else
    files_by_date[$date]+=$'\n'"$file"
  fi
done < <(exiftool -q -f -T -FileName -DateTimeOriginal -d '%Y%m%d' -- "${files[@]}")

if [[ ${#dates[@]} -eq 0 ]]; then
  echo "No photos to sort in $import_dir"
  exit 0
fi

dates=("${(@on)dates}")

choose_destination() {
  local date="$1"
  local year="${date[1,4]}"
  local year_dir="$pictures/$year"
  local -a matches
  local match choice name i

  mkdir -p "$year_dir"

  matches=()
  for match in "$year_dir"/${date}*(N/); do
    matches+=("$match")
  done

  if [[ ${#matches[@]} -eq 1 ]]; then
    dest="${matches[1]}"
    echo "Using existing folder: ${dest:t}"
    return
  fi

  if [[ ${#matches[@]} -gt 1 ]]; then
    echo "Several folders start with $date:"
    i=1
    for match in "${matches[@]}"; do
      echo "  $i) ${match:t}"
      i=$((i + 1))
    done
    while true; do
      printf "Which folder should these photos go to? "
      read -r choice
      if [[ "$choice" =~ '^[0-9]+$' ]] && (( choice >= 1 && choice <= ${#matches[@]} )); then
        dest="${matches[$choice]}"
        return
      fi
      echo "Enter a number from 1 to ${#matches[@]}."
    done
  fi

  while true; do
    printf "Shoot name for %s: " "$date"
    read -r name
    name="${name## }"
    name="${name%% }"
    if [[ -n "$name" ]]; then
      dest="$year_dir/$date - $name"
      mkdir -p "$dest"
      echo "Created folder: ${dest:t}"
      return
    fi
    echo "Please enter a shoot name."
  done
}

for date in "${dates[@]}"; do
  files=("${(@f)files_by_date[$date]}")
  echo ""
  echo "$date: ${#files[@]} photo(s)"
  dest=""
  choose_destination "$date"
  echo "Moving ${#files[@]} photo(s) to ${dest:t}"
  mv -n -- "${files[@]}" "$dest/"
done

if (( skipped > 0 )); then
  echo ""
  echo "Skipped $skipped file(s) with no capture date."
fi
