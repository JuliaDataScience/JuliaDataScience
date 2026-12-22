#!/usr/bin/env bash
# Fail if the spell check passes without some line of .typos.toml: an entry that silences
# nothing today can only hide a real typo later. Usage: unused-typos-entries.sh [TYPOS]
set -euo pipefail
cd "$(dirname "$0")/../.."

config="$(mktemp --suffix=.toml)"
trap 'rm -f "$config" "$config.next"' EXIT
cp .typos.toml "$config"

typos="${1:-typos}"
# .typos.toml spells out the words it allows, so it is not evidence that they are used
check() { "$typos" --isolated --config "$1" --exclude .typos.toml --format brief; }
check "$config"

# from the last line to the first, so that removing a line does not move those still to try
unused=()
for ((n = $(wc -l < "$config"); n > 0; n--)); do
  line="$(sed -n "${n}p" "$config")"
  case "$line" in "" | "["* | "]"* | "#"*) continue ;; esac
  sed "${n}d" "$config" > "$config.next"
  if check "$config.next" &> /dev/null; then
    unused+=("$line")
    cp "$config.next" "$config"
  fi
done

if [ ${#unused[@]} -gt 0 ]; then
  echo "::error file=.typos.toml::The spell check passes without these lines. Remove them from .typos.toml."
  printf '%s\n' "${unused[@]}"
  exit 1
fi
echo "Every entry of .typos.toml is used."
