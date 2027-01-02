> Russian version: [README.ru.md](README.ru.md)

# 🦀 Microcore Controller SDK (Rust)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

> **In development — nothing to use yet.** This is a Rust port of the original
> [Microcore Controller SDK](https://github.com/go-microcore/controller-sdk), written in Go.
> For now the repository holds the project rules, the checks and a draft spec. There is no crate code: it appears once the spec is
> approved. The API and the structure will change.

The controller is the Microcore service that knows which services are running and which
operations they offer. This SDK connects a Rust service to it. The controller itself stays
in Go and is not rewritten.

## What it will do
- **Registration:** tells the controller about a running instance and keeps the registration alive.
- **Operation context:** lets any part of the service see which operation is being handled.
- **gRPC:** determines the operation of an incoming call.
- **Message bus:** does the same for incoming messages.

## How it will be connected
The SDK builds on the [Microcore runtime for Rust](https://github.com/rust-microcore/runtime-rs).
Until the crates are published, they are connected from git. The planned form, which does
not work yet:

```toml
[dependencies]
microcore-runtime = { git = "https://github.com/rust-microcore/runtime-rs" }
microcore-controller-sdk = { git = "https://github.com/rust-microcore/controller-sdk-rs" }
```

A service connects only the parts it needs.

## Original (source of truth)
[github.com/go-microcore/controller-sdk](https://github.com/go-microcore/controller-sdk),
tag `v1.0.0-rc.6`. If anything diverges — the original's code is authoritative.

## Where to start
- **[`specs/project.md`](specs/project.md)** — the project rules, the original structure and
  the planned crates. Read it first.
- [`specs/controller-sdk.md`](specs/controller-sdk.md) — the draft spec of the SDK.
- `make check` — every check, the same as in CI.

## License

This project is licensed under the terms of the [MIT License](LICENSE).

Copyright (c) 2025 Microcore (the original, in Go)\
Copyright (c) 2026 rust-microcore (this port)
