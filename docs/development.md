# Development

## Isolate Blood 0.0.25

Use exactly [Blood 0.0.25](https://github.com/anomalyco/blood/releases/tag/v0.0.25)
with the standard store and migration data in its archive. Install Clang 16 or
newer, Git and Python 3. Start a child shell with `sh` at the checkout root.
Choose an absolute `TMPDIR` outside all checkouts on a volume with room for
the compiler, packages and build outputs.

On Apple silicon run the following in that shell. For another platform use
the archive and SHA-256 published for that platform in the same release.

```sh
set -eu
umask 077
run=$(mktemp -d "${TMPDIR:-/tmp}/graphql-server.XXXXXXXX")
trap 'rm -rf "$run"' EXIT
mkdir "$run/dist" "$run/cache" "$run/tmp"
archive=blood-0.0.25-macos-arm64.tar.gz
sha=d480f13c805a11a829297fd5dcc9cb0cef71fbcbbacae87725dd3edaabdbe566
curl -fsSL --retry 3 "https://github.com/anomalyco/blood/releases/download/v0.0.25/$archive" -o "$run/$archive"
printf '%s  %s\n' "$sha" "$run/$archive" | shasum -a 256 -c -
tar -xzf "$run/$archive" -C "$run/dist"

unset BLOOD_TOOLCHAIN_ACTIVE BLOOD_TOOLCHAIN_REPO BLOOD_RELEASE_REPO BLOOD_STD_SNAPSHOT
unset BLOOD_PKG_OFFICIAL_REPO BLOOD_PKG_ALLOW_LOCAL BLOOD_GIT BLOOD_OFFLINE
unset BLOOD_PKG_CACHE BLOOD_OBJ_CACHE BLOOD_DB BLOOD_JOBSERVER BLOOD_JOBSERVER_SLOTS
export PATH="$run/dist:$PATH" TMPDIR="$run/tmp"
export BLOOD_TOOLCHAIN=local BLOOD_TOOLCHAIN_AUTO=0 BLOOD_STD_STORE="$run/dist/std-store"
export BLOOD_CACHE_DIR="$run/cache" BLOOD_JOBS=2 BLOOD_THREADS=2 BLOOD_CACHE_MAX_GB=2
export BLOOD_NO_VERDICT_CACHE=1
test "$(command -v blood)" = "$run/dist/blood"
sh tests/toolchain.sh --probe
```

The probe checks the executable, JSON version and sibling `std-store/sysroot.k2`,
then typechecks a standard-library call before any package fetch. Keep this
shell for the steps below, including any client examples. Run `exit` when done.
The trap removes only this run's directory and the parent shell retains its
original compiler and cache settings.

## Reproduce CI

Prepare both graphs online from the checkout root, in order.

```sh
python3 tests/check-lock.py core
blood pkg fetch
sh tests/http.sh fetch
git diff --exit-code -- package.lock tests/http/package.lock
```

The core fetch alone supports `sh tests/consumer.sh`. Both locks contain the
same grant-free [graphql 0.1.1](https://github.com/cjanietz/graphql.blood/releases/tag/v0.1.1).
Only the HTTP workspace resolves native packages. The [lock checks](../tests/check-lock.py)
verify origins, commits, hashes, dependency edges and grants before fetch.
Blood keeps package data and Git receipts under `$BLOOD_CACHE_DIR/v1/pkgs`
and separates workspaces under `v1/ws`. Preserve the same cache for all
fixtures. There is no checkout-local package cache to copy.

With external network access disabled and loopback available, run

```sh
sh tests/verify.sh
blood --frozen test --asan
blood --frozen test --ubsan
```

Verification re-locks disposable copies offline and compares them byte for
byte with the tracked locks. The scripts disable Git during offline replay
so a local mirror cannot silently restore a missing package or receipt.
Verification runs frozen check, lint, debug and release
tests. `BLOOD_NO_VERDICT_CACHE=1` makes each invocation execute its tests
even when the build is warm. Each build runs [25 named tests](../tests/core-tests.txt), comprising
24 server cases and the parser's inline `graphql.viewer query`. The two
temporary workspaces run seven direct and four HTTP tests, followed by a
Python loopback matrix. Node.js and OpenSpec are unnecessary. The optional
GraphQL.js reference refresh uses a separate directory.

When changing dependencies, review both parser declarations, update the
expected release pins and generate locks explicitly with `blood pkg lock`
and `sh tests/http.sh lock`. Inspect the diffs, then repeat preparation with
an empty cache. A local parser checkout cannot qualify a release. If a
dependency or receipt is missing, repeat the online fetch in a fresh cache
before retrying offline verification.

## Test a Git installation

From a clean checkout of the exact published revision run

```sh
sh tests/git-consumer.sh https://github.com/cjanietz/graphql-server.blood.git "$(git rev-parse HEAD)"
```

The script uses another empty cache. It verifies the two-entry lock, runs
the greeting with no grants, re-locks offline and repeats the test with an
identical lock. Use `"file://$PWD"` for a local commit. Pushes to main run
this step at the pushed SHA. Pull requests verify their checkout. The weekly
job also runs both sanitizers.

## Local Git exclusions

Local rules in `.git/info/exclude` stay in this checkout. If you use OpenSpec in a fresh clone, append these patterns there. They leave unrelated skills and workflows visible.

```gitignore
/openspec/
/.openspec/
/.agents/skills/openspec-*/
/.codex/skills/openspec-*/
/.claude/skills/openspec-*/
/.claude/commands/opsx/
/.github/prompts/opsx-*
```
