# Offline validation inventory

Target September 2026 GraphQL, following the parser. Baseline GraphQL.js
17.1.0 (a58e1fb9c38e3483ee7ac9380e11cd1715ebe5e6). The case table in
validation.cjs lists each covered rule. It samples each rule with an original
document and compares acceptance, not the full upstream test suite or exact
message wording. FieldsOnCorrectType also checks line 2, column 3.

Excluded rules are DeferStreamDirectiveOnRootField, DeferStreamDirectiveOnValidOperations,
DeferStreamDirectiveLabel and StreamDirectiveOnListField because incremental
delivery is outside this release. MaxIntrospectionDepth is a recommended
resource policy, covered separately by admission limits.

Refresh with npm install --prefix .blood/reference --ignore-scripts graphql@17.1.0
and the command at the top of validation.cjs. Run blood test -k 'validation reference'
offline against the checked-in cases.
