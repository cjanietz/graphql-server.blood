#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
mkdir "$dir/graphql_server" "$dir/client"
cp ./*.blood "$dir/graphql_server/"
cp examples/basic.blood.example "$dir/client/basic_tests.blood"
cp tests/extensions.blood.example "$dir/client/extensions_tests.blood"
echo 'Workspace { members: ["graphql_server", "client"] }' > "$dir/workspace.blood"
echo 'Package { name: "client", deps: [Dep { name: "graphql_server", caps: [] }] }' > "$dir/client/package.blood"
cp package.lock "$dir/"
mkdir "$dir/.blood"
cp -R .blood/pkgs "$dir/.blood/"
cd "$dir"
blood test -k 'consumer ' >results || { cat results; exit 1; }
cat results
grep -q 'passed=4 ' results
