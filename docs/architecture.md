# Integration boundaries

The application owns the listener, routing and HTTP grants. The library depends only on the graphql parser with an empty capability set. Syntax parsing gives us an AST or diagnostic. Schema validation, resolver execution and response formatting are future layers.

## Two consumers

Run `blood pkg fetch`, then `sh tests/consumer.sh`. The client depends on graphql_server with empty caps. It can read the version without a network service.

Run `sh tests/http.sh fetch`, then `sh tests/http.sh`. The [HTTP client](../tests/http/package.blood.example) adds Blood's http package with Clock, Fs, Net, Process, Random and Scheduler. Approve transitive grants at the [workspace root](../tests/http/workspace.blood.example). The routes start at http, with Clock for schedule, Fs for tls, and Fs and Net for tls.io.

The [fixture](../tests/http/handler.blood.example) typechecks both handler methods and the call to serve_handler with a borrowed listener. Its test serializes a version response in memory. It never binds a port. Keep a future HTTP adapter in a separate package so these grants remain optional.

## Resolver experiment

Run `sh tests/consumer.sh` to compile the [external fixtures](../tests/extensions.blood.example). A function argument and a generic Resolver both accept a borrowed service and typed context, returning a value or Denied. Prefer the trait for service-backed resolvers and a function argument for simple callbacks. Neither experiment demonstrates a heterogeneous runtime registry.

A callback declaring Clock works under Clock.Fixed. Two read-only dispatches share the service under deterministic scoped tasks. This checks concurrent borrowing, without measuring thread safety or throughput of mutable services.

## Request hooks

Prefer explicit start and response callbacks that borrow one fresh mutable state per request. With event digits 1 and 2 surrounding request IDs 3 and 4, the fixture records 132 and 142. Reusing the previous trace or reversing the hooks fails the check. The fixture has no public plugin API.

To reproduce compiler rejections, copy the external fixture to a temporary package and run each variant separately. Both tests intentionally fail.

```sh
dir=$(mktemp -d)
echo 'Package { name: "client" }' > "$dir/package.blood"
sed 's/ needs { std.sys.Clock }//' tests/extensions.blood.example > "$dir/probe_tests.blood"
(cd "$dir" && blood test)
sed 's/start(mut state)/start(state)/' tests/extensions.blood.example > "$dir/probe_tests.blood"
(cd "$dir" && blood test)
```

The first reports `service_wiring` at Clock.now. Declare Clock on the resolver and provide it at the root. The second reports `convention_mismatch` because a view cannot satisfy the mutable hook argument. Use an explicit mutable borrow. Run `blood map --sig graphql_server` to verify that only the version accessor ships.
