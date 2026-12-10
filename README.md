# cmdtrail

![cmdtrail](assets/cmdtrail-banner.png)

Save every command you type in the terminal to one plain text file, **forever**, and search it instantly with **Ctrl+F**.

Unlike `~/.bash_history`, cmdtrail:

- saves each command **immediately** (not when the terminal closes),
- shares one file between **all open terminals**,
- **never trims** the file, so old commands are kept for life,
- works with **bash and zsh**.

History is stored in `~/.command_history.txt`, one command per line. Open it in any editor and search it, or use the built-in Ctrl+F search below.

## Requirements

- Linux with bash or zsh
- `g++`, `cmake`, `make` (to build)
- `fzf` (for the Ctrl+F search, optional)

```bash
# Ubuntu / Debian
sudo apt update && sudo apt install -y g++ cmake make fzf
```

## Install

```bash
git clone https://github.com/priyanshu28012002/cmdtrail.git
cd cmdtrail
chmod +x scripts/install.sh scripts/uninstall.sh
./scripts/install.sh
```

Then **open a new terminal** (or run `source ~/.bashrc`). From now on every command is saved.

## Use

**See your history**

```bash
cat ~/.command_history.txt
tail -f ~/.command_history.txt     # watch commands arrive live
grep -i docker ~/.command_history.txt
```

**Search and reuse a command (Ctrl+F)**

1. Press **Ctrl+F** in the terminal.
2. Type part of a command. The list filters as you type.
3. Move with the arrow keys and press **Enter**.
4. The command appears on your prompt. Edit it if you like, then press Enter again to run it.

Press **Esc** to close the search without choosing anything.

Tips:

- Anything already typed on your prompt becomes the starting search text.
- Newest commands are shown first and duplicates are hidden.
- In most terminals the window's own find box is Ctrl+Shift+F, so Ctrl+F reaches the shell. If your terminal uses plain Ctrl+F, change that shortcut in the terminal settings.

## How it works

No background program runs. Three small parts work together:

| Part | What it does |
|------|--------------|
| `src/cmdtrail.cpp` | Tiny program that appends one command to `~/.command_history.txt` and exits. Installed as `~/.local/bin/cmdtrail`. |
| `scripts/hook.sh` | Loaded by your shell at startup. Calls `cmdtrail` with each command when you press Enter, and adds the Ctrl+F search. Installed to `~/.local/share/cmdtrail/`. |
| `scripts/install.sh` | Builds the program, copies the files above, and adds one block to `~/.bashrc` (and `~/.zshrc` if zsh is installed). |

Each command costs about a millisecond. Nothing runs between commands, so there is no background CPU or memory use.

## Update

After pulling new changes or editing the code:

```bash
./scripts/install.sh
```

Running it again is safe; it will not add the hook twice. Open a new terminal afterwards.

## Uninstall

```bash
./scripts/uninstall.sh
```

This removes the hook and the program. Your history file `~/.command_history.txt` is **kept**; delete it yourself if you want.

## Troubleshooting

**A command is missing from the file**

- Only terminals opened **after** install are logged. Open a new one.
- Commands that start with a space are skipped when `HISTCONTROL` contains `ignorespace`. Check with `echo $HISTCONTROL`.
- Repeating the same command twice in a row is skipped when `HISTCONTROL` contains `ignoredups`.
- Commands run as another user (`sudo -u`, `su`) go to that user's home, not yours.
- Commands typed inside an `ssh` session run on the other machine, so they are logged there only if cmdtrail is installed there too. Your own `ssh ...` line is logged locally.

**Ctrl+F does nothing**

- Install `fzf`: `sudo apt install -y fzf`
- Open a new terminal after installing.

## Privacy

Everything you type is saved as plain text, **including passwords or tokens written in a command line** (for example `mysql -p secret`). The file is created readable only by you (permission `600`). Keep it that way, and do not share or upload it without checking its contents.

## License

MIT. See [LICENSE](LICENSE).
