# Zellij shell integration: OSC 133 prompt/command marks + OSC 7 cwd reporting
# Emits standard sequences understood by Zellij >= 0.45 for prompt navigation,
# command selection/copying, command status, and cwd tracking.

[[ -n "$ZELLIJ" && -o interactive ]] || return 0

autoload -Uz add-zsh-hook

typeset -g _zellij_command_running=0

_zellij_osc7() {
  local p=$PWD
  p=${p//\%/%25}
  p=${p// /%20}
  p=${p//\#/%23}
  p=${p//\?/%3F}
  print -rn -- $'\e]7;file://localhost'"$p"$'\a'
}

_zellij_ps1_mark() {
  # Wrap PS1 with OSC 133 A/B marks, removing stale marks first.
  PS1=${PS1//$'%{\e]133;A\a%}'/}
  PS1=${PS1//$'%{\e]133;B\a%}'/}
  PS1=$'%{\e]133;A\a%}'${PS1}$'%{\e]133;B\a%}'
}

_zellij_precmd() {
  local exit_status=$?
  if (( _zellij_command_running )); then
    print -rn -- $'\e]133;D;'"${exit_status}"$'\a'
    _zellij_command_running=0
  fi
  _zellij_osc7
  _zellij_ps1_mark
}

_zellij_preexec() {
  _zellij_command_running=1
  print -rn -- $'\e]133;C;cmdline='"${(q)1}"$'\a'
}

add-zsh-hook precmd _zellij_precmd
add-zsh-hook preexec _zellij_preexec

# Run after prompt has been built on first prompt as well.
_zellij_ps1_mark
