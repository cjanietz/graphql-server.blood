# Optional extensions

All capacities default to zero. Set CacheOptions on Config before starting.
Use blood test -k cache and blood test -k persisted to reproduce the examples.

## Document cache

Set documents to an entry count. FIFO eviction bounds the store. Identical
source, schema and parser budgets reuse standard validation. Changing the
schema SDL or incrementing generation invalidates previous keys. Custom
rules, variable coercion, cost and authorization still run per request.

## Persisted operations

Set persisted to a positive capacity and supply extensions.persistedQuery
with version 1 and sha256Hash from digest(source). A miss returns
PERSISTED_QUERY_NOT_FOUND. Retry with matching source to register after
validation and authorization. Mismatches fail. For registered_only, preload
with register. This registry is separate from automatically learned entries.

## Response cache

Set responses and ttl and explicitly opt a query into caching by supplying
a trusted partition. Leave it empty to bypass. Use an identity and permission
partition for private data. Set vary for all additional response dependencies
and supply monotonically increasing now in TTL units on each request.
HTTP factories supply these values through Context. Never accept them from
client metadata. Increment generation on policy changes. Mutations flush
responses. Errors are excluded and plugin metadata is added after lookup.

## Server metrics and tracing

Enable telemetry and provide Hooks.now in host clock units. Stores.metrics
contains fixed counters and elapsed time by stage. Stores.last_trace holds
the latest request's stage, start and duration records only. No variable,
identity or credential values are recorded. The trace and fresh inputs test
checks balanced spans after failure. Plain uses zero timestamps without a sink.

## Local comparison

Blood 0.0.20, blood bench -k cache --samples 5 --warmup-ms 10 --min-ms 10.
The median for a viewer/name query was 4131.7 ns cold, 1327.1 ns warm
and 2422.4 ns disabled. Peak RSS was 2.6 MiB in each run.
