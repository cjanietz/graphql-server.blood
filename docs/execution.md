# In-memory execution

Implement Resolver<C> on the application dispatcher. Pass a prepared operation,
its policy key, operation name (empty for one operation), variables, typed
context and a mutable dispatcher to execute. The consumer owns all services.
See tests/execution_tests.blood for a complete dispatcher.

## Field collection and query execution

The execution collection test merges a:viewer from two fragments. It resolves
viewer once and skips numbers via @skip(if:true). Return Ok(None) to look up
a parent property such as name. For abstract results, supply a concrete
object type. Query as the result of Node produces a located field error.

## Mutation execution

Run mutation { write read } to observe the new value within the same request.
A failed non-null bad field in mutation { bad read } ends the operation
before read. Query fields currently also run sequentially.

## Result completion and GraphQL errors

The reference test returns [1,null,3] for [Int] and null for [Int!] when
the middle item is invalid. Path segments are JSON tokens, so alias and
integer 1 serialize as ["alias",1]. Request errors such as { missing }
omit data. An execution failure at the root supplies the JSON value null.
Run blood test -k execution and compare tests/reference/execution.json.

## Introspection execution

Run blood test -k introspection for the GraphQL.js 17.1.0 default document.
Live introspection uses the compiled schema, including fields added by SDL
extensions. Fields, input fields, arguments, enum values, and directives
exclude deprecated entries unless `includeDeprecated` is true on their list.
Directives expose `isDeprecated` and `deprecationReason`. An unknown
`__type(name: "Missing")` returns null without an error.

## Sequential baseline

On this development machine Blood 0.0.20 measured 1037.4 ns median,
1144.0 ns p95 and 2.4 MiB peak RSS for a prepared viewer/name query.
Reproduce with blood bench -k sequential --samples 5 --warmup-ms 10 --min-ms 10.
This excludes parsing, transport and external service latency.
