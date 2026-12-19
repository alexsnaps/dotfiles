# Interactive zsh. Environment and $PATH live in ~/.zshenv.

# Plugin manager ----------------------------------------------------------------
# zinit installs itself, the plugins and the CLI tools below on first start, so
# a new machine only needs this file. `zinit update` updates all of it.
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -d $ZINIT_HOME ]]; then
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "$ZINIT_HOME/zinit.zsh"

# Line editing ----------------------------------------------------------------------
# vi keys, on purpose (zsh would pick them anyway because $EDITOR is nvim).
# Set before anything binds keys, so plugins bind into the right keymaps.
bindkey -v
bindkey -M viins '^?' backward-delete-char # backspace over text typed before entering insert mode
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word

# `v` in normal mode: edit the command line in nvim
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'v' edit-command-line

# Up/Down (and k/j in normal mode) walk the history entries that start with
# what is already typed.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
for key in '^[[A' '^[OA'; do bindkey -M viins $key up-line-or-beginning-search; done
for key in '^[[B' '^[OB'; do bindkey -M viins $key down-line-or-beginning-search; done
bindkey -M vicmd 'k' up-line-or-beginning-search
bindkey -M vicmd 'j' down-line-or-beginning-search
unset key

# History ---------------------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=$HISTSIZE
setopt share_history        # one history across all open shells, written as you go
setopt hist_ignore_space    # a leading space keeps a command out of it
setopt hist_ignore_all_dups # a repeated command replaces its older entry
setopt hist_save_no_dups
setopt hist_find_no_dups
setopt hist_reduce_blanks

# Tools, as release binaries --------------------------------------------------------
# Each one is also linked into ~/.local/bin so that git, nvim and scripts find
# it outside an interactive shell. Their shell init is generated once, at
# install/update time, instead of on every start.

# The release build for this machine, for the tools whose assets zinit cannot
# tell apart by itself.
case $OSTYPE:$CPUTYPE in
  darwin*:arm64)  release_target=aarch64-apple-darwin ;;
  darwin*)        release_target=x86_64-apple-darwin ;;
  *:aarch64)      release_target=aarch64-unknown-linux-gnu ;;
  *)              release_target=x86_64-unknown-linux-gnu ;;
esac

zinit ice as"command" from"gh-r" \
  atclone'ln -sf "$PWD/starship" ~/.local/bin/starship; ./starship init zsh > init.zsh; ./starship completions zsh > _starship' \
  atpull"%atclone" src"init.zsh"
zinit light starship/starship

zinit ice as"command" from"gh-r" \
  atclone'ln -sf "$PWD/zoxide" ~/.local/bin/zoxide; ./zoxide init zsh > init.zsh' \
  atpull"%atclone" src"init.zsh" nocompile'!'
zinit light ajeetdsouza/zoxide

zinit ice as"command" from"gh-r" bpick"*$release_target*" mv"delta*/delta -> delta" \
  atclone'ln -sf "$PWD/delta" ~/.local/bin/delta; ./delta --generate-completion zsh > _delta' \
  atpull"%atclone"
zinit light dandavison/delta

# Plugins ---------------------------------------------------------------------------
zinit light zsh-users/zsh-completions

zinit snippet OMZL::git.zsh # helpers the git aliases call (current branch, main branch)
zinit snippet OMZP::git     # g, gst, gco, gp, ...
zinit snippet OMZP::sudo    # Esc Esc puts sudo in front of the current/last command
zinit snippet OMZP::rust

# fzf: Ctrl-T files, Alt-C cd -------------------------------------------------------
# Before fzf-tab, which takes over Tab from it.
# Preview file content using bat (https://github.com/sharkdp/bat)
export FZF_CTRL_T_OPTS="
  --walker-skip .git,node_modules,target
  --preview 'bat -n --color=always {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'"
source <(fzf --zsh)

# Completion ------------------------------------------------------------------------
# The completion dump is rebuilt (with its security check) at most once a day;
# every other start trusts it.
autoload -Uz compinit
() {
  setopt local_options extended_glob
  if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh-24) ]]; then
    compinit -C
  else
    compinit
  fi
}
zinit cdreplay -q

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'  # `cd doc` finds Documents
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no                          # fzf-tab draws the menu
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:git-checkout:*' sort false        # keep git's recency order

