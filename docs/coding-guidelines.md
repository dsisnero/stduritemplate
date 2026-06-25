# Coding Guidelines

## Source of truth

Upstream behavior is the contract — the Go implementation at
`vendor/stduritemplate/go/stduritemplate.go` is the authoritative reference.
Port behavior first, then express with Crystal idioms only where semantics
stay unchanged.

## Rules

- Preserve parameter order, edge cases, and invalid-input behavior.
- Use runtime type checks (`is_a?`) rather than overloaded method signatures
  for substitution value dispatch (matches Go's type-switch approach).
- Keep the public API minimal — single `expand` function, per upstream design.
- Do not weaken upstream tests or fixtures to make Crystal look green.
- Each feature must be committed before starting the next.

## Ameba suppressions

Two methods have intentionally high cyclomatic complexity because they port the
Go char-by-char state machine and encoding engine verbatim:

- `expand_impl` — the main parser loop with 4 nested state transitions
- `add_expanded_value` — the percent-encoding engine with reserved-buffer
  passthrough

Both are annotated with `# ameba:disable Metrics/CyclomaticComplexity`.

## Naming conventions

Crystal predicate methods use `?` suffix without `is_` prefix:

| Go | Crystal |
|----|---------|
| `isSurrogate` | `surrogate?` |
| `isIprivate` | `iprivate?` |
| `isUcschar` | `ucschar?` |
| `isEmpty` | `empty?` |

Block parameters use descriptive names (>= 3 chars, per ameba
`Naming/BlockParameterName`).

## Style

- Follow Crystal standard formatting (`crystal tool format`).
- Use `ameba` for linting — run `make lint` before committing.
- Keep the implementation self-contained: `src/stduritemplate.cr` is the single
  source file (matching the upstream single-file design).
- Use `IO::Memory` for string building (Crystal's closest match to Go's
  `strings.Builder`).

## Dependencies

No runtime dependencies beyond Crystal stdlib (`uri`, `json`). `ameba` is a
development-only dependency.

## Error handling

Raise `ArgumentError` with a descriptive message including the column number
(matches Go's `fmt.Errorf("... at col: %d", col)` pattern). No custom exception
classes.
