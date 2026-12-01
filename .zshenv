# A UTF-8 locale, so zsh and tmux count a glyph (prompt, Nerd Font icons) as one character, not
# its bytes. Here and not in .zshrc: `ssh host tmux` starts the tmux server without .zshrc.
# A Mac GUI app (WezTerm) starts with no locale, and ssh can carry a locale this host does not
# have (the Mac's LC_CTYPE=UTF-8 on Linux). So test the effect: é (2 bytes) must be 1 character.
() { local e=$'\xc3\xa9'; (( $#e == 1 )) } || {
  unset LC_ALL LC_CTYPE
  export LANG=en_US.UTF-8
}

if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi
