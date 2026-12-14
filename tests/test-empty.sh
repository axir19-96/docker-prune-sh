#!/usr/bin/env bash
# Empty candidate sets should exit 0 and never call a mutating docker command.
set -uo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "${TMP_DIR}/stub"
cat > "${TMP_DIR}/stub/docker" <<'STUB'
#!/usr/bin/env bash
case "$1" in
  ps|images) exit 0 ;;
  *) printf 'unexpected call: %s\n' "$1" >&2; exit 9 ;;
esac
STUB
chmod +x "${TMP_DIR}/stub/docker"

PATH="${TMP_DIR}/stub:${PATH}"
export PATH

output=$("${ROOT_DIR}/bin/docker-prune" --force --config "${ROOT_DIR}/config/prune.json")
status=$?

if [ "$status" -ne 0 ]; then
  printf 'expected exit 0, got %s\n' "$status" >&2
  exit 1
fi

case "$output" in
  *"nothing to prune"*) exit 0 ;;
  *) printf 'missing empty-set message\n' >&2; exit 1 ;;
esac
