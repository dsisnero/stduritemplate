# stduritemplate

Crystal port of [std-uritemplate](https://github.com/std-uritemplate/std-uritemplate) — a complete implementation of URI Template expansion (RFC 6570, Level 4).

## Source of truth

- Upstream: https://github.com/std-uritemplate/std-uritemplate
- Reference implementation: Go (`vendor/stduritemplate/go/`)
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

## Principles

- Upstream behavior is the source of truth — port behavior first, then express with Crystal idioms only where semantics stay unchanged.
- Preserve parameter order, edge cases, and invalid-input behavior.
- Use explicit numeric widths when signedness or range matters.
- Each feature must be committed before starting the next.
- Do not weaken upstream tests or fixtures to make Crystal look green.
