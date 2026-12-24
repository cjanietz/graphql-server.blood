# Roadmap

The current library reports its version. The tests demonstrate parsing and integration patterns. The following features are planned.

1. Compile SDL into a type registry and bind application resolvers.
2. Validate operations, select by name and coerce variables.
3. Execute queries and mutations with field completion, error paths and null propagation.
4. Add direct execution with typed context, Apollo-inspired schema options, validation rules, error formatting and lifecycle callbacks. Allow plugins to contribute response extensions.
5. Connect an optional Blood HTTP adapter to the same pipeline. Support JSON POST and query-only GET.
6. Apply finite parser budgets, operation limits, CSRF checks and safe error defaults before exposing a production endpoint.
7. Add persisted queries, bounded caches, metrics and tracing.
8. Investigate streaming transports and subscription cancellation.
