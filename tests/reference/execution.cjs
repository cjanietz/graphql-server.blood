const g = require('../../.blood/reference/node_modules/graphql')
const assert = require('node:assert/strict')
assert.equal(g.version, '17.1.0')
const schema = g.buildSchema('type Query { numbers: [Int] } type Mutation { write: Int read: Int }')
const calls = []
let value = 0
const rootValue = {
  write(){calls.push('write');return value=7},
  read(){calls.push('read');return value},
  numbers(){return [1,'bad',3]}
}
const run = source=>g.graphqlSync({schema,source,rootValue})
const mutation = run('mutation { write read }')
const list = run('{ alias: numbers }')
const record = {calls, mutation:mutation.data, list:list.data, path:list.errors[0].path, locations:list.errors[0].locations}
assert.deepEqual(calls,['write','read'])
assert.deepEqual(record.path,['alias',1])
assert.notDeepEqual([...calls].reverse(),calls)
assert.notDeepEqual(['alias',0],record.path)
console.log(JSON.stringify(record))
