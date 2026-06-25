# Development

## Prerequisites

- Crystal >= 1.20.2
- [shards](https://github.com/crystal-lang/shards)
- [ameba](https://github.com/crystal-ameba/ameba) (installed via `shards install`)

## Setup

```bash
git submodule update --init --recursive
make install
```

The submodule at `vendor/stduritemplate` contains the Go reference
implementation and the `uritemplate-test` JSON fixtures.

## Quality gates

| Check | Command |
|-------|---------|
| Format | `crystal tool format --check src spec` |
| Lint | `ameba src spec` |
| Specs | `crystal spec` |

Makefile shortcuts:

```bash
make format    # crystal tool format src spec
make lint      # ameba src spec
make test      # crystal spec
```

To run a subset:

```bash
crystal spec spec/stduritemplate_spec.cr    # unit specs only
crystal spec spec/conformance_spec.cr       # conformance specs only
```

## Build

```bash
crystal build src/stduritemplate.cr
```

## Parity tracking

Parity scripts in `./scripts/` track port completeness against the Go
reference:

```bash
./scripts/check_port_inventory.sh . plans/inventory/go_port_inventory.tsv vendor/stduritemplate/go go
./scripts/check_source_parity.sh . plans/inventory/go_source_parity.tsv vendor/stduritemplate/go go
./scripts/check_test_parity.sh . plans/inventory/go_test_parity.tsv vendor/stduritemplate/go go
```

Full adversarial verification:

```bash
./scripts/verify_parity_adversarial.sh . vendor/stduritemplate/go go \
  'crystal spec' \
  'cd vendor/stduritemplate/go && go test ./...'
```

## Cleanup

```bash
make clean    # rm -rf temp
```
