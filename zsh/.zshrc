# zdots Zsh configuration
# Load order matters: compinit -> fzf-tab -> zsh-autosuggestions -> zsh-syntax-highlighting

# --- Environment ---
export KEYTIMEOUT=20 # 200ms (in 10ms units) so `jk` chord works comfortably while Esc stays snappy
export BAT_THEME="ansi"

[[ -f "$HOME/.local/bin/env" ]] && source "$HOME/.local/bin/env"

# --- History ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt append_history
setopt share_history
setopt hist_ignore_dups
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt hist_verify

# --- Shell ergonomics ---
setopt autocd
setopt interactive_comments
unsetopt beep

# --- Vi mode + cursor feedback + jk escape ---
bindkey -v
bindkey -M viins 'jk' vi-cmd-mode
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word

function zle-keymap-select {
  case "$KEYMAP" in
    vicmd)      printf '\e[1 q' ;; # block cursor in Normal mode
    viins|main) printf '\e[5 q' ;; # beam cursor in Insert mode
  esac
}
zle -N zle-keymap-select

function zle-line-init {
  printf '\e[5 q'
}
zle -N zle-line-init

# --- Completions (cached for 24h) ---
[[ -d /usr/share/zsh/site-functions ]] && fpath=(/usr/share/zsh/site-functions $fpath)
autoload -Uz compinit
() {
  setopt local_options extended_glob
  local -a stale=("$HOME/.zcompdump"(#qN.mh+24))
  if [[ ! -f "$HOME/.zcompdump" ]] || (( ${#stale} )); then
    compinit
  else
    compinit -C
  fi
}
zmodload zsh/complist

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'

# --- fzf (bottom drawer + fd/bat/eza previews + live ze theme colors) ---
FZF_BASE_OPTS="--height=40% --layout=reverse --border=top --info=inline-right --prompt='❯ ' --pointer='▸' --marker='✓'"

_ze_sync_fzf_colors() {
  local ze_fzf="$HOME/.config/ze/current/theme/fzf.zsh"
  FZF_ZE_COLORS=""
  [[ -r "$ze_fzf" ]] && source "$ze_fzf"
  export FZF_DEFAULT_OPTS="$FZF_BASE_OPTS $FZF_ZE_COLORS"
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _ze_sync_fzf_colors
_ze_sync_fzf_colors

if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi

if (( $+commands[bat] )); then
  export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range=:300 {}' --preview-window='right:55%:border-left' --bind 'ctrl-/:change-preview-window(down|hidden|)'"
fi

if (( $+commands[eza] )); then
  export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons --color=always {} | head -200' --preview-window='right:55%:border-left' --bind 'ctrl-/:change-preview-window(down|hidden|)'"
fi

if (( $+commands[fzf] )); then
  source <(fzf --zsh)
  # Ensure fzf widgets work in both Insert and Normal modes
  bindkey -M vicmd '^R' fzf-history-widget
  bindkey -M vicmd '^T' fzf-file-widget
  bindkey -M vicmd '\ec' fzf-cd-widget
fi

# --- fzf-tab (must load after compinit, before autosuggestions & syntax highlighting) ---
for _fzf_tab in \
  /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh \
  /usr/share/zsh/plugins/fzf-tab-git/fzf-tab.plugin.zsh; do
  if [[ -r "$_fzf_tab" ]]; then
    zstyle ':completion:*' menu no
    source "$_fzf_tab"
    zstyle ':fzf-tab:*' use-fzf-default-opts yes
    zstyle ':fzf-tab:*' fzf-flags --height=40% --layout=reverse --border=top --info=inline-right
    zstyle ':fzf-tab:*' switch-group '<' '>'
    if (( $+commands[eza] && $+commands[bat] )); then
      zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons --color=always --group-directories-first $realpath'
      zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --icons --color=always --group-directories-first $realpath'
      zstyle ':fzf-tab:complete:*:*' fzf-preview '[[ -d $realpath ]] && eza -1 --icons --color=always --group-directories-first $realpath || bat -n --color=always --line-range=:200 $realpath 2>/dev/null'
    fi
    break
  fi
done
unset _fzf_tab

# --- Modern CLI aliases & zoxide ---
if (( $+commands[eza] )); then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -la --icons --group-directories-first --git'
  alias la='eza -a --icons --group-directories-first'
  alias lt='eza --tree --level=2 --icons --group-directories-first'
fi

if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# --- Starship prompt ---
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# --- Widget plugins (must be sourced last) ---
if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=8"
  export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
