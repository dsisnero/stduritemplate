# Testing

## Test structure

| File | Count | Type |
|------|-------|------|
| `spec/stduritemplate_spec.cr` | 46 | Unit specs — handwritten per-operator tests |
| `spec/conformance_spec.cr` | 252 | Conformance specs — JSON-driven from upstream fixtures |

Total: 298 specs, 0 failures.

## Conformance fixtures

The upstream `uritemplate-test` submodule provides four JSON fixtures:

| File | Contents |
|------|----------|
| `spec-examples.json` | RFC 6570 examples by level (1–4) |
| `spec-examples-by-section.json` | Examples grouped by RFC section |
| `extended-tests.json` | Additional edge cases (percents, Unicode, reserved expansion) |
| `negative-tests.json` | Malformed templates expected to raise `ArgumentError` |

The conformance harness at `spec/conformance_spec.cr` parses each fixture,
converts variables to native Crystal types (transparently unwrapping
`JSON::Any`), calls `Stduritemplate.expand`, and validates results. For tests
with non-deterministic map outputs (marked as arrays in the JSON), it checks
that the result matches any valid variant.

## Running tests

```bash
make test           # all specs
crystal spec        # all specs

# Run subsets
crystal spec spec/stduritemplate_spec.cr
crystal spec spec/conformance_spec.cr

# Run a specific test
crystal spec spec/stduritemplate_spec.cr:6
```

## Writing tests

- Port upstream tests from the `uritemplate-test` JSON fixtures as first-class
  work.
- If upstream lacks tests, write characterization specs from observable
  behavior and mark inferred behavior clearly.
- Do not weaken assertions or change fixtures to fit the current Crystal
  implementation.
- New conformance-level tests should be added to the upstream JSON fixtures
  first, then consumed by the Crystal harness.

## Test helper

`spec/spec_helper.cr` loads the stdlib `spec` framework and requires
`../src/stduritemplate`. No additional test dependencies.
