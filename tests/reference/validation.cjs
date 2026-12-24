// Refresh with node tests/reference/validation.cjs > tests/reference/validation_tests.blood
const g = require('../../.blood/reference/node_modules/graphql')
const assert = require('node:assert/strict')
assert.equal(g.version, '17.1.0')
const sdl = 'type Query { id: ID viewer(id: ID!): User search(filter: Filter): ID } type User { id: ID name: String } input Filter { id: ID } type Subscription { a: ID b: ID }'
const schema = g.buildSchema(sdl)
const cases = {
  ExecutableDefinitions:'type Extra { id: ID }',
  KnownOperationTypes:'mutation { id }',
  UniqueOperationNames:'query A { id } query A { id }',
  LoneAnonymousOperation:'{ id } query A { id }',
  SingleFieldSubscriptions:'subscription { a b }',
  KnownTypeNames:'query Q($x: Missing) { viewer(id:$x) { id } }',
  FragmentsOnCompositeTypes:'{ ... on ID { id } }',
  VariablesAreInputTypes:'query A($x: User) { viewer(id:$x) { id } }',
  ScalarLeafs:'{ id { name } }',
  FieldsOnCorrectType:'{\n  nope\n}',
  UniqueFragmentNames:'{ ...F } fragment F on Query { id } fragment F on Query { id }',
  KnownFragmentNames:'{ ...Missing }',
  NoUnusedFragments:'{ id } fragment F on Query { id }',
  PossibleFragmentSpreads:'{ ... on User { name } }',
  NoFragmentCycles:'query A { id } query B { ...F } fragment F on Query { ...F }',
  UniqueVariableNames:'query A($x: ID!, $x: ID!) { viewer(id:$x){id} }',
  NoUndefinedVariables:'{ viewer(id:$x){id} }',
  NoUnusedVariables:'query A($x: ID) { id }',
  KnownDirectives:'{ id @unknown }',
  UniqueDirectivesPerLocation:'{ id @skip(if:true) @skip(if:false) }',
  KnownArgumentNames:'{ id(bad:1) }',
  UniqueArgumentNames:'{ viewer(id:1,id:2){id} }',
  ValuesOfCorrectType:'{ viewer(id:true){id} }',
  ProvidedRequiredArguments:'{ viewer { id } }',
  VariablesInAllowedPosition:'query A($x: ID) { viewer(id:$x){id} }',
  OverlappingFieldsCanBeMerged:'{ x:viewer(id:1){id} x:viewer(id:2){id} }',
  UniqueInputFieldNames:'{ search(filter:{id:1,id:2}) }',
  Valid:'query A($x: ID!) { viewer(id:$x){id ...F} } fragment F on User { id name }',
  ValidSubscription:'subscription { a }'
}
const quote = s=>JSON.stringify(s).replaceAll('$','$$$$')
console.log('namespace graphql_server\n\ntest "validation reference" {')
console.log('    let .Ok(s) = compile_schema('+quote(sdl)+') else { assert false\n        return }')
for(const [rule,q] of Object.entries(cases)){
  const errors = g.validate(schema,g.parse(q))
  if(rule==='FieldsOnCorrectType') assert.deepEqual(errors[0].locations,[{line:2,column:3}])
  assert.equal(!errors.length,rule.startsWith('Valid'),rule)
  console.log('    // '+rule+'\n    assert prepare(s,'+quote(q)+').is_'+(errors.length?'err':'ok')+'()')
}
console.log('}')
