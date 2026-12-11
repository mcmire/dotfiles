if type mise &>/dev/null; then
  zshrc="${ZDOTDIR:-$HOME}/.zshrc"
  activation='eval "$(mise activate zsh)"'
  mkdir -p "$(dirname "$zshrc")"
  grep -qxF "$activation" "$zshrc" 2>/dev/null || printf '%s\n' "$activation" >> "$zshrc"
fi
