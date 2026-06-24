# Coding Guidelines

## Source of truth

Upstream behavior is the contract. Port behavior first, then express with Crystal idioms only where semantics stay unchanged.

## Rules

- Preserve parameter order, edge cases, and invalid-input behavior.
- Use explicit numeric widths when signedness or range matters.
- Use `Bytes` for binary semantics instead of `String`.
- Do not weaken upstream tests or fixtures to make Crystal look green.
- Each feature must be committed before starting the next.

## Style

- Follow Crystal standard formatting (`crystal tool format`).
- Use `ameba` for linting.
- Keep the public API minimal — single `expand` function per upstream design.
