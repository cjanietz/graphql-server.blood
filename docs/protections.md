# Admission and cancellation

## Resource limits and operation complexity

Config defaults to 256 KiB source, 10000 tokens, 1000 comments and parser
depth 64. Limits defaults to operation depth 20, 100 aliases, cost 1000,
list multiplier 10 and 50 returned errors. Standard validation caps work at
100,000 units, fragment processing at 10,000 spreads, and field comparisons
at 10,000 pairs. A budget failure returns `OPERATION_LIMIT_EXCEEDED` and the
document is excluded from the prepared document cache. Ceilings are inclusive.
The server also bounds execution expansion at depth 128 and 100,000 visited
selections per operation, including fragment spreads. Nested response fields
count toward the configured operation cost depth.
With depth 1, { ...A } fragment A on Query { viewer { name } } fails
before dispatch with OPERATION_LIMIT_EXCEEDED.

Set weights by coordinate, for example Query.items. Page arguments first,
last and limit override the default list size. A larger page costs more.
Overflow is rejected before multiplication. Abstract selections use the
most expensive possible branch. Enforce actual page sizes in the resolver.

## CSRF prevention

GET needs Apollo-Require-Preflight: 1 or a JSON content type by default.
Set Options.preflight_header to choose another non-simple header. An
unqualified GET fails in check_head before context construction. Keep
the host's CORS allowlist restrictive.

## Error masking

The plain formatter hides service failures behind INTERNAL_SERVER_ERROR.
Explicitly public Problem codes include BAD_USER_INPUT, UNAUTHENTICATED
and FORBIDDEN. Only put client-safe text in those messages. Syntax and
validation failures use GRAPHQL_PARSE_FAILED and GRAPHQL_VALIDATION_FAILED.

## Request cancellation and introspection policy

Hooks.cancelled polls the caller's cancellation token or clock between
stages and fields. Supply a host deadline there. A running blocking resolver
must cooperate. Set Config.introspection to false to reject __schema and
__type even through aliased fragments. __typename remains available.

## Limits baseline

Blood 0.0.20, blood bench -k limits --samples 5 --warmup-ms 10 --min-ms 10,
18 fragment links and 1024 IDs, measured 38142 ns median, 43409 ns p95
and 3.0 MiB peak RSS locally. Keep depth 20 to accommodate this workload.
Run blood test --asan -k 'limit boundaries' and repeat with --ubsan.
Tune list weights and body caps for real service costs before deployment.
