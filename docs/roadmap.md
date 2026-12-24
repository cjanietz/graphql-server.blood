# Implementation coverage

The current development version contains schema compilation, validation,
direct execution, lifecycle hooks, the optional HTTP package, request limits,
caching and subscription primitives. See the [guide index](../README.md).

The validation corpus samples individual rules. It does not certify full
GraphQL specification conformance. The standard introspection document is
tested through direct execution. Admission limits may require tuning for
large introspection workloads. The host supplies cancellation, clock,
authorization, streaming I/O and application services.

Follow-up coverage should include the complete upstream validation and
execution suites, live streaming interoperability and application load tests.
