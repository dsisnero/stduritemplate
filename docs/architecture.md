# Architecture

## Overview

stduritemplate is a Crystal port of the [std-uritemplate](https://github.com/std-uritemplate/std-uritemplate) library, implementing URI Template expansion per RFC 6570, Level 4.

## Design

Single public entry point with no configuration, no options, no regex:

```crystal
Stduritemplate.expand(template : String, substitutions : Hash(String, T)) : String
```

All internal details are private. Supported substitution types: String, numeric types, Bool, Time (RFC3339), Array, and Hash (sorted by key for deterministic output).

## Source layout

- `src/stduritemplate.cr` — public API and full implementation
- `spec/` — Crystal specs ported from upstream conformance tests
- `vendor/stduritemplate/` — upstream source of truth (Go reference, test fixtures)
- `plans/` — parity tracking and inventory
