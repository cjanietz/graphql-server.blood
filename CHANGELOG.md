# Changelog

## Unreleased

- Schema compilation and whole-document validation use the pinned GraphQL
  library. The server rejects conflicting nested selections and invalid SDL
  defaults, and diagnostics can identify a declaration more precisely. See
  the schema and validation reference tests for representative cases.
- Live introspection reads the compiled schema. Directive listings support
  `includeDeprecated`, and directives expose `isDeprecated` and
  `deprecationReason`. The introspection tests cover extension fields,
  type wrappers, defaults, and deprecation filtering.
- Standard validation has finite work, spread, and field comparison budgets.
  Requests that exceed them fail before dispatch or document caching. The
  validation budget and fragment expansion tests exercise those boundaries.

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
