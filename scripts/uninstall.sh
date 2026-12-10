#!/usr/bin/env bash
# Remove the cmdtrail hook and binary (your history file is kept).
set -euo pipefail

for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [ -f "$rc" ] && sed -i '/# >>> cmdtrail >>>/,/# <<< cmdtrail <<</d' "$rc"
done
rm -f "$HOME/.local/bin/cmdtrail"
rm -rf "$HOME/.local/share/cmdtrail"
echo "Removed. $HOME/.command_history.txt was left in place."
