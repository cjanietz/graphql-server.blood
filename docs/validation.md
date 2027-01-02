# Preparing requests

## Operation validation

prepare(schema, source) uses the shared GraphQL validator to check every operation before selection. Repeating
id through a compatible fragment is valid. In the selection and policy test,
query A { id } query B { ...F } followed on line two by
fragment F on Query { ...F } fails on line two even if A was intended.
The server returns the first reported issue with its source location when
available. HTTP and direct server requests use `GRAPHQL_PARSE_FAILED` for
syntax errors, `GRAPHQL_VALIDATION_FAILED` for invalid documents, and
`OPERATION_LIMIT_EXCEEDED` for exhausted parse or validation budgets.
The [fixture inventory](../tests/reference/README.md) records sampled rules.

## Operation selection

Use prepared.select(schema, policy, operationName) to obtain the definition
index. For query A { id } query B { id }, B selects index 1. An empty name
is ambiguous and C is unknown. A subscription must select one root field.

## Input coercion

Build a fresh Variables map of value nodes for every call. Pass the selected
operation and map to variables. Omitting x for id(x: ID = 7) gives "7".
Supplying null for $x: ID! = 4 fails even though a default exists.
The coercion and reuse test also checks OneOf objects and enum membership.
JSON variable strings can name enum values. GraphQL literals use unquoted
enum names. SDL can declare custom scalars and their defaults, while the
request pipeline requires a runtime conversion for supplied custom scalar values.

## Validation rules

prepare_with takes a policy key and an operation callback returning an optional
Problem. Compose extra checks in the callback. A named-only policy rejects
{ id }. An allow-all callback still rejects { nope } against Query.id.
Mandatory checks run first and the error budget is one.

## Prepared operations

Use a distinct policy key for each ruleset. Selection compares that key and
the schema SDL to the preparation inputs. Prepare again if either changes.
A document can be reused with IDs 42 and 43 without sharing variable maps.
Run blood test -k 'selection and policy' and blood test -k 'coercion and reuse'.
