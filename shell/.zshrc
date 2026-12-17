# ============================================================================
# ZINIT INITIALIZATION
# ============================================================================

ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "${ZINIT_HOME}/zinit.zsh"
unalias zi 2>/dev/null || true 

# ============================================================================
# EDITOR
# ============================================================================

export EDITOR="nvim"
export VISUAL="nvim"
export NVIM_APPNAME="nvim"
export COLORTERM="truecolor"

# ============================================================================
# HISTORY CONFIGURATION
# ============================================================================

HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history

setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_REDUCE_BLANKS

# True if the line's first word is a real command or directory (AUTO_CD)
_is_real_cmd() {
  local cmd=${${(zA)1}[1]}  # (A) keeps a one-word line from indexing letters
  whence -- "$cmd" >/dev/null || [[ -d ${~cmd} ]]
}

zshaddhistory() {
  _is_real_cmd "$1" || return 2
}

# ============================================================================
# PLUGINS & TOOLS (via Zinit)
# ============================================================================

zinit ice depth=1 wait"!" lucid atload'zvm_init'
zinit light jeffreytse/zsh-vi-mode

zinit ice wait lucid
zinit light zdharma-continuum/fast-syntax-highlighting

# Deja keys: Ctrl+E accepts, Ctrl+N cycles; Tab stays with zsh completion
export DEJA_ACCEPT_KEY='^E'
export DEJA_CYCLE_KEY='^N'
export DEJA_TOGGLE_KEY=''  # leave Ctrl+X free for ^X^K / ^X^L

# Deja records commands itself and ignores zshaddhistory, so extend its
# private ignore check to skip typos too. Re-check after deja updates.
_deja_skip_typos() {
  (( $+functions[_deja_history_ignored] )) || return
  functions[_deja_history_ignored_orig]=$functions[_deja_history_ignored]
  _deja_history_ignored() {
    _deja_history_ignored_orig "$1" || ! _is_real_cmd "$1"
  }
}
zinit ice wait"0" lucid depth=1 pick"deja.plugin.zsh" atload'_deja_skip_typos'
zinit light Giammarco-Ferranti/deja

zinit ice wait lucid blockf atpull'zinit creinstall -q .'
zinit light zsh-users/zsh-completions

zinit ice wait lucid
zinit light Aloxaf/fzf-tab

# ============================================================================
# COMPLETION & AUTOCOMPLETE
# ============================================================================

autoload -Uz compinit && compinit
zinit cdreplay -q

zstyle ':completion::complete:*' use-cache 1
zstyle ':completion::complete:*' cache-path ~/.zsh/cache
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select
zstyle ':completion:*' insert-tab false  # Tab on an empty line opens fzf-tab
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# zstyle ':fzf-tab:*' fzf-flags '--color=bg+:#3c3836,bg:#282828,spinner:#8ec07c,hl:#83a598,fg:#d5c4a1,header:#83a598,info:#fabd2f,pointer:#8ec07c,marker:#8ec07c,fg+:#ebdbb2,prompt:#fabd2f,hl+:#83a598'

# ============================================================================
# FZF CONFIGURATION
# ============================================================================

if command -v fzf >/dev/null 2>&1; then
    # Gruvbox dark
    # FZF_THEME="--color=bg+:#3c3836,bg:#282828,spinner:#8ec07c,hl:#83a598,fg:#d5c4a1,header:#83a598,info:#fabd2f,pointer:#8ec07c,marker:#8ec07c,fg+:#ebdbb2,prompt:#fabd2f,hl+:#83a598"
    # export FZF_DEFAULT_OPTS="$FZF_THEME"
    # export FM_FZF_COLORS="$FZF_THEME"

    # Catppuccin Mocha
    # fzf_theme_opts="--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc,marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"

    # Rosé Pine (manually maintained)
    fzf_theme_opts="--color=fg:#908caa,bg:#191724,hl:#ebbcba,fg+:#e0def4,bg+:#26233a,hl+:#ebbcba,border:#403d52,header:#31748f,gutter:#191724,spinner:#f6c177,info:#9ccfd8,pointer:#c4a7e7,marker:#eb6f92,prompt:#908caa"
    export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS $fzf_theme_opts"
    export FM_FZF_COLORS="$fzf_theme_opts"
    zstyle ':fzf-tab:*' use-fzf-default-opts yes

    # Carbon (alternative theme)
    # export FZF_DEFAULT_OPTS="--color=bg+:#262626,bg:#161616,spinner:#be95ff,hl:#33b1ff,fg:#f2f4f8,header:#33b1ff,info:#be95ff,pointer:#ff7eb6,marker:#3ddbd9,fg+:#f2f4f8,prompt:#be95ff,hl+:#ff7eb6"

    source <(fzf --zsh) 2>/dev/null || true
fi

# ============================================================================
# KEYBINDINGS & SHORTCUTS
# ============================================================================

