# Testing

## Conformance tests

Tests are driven by the upstream `uritemplate-test` fixture suite at
`vendor/stduritemplate/uritemplate-test/`. JSON files contain test cases:

- `spec-examples.json` — RFC 6570 examples
- `spec-examples-by-section.json` — examples grouped by spec section
- `extended-tests.json` — additional edge cases
- `negative-tests.json` — expected rejections

## Running tests

```bash
make test
# or
crystal spec
```

## Writing tests

- Port upstream tests as first-class work.
- If upstream lacks tests, write characterization specs from observable behavior.
- Do not weaken assertions or change fixtures to fit the Crystal implementation.
