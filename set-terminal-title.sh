#!/usr/bin/env bash
# Usage: set-title "🟡 Claude" or `set-title y`

TITLE="$*"

# 1) First try current tty
T="$(tty 2>/dev/null || true)"

# 2) If not found, walk up parent processes to find first one with tty
if [[ -z "$T" || "$T" == "not a tty" ]]; then
  P="$PPID"
  while true; do
    TNAME="$(ps -o tty= -p "$P" 2>/dev/null | tr -d ' ')"
    if [[ -n "$TNAME" && "$TNAME" != "?" ]]; then
      T="/dev/$TNAME"
      break
    fi
    NP="$(ps -o ppid= -p "$P" 2>/dev/null | tr -d ' ')"
    [[ -z "$NP" || "$NP" == "$P" ]] && break
    P="$NP"
  done
fi

# 3) Fallback: exit if still no tty found
[[ -z "$T" || ! -e "$T" ]] && exit 0

printf '\e]0;%s\a' "$TITLE" > "$T"
case "$TITLE" in
  "y") printf '\e]0;%s\a' "🟡 Claude" > "$T" ;;
  "g") printf '\e]0;%s\a' "🟢 Claude" > "$T" ;;
  "r") printf '\e]0;%s\a' "🔴 Claude" > "$T" ;;
esac