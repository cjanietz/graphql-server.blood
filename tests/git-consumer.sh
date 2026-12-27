#!/bin/sh
# Run from a checkout of the revision under test.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
source_url=${1:?expected Git URL}
revision=${2:?expected full commit SHA}
[ "$(git rev-parse HEAD)" = "$revision" ] || { echo "Expected the full checkout SHA" >&2; exit 1; }
dir=$(mktemp -d "${TMPDIR:-/tmp}/graphql-server.XXXXXXXX")
trap 'rm -rf "$dir"' EXIT
mkdir "$dir/client"
export BLOOD_CACHE_DIR="$dir/cache"
cp examples/query.blood.example "$dir/client/query_tests.blood"
cd "$dir/client"
sh "$root/tests/toolchain.sh"
echo 'Package { name: "client" }' > package.blood
blood pkg add "$source_url" --name=graphql_server --rev="$revision"
blood pkg lock
export BLOOD_OFFLINE=1 BLOOD_GIT=/usr/bin/false BLOOD_NO_VERDICT_CACHE=1
python3 "$root/tests/check-lock.py" git "$source_url" "$revision"
cp package.lock before.lock
check_query() {
    blood --frozen test -k 'consumer greeting' >results || { cat results; exit 1; }
    cat results
    grep -q 'executed=1 passed=1 failed=0 skipped=0 refused=0' results
}
blood --frozen check
check_query
blood pkg lock --offline
cmp before.lock package.lock
check_query
cmp before.lock package.lock
