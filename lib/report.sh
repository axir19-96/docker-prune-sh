#!/usr/bin/env bash
# Human readable output for candidate lists and run summaries.

report_candidates() {
  _label=$1
  _count=$2
  _ids=$3
  printf '%s: %s\n' "$_label" "$_count"
  if [ -n "$_ids" ]; then
    printf '%s\n' "$_ids" | sed 's/^/  /'
  fi
}

report_summary() {
  _containers=$1
  _images=$2
  _mode=$3
  printf 'mode=%s containers=%s images=%s\n' "$_mode" "$_containers" "$_images"
}
