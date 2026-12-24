# Contributing

Follow the [development guide](docs/development.md) to fetch dependencies and run `sh tests/verify.sh`. Include the Blood version and test results with your change. Add a consumer check for public behavior and update the corresponding example or documentation.

Use the `.blood.example` suffix for client sources. Blood scans ordinary `.blood` files in Git dependencies and rejects public items outside the package namespace.

For sensitive findings, follow [private reporting](SECURITY.md).
