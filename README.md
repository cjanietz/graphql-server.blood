# ![GraphQL Server — Write resolvers in Blood.](brand/media/graphql-server-banner.webp)

**GraphQL Server** runs GraphQL queries and mutations inside a [Blood](https://blood-lang.org/)
application. Your **schema** defines which fields clients can ask for.
A **resolver** is a Blood function that supplies a field’s value. The
library checks each query against the schema and builds the JSON response.

Start with `{ hello }`. The resolver reads the name `Ada` from the request
context, so the client gets this response.

```json
{"data":{"hello":"Ada"}}
```

[Quickstart](#quickstart) · [Your first resolver](#your-first-resolver) · [Serve over HTTP](#serve-over-http) · [Guides](#guides)

## Quickstart

The example runs in memory. The core package needs **no capability grants**
and opens no network port. Use **Blood 0.0.25** with its bundled standard
store, Clang 16 or newer, and Git. The [setup guide](docs/development.md#isolate-blood-0025)
shows how to try this version in a temporary shell.

### Install from GitHub

If you already have a Blood package, skip to the `blood pkg add` command.
Otherwise, create a package for the example.

```sh
mkdir hello-graphql &&
  cd hello-graphql &&
  printf '%s\n' 'Package { name: "client" }' > package.blood
```

From your package directory, install the core and lock its dependencies.

```sh
blood pkg add github:cjanietz/graphql-server.blood --name=graphql_server --tag=v0.1.2
blood pkg lock
```

Commit `package.lock` with your application to pin both `graphql_server` and
its parser, [`graphql`](https://github.com/cjanietz/graphql.blood).

## Your first resolver

The `str` in `Resolver<str>` is the type of the request context. Here it’s
just a name. In your application it could be a struct with a user ID and
the services your resolver needs.

Save the [greeting example](examples/query.blood.example) below as
`query_tests.blood` beside `package.blood`. If you used an existing package,
change `namespace client` to match its name.

```blood
namespace client

struct Greeting {}

impl graphql_server.Resolver<str> for Greeting {
    fn resolve(
        mut app: Self, ctx: str, id: u64, key: str,
        parent: graphql.Node, args: graphql_server.Variables
    ) -> Result<Option<graphql.Node>, graphql_server.Problem> {
        .Ok(.Some(graphql_server.string_value(ctx)))
    }
}

test "consumer greeting" {
    let schema = graphql_server.compile_schema("type Query { hello: String! }")?
    let query = graphql_server.prepare(schema, "{ hello }")?
    let app = Greeting {}
    let result = graphql_server.execute(
        schema, query, "", "", graphql_server.Variables {}, "Ada", mut app
    )
    assert graphql_server.response_json(result) == "{\"data\":{\"hello\":\"Ada\"}}"
}
```

Run the test from the same directory.

```sh
blood --frozen test -k 'consumer greeting'
```

Look for `executed=1 passed=1 failed=0`. The test checks the exact JSON
response shown above.

### How the query runs

1. **Compile the schema.** `hello: String!` means the field must return a
   string. Compile once and reuse the schema across requests.
2. **Prepare the query.** `prepare` checks the document against the schema.
   If you ask for `{ missing }`, the `?` ends the test with a validation
   error before the resolver runs.
3. **Execute the query.** The first `""` matches the default
   [validation policy](docs/validation.md#prepared-operations) used by `prepare`.
   The second leaves the operation name blank because there’s only one query.
   `Variables {}` supplies an empty set of inputs. `"Ada"` becomes `ctx` in
   `Greeting.resolve`, which returns a GraphQL string.
4. **Read the response.** `response_json` serializes the data and any errors.

<details>
<summary>Try two greetings in one query</summary>

Give `hello` an optional `name` argument. Use the caller’s name from `ctx`
when the argument is absent. Add these lines at the start of `resolve`,
just before the existing `.Ok` line.

```blood
if args.values.get_view("name") is .Some(name) && name.kind == .StringValue {
    return .Ok(.Some(graphql_server.string_value(name.value)))
}
```

Replace the `schema` and `query` lines in the test.

```blood
let schema = graphql_server.compile_schema(
    "type Query { hello(name: String): String! }"
)?
let query = graphql_server.prepare(
    schema, "{ me: hello friend: hello(name: \"Grace\") }"
)?
```

The aliases `me` and `friend` give each result its own key. Both calls
receive `"hello"` as the field name. Only the second supplies a name in
`args`. Update the assertion and rerun the same test.

```blood
let expected = "{\"data\":{\"me\":\"Ada\",\"friend\":\"Grace\"}}"
assert graphql_server.response_json(result) == expected
```

</details>

## Serve over HTTP

Use the optional [`graphql_server_http` adapter](docs/http.md) to expose
your resolvers over HTTP. From a checkout of this repository, follow the
[workspace example](docs/http.md#use-the-adapter-in-your-own-workspace)
to build the application, core and adapter together and start the server on
`127.0.0.1:8080`. Try the same query from another terminal.

```sh
curl -H 'Content-Type: application/json' -H 'Authorization: Bearer demo' \
  --data '{"query":"{ hello }"}' http://127.0.0.1:8080/api/graphql
```

The [example handler](tests/http/handler.blood.example) changes the default
path from `/graphql` to `/api/graphql` and maps `Bearer demo` to `Ada`.
You’ll get the same JSON as in the first test. Replace the demo mapping
with your own authentication before serving real requests.

## Guides

| What you want to do | Guide |
| --- | --- |
| Bind different fields to different services | [Schemas and field IDs](docs/schema.md#resolver-binding) |
| Pass variables or select a named operation | [Preparing requests](docs/validation.md) |
| Return nested objects, run mutations or handle field errors | [Execution](docs/execution.md) |
| Start and stop a server, pass context or add plugins | [Direct server](docs/server.md) |
| Limit query cost, cancel work or mask errors | [Request limits](docs/protections.md) |
| Cache responses, persist queries or trace requests | [Extensions](docs/extensions.md) |
| Stream subscription events over SSE or WebSocket | [Subscriptions](docs/subscriptions.md) |

## Development

From this checkout, follow the [development guide](docs/development.md) to
prepare an isolated shell with Python 3. Fetch the locked dependencies once,
then run the offline suite.

```sh
python3 tests/check-lock.py core
blood pkg fetch
sh tests/http.sh fetch
sh tests/verify.sh
```

The suite runs debug and release tests, checks both packages from a separate
application and exercises the HTTP example on loopback. For a core-only check,
run `sh tests/consumer.sh` after `blood pkg fetch`. This includes the
[version check](examples/basic.blood.example) for `graphql_server.version()`.

[Architecture](docs/architecture.md) · [Coverage and roadmap](docs/roadmap.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Changelog](CHANGELOG.md) · [Logo and artwork](brand/README.md)

Both packages use the [MIT license](LICENSE).
