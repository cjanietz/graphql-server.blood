# Integration boundaries

The application owns the listener, routing and HTTP grants. The server uses
the grant-free GraphQL library for parsing, schema compilation, and standard
operation validation. The server applies request policies and coerces runtime
inputs, dispatches resolvers, and completes responses. Live introspection
reads the same compiled schema used for validation and execution.

## Two consumers

After [selecting Blood 0.0.25 and its store](development.md), run
`blood pkg fetch`, then `sh tests/consumer.sh`. The client depends on
graphql_server with empty caps. It can read the version without a network service.

Run `sh tests/http.sh fetch`, then `sh tests/http.sh`. The [HTTP client](../tests/http/package.blood.example) adds Blood's http package with Clock, Fs, Net, Process, Random and Scheduler. Approve transitive grants at the [workspace root](../tests/http/workspace.blood.example). The routes start at http, with Clock for schedule, Fs for tls, and Fs and Net for tls.io.

The [fixture](../tests/http/handler.blood.example) typechecks both handler methods and the call to serve_handler with a borrowed listener. Its test serializes a version response in memory. It never binds a port. The optional adapter is exercised separately over loopback.

## Resolver experiment

Run `sh tests/consumer.sh` to compile the [external fixtures](../tests/extensions.blood.example). A function argument and a generic Resolver both accept a borrowed service and typed context, returning a value or Denied. Prefer the trait for service-backed resolvers and a function argument for simple callbacks. Neither experiment demonstrates a heterogeneous runtime registry.

A callback declaring Clock works under Clock.Fixed. Two read-only dispatches share the service under deterministic scoped tasks. This checks concurrent borrowing, without measuring thread safety or throughput of mutable services.

## Request hooks

Prefer explicit start and response callbacks that borrow one fresh mutable state per request. With event digits 1 and 2 surrounding request IDs 3 and 4, the fixture records 132 and 142. Reusing the previous trace or reversing the hooks fails the check. The fixture has no public plugin API.

To reproduce the two compiler rejections on 0.0.25, copy the stand-alone
portion of the fixture. The later schema and hook tests require the server
workspace. The following script requires each variant to fail with its
expected diagnostic.

```sh
(
set -eu
dir=$(mktemp -d "${TMPDIR:-/tmp}/graphql-server.XXXXXXXX")
trap 'rm -rf "$dir"' EXIT
echo 'Package { name: "client" }' > "$dir/package.blood"
sed '/^test "consumer schema bindings"/,$d' tests/extensions.blood.example > "$dir/source"
cd "$dir"
reject() {
    if blood --frozen test > result 2>&1; then exit 1; fi
    grep -F "$1" result
}
sed 's/ needs { std.sys.Clock }//' source > probe_tests.blood
reject service_wiring
sed 's/start(mut state)/start(state)/' source > probe_tests.blood
reject convention_mismatch
)
```

The first reports `service_wiring` at Clock.now. Declare Clock on the resolver and provide it at the root. The second reports `convention_mismatch` because a view cannot satisfy the mutable hook argument. Use an explicit mutable borrow. Run `blood map --sig graphql_server` to inspect the current public surface.

## Field dispatch

Blood 0.0.25 compiled the two-service dispatcher in the external consumer with
empty grants. The same borrowed context selects 42 and 7 from separate services.
A denied counter access returns Denied. Use schema-local field indexes and
keep the typed service aggregate in the application. Run sh tests/consumer.sh.

## Optional adapter package

The isolated workspace built by tests/http.sh copies http/*.blood into the
graphql_server_http member alongside graphql_server and client. Use those
three member names and the example workspace grants when consuming a checkout.
The HTTP consumer resolves the native packages using tests/http/package.lock.
The direct consumer retains empty grants. The two scripts compile independently.

## Streaming ownership probe

Blood 0.0.25 typechecked http/stream.blood in the isolated HTTP consumer.
StartSse writes an event-stream head with a bounded native queue. The reactor
calls on_stream_close with the generational connection ID on disconnect,
overflow or drain. UpgradeDetach hands off the descriptor and unread bytes
once the 101 response flushes. The host owns the raw descriptor after
StreamOwner.upgraded and must close it. The producer probe compiles separately
with no networking. These checks cover the contract, not live socket timing.
