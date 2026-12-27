#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
root=$PWD
dir=$(mktemp -d "${TMPDIR:-/tmp}/graphql-server.XXXXXXXX")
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
sh "$root/tests/toolchain.sh"
case "${1:-test}" in
    lock)
        blood pkg lock
        python3 "$root/tests/check-lock.py" http
        cp package.lock "$root/tests/http/package.lock"
        ;;
    fetch)
        cp "$root/tests/http/package.lock" .
        python3 "$root/tests/check-lock.py" http
        blood pkg fetch
        cmp package.lock "$root/tests/http/package.lock"
        ;;
    check-lock|test)
        cp "$root/tests/http/package.lock" .
        export BLOOD_OFFLINE=1 BLOOD_GIT=/usr/bin/false BLOOD_NO_VERDICT_CACHE=1
        python3 "$root/tests/check-lock.py" http
        blood pkg lock --offline
        cmp package.lock "$root/tests/http/package.lock"
        if [ "${1:-test}" = check-lock ]; then exit 0; fi
        blood --frozen check
        blood --frozen test -k 'consumer http' >results || { cat results; exit 1; }
        cat results
        grep -q 'executed=4 passed=4 failed=0 skipped=0 refused=0' results
        blood --frozen build client.main -o "$dir/server"
        python3 "$root/tests/http/loopback.py" "$dir/server"
        ;;
    *) exit 2 ;;
esac
