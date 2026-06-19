#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=lib/history_format.sh
source "$SCRIPT_DIR/lib/history_format.sh"

die() {
  printf 'history-search: %s\n' "$*" >&2
  exit 2
}

usage() {
  cat <<'EOF'
Usage: bash_history_search.sh [options]

Search a Bash history file that uses #<epoch> timestamp markers.

Options:
  --file PATH       History file to read (default: $HISTFILE or ~/.bash_history)
  --query TEXT      Case-insensitive substring filter
  --limit N         Maximum rows to print (default: 20)
  --timestamps      Print formatted timestamps before commands
  --no-dedupe       Keep repeated commands instead of collapsing them
  -h, --help        Show this help text
EOF
}

history_file=${HISTFILE:-$HOME/.bash_history}
limit=20
query=""
dedupe=1
show_time=0

while (($# > 0)); do
  case "$1" in
    --file)
      [[ $# -ge 2 ]] || die "missing value for --file"
      history_file=$2
      shift 2
      ;;
    --query)
      [[ $# -ge 2 ]] || die "missing value for --query"
      query=$2
      shift 2
      ;;
    --limit)
      [[ $# -ge 2 ]] || die "missing value for --limit"
      limit=$2
      shift 2
      ;;
    --timestamps)
      show_time=1
      shift
      ;;
    --no-dedupe)
      dedupe=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
done

[[ -r $history_file ]] || die "cannot read history file: $history_file"
[[ $limit =~ ^[1-9][0-9]*$ ]] || die "limit must be a positive integer"

declare -A latest=()
declare -a rows=()

while IFS=$'\t' read -r stamp command; do
  [[ -z $command ]] && continue
  history_match "$command" "$query" || continue
  if ((dedupe)); then
    previous=${latest[$command]:-}
    if [[ -z $previous || $stamp -gt $previous ]]; then
      latest[$command]=$stamp
    fi
  else
    rows+=("$stamp"$'\t'"$command")
  fi
done < <(history_collect "$history_file")

if ((dedupe)); then
  for command in "${!latest[@]}"; do
    rows+=("${latest[$command]}"$'\t'"$command")
  done
fi

if ((${#rows[@]} == 0)); then
  exit 0
fi

mapfile -t sorted < <(printf '%s\n' "${rows[@]}" | sort -t $'\t' -k1,1nr -k2,2)
count=0
for row in "${sorted[@]}"; do
  if ((count >= limit)); then
    break
  fi
  IFS=$'\t' read -r stamp command <<< "$row"
  if ((show_time)); then
    printf '%s  %s\n' "$(history_stamp "$stamp")" "$command"
  else
    printf '%s\n' "$command"
  fi
  count=$((count + 1))
done
