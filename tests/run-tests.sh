#!/usr/bin/env bash
# Offline tests: a stub docker binary records every mutating call.
set -uo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
PRUNE="${ROOT_DIR}/bin/docker-prune"
CONFIG="${ROOT_DIR}/config/prune.json"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

STUB_DIR="${TMP_DIR}/stub"
mkdir -p "$STUB_DIR"

cat > "${STUB_DIR}/docker" <<'STUB'
#!/usr/bin/env bash
case "$1" in
  ps)     printf 'c1\nc2\n' ;;
  images) printf 'i1\n' ;;
  rm|rmi|volume)
    printf '%s %s\n' "$1" "$*" >> "${STUB_LOG}"
    ;;
  *) exit 0 ;;
esac
STUB
chmod +x "${STUB_DIR}/docker"

export STUB_LOG="${TMP_DIR}/calls.log"
: > "$STUB_LOG"
PATH="${STUB_DIR}:${PATH}"
export PATH

pass=0
fail=0

check() {
  _name=$1
  _want=$2
  _got=$3
  if [ "$_want" = "$_got" ]; then
    pass=$((pass + 1))
    printf 'ok   %s\n' "$_name"
  else
    fail=$((fail + 1))
    printf 'FAIL %s want=%s got=%s\n' "$_name" "$_want" "$_got"
  fi
}

: > "$STUB_LOG"
"$PRUNE" --dry-run --config "$CONFIG" > "${TMP_DIR}/dry.out" 2>&1
check "dry run exit" "0" "$?"
check "dry run touches nothing" "0" "$(wc -l < "$STUB_LOG" | tr -d ' ')"
check "dry run lists containers" "1" "$(grep -c '^containers: 2$' "${TMP_DIR}/dry.out")"

: > "$STUB_LOG"
"$PRUNE" --force --config "$CONFIG" > "${TMP_DIR}/force.out" 2>&1
check "force exit" "0" "$?"
check "force removes containers" "1" "$(grep -c '^rm rm c1 c2$' "$STUB_LOG")"
check "force removes images" "1" "$(grep -c '^rmi rmi i1$' "$STUB_LOG")"

"$PRUNE" --nope > "${TMP_DIR}/bad.out" 2>&1
check "unknown option exit" "2" "$?"

"$PRUNE" --config "${TMP_DIR}/absent.json" > "${TMP_DIR}/missing.out" 2>&1
check "missing config exit" "3" "$?"

"$PRUNE" --config "$CONFIG" < /dev/null > "${TMP_DIR}/notty.out" 2>&1
check "no tty exit" "1" "$?"

printf 'passed=%s failed=%s\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
