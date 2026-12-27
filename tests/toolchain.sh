#!/bin/sh
# Run in the workspace about to use Blood. See docs/development.md for setup.
set -eu
fail() { echo "Blood setup error: $*" >&2; exit 1; }

case ${BLOOD_CACHE_DIR:-} in
    /*) ;;
    *) fail "set an absolute, private BLOOD_CACHE_DIR" ;;
esac
case "$BLOOD_CACHE_DIR/" in
    "$PWD/"*) fail "keep the cache outside the checkout" ;;
esac
[ -z "${BLOOD_PKG_CACHE:-}${BLOOD_OBJ_CACHE:-}${BLOOD_DB:-}${BLOOD_PKG_OFFICIAL_REPO:-}${BLOOD_STD_SNAPSHOT:-}${BLOOD_TOOLCHAIN_ACTIVE:-}" ] ||
    fail "clear inherited cache, repository, store and dispatch overrides"
[ "${BLOOD_TOOLCHAIN:-}" = local ] && [ "${BLOOD_TOOLCHAIN_AUTO:-}" = 0 ] ||
    fail "use the local toolchain with automatic dispatch disabled"
exe=$(command -v blood) || fail "blood is missing"
case "$exe" in
    /*/blood) ;;
    *) fail "use the absolute distribution directory on PATH" ;;
esac
[ "${BLOOD_STD_STORE:-}" = "${exe%/*}/std-store" ] && [ -s "$BLOOD_STD_STORE/sysroot.k2" ] ||
    fail "expected std-store beside $exe"
blood --json --version | python3 -c '
import json, sys
v = json.load(sys.stdin)
if not v["ok"] or v["version"] != "0.0.25":
    sys.exit(f"Expected Blood 0.0.25, got {v}")
'
if [ "${1:-}" = --probe ]; then
    dir=$(mktemp -d "${TMPDIR:-/tmp}/graphql-server.XXXXXXXX")
    trap 'rm -rf "$dir"' EXIT
    cd "$dir"
    echo 'Package { name: "stdprobe" }' > package.blood
    printf '%s\n' 'namespace stdprobe' 'pub fn ready() -> bool { std.text.ends_with("store", "re") }' > lib.blood
    blood --frozen check
fi
