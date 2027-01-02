# Compiling a schema

## Schema compilation

Call graphql_server.compile_schema with SDL. The server compiles SDL with the
shared GraphQL compiler. Resolve names with definition and use member to find fields by
role. For example, extending User with friends: [User!]! preserves both
wrappers and refers back to User. An extension without a definition fails.
In the registry test, append a newline and "extend type Missing { x: Int }"
to "type Query { id: ID }" to get line 2, column 13 at `Missing`.

## Schema validation

A required cycle such as input A { b: B! } input B { a: A! } fails at
startup. Make either edge nullable or a list to allow finite inputs.
The schema type graph test also checks interface covariance and union membership.

## Resolver binding

Resolve coordinates once at startup using s.bind("Query","value"). Match the
returned index in the application's dispatcher and retain services in the
caller. IDs belong to one compiled schema. The same field name on different
types has distinct bindings, including fields added by extensions. Rebind
after recompilation.
A missing binding returns a problem naming the coordinate, such as Query.missing.
Run sh tests/consumer.sh for the two-service example.

## Schema introspection

Read directives, descriptions, argument defaults and type wrappers by role.
On status(a: ID, b: ID = null), child with DefaultValue returns None for a
and a NullValue node for b. The metadata test also checks the reason on
OLD @deprecated(reason: "legacy"). Run blood test -k metadata.

## Scalar coercion

Pass a typed value node and a conversion mode to scalar. The application
callback handles custom scalars in literal, input and output positions.
The scalar conversions test passes integer 2147483648 as ID and gets the
string "2147483648". The same value as Int returns an error before narrowing.
