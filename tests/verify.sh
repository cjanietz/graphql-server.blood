#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
before=$(mktemp)
trap 'rm -f "$before"' EXIT
cp package.lock "$before"
blood pkg lock --offline
cmp "$before" package.lock
blood check
blood --frozen lint
blood --frozen test
blood --frozen test --release
sh tests/consumer.sh
sh tests/http.sh
