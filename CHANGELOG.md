# Changelog

## [0.1.0] — 2026-06-24

### Added

- `StdUriTemplate.expand(template, substitutions)` — single public API accepting
  any `Hash` (including `Hash(String, JSON::Any)`)
- Full RFC 6570 Level 4 operator support: `+` `#` `.` `/` `;` `?` `&`
- Composite explode modifier (`*`)
- Prefix truncation (`:n`)
- Char-by-char parser, no regex
- Deterministic sorted-key map expansion (matching Go reference)
- Percent-encoding engine with reserved `%XX` passthrough matching
  `url.QueryEscape` / `url.QueryUnescape` semantics
- JSON::Any transparent unwrapping for seamless JSON fixture integration
- 46 unit specs covering all operators and value types
- 252 conformance specs from upstream `uritemplate-test` fixtures
- Full project baseline: Makefile, ameba, rumdl, parity scripts, docs
- Upstream Go reference pinned as git submodule at `vendor/stduritemplate`
- `plans/parity.md` and `plans/inventory/` parity tracking
