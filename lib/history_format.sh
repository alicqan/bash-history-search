#!/usr/bin/env bash
# shellcheck shell=bash
# Shared parsing helpers for bash_history_search.sh.

history_stamp() {
  local stamp=$1
  if [[ $stamp =~ ^[0-9]+$ ]]; then
    printf '%(%Y-%m-%d %H:%M:%S)T' "$stamp"
  else
    printf 'unknown-time'
  fi
}

history_match() {
  local command=$1 query=$2
  [[ -z $query || ${command,,} == *${query,,}* ]]
}

history_collect() {
  local file=$1 line stamp=0
  while IFS= read -r line || [[ -n $line ]]; do
    if [[ $line =~ ^#([0-9]{9,})$ ]]; then
      stamp=${BASH_REMATCH[1]}
      continue
    fi
    if [[ -z $line ]]; then
      continue
    fi
    printf '%s\t%s\n' "$stamp" "$line"
  done < "$file"
}
