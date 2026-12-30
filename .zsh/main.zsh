startTimeGlobal="$(gdate +%s%N | cut -b1-13)"
startTime="$(gdate +%s%N | cut -b1-13)"

RED='\033[0;31m'
RED_BG='\033[97;41m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
GREEN='\033[0;32m'
NC='\033[0m'

function yellow() {
  echo "${YELLOW}$@${NC}"
}

function red() {
  echo "${RED}$@${NC}"
}

function red-bg() {
  if [[ $# -gt 0 ]]; then
    echo "${RED_BG}$@${NC}"
  else
    while IFS= read -r line; do
      echo "${RED_BG}${line}${NC}"
    done
  fi
}

function box() {
  local msg="$*"
  local len=${#msg}
  local padding=$(printf '%*s' $((len + 2)) '')
  echo ""
  echo " ${padding} "
  echo "  ${msg}  "
  echo " ${padding} "
  echo ""
}

# Ask a yes/no question. Returns 0 for yes, 1 for no.
# Usage: ask_yn "Question?" [y|n] [--continue-on-timeout]
# Example:
#   if ask_yn "Delete files?" n --continue-on-timeout; then
#     rm -rf ./files
#   fi
# Always use the `if` form, never `ask_yn ... && cmd`. Aliases expand textually,
# so if `cmd` is an alias containing `|| ...` the action can run even when the
# answer is no. ask_yn can't guard against that itself.
function ask_yn() {
  local question="$1"
  local default="${2:-n}"
  local continue_on_timeout=0
  local prompt answer

  for arg in "$@"; do
    [[ "$arg" == "--continue-on-timeout" ]] && continue_on_timeout=1
  done

  # Unattended shells (e.g. software-factory) take the default without asking
  if [[ -n "$DOTFILES_SKIP_PROMPTS" ]]; then
    [[ "$default" == [yY] ]]
    return
  fi

  if [[ "$default" == [yY] ]]; then
    prompt="[Y/n]"
  else
    prompt="[y/N]"
  fi

  if [[ $continue_on_timeout -eq 1 ]]; then
    printf "%s %s (continuing in 5s) " "$question" "$prompt"
  else
    printf "%s %s " "$question" "$prompt"
  fi
  if [[ $continue_on_timeout -eq 1 ]]; then
    if ! read -r -t 5 answer; then
      echo "(timed out, using default: $default)"
      answer="$default"
    fi
  else
    read -r answer
  fi

  [[ "${answer:-$default}" == [yY] ]]
}

# Inserts <line> right after the first line exactly equal to <anchor>,
# By default: unless <line> already appears in <file>. Matches whole lines as plain text.
# Use -a|--always flag to insert unconditionally
# Usage: add_line_after [-a|--always] <line> <anchor> <file>
# Example: add_line_after --always 'Line to always include' '# Heading' file-to-edit.md
add_line_after() {
  local -a always
  zparseopts -D -F -- a=always -always=always || return 2
  if (( $# != 3 )); then
    print -u2 "usage: add_line_after [-a|--always] <line> <anchor> <file>"; return 2
  fi
  local line=$1 anchor=$2 file=$3
  [[ -f $file ]] || { print -u2 "add_line_after: no such file: $file"; return 1 }
  if (( ! $#always )) && grep -qxF -- "$line" "$file"; then
    return 0
  fi
  grep -qxF -- "$anchor" "$file" || { print -u2 "add_line_after: anchor not found in $file: $anchor"; return 1 }
  local tmp
  tmp=$(mktemp) || return 1
  LINE=$line ANCHOR=$anchor awk '
    { print }
    !done && $0 == ENVIRON["ANCHOR"] { print ENVIRON["LINE"]; done = 1 }
  ' "$file" > "$tmp" && cat "$tmp" > "$file"
  rm -f "$tmp"
}

function cyan() {
  echo "${CYAN}$@${NC}"
}

function blue() {
  echo "${BLUE}$@${NC}"
}

function purple() {
  echo "${PURPLE}$@${NC}"
}

function green() {
  echo "${GREEN}$@${NC}"
}

function info() {
  blue "[INFO] $@"
}

function info-secondary() {
  purple "[INFO] $@"
}

function success() {
  green "[SUCCESS] $@"
}

function warn() {
  yellow "[WARN] $@"
}

function error() {
  red "[ERROR] $@"
}

# Usage: run-hooks <array-name>
# Calls each function (or alias) named in the array, continuing past failures.
# Returns non-zero if any hook failed.
function run-hooks() {
  local hook failed=0
  for hook in "${(@P)1}"; do
    # "$hook" bypasses alias expansion, so run an alias's own definition instead
    if (( $+aliases[$hook] )); then
      eval "$aliases[$hook]" || { warn "Hook '$hook' failed"; failed=1; }
    else
      "$hook" || { warn "Hook '$hook' failed"; failed=1; }
    fi
  done
  return $failed
}

. "/Users/george.gillams/Documents/github.com/georgegillams/dotfiles/system-install/00-setup-type.sh" >/dev/null
info "Machine configuration: $setup_type"

export ZSH=$HOME/.oh-my-zsh
export USER_ZSH="/Users/george.gillams/Documents/github.com/georgegillams/dotfiles/.zsh"

export JAVA_HOME="/Library/Java/JavaVirtualMachines/adoptopenjdk-8.jdk/Contents/Home"
export ANDROID_SDK_ROOT="$HOME/Library/Android/sdk"
export ANDROID_HOME="$ANDROID_SDK_ROOT"
export TERM="xterm-256color"
export GPG_TTY=$(tty)

if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='vim'
fi

export PATH=~/usr/bin:/bin:/usr/sbin:/sbin:~/go/bin/:$PATH

# Auto-attach to tmux in every new iTerm2 window/tab
# if [[ "$TERM_PROGRAM" == "iTerm.app" ]] && command -v tmux &>/dev/null && [[ -z "$TMUX" ]]; then
#   tmux new-session
# fi

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

endTime="$(gdate +%s%N | cut -b1-13)"
info "ZSH loaded ($((endTime-startTime))ms)"
startTime="$(gdate +%s%N | cut -b1-13)"

HIST_STAMPS="dd/mm/yyyy"

plugins=(
  git macos
  # zsh-autosuggestions
  # fzf-tab
)

# asdf — only configure when installed via brew
_asdf_sh="$(brew --prefix asdf 2>/dev/null)/libexec/asdf.sh"
if [[ -f "$_asdf_sh" ]]; then
  . "$_asdf_sh"
fi
unset _asdf_sh

# nvm — only configure when installed
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
_nvm_sh=""
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  _nvm_sh="$NVM_DIR/nvm.sh"
elif [[ -s "$(brew --prefix nvm 2>/dev/null)/nvm.sh" ]]; then
  _nvm_sh="$(brew --prefix nvm)/nvm.sh"
fi
if [[ -n "$_nvm_sh" ]]; then
  . "$_nvm_sh"
fi
unset _nvm_sh

# rvm — only configure when installed
if [[ -d "$HOME/.rvm/bin" ]]; then
  export PATH="$PATH:$HOME/.rvm/bin"
  [[ -s "$HOME/.rvm/scripts/rvm" ]] && source "$HOME/.rvm/scripts/rvm"
fi

# rbenv — only configure when installed
if command -v rbenv &>/dev/null; then
  eval "$(rbenv init - zsh)"
fi

endTime="$(gdate +%s%N | cut -b1-13)"
info "Plugins loaded ($((endTime-startTime))ms)"
startTime="$(gdate +%s%N | cut -b1-13)"

# Sourced files append function names to these to extend the matching commands:
#   startup_check_callbacks - deferred checks (e.g. "tokens need rotating?")
#                             run once the shell has finished loading
#   fix_all_callbacks       - fixes queued by startup checks, run by fix-all
#   daily_backup_hooks      - extra steps run by daily-backup
#   rebuild_hooks           - extra steps run by zsh-rebuild
# Entries are function or alias names to call, never evaluated directly, to
# prevent injection of arbitrary commands.
startup_check_callbacks=()
typeset -gU fix_all_callbacks=()
daily_backup_hooks=()
rebuild_hooks=()

# Usage: fix-required <WHAT> <fix-function>
# Warns that <WHAT> is required and queues <fix-function> for fix-all.
function fix-required() {
  box "$1 REQUIRED. RUN fix-all (or $2) ASAP." | red-bg
  fix_all_callbacks+=("$2")
}

# Because sourcing this can be noisy, route output to /dev/null
source $ZSH/oh-my-zsh.sh >> /dev/null

source $USER_ZSH/docker.zsh
source $USER_ZSH/git.zsh
source $USER_ZSH/lang.zsh
source $USER_ZSH/npm.zsh
source $USER_ZSH/system.zsh
source $USER_ZSH/personal.zsh
source $USER_ZSH/vscode.zsh
source $USER_ZSH/network.zsh
source $USER_ZSH/kubectl.zsh

if [[ -f $USER_ZSH/typeform.zsh ]]; then
  source $USER_ZSH/typeform.zsh
fi
if [[ -f "$HS_DOTFILES/.zsh/hs.zsh" ]]; then
  source "$HS_DOTFILES/.zsh/hs.zsh"
fi

alias tmux-kill-server='tmux kill-server'
alias tmux-reload='tmux source-file ~/.tmux.conf'

alias dec='declare -f'

alias clear-scrollback-buffer='printf "\e]1337;ClearScrollback\a"'

function gif-make-loop-forever() { convert -delay 5 -loop 0 $@ $@ }

alias optimise-all-pngs='find . -name "*.png" -exec imageoptim {} \;'
alias daily-sign-in='open /Applications/1Password.app && tf-daily-sign-in'

 if [ -x "$(which cursor)" ]; then
   CODE_EDITOR_CMD='cursor'
 else
   CODE_EDITOR_CMD='code'
 fi
# With no args, open the root of the current git repo (if inside one),
# otherwise the current directory (unless it's ~)
unalias open-code-editor 2>/dev/null
function open-code-editor() {
  local root
  if [[ $# -eq 0 && "$PWD" == "$HOME" ]]; then
    if ! ask_yn "Open code editor in ~/?" n --continue-on-timeout; then
      return 1
    fi
  fi
  if [[ $# -eq 0 ]] && root=$(git-repo-root); then
    $CODE_EDITOR_CMD "$root"
  elif [[ $# -eq 0 && "$PWD" != "$HOME" ]]; then
    $CODE_EDITOR_CMD .
  else
    $CODE_EDITOR_CMD "$@"
  fi
}
alias c='open-code-editor'

alias lightroom-delete-preview-files='find . -name "*Previews.lrdata" -exec rm -rf {} \;'
alias premiere-install-LUTs='cd ~/Library/Application\ Support/Adobe/Common/LUTs && mkdir -p Creative Technical && open ./'
alias delete-lrf-files='find . -name "*.LRF" -exec rm -rf {} \; && find . -name "*.SRT" -exec rm -rf {} \;'

function has-nix-project() {
  [[ -f flake.nix || -f shell.nix || -f default.nix ]]
}

function has-asdf() {
  command -v asdf &>/dev/null
}

function has-nvm() {
  command -v nvm &>/dev/null
}

function has-rvm() {
  command -v rvm &>/dev/null
}

function has-rbenv() {
  command -v rbenv &>/dev/null
}

# NOTE: Actual version switching is handled automagically by asdf.
# This function is just used for automatic installation and info logging.
function load-asdf() {
  if ! has-asdf || [[ ! -f .tool-versions || ! -r .tool-versions ]]; then
    return
  fi

  startTime="$(gdate +%s%N | cut -b1-13)"

  # If versions are not installed, install them
  if asdf current 2>&1 | grep -q "false - Run"; then
    asdf install
  fi

  endTime="$(gdate +%s%N | cut -b1-13)"
  if command -v node &>/dev/null; then
    info-secondary "asdf Node version $(node -v) set ($((endTime-startTime))ms)"
    if command -v iterm2_set_user_var &>/dev/null; then
      iterm2_set_user_var nodeVersion $(node -v | cut -d'v' -f2-)
    fi
  else
    info-secondary "asdf versions set ($((endTime-startTime))ms)"
  fi
}

function load-nvm() {
  if ! has-nvm || [[ ! -f .nvmrc || ! -r .nvmrc ]]; then
    return
  fi

  startTime="$(gdate +%s%N | cut -b1-13)"
  local nvmrc_version
  nvmrc_version="$(tr -d '[:space:]' < .nvmrc)"

  if ! nvm use "$nvmrc_version" 2>/dev/null; then
    nvm install "$nvmrc_version"
    nvm use "$nvmrc_version"
  fi

  endTime="$(gdate +%s%N | cut -b1-13)"
  if command -v node &>/dev/null; then
    info-secondary "nvm Node version $(node -v) set ($((endTime-startTime))ms)"
    if command -v iterm2_set_user_var &>/dev/null; then
      iterm2_set_user_var nodeVersion $(node -v | cut -d'v' -f2-)
    fi
  fi
}

function load-rvm() {
  if ! has-rvm || [[ ! -f .ruby-version || ! -r .ruby-version ]]; then
    return
  fi

  startTime="$(gdate +%s%N | cut -b1-13)"
  rvm use
  endTime="$(gdate +%s%N | cut -b1-13)"
  if command -v ruby &>/dev/null; then
    info-secondary "Ruby version $(ruby -v) set ($((endTime-startTime))ms)"
    if command -v iterm2_set_user_var &>/dev/null; then
      iterm2_set_user_var rubyVersion $(rvm current 2>/dev/null | cut -d'-' -f2-)
    fi
  fi
}

function load-rbenv() {
  if ! has-rbenv || [[ ! -f .ruby-version || ! -r .ruby-version ]]; then
    return
  fi

  startTime="$(gdate +%s%N | cut -b1-13)"
  rbenv local
  endTime="$(gdate +%s%N | cut -b1-13)"
  if command -v ruby &>/dev/null; then
    info-secondary "rbenv Ruby version $(ruby -v) set ($((endTime-startTime))ms)"
    if command -v iterm2_set_user_var &>/dev/null; then
      iterm2_set_user_var rubyVersion $(rbenv version-name 2>/dev/null)
    fi
  fi
}

function apply-tool-versions() {
  if has-nix-project; then
    return
  fi

  if has-asdf && [[ -f .tool-versions && -r .tool-versions ]]; then
    load-asdf
    return
  fi

  if [[ -f .nvmrc && -r .nvmrc ]] && has-nvm; then
    load-nvm
    return
  fi

  if [[ -f .ruby-version && -r .ruby-version ]] && has-rvm; then
    load-rvm
    return
  fi

  if [[ -f .ruby-version && -r .ruby-version ]] && has-rbenv; then
    load-rbenv
    return
  fi
}

endTime="$(gdate +%s%N | cut -b1-13)"
info "Aliases ready ($((endTime-startTime))ms)"

startTime="$(gdate +%s%N | cut -b1-13)"

# iTerm custom commands:
function iterm2_print_user_vars() {
  iterm2_set_user_var ipAddress $(ipconfig getifaddr en0)
}

endTime="$(gdate +%s%N | cut -b1-13)"
info "iTerm user variables set ($((endTime-startTime))ms)"

startTime="$(gdate +%s%N | cut -b1-13)"

function on-change-dir() {
  apply-tool-versions
}

#Auto switch nvm versions:
autoload -U add-zsh-hook
add-zsh-hook chpwd on-change-dir

endTime="$(gdate +%s%N | cut -b1-13)"
info "chpwd hooks initialised ($((endTime-startTime))ms)"

startTime="$(gdate +%s%N | cut -b1-13)"
if [ -x "$(which starship)" ]; then
  eval "$(starship init zsh)"
fi
endTime="$(gdate +%s%N | cut -b1-13)"
info "starship initialised ($((endTime-startTime))ms)"

on-change-dir

endTimeGlobal="$(gdate +%s%N | cut -b1-13)"
info "Total time taken: $((endTimeGlobal-startTimeGlobal))ms"

function _done_within_week() {
  local last="$1" one_week=$((7 * 24 * 60 * 60))
  [[ -n "$last" ]] && (( $(date +%s) - last < one_week ))
}

function _update_is_recent() { _done_within_week "$(get-last-update)" }
function _backup_is_recent() { _done_within_week "$(get-last-backup)" }

# Startup checks only warn; they never prompt, so automated tab/command
# launches aren't blocked. Instead they queue their fix in fix_all_callbacks,
# and `fix-all` runs them later without re-checking.
function _check_recent_update() {
  if _update_is_recent; then
    success "Recent update done"
  else
    fix-required "UPDATE" system-update-apps
  fi
}
startup_check_callbacks+=(_check_recent_update)

function _check_recent_backup() {
  if _backup_is_recent; then
    success "Recent backup done"
  else
    fix-required "BACKUP" daily-backup
  fi
}
startup_check_callbacks+=(_check_recent_backup)

# Run the fixes queued by startup checks
function fix-all() {
  if (( ${#fix_all_callbacks} == 0 )); then
    success "Nothing to fix"
    return
  fi
  local -a pending=("${fix_all_callbacks[@]}")
  fix_all_callbacks=()
  run-hooks pending
}

# PostgreSQL
if [ -d "/opt/homebrew/opt/libpq/bin" ]; then
  export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
fi


export PATH="/Users/george.gillams/.local/bin:$PATH"

### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
export PATH="/Users/george.gillams/.rd/bin:$PATH"
### MANAGED BY RANCHER DESKTOP END (DO NOT EDIT)

# Run deferred startup checks now that everything is loaded
run-hooks startup_check_callbacks
unset startup_check_callbacks
