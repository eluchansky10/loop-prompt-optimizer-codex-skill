#!/usr/bin/env bash
# Count the characters in a prompt and check it against the Codex 4,000-char budget.
#
# Usage:
#   count_chars.sh <file>        # count the contents of a file (preferred — no trailing newline surprises)
#   printf '%s' "$prompt" | count_chars.sh   # or pipe text on stdin
#
# Prints "OK: <n> / 4000 (<k> to spare)" and exits 0 when within budget,
# or  "OVER: <n> / 4000 (<k> over budget — compress further)" and exits 1 when over.
# The non-zero exit on OVER lets you drive a compress-and-recheck loop:
#   until count_chars.sh /tmp/codex_prompt.txt; do  # ...tighten the prompt...  done
set -euo pipefail

BUDGET=4000

if [ "$#" -ge 1 ] && [ "$1" != "-" ]; then
  if [ ! -f "$1" ]; then
    echo "count_chars.sh: no such file: $1" >&2
    exit 2
  fi
  count=$(wc -m < "$1")
else
  count=$(wc -m)
fi

# Strip whitespace that some wc builds pad the number with.
count=$(printf '%s' "$count" | tr -d '[:space:]')

if [ "$count" -le "$BUDGET" ]; then
  echo "OK: $count / $BUDGET ($((BUDGET - count)) to spare)"
else
  echo "OVER: $count / $BUDGET ($((count - BUDGET)) over budget — compress further)"
  exit 1
fi
