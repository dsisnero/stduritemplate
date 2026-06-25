# stduritemplate

Crystal port of [std-uritemplate](https://github.com/std-uritemplate/std-uritemplate) — a complete implementation of URI Template expansion (RFC 6570, Level 4).

## Source of truth

- Upstream: https://github.com/std-uritemplate/std-uritemplate
- Reference implementation: Go (`vendor/stduritemplate/go/stduritemplate.go`)
- Conformance tests: `vendor/stduritemplate/uritemplate-test/`
- Canonical spec: [RFC 6570](https://www.rfc-editor.org/rfc/rfc6570)

## Commands

```bash
make install   # shards install
make update    # shards update
make format    # crystal tool format src spec
make lint      # ameba src spec
make test      # crystal spec
make clean     # rm -rf temp
```

## Documentation

- [Architecture](docs/architecture.md) — design, internal components, source layout
- [Development](docs/development.md) — setup, quality gates, parity scripts
- [Coding Guidelines](docs/coding-guidelines.md) — naming, style, error handling
- [Testing](docs/testing.md) — conformance fixtures, test structure
- [PR Workflow](docs/pr-workflow.md) — feature dev, commit format, parity tracking
- [Changelog](CHANGELOG.md)

## Principles

- Upstream behavior is the source of truth — port behavior first, then express with Crystal idioms only where semantics stay unchanged.
- Preserve parameter order, edge cases, and invalid-input behavior.
- Use runtime type checks (`is_a?`) for substitution value dispatch.
- Each feature must be committed before starting the next.
- Do not weaken upstream tests or fixtures to make Crystal look green.
