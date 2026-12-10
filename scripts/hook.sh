# cmdtrail shell hook - source this from ~/.bashrc and/or ~/.zshrc
# Sends every command you run to the cmdtrail binary.

__cmdtrail_BIN="${cmdtrail_BIN:-$HOME/.local/bin/cmdtrail}"

if [ -n "$BASH_VERSION" ]; then
    __cmdtrail_last_num=""
    __cmdtrail_hook() {
        local entry num cmd
        entry=$(HISTTIMEFORMAT= builtin history 1)
        read -r num cmd <<< "$entry"
        # Only log when a new history entry appeared
        if [ -n "$cmd" ] && [ "$num" != "$__cmdtrail_last_num" ]; then
            __cmdtrail_last_num=$num
            "$__cmdtrail_BIN" "$cmd" 2>/dev/null
        fi
    }
    case ";${PROMPT_COMMAND};" in
        *";__cmdtrail_hook;"*) ;;
        *) PROMPT_COMMAND="__cmdtrail_hook${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
    esac

    # Ctrl+F: search ~/.command_history.txt (needs fzf); Enter puts the
    # chosen command on the prompt so you can run or edit it.
    __cmdtrail_search() {
        local sel
        sel=$(tac "$HOME/.command_history.txt" 2>/dev/null | awk '!seen[$0]++' |
              fzf --height 40% --reverse --prompt='history> ' --query="$READLINE_LINE")
        if [ -n "$sel" ]; then
            READLINE_LINE=$sel
            READLINE_POINT=${#sel}
        fi
    }
    case $- in *i*) bind -x '"\C-f": __cmdtrail_search' ;; esac
elif [ -n "$ZSH_VERSION" ]; then
    autoload -Uz add-zsh-hook
    __cmdtrail_preexec() { "$__cmdtrail_BIN" "$1" 2>/dev/null; }
    add-zsh-hook preexec __cmdtrail_preexec

    # Ctrl+F: search ~/.command_history.txt (needs fzf)
    __cmdtrail_search() {
        local sel
        sel=$(tac "$HOME/.command_history.txt" 2>/dev/null | awk '!seen[$0]++' |
              fzf --height 40% --reverse --prompt='history> ' --query="$BUFFER")
        if [[ -n $sel ]]; then
            BUFFER=$sel
            CURSOR=${#BUFFER}
        fi
        zle reset-prompt
    }
    zle -N __cmdtrail_search
    bindkey '^F' __cmdtrail_search
fi