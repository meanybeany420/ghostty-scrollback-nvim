# Open Ghostty scrollback without changing the pending command.
terminal-scrollback-widget() {
  if [[ -z $GHOSTTY_SURFACE_ID || -n $TMUX$HERDR_PANE_ID ]]; then
    zle -M 'Scrollback needs a direct Ghostty prompt. In Herdr use Ctrl+B, e.'
    return
  fi
  local -i result=0
  zle -I
  SCROLLBACK_ZSH_COMMAND=${ZSH_HIGHLIGHT_STYLES[command]-} \
    SCROLLBACK_ZSH_PRECOMMAND=${ZSH_HIGHLIGHT_STYLES[precommand]-} \
    "$HOME/.local/bin/terminal-scrollback" --zle <> "$TTY" || result=$?
  zle reset-prompt
  (( result == 0 )) || zle -M 'Ghostty scrollback capture did not complete.'
}
zle -N terminal-scrollback-widget
bindkey '^[[121;6u' terminal-scrollback-widget
bindkey -M vicmd '^[[121;6u' terminal-scrollback-widget
