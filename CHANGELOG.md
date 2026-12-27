# Changelog

## 0.1.1

- Updated `graphql_server` and `graphql_server_http` together for Blood
  0.0.25 and its matching standard store. The version accessor returns 0.1.1.
- Pinned the grant-free GraphQL parser at 0.1.1 and refreshed native HTTP
  packages, including the grant-free HTML dependency. Existing client grants
  and public interfaces are unchanged.
- Switched verification to an isolated cache, checked both dependency graphs
  and added offline lock replay and named test checks.

## Initial development (0.1.0)

- Added the graphql_server package and version accessor.
- Pinned graphql.blood and tested parsing, diagnostics and resource limits.
- Added external consumers for native HTTP and resolver and hook experiments.
- Added SDL compilation, request preparation, sequential execution and introspection.
- Added the server lifecycle, typed context, plugins, request budgets and optional caches.
- Added an optional native HTTP handler and application-owned streaming integrations.
- Prepared the core and optional HTTP adapter for distribution together under MIT.
