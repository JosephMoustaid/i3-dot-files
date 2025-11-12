#!/usr/bin/env bash
set -euo pipefail

# check deps
if ! command -v i3-msg >/dev/null 2>&1; then
  echo "i3-msg not found. Are you running this inside i3?"
  exit 1
fi
if ! command -v jq >/dev/null 2>&1; then
  echo "jq not found. Install it: sudo apt install jq"
  exit 1
fi

# focused workspace name
ws=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused==true).name')
[ -n "$ws" ] || { echo "Could not detect focused workspace"; exit 1; }

# count windows inside that workspace
count=$(i3-msg -t get_tree \
  | jq --arg ws "$ws" '.. | select(.type? == "workspace" and .name? == $ws) | .. | objects | select(has("window")) | .window' \
  | wc -l)

# If there are no windows yet, don't split (first window becomes master)
if [ "$count" -eq 0 ]; then
  exit 0
fi

# Choose split direction to approximate a spiral pattern
# (you can invert h/v if you prefer)
if [ $((count % 2)) -eq 0 ]; then
  i3-msg split h
else
  i3-msg split v
fi

exit 0
