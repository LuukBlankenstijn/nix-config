build() {
  NIXPKGS_ALLOW_UNFREE=1 nix build --impure --no-link --print-out-paths "nixpkgs#$1"
}

search() {
  QUERY="$1" awk -F '\t' '
    BEGIN { query = tolower(ENVIRON["QUERY"]) }
    {
      binary = tolower($1)
      position = index(binary, query)
      if (binary == query) score = 300000
      else if (position == 1) score = 200000 - 100 * length(binary)
      else if (position > 1) score = 100000 - 100 * (position + length(binary))
      else if (index(tolower($2), query)) score = -100 * length($2)
      else next
      print (score - length($2)) "\t" $0
    }
  ' "$NOCTALIA_COMMA_INDEX" | sort -t "$(printf '\t')" -k1,1nr | awk -v limit="$2" 'NR <= limit' | cut -f 2-
}

has_desktop_entry_for() {
  local out="$1" target entry program
  target=$(realpath "$out/bin/$2")
  for entry in "$out"/share/applications/*.desktop; do
    [ -e "$entry" ] || continue
    program=$(awk -F '=' '
      /^\[/ { inMain = ($0 == "[Desktop Entry]") }
      inMain && $1 == "Exec" && program == "" { split(substr($0, 6), words, " "); program = words[1]; gsub(/"/, "", program) }
      inMain && $1 == "Terminal" { terminal = $2 }
      END { if (terminal != "true") print program }
    ' "$entry")
    [ -n "$program" ] || continue
    [[ $program == /* ]] || program="$out/bin/$program"
    [ "$(realpath -q "$program")" = "$target" ] && return 0
  done
  return 1
}

app() {
  local attr="$1" binary="$2" errors out
  errors=$(mktemp)
  notify-send --transient --expire-time 4000 --icon package-x-generic "Starting $binary" "nixpkgs#$attr"
  if ! out=$(build "$attr" 2>"$errors"); then
    notify-send --urgency critical "Could not start $binary" "$(tail -n 5 "$errors")"
    rm -f "$errors"
    exit 1
  fi
  rm -f "$errors"
  if has_desktop_entry_for "$out" "$binary"; then
    exec "$out/bin/$binary"
  fi
  exec xdg-terminal-exec "$0" shell "$attr" "$binary"
}

shell() {
  local attr="$1" binary="$2" out
  if ! out=$(build "$attr"); then
    read -rp "Press Enter to close"
    exit 1
  fi
  export PATH="$out/bin:$PATH"
  "$binary" || true
  exec "${SHELL:-bash}"
}

command="$1"
shift
case "$command" in
  search) search "$1" "${2:-30}" ;;
  app) app "$1" "$2" ;;
  shell) shell "$1" "$2" ;;
  *)
    echo "usage: noctalia-comma search QUERY [LIMIT] | app ATTR BINARY | shell ATTR BINARY" >&2
    exit 2
    ;;
esac
