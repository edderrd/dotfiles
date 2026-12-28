## enable this if there's no pretty colors
# export TERM="xterm-256color"   # pretty colors

# solve too many files open error
#ulimit -n 4096

[[ -f ~/.zsh/brew.zsh ]] && source ~/.zsh/brew.zsh
[[ -f ~/.zsh/goto.zsh ]] && source ~/.zsh/goto.zsh

# my path
export PATH=/usr/local/bin:/usr/local/sbin/$HOME/.local/bin:$PATH:$HOME/.bin:/usr/local/share/npm/bin:~/.composer/vendor/bin

# loading item2 integrations
test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

export PATH="/usr/local/opt/openssl/bin:$PATH"


## avr-gcc path used by qmk firmware
export PATH="/usr/local/opt/avr-gcc@8/bin:$PATH"

## mysql-client
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"

## kitty terminal aliases
if [[ $TERM == "xterm-kitty" ]]; then
  # alias ssh="kitty +kitten ssh"
fi

## kitty terminal aliases
if [[ $TERM == "wezterm" ]]; then
  alias ssh="wezterm ssh"
fi

##########
# ripgrep
##########
if (( $+commands[rg] )); then
    alias grep="rg --color=auto"
else
    alias grep="grep --colour=auto"
fi

## raycast confetti
# alias confetti="open raycast://confetti"

FPATH="/opt/homebrew/share/zsh/site-functions:${FPATH}"

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

alias ssh='export TERM="xterm-256color"; ssh'
alias sshp="ssh -o ProxyCommand='nc -x 127.0.0.1:9999 %h %p' -E /dev/null"

# Lando
export PATH="/Users/edder/.lando/bin${PATH+:$PATH}"; #landopath

# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/edder/.docker/completions $fpath)
(( ${+_comps[docker]} )) || compinit
# End of Docker CLI completions

## worktrunk command
if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

## show a rex notification when you append at the end using a `; fin`

autoload -Uz add-zsh-hook
_fin_remember() { _FIN_LINE="$1" }            # zsh passes the full command line, e.g. "npm i; fin"
add-zsh-hook preexec _fin_remember

fin() {
  local s=$?                                   # exit status of the command before it
  local msg
  if (( $# )); then msg="$*"; else msg="$_FIN_LINE"; fi
  msg="${msg//[[:cntrl:]]/ }"                  # the protocol forbids control chars (newline, tab)
  msg="${msg#"${msg%%[![:space:]]*}"}"         # trim leading spaces
  (( ${#msg} > 200 )) && msg="${msg[1,200]}..."   # protocol cap is 2048 bytes; keep it readable
  local state=done
  [[ $s -ne 0 ]] && { state=error; msg="$msg (exit $s)"; }
  printf '\033]7501;state=%s:app=shell:msg=%s\033\\' \
    "$state" "$(printf '%s' "${msg:-Command finished}" | base64 | tr -d '\n')"
  return $s
}
