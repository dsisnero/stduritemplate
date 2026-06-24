# Development

## Prerequisites

- Crystal >= 1.20.2
- [shards](https://github.com/crystal-lang/shards)

## Setup

```bash
make install
```

## Quality gates

```bash
crystal tool format --check src spec
ameba src spec
crystal spec
```

Or use the Makefile shortcuts:

```bash
make format
make lint
make test
```

## Upstream checkout

The source of truth is pinned as a git submodule at `vendor/stduritemplate`.

```bash
git submodule update --init --recursive
```
