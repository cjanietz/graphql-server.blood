#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
root=$PWD
dir=$(mktemp -d "${TMPDIR:-/tmp}/graphql-server.XXXXXXXX")
trap 'rm -rf "$dir"' EXIT
mkdir "$dir/graphql_server" "$dir/client"
cp ./*.blood "$dir/graphql_server/"
cp examples/basic.blood.example "$dir/client/basic_tests.blood"
cp tests/extensions.blood.example "$dir/client/extensions_tests.blood"
echo 'Workspace { members: ["graphql_server", "client"] }' > "$dir/workspace.blood"
echo 'Package { name: "client", deps: [Dep { name: "graphql_server", caps: [] }] }' > "$dir/client/package.blood"
cp package.lock "$dir/"
cd "$dir"
sh "$root/tests/toolchain.sh"
export BLOOD_OFFLINE=1 BLOOD_GIT=/usr/bin/false BLOOD_NO_VERDICT_CACHE=1
python3 "$root/tests/check-lock.py" core
blood pkg lock --offline
cmp package.lock "$root/package.lock"
blood --frozen test -k 'consumer ' >results || { cat results; exit 1; }
cat results
grep -q 'executed=7 passed=7 failed=0 skipped=0 refused=0' results
