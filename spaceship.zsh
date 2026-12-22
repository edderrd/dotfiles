SPACESHIP_PROMPT_ORDER=(
  time
  os
  dir
  user
  host
  git
  node
  ruby
  xcode
  swift
  golang
  php
  rust
  docker
  venv
  package
  line_sep
  char
)

## Right prompt
SPACESHIP_RPROMPT_ORDER=(
  exec_time
)
# Show the prefix even when exec_time is the first (and only) right-side section
SPACESHIP_RPROMPT_FIRST_PREFIX_SHOW=true

## Separator (shown as the prefix of the sections after the first one)
# Swap the glyph: │ \u2502, ┃ \u2503, ┊ \u250a, ▏ \u258f, powerline thin \ue0b1 / \ue0b5
_SEP_GLYPH=$'\u2502'
SEPARATOR="%F{240}${_SEP_GLYPH}%f "
unset _SEP_GLYPH

## OS
SPACESHIP_OS_SHOW="${SPACESHIP_OS_SHOW=true}"
SPACESHIP_OS_PREFIX=""
SPACESHIP_OS_SUFFIX=" "
SPACESHIP_OS_COLOR="white"

# Resolve the icon once at load time, not on every prompt
case "$OSTYPE" in
  darwin*) typeset -g _SPACESHIP_OS_ICON=$'\uf179' ;;   # Apple
  linux*)
    _os_id=$(. /etc/os-release 2>/dev/null; echo "$ID")
    case "$_os_id" in
      ubuntu) typeset -g _SPACESHIP_OS_ICON=$'\uf31b' ;;
      debian) typeset -g _SPACESHIP_OS_ICON=$'\uf306' ;;
      arch)   typeset -g _SPACESHIP_OS_ICON=$'\uf303' ;;
      fedora) typeset -g _SPACESHIP_OS_ICON=$'\uf30a' ;;
      nixos)  typeset -g _SPACESHIP_OS_ICON=$'\uf313' ;;
      *)      typeset -g _SPACESHIP_OS_ICON=$'\uf17c' ;; # Tux
    esac
    unset _os_id
    ;;
  *) typeset -g _SPACESHIP_OS_ICON=$'\uf108' ;;
esac

spaceship_os() {
  [[ $SPACESHIP_OS_SHOW == false ]] && return

  spaceship::section \
    --color "$SPACESHIP_OS_COLOR" \
    --prefix "$SPACESHIP_OS_PREFIX" \
    --suffix "$SPACESHIP_OS_SUFFIX" \
    "$_SPACESHIP_OS_ICON"
}


## DIR
SPACESHIP_DIR_PREFIX=""

## GIT
SPACESHIP_GIT_SYMBOL="󰊢 "
SPACESHIP_GIT_PREFIX=$SEPARATOR
SPACESHIP_GIT_STATUS_MODIFIED=" "
SPACESHIP_GIT_STATUS_UNTRACKED=" "
SPACESHIP_GIT_STATUS_STASHED=" "
SPACESHIP_GIT_STATUS_PREFIX=" " 
SPACESHIP_GIT_STATUS_SUFFIX="" 
SPACESHIP_GIT_STATUS_COLOR="yellow"
SPACESHIP_GIT_STATUS_AHEAD="󰁞 "
SPACESHIP_GIT_STATUS_BEHIND="󰁆 "
SPACESHIP_GIT_STATUS_DIVERGED="󰹺 "
SPACESHIP_GIT_STATUS_DELETED=" "

## Package
SPACESHIP_PACKAGE_SYMBOL=" "
SPACESHIP_PACKAGE_PREFIX=$SEPARATOR
SPACESHIP_PACKAGE_COLOR="grey"

## Node.js
SPACESHIP_NODE_SYMBOL="󰎙 "
SPACESHIP_NODE_PREFIX=$SEPARATOR

## Docker
SPACESHIP_DOCKER_SYMBOL=" "
SPACESHIP_DOCKER_PREFIX=$SEPARATOR

## PHP
SPACESHIP_PHP_SYMBOL=" "
SPACESHIP_PHP_PREFIX=$SEPARATOR

# Ruby

SPACESHIP_RUBY_SYMBOL=" "
SPACESHIP_RUBY_PREFIX=$SEPARATOR

## Xcode / Swift / Go / Rust / Python venv
SPACESHIP_XCODE_PREFIX=$SEPARATOR
SPACESHIP_SWIFT_PREFIX=$SEPARATOR
SPACESHIP_GOLANG_PREFIX=$SEPARATOR
SPACESHIP_RUST_PREFIX=$SEPARATOR
SPACESHIP_VENV_PREFIX=$SEPARATOR

## user
SPACESHIP_USER_PREFIX="$SEPARATOR  "
SPACESHIP_USER_SUFFIX=""

## Hostname
SPACESHIP_HOST_PREFIX="@"
SPACESHIP_HOST_SUFFIX=" "

## Execution time
SPACESHIP_EXEC_TIME_PREFIX="󰔟 "
SPACESHIP_EXEC_TIME_SUFFIX=""

## Char
SPACESHIP_CHAR_SYMBOL="╰─► "
SPACESHIP_CHAR_SYMBOL_FAILURE="╰─󰞔 "
SPACESHIP_CHAR_SYMBOL_SECONDARY="╰─ "
