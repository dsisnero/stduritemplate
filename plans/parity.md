# Parity Plan — stduritemplate (Crystal port)

Source of truth: `std-uritemplate/std-uritemplate` Go implementation (`vendor/stduritemplate/go/stduritemplate.go`)
Pinned: `0276db7`

## Features

- [ ] **Core types, parser, and string expansion (Level 1–3)**
  Op enum, substitution type constants, `Expand` public API, `expandImpl` main loop,
  `expandToken` string branch, `addExpandedValue` encoding engine, `validateLiteral`,
  `getOperator`, `getMaxChar`, `expandToken`, `addValue`/`addStringValue`,
  `getSubstitutionType`, `isEmpty`, `convertNativeTypes`, `isSurrogate`/`isUcschar`/`isIprivate`.
  Passing: spec-examples.json Level 1–3.

- [ ] **List expansion (Level 4)**
  `addListValue`, `addValueElement`, `convertNativeList`, composite/non-composite list
  separators. Passing: Level 4 list test cases.

- [ ] **Map expansion (Level 4)**
  `addMapValue`, `convertNativeMap`, sorted-key iteration, composite/non-composite
  map separators. Passing: Level 4 map test cases.

- [ ] **Full conformance**
  Extended tests (spec-examples-by-section.json, extended-tests.json) and
  negative tests (negative-tests.json).
