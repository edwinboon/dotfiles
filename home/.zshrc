# ---- Homebrew ----
# First, so every `command -v` check below can find Homebrew-installed tools,
# even in shells that didn't source ~/.zprofile.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Keep PATH free of duplicates when shells are nested (tmux, nvim :terminal).
typeset -U path

# ---- Java ----
# Must be above the instant prompt preamble to avoid Powerlevel10k console I/O warnings.
# Stderr is silenced so a missing JDK version doesn't produce output during init.
if [[ -z "$JAVA_HOME" ]] && [[ -x /usr/libexec/java_home ]]; then
  export JAVA_HOME=$(/usr/libexec/java_home -v 17 2>/dev/null)
fi

# ---- Completion ----
# Needed before anything that calls `compdef` (eo, bun completions). Kept
# above instant prompt because compinit may ask about insecure directories.
# The full security check runs at most once a day; otherwise the cached dump is used.
autoload -Uz compinit
() {
  setopt local_options extended_glob
  if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) || ! -f ${ZDOTDIR:-$HOME}/.zcompdump ]]; then
    compinit
  else
    compinit -C
  fi
}

# Suppress any remaining instant-prompt warnings (belt-and-suspenders).
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Theme + plugins installed via Homebrew
[[ -r /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme ]] && source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme
[[ -r /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# ---- History setup ----
HISTFILE=$HOME/.zhistory
HISTSIZE=50000
SAVEHIST=50000
setopt extended_history       # save timestamps
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_ignore_space      # prefix a command with a space to keep it out of history
setopt hist_verify

# ---- completion using arrow keys (based on history) ----
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# ---- fzf ----
# Ctrl-R: fuzzy history search, Ctrl-T: insert a file path, Alt-C: cd into a directory.
# Sourced after the arrow-key bindings above, which stay as they are.
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

# ---- Eza (better ls) -----
if command -v eza >/dev/null 2>&1; then
  alias ls="eza --icons=always"
fi

# ---- Zoxide (better cd) ----
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
  alias cd="z"
fi

# ---- Direnv ----
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi

# ---- eo cli autocompletion ----
if command -v eo >/dev/null 2>&1; then
  source <(eo completion zsh)
fi

# ---- Pnpm ----
alias pn="pnpm"

# ---- Node (fnm) ----
# Node comes from fnm, not Homebrew. On every cd, fnm switches to the version a
# repo asks for: .nvmrc or .node-version (searched upwards), else the highest
# installed version that satisfies package.json "engines". Elsewhere: the default.
if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"

  # Install the newest Node LTS, make it the default and remove older LTS
  # versions of the same major. Run this whenever a security release is out.
  node-update() {
    local before after
    before=$(fnm exec --using=default node --version 2>/dev/null)
    fnm install --lts || return
    after=$(fnm ls | awk '/lts-latest/ {print $2}')
    fnm default "$after" && fnm use default >/dev/null
    local major=${after%%.*} v
    for v in $(fnm ls | awk '{print $2}' | grep "^${major}\\."); do
      [[ $v != "$after" ]] && fnm uninstall "$v"
    done
    echo "Node: ${before:-none} -> $after"
  }
fi

# ---- PNPM path ----
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# ---- Go ----
export PATH="$HOME/go/bin:$PATH"

# ---- ~/.local/bin ----
# Claude Code's native installer puts `claude` here.
export PATH="$HOME/.local/bin:$PATH"

# ---- Rokit (Roblox toolchain) ----
export PATH="$HOME/.rokit/bin:$PATH"

# ---- Bun ----
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# ---- Secrets (not tracked in git) ----
# Put things like NPM_TOKEN in ~/.zshrc.secrets
[[ -f ~/.zshrc.secrets ]] && source ~/.zshrc.secrets

# ---- Syntax highlighting ----
# Must be sourced last: it only highlights widgets that exist when it loads.
[[ -r /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
