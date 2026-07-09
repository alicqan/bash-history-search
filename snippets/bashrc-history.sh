# shellcheck shell=bash
# Source this from ~/.bashrc to add a short history search helper.
HISTTIMEFORMAT='%F %T '
shopt -s histappend
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
hs() {
  local helper="${BASH_SOURCE[0]%/*}/../bash_history_search.sh"
  if [[ -x $helper ]]; then
    "$helper" --file "${HISTFILE:-$HOME/.bash_history}" "$@"
  else
    printf 'hs: helper not found next to snippet\n' >&2
    return 1
  fi
}
