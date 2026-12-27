#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
root=$PWD
sh tests/toolchain.sh
# Do not let a local Git mirror silently repair missing packages or receipts.
export BLOOD_OFFLINE=1 BLOOD_GIT=/usr/bin/false BLOOD_NO_VERDICT_CACHE=1
dir=$(mktemp -d "${TMPDIR:-/tmp}/graphql-server.XXXXXXXX")
trap 'rm -rf "$dir"' EXIT

# Fail on either stale graph before building. Re-lock only disposable copies.
cp package.blood package.lock "$dir/"
(
    cd "$dir"
    python3 "$root/tests/check-lock.py" core
    blood pkg lock --offline
    cmp package.lock "$root/package.lock"
)
sh tests/http.sh check-lock
blood --frozen check
blood --frozen lint

blood --frozen test --list > "$dir/list"
cat "$dir/list"
sed -n 's/ (depth .*//p' "$dir/list" | LC_ALL=C sort > "$dir/names"
diff -u tests/core-tests.txt "$dir/names"
count=$(awk 'END {print NR}' tests/core-tests.txt)
test_core() {
    blood --frozen test "$@" > "$dir/results" || { cat "$dir/results"; exit 1; }
    cat "$dir/results"
    grep -q "executed=$count passed=$count failed=0 skipped=0 refused=0" "$dir/results"
}
test_core
test_core --release
sh tests/consumer.sh
sh tests/http.sh test
