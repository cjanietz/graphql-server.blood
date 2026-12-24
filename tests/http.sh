#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
root=$PWD
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
mkdir "$dir/graphql_server" "$dir/client"
cp ./*.blood "$dir/graphql_server/"
mkdir "$dir/graphql_server_http"
cp http/*.blood "$dir/graphql_server_http/"
cp tests/http/package.blood.example "$dir/client/package.blood"
cp tests/http/handler.blood.example "$dir/client/handler.blood"
cp tests/http/stream.blood.example "$dir/client/stream_tests.blood"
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
        grep -q 'passed=4 ' results
        blood build client.main -o "$dir/server"
        python3 "$root/tests/http/loopback.py" "$dir/server"
        ;;
    *) exit 2 ;;
esac