# Tab opens a fuzzy menu; directories and files get a preview. (Loaded with the
# other widget plugins, further down.)
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:complete:(cd|z|__zoxide_z):*' fzf-preview 'eza -1 --color=always --icons=always $realpath'
zstyle ':fzf-tab:complete:(nvim|vi|bat|cat|ls|eza):*' fzf-preview \
  '[[ -d $realpath ]] && eza -1 --color=always --icons=always $realpath || bat -n --color=always --line-range :200 $realpath 2>/dev/null'


# atuin: Ctrl-R ---------------------------------------------------------------------
# History search with directory, exit status and duration. Loaded after fzf so
# that it owns Ctrl-R; Up stays the prefix search from above. Local only: it
# talks to no server unless you run `atuin register` / `atuin login`.
zinit ice as"command" from"gh-r" bpick"atuin-$release_target.tar.gz" mv"atuin*/atuin -> atuin" \
  atclone'ln -sf "$PWD/atuin" ~/.local/bin/atuin; ./atuin init zsh --disable-up-arrow > init.zsh; ./atuin gen-completions --shell zsh > _atuin' \
  atpull"%atclone" src"init.zsh"
zinit light atuinsh/atuin
unset release_target
bindkey -M vicmd '^r' atuin-search-vicmd # normal mode too (fzf had it)

# Transient prompt ------------------------------------------------------------------
# Once a command is accepted its prompt collapses to a bare `❯`, so scrollback
# is commands and output, not a stack of status lines. starship has no switch
# for this in zsh; this is the usual recursive-edit technique.
zle-line-init() {
  emulate -L zsh
  [[ $CONTEXT == start ]] || return 0
  while true; do
    zle .recursive-edit
    local -i ret=$?
    [[ $ret == 0 && $KEYS == $'\4' ]] || break # Ctrl-D on an empty line
    [[ -o ignore_eof ]] || exit 0
  done
  local saved_prompt=$PROMPT saved_rprompt=$RPROMPT
  PROMPT='%F{green}❯%f ' RPROMPT=''
  zle .reset-prompt
  PROMPT=$saved_prompt RPROMPT=$saved_rprompt
  if (( ret )); then
    zle .send-break
  else
    zle .accept-line
  fi
  return ret
}
zle -N zle-line-init

# Ghostty shell integration inside herdr ----------------------------------------------
# Ghostty only injects this into shells it starts itself, not into herdr's panes.
# It gives the vi-mode cursor (bar in insert, block in normal), prompt marks and titles.
if [[ -n $HERDR_ENV && -r $GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration ]]; then
  source "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration"
fi

# Widget plugins --------------------------------------------------------------------
# Loaded right after the first prompt is drawn ("turbo"), so the prompt never
# waits for them. Order matters: fzf-tab first, then the two that wrap every
# widget and therefore have to come after everything that defines one.
zinit wait lucid for \
  Aloxaf/fzf-tab \
  atload'_zsh_autosuggest_start' zsh-users/zsh-autosuggestions \
  zsh-users/zsh-syntax-highlighting

# Aliases & functions ---------------------------------------------------------------
alias ls='eza --icons=auto --git -1' # colours and icons on a terminal, plain text in a pipe
alias cat=bat
alias vi=nvim
alias dotfiles='/usr/bin/git --git-dir=$HOME/.dotfiles.git/ --work-tree=$HOME'

# macOS-style clipboard commands, on whatever the session provides
if [[ -n $WAYLAND_DISPLAY ]] && (( $+commands[wl-copy] )); then
  alias pbcopy='wl-copy'
  alias pbpaste='wl-paste --no-newline'
elif (( $+commands[xsel] )); then
  alias pbcopy='xsel --clipboard --input'
  alias pbpaste='xsel --clipboard --output'
fi

# yazi, and stay in the directory it was left in
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/alxs/.docker/completions $fpath)
autoload -Uz compinit
(( ${+_comps[docker]} )) || compinit
# End of Docker CLI completions

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion


# Added by Antigravity CLI installer
export PATH="/Users/alxs/.local/bin:$PATH"

# pnpm
export PNPM_HOME='/Users/alxs/Library/pnpm'
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
