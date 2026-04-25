#!/usr/bin/env bash
# Shared helpers: line counting, boolean config lookup, and the prompt.

count_lines() {
  if [ -z "$1" ]; then
    printf '0\n'
    return 0
  fi
  printf '%s\n' "$1" | awk 'NF { n++ } END { print n + 0 }'
}

json_bool() {
  # json_bool FILE KEY DEFAULT
  _file=$1
  _key=$2
  _default=$3
  _value=$(sed -n "s/.*\"${_key}\"[[:space:]]*:[[:space:]]*\(true\|false\).*/\1/p" "$_file" | head -n 1)
  if [ -z "$_value" ]; then
    printf '%s\n' "$_default"
    return 0
  fi
  printf '%s\n' "$_value"
}

confirm() {
  _prompt=$1
  if [ ! -t 0 ]; then
    printf '%s? no tty attached, refusing\n' "$_prompt" >&2
    return 1
  fi
  printf '%s? [y/N] ' "$_prompt"
  read -r _answer || _answer=""
  case "$_answer" in
    y|Y|yes|YES) return 0 ;;
    *) return 1 ;;
  esac
}
