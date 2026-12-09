#!/bin/sh
set -eu

pins="$(dirname "$0")/../opencode/favorites.json"
dir="${XDG_STATE_HOME:-$HOME/.local/state}/opencode"
state="$dir/model.json"
mkdir -p "$dir"
tmp=$(mktemp "$dir/.favorites.XXXXXX")
trap 'rm -f "$tmp"' EXIT

if [ -e "$state" ]; then
    jq -e --slurpfile pins "$pins" 'if type == "object" then .favorite = $pins[0] else error("invalid model state") end' "$state" > "$tmp"
else
    jq '{favorite: ., recent: [], variant: {}}' "$pins" > "$tmp"
fi
mv "$tmp" "$state"
