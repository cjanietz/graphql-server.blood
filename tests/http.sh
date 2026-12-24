#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
root=$PWD
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
mkdir "$dir/graphql_server" "$dir/client"
cp ./*.blood "$dir/graphql_server/"
cp tests/http/package.blood.example "$dir/client/package.blood"
cp tests/http/handler.blood.example "$dir/client/handler.blood"
cp tests/http/workspace.blood.example "$dir/workspace.blood"
cd "$dir"
case "${1:-test}" in
    lock) blood pkg lock; cp package.lock "$root/tests/http/package.lock" ;;
    fetch)
        cp "$root/tests/http/package.lock" .
        blood pkg fetch
        mkdir -p "$root/.blood/http"
        cp -R .blood/pkgs "$root/.blood/http/"
        ;;
    test)
        cp "$root/tests/http/package.lock" .
        mkdir .blood
        cp -R "$root/.blood/http/pkgs" .blood/
        blood pkg lock --offline
        cmp package.lock "$root/tests/http/package.lock"
        blood check
        blood test -k 'consumer http' >results || { cat results; exit 1; }
        cat results
        grep -q 'passed=1 ' results
        ;;
    *) exit 2 ;;
esac
