# Development

Run `sh tests/consumer.sh` from the root to compile the basic example in a temporary workspace. The script removes the workspace on exit.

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

## Try an unpublished parser

Run the following from the server root with a sibling graphql.blood checkout. Only temporary copies use the local dependency.

```sh
(
  set -eu
  dir=$(mktemp -d)
  trap 'rm -rf "$dir"' EXIT
  mkdir "$dir/graphql" "$dir/graphql_server"
  cp ../graphql.blood/*.blood "$dir/graphql/"
  cp lib.blood tests/parser_tests.blood "$dir/graphql_server/"
  echo 'Workspace { members: ["graphql", "graphql_server"] }' > "$dir/workspace.blood"
  echo 'Package { name: "graphql_server", deps: [Dep { name: "graphql", source: .Path { path: "../graphql" }, caps: [] }] }' > "$dir/graphql_server/package.blood"
  cd "$dir"
  blood test -k 'inclusive parser budgets'
)
```

## Reproduce CI

Use Blood 0.0.20 with its matching std-store and Clang 16 or newer. Prepare both caches online from the repository root.

```sh
blood pkg fetch
sh tests/http.sh fetch
```

Then run `sh tests/verify.sh` offline. No Node.js or OpenSpec installation is required. This checks lock consistency, establishes a compiler head with `blood check`, then runs frozen lint and debug and release tests. It also runs the direct and HTTP consumers in temporary workspaces. The current suite runs 25 tests per build, seven direct consumer tests and four HTTP tests, followed by a Python 3 loopback check.

After an intentional parser update, run `blood pkg lock` and `sh tests/http.sh lock`, review both lockfiles and repeat preparation. A stale lock fails verification. The root lock may be regenerated during that check, so inspect its diff before retrying.

## Test a Git installation

After pushing main, CI runs the following network check from the pushed checkout.
Pull requests use the local checkout and skip this step.

```sh
sh tests/git-consumer.sh https://github.com/cjanietz/graphql-server.blood.git "$(git rev-parse HEAD)"
```

This checks that only the server and pinned parser resolve, runs the query,
then repeats with an offline lock and verifies that the lock stays unchanged.
For a local commit use "file://$PWD" as the first argument.
