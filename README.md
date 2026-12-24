# graphql-server.blood

An early Blood library for embedding GraphQL in an application. The current public API reports the package version. Schema execution and an HTTP endpoint are planned.

Install Blood 0.0.20 with its matching std-store and Clang 16 or newer. From the repository root run

```sh
blood pkg fetch
sh tests/consumer.sh
```

The [basic example](examples/basic.blood.example) runs in a separate package and checks that `graphql_server.version()` returns `"0.1.0"` without requiring any grants.

See [development](docs/development.md) for setup and local Git exclusions.

The [architecture notes](docs/architecture.md) describe native HTTP integration and compiler experiments. The [roadmap](docs/roadmap.md) lists planned server features.

[Contributing](CONTRIBUTING.md) · [Security reports](SECURITY.md) · [Changelog](CHANGELOG.md)
