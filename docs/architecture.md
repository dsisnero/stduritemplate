# Architecture

## Overview

stduritemplate is a Crystal port of the [std-uritemplate](https://github.com/std-uritemplate/std-uritemplate)
Go implementation, implementing URI Template expansion per RFC 6570, Level 4.

## Design

Single public entry point, no configuration, no options, no regex:

```crystal
def self.expand(template : String, substitutions : Hash) : String
```

All internal methods are `private`. Raises `ArgumentError` on malformed
templates (matches Go's error return semantics via exceptions).

### Substitution types

Values in the substitutions `Hash` are checked at runtime via `is_a?`:

| Type | Classification | Example |
|------|---------------|---------|
| `Nil` | EMPTY — skipped | |
| `String` | STRING | `"value"` |
| `Number` (Int, Float) | STRING — converted via `.to_s` | `1024`, `37.76`, `-122.427` |
| `Bool` | STRING — converted via `.to_s` | `true` |
| `Array` | LIST — elements converted to strings | `["red", "green"]` |
| `Hash` | MAP — sorted keys, values converted | `{"key" => "val"}` |
| `JSON::Any` | unwrapped transparently via `.raw` | |

Maps are sorted alphabetically by key for deterministic output (matches Go
reference, per
[uri-templates/uritemplate-test#58](https://github.com/uri-templates/uritemplate-test/pull/58#issuecomment-1640029982)).

## Internal components

### Operator enum (`Op`)

```
Undefined  None  Plus  Hash  Dot  Slash  Semicolon  QMark  Amp
```

`Op::Undefined` is the initial state before parsing the first operator character
(Go `OpUndefined = 0`). `Op::None` represents a literal token with no operator
prefix (Go `OpNone = -1`).

### Parser (`expand_impl`)

A state-machine driven char-by-char loop over the template string. States:

- **`to_token`** — inside `{...}` scanning for operators, variable names,
  `:` prefix modifiers, and `*` composite flag
- **`to_max_char_buffer`** — collecting digits after `:` into `max_char_buffer`
- **Default (outside `{}`)** — literal characters appended to result buffer

On `{` it resets state and enters token mode. On `}` or `,` it calls
`expand_token` with the accumulated token, operator, composite flag, and
max-char limit.

### Percent-encoding engine (`add_expanded_value`)

Emits each character into the result buffer with these rules:

| Condition | Encoding |
|-----------|----------|
| `' '` (space) | `%20` |
| `'%'` | `%25` |
| surrogates (codepoint > U+007F) | `%XX%XX` (UTF-8 bytes) |
| UCS chars (U+00A0–U+D7FF, U+F900–U+FFEF) | `%XX%XX` |
| Private-use (U+E000–U+F8FF) | `%XX%XX` |
| `replaceReserved` mode | all non-unreserved chars → `%XX` |
| All else | literal pass-through |

The `replaceReserved` flag is `true` for most operators (`.`, `/`, `;`, `?`,
`&`, none) and `false` for `+` and `#`. When `false` and a `%` is encountered,
a 3-char reserved buffer accumulates the next two chars. If `URI.decode` can
decode the `%XX` sequence, it passes through unchanged; otherwise `%25` is
emitted followed by the remaining chars.

### Custom `percent_encode` function

Replaces Go's `url.QueryEscape`. Encodes all characters except letters, digits,
`-`, `_`, `.`, `~`. Each non-safe codepoint is encoded byte-by-byte in UTF-8 as
`%XX`.

### Value conversion

- `get_substitution_type` — determines STRING/LIST/MAP/EMPTY classification
- `empty?` — checks if a value is effectively empty (nil String, zero-length Array/Hash)
- `convert_native_types` — converts scalar values to `String`
- `convert_native_list` — maps an `Array` through `convert_native_types`
- `convert_native_map` — transforms a `Hash`'s values through `convert_native_types`

## Source layout

| Path | Purpose |
|------|---------|
| `src/stduritemplate.cr` | Full implementation (~415 lines) |
| `spec/stduritemplate_spec.cr` | 46 unit specs (hand-written) |
| `spec/conformance_spec.cr` | 252 conformance specs (JSON-driven) |
| `vendor/stduritemplate/` | Upstream source of truth (Go reference, test fixtures) |
| `plans/` | Parity tracking and inventory |
