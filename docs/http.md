# Blood HTTP adapter

## Run the example from GitHub

Use one checkout for both 0.1.2 packages. On Blood 0.0.25, adding
`graphql_server_http` with `--path=http` requires a root `workspace.blood`
to resolve its `graphql_server` dependency. The repository root is the core
package. The example stages both as named members of the client workspace.

```sh
git clone --branch v0.1.2 --single-branch https://github.com/cjanietz/graphql-server.blood.git
cd graphql-server.blood
git rev-parse HEAD
```

Follow [the setup steps](development.md#isolate-blood-0025) for Blood 0.0.25,
its matching standard store, Clang 16+ and Python 3. In that shell run

```sh
python3 tests/check-lock.py core
blood pkg fetch
sh tests/http.sh fetch
sh tests/http.sh test
```

This runs four consumer tests and starts a temporary server on 127.0.0.1. The
[loopback check](../tests/http/loopback.py) posts `{"query":"{ hello }"}`
to `/api/graphql` with `Authorization: Bearer demo` and expects HTTP 200
and `{"data":{"hello":"Ada"}}`. The script stops the server on exit.

## Use the adapter in your own workspace

Record the printed commit and check out that revision before updating both
packages. The [runner](../tests/http.sh) builds a temporary workspace.
To build it manually, run these commands from the same checkout.

```sh
dest=$(mktemp -d "${TMPDIR:-/tmp}/greeting-workspace.XXXXXXXX")
mkdir "$dest/client" "$dest/graphql_server" "$dest/graphql_server_http"
cp ./*.blood "$dest/graphql_server/"
cp http/*.blood "$dest/graphql_server_http/"
cp tests/http/workspace.blood.example "$dest/workspace.blood"
cp tests/http/package.blood.example "$dest/client/package.blood"
cp tests/http/handler.blood.example "$dest/client/handler.blood"
cp tests/http/package.lock "$dest/package.lock"
cd "$dest"
blood pkg fetch
blood --frozen build client.main -o server
./server 8080
```

From another terminal, try the example identity provider with

```sh
curl -H 'Content-Type: application/json' -H 'Authorization: Bearer demo' \
  --data '{"query":"{ hello }"}' http://127.0.0.1:8080/api/graphql
```

Replace the demo identity provider before serving real traffic. The
[client manifest](../tests/http/package.blood.example) grants Clock, Fs,
Net, Process, Random and Scheduler to the adapter and native HTTP. The
[workspace](../tests/http/workspace.blood.example) grants Clock to schedule,
Fs to tls and Fs and Net to tls.io. The core, parser and native HTML
dependency require no grants. Stop the example with Ctrl-C. The setup shell
cleans up its temporary workspace on exit.

## Blood HTTP adapter and routing integration

Options.path defaults to /graphql. The example uses /api/graphql. In a
router, call matches before forwarding both handler methods. A false result
leaves /health to the host. A dedicated handler returns 404 for other paths.
Set http.Config.max_body to the same value as Options.max_body (default
1 MiB) to bound chunked buffering. Over-limit declarations receive 413.

## GraphQL over HTTP and content negotiation

The matrix in loopback.py targets graphql/graphql-over-http revision
c64a8063c9e33219c94b99893d98270e677d63b3. Send JSON POST or query-only GET
with Apollo-Require-Preflight: 1. GET selecting a mutation returns 405 and
Allow: POST. Arrays are rejected. Unsupported POST media returns 415.
Accept application/graphql-response+json for 400 on validation errors.
Legacy application/json carries these errors with 200. Partial results
use 200 for both. An unacceptable representation returns 406.

## HTTP context factory

The example converts an Authorization value into a borrowed principal once
per accepted request. Bearer demo produces Ada, while denied returns 401
without dispatch. Only the approved X-Request-Id value is forwarded.
Replace the example identity mapping with host authentication before use.
