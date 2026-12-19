# Environment for every zsh: interactive shells, scripts, and whatever a
# desktop launcher or editor spawns. Keep it cheap; nothing interactive here.

export EDITOR=nvim
export VISUAL=nvim
export MANPAGER='nvim +Man!' # man pages in nvim: links, search, folds
export BAT_THEME=base16

# -U: every entry once, however often this file or a tool's installer adds it.
typeset -U path PATH
path=(
  ~/.local/bin
  ~/.cargo/bin
  $path
  ~/.radicle/bin
  ~/.local/share/JetBrains/Toolbox/scripts
)
