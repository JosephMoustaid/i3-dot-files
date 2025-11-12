#!/bin/bash
# master_stack.sh
# Master-stack tiling emulation in i3 without external repos

# Count number of windows in current workspace
workspace=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused==true).name')
win_count=$(i3-msg -t get_tree | jq "[.. | select(.type==\"con\" and .workspace==\"$workspace\")]|length")

# Decide split type
if [ "$win_count" -eq 0 ]; then
    # First window: full width
    alacritty
elif [ "$win_count" -eq 1 ]; then
    # Second window: horizontal split (right half)
    i3-msg split h
    alacritty
else
    # Third+ windows: vertical split in the stack
    i3-msg split v
    alacritty
fi
