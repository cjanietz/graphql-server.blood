# Contributing

Follow the [development guide](docs/development.md) to select Blood 0.0.25
and its matching standard store in a private environment. Run the core lock
check, `blood pkg fetch`, then `sh tests/http.sh fetch` before running
`sh tests/verify.sh` offline. Include the Blood version and test results with
your change. Keep [the named inventory](tests/core-tests.txt) in sync with
intentional test changes. Add a consumer check for public behavior and
update the corresponding example or documentation.

Use the `.blood.example` suffix for client sources. Blood scans ordinary `.blood` files in Git dependencies and rejects public items outside the package namespace.

For sensitive findings, follow [private reporting](SECURITY.md).

Both packages share a version and the [MIT license](LICENSE). Keep HTTP grants
in the adapter fixture and run the core consumer with empty grants. Test the
[Git installation](README.md#install-from-github) and the [three-member
workspace](docs/http.md). Run `blood --frozen test --asan` and
`blood --frozen test --ubsan` before publication.
