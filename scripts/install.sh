#!/usr/bin/env bash
# Build cmdtrail, install it for the current user and hook it into bash/zsh.
set -euo pipefail

cd "$(dirname "$0")"

BIN_DIR="$HOME/.local/bin"
SHARE_DIR="$HOME/.local/share/cmdtrail"
MARK="# >>> cmdtrail >>>"

cd ..

cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build



mkdir -p "$BIN_DIR" "$SHARE_DIR"
install -m 755 build/cmdtrail "$BIN_DIR/cmdtrail"
install -m 644 scripts/hook.sh "$SHARE_DIR/hook.sh"

for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    # only touch zshrc if zsh is actually installed
    [ "$rc" = "$HOME/.zshrc" ] && ! command -v zsh >/dev/null && continue
    touch "$rc"
    if ! grep -qF "$MARK" "$rc"; then
        printf '\n%s\n[ -f "%s/hook.sh" ] && . "%s/hook.sh"\n# <<< cmdtrail <<<\n' \
            "$MARK" "$SHARE_DIR" "$SHARE_DIR" >> "$rc"
        echo "Hooked into $rc"
    fi
done

install_fzf() {
    if   command -v apt-get >/dev/null; then sudo apt-get install -y fzf
    elif command -v dnf     >/dev/null; then sudo dnf install -y fzf
    elif command -v pacman  >/dev/null; then sudo pacman -S --noconfirm fzf
    elif command -v zypper  >/dev/null; then sudo zypper install -y fzf
    else return 1
    fi
}

if ! command -v fzf >/dev/null; then
    echo "fzf is needed for the Ctrl+F search."
    read -r -p "Install fzf now? [Y/n] " ans || ans=n
    case "${ans:-Y}" in
        [Yy]*) install_fzf || echo "Could not install fzf automatically. Please install it manually." ;;
        *)     echo "Skipped. Install fzf later to use Ctrl+F search." ;;
    esac
fi

echo "Done. Open a new terminal; commands will be saved to $HOME/.command_history.txt"