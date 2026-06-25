# Changelog

## [0.5.0] — 2026-06-24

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
- 263 conformance specs from all upstream `uritemplate-test` and
  `uritemplate-test-additional` fixtures
- Script-mode test harness (`test.sh`, `test_runner.cr`) conforming to
  upstream `tests/test.sh` contract
- Module renamed to `StdUriTemplate` (matching upstream naming convention)
- `VERSION` derived at compile time from `shard.yml` via macro
- Full project baseline: Makefile, ameba, rumdl, parity scripts, docs
- Upstream Go reference pinned as git submodule at `vendor/stduritemplate`
- `plans/parity.md` and `plans/inventory/` parity tracking
- Documentation: architecture, development, coding guidelines, testing, PR workflow

### Conformance

309 specs, 0 failures. Tested against:

| Fixture | Tests |
|---------|-------|
| spec-examples.json | 66 |
| spec-examples-by-section.json | 124 |
| extended-tests.json | 35 |
| edge-cases.json | 11 |
| negative-tests.json | 27 |
| Handwritten unit specs | 46 |
| **Total** | **309** |

## [0.1.0] — 2026-06-24

Initial development release.