# Re-apply custom keybindings after zsh-vi-mode initialises
function zvm_after_init {
  export VIM_INSERT="I"

  bindkey -M viins '^I' expand-or-complete
  bindkey -M viins '^R' history-incremental-search-backward
  bindkey -M viins '^S' history-incremental-search-forward
  bindkey -M viins '^[[1;5C' forward-word
  bindkey -M viins '^[[1;5D' backward-word
  bindkey -M viins '^A' beginning-of-line
  bindkey -M viins '^[e' end-of-line
  bindkey -M viins '^X^K' kill-line
  bindkey -M viins '^X^L' clear-screen
  bindkey -M viins '^U' kill-whole-line
  bindkey -M viins '^W' backward-kill-word
  bindkey -M viins '^[[3~' delete-char
  bindkey -M viins '^[[H' beginning-of-line
  bindkey -M viins '^[[F' end-of-line
}

# ============================================================================
# ALIASES
# ============================================================================

# Sudo
alias sudo='sudo '

# Update
alias update='paru -Syu'
alias pac-upd='sudo pacman -Syu'

# Install/Remove
# alias pi='paru -S '
alias pac-install='sudo pacman -S '
alias remove='sudo pacman -Rs '
alias remove-all='sudo pacman -Rns '


if command -v nls >/dev/null 2>&1; then
    alias ls='nls'
    alias ll='nls -la'
    alias la='nls -a'
else
    alias ls='ls --color=auto'
    alias ll='ls -la --color=auto'
    alias la='ls -a --color=auto'
fi

# System
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias h='history'
alias j='jobs'
alias c='clear'
alias cd='z'
alias bios='systemctl reboot --firmware-setup'
alias fedora='read -q "?Reboot into Fedora? [y/N] " && echo && sudo efibootmgr --bootnext 0003 && systemctl reboot'
alias pswd-reset='faillock --user $USER --reset'

# Shell
alias reload='exec zsh'

# Programs
alias nv='nvim'
alias lv='NVIM_APPNAME=lazyvim nvim'
alias rb='reboot'
alias wm='wiremix'
alias ff='fastfetch'

# Orphan pkgs
alias orphan-check='pacman -Qdtq'
alias remove-orphan='sudo pacman -Rns $(pacman -Qdtq)'

alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gpl='git pull'
alias gl='git log --oneline'
alias gd='git diff'

# Lazygit
alias lg='lazygit'

# Tmux
alias tn='tmux new-session -A -s'
alias tl='tmux list-sessions'
alias ta='tmux attach-session -t'
alias tk='tmux kill-session -t'
alias td='tmux detach'

# Zsh
alias zshrc='nv ~/dotfiles/shell/.zshrc'

# ============================================================================
# FUNCTIONS
# ============================================================================

mkcd() {
    mkdir -p "$1" && builtin cd "$1"
}

# Open a directory in oil.nvim.
oil() {
    nvim "${1:-.}"
}

extract() {
    if [[ -f $1 ]]; then
        case $1 in
            *.tar.bz2) tar xjf $1 ;;
            *.tar.gz)  tar xzf $1 ;;
            *.bz2)     bunzip2 $1 ;;
            *.rar)     unrar x $1 ;;
            *.gz)      gunzip $1 ;;
            *.tar)     tar xf $1 ;;
            *.tbz2)    tar xjf $1 ;;
            *.tgz)     tar xzf $1 ;;
            *.zip)     unzip $1 ;;
            *.Z)       uncompress $1 ;;
            *.7z)      7z x $1 ;;
            *)         echo "Don't know how to extract '$1'" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# ============================================================================
# ADDITIONAL OPTIONS
# ============================================================================

setopt AUTO_CD
setopt CORRECT
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END
setopt EXTENDED_GLOB

unsetopt BEEP

# ============================================================================
# PATH CONFIGURATION
# ============================================================================

[[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"
[[ -d "$HOME/bin" ]] && export PATH="$HOME/bin:$PATH"
[[ -d "$HOME/scripts" ]] && export PATH="$HOME/scripts:$PATH"

# ============================================================================
# FINAL SETUP
# ============================================================================

function zvm_after_select_vi_mode {
  unset VIM_NORMAL VIM_INSERT VIM_VISUAL
  case $ZVM_MODE in
    $ZVM_MODE_NORMAL)      export VIM_NORMAL="N" ;;
    $ZVM_MODE_VISUAL)      export VIM_VISUAL="V" ;;
    $ZVM_MODE_VISUAL_LINE) export VIM_VISUAL="VL" ;;
    *)                     export VIM_INSERT="I" ;;
  esac
}

export STARSHIP_CONFIG=~/.config/starship/starship.toml
eval "$(starship init zsh)"

[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

# ============================================================================
# KITTY SHELL INTEGRATION
# ============================================================================

 if [[ -n "$KITTY_WINDOW_ID" ]]; then
     if (( $+functions[_ksi_deferred_init] )); then
         precmd_functions=(${precmd_functions:#_ksi_deferred_init} _ksi_deferred_init)
     elif (( $+functions[_ksi_precmd] )); then
         precmd_functions=(${precmd_functions:#_ksi_precmd} _ksi_precmd)
     fi
 fi

eval "$(zoxide init zsh)"

# OpenLens
export OPENLENS_MODEL="opencode/deepseek-v4.1-flash-free"
olr() {
          XDG_DATA_HOME="$HOME/.local/share/openlens" \
          XDG_STATE_HOME="$HOME/.local/state/openlens" \
          XDG_CACHE_HOME="$HOME/.cache/openlens" \
                  openlens run -m "$OPENLENS_MODEL" "$@"
  }
