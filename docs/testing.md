# Testing

## Test structure

| File | Count | Type |
|------|-------|------|
| `spec/stduritemplate_spec.cr` | 46 | Unit specs — handwritten per-operator tests |
| `spec/conformance_spec.cr` | 263 | Conformance specs — JSON-driven from upstream fixtures |

Total: 309 specs, 0 failures.

## Conformance fixtures

The upstream `uritemplate-test` and `uritemplate-test-additional` submodules
provide five JSON fixtures:

| File | Contents |
|------|----------|
| `spec-examples.json` | RFC 6570 examples by level (1–4) |
| `spec-examples-by-section.json` | Examples grouped by RFC section |
| `extended-tests.json` | Additional edge cases (percents, Unicode, reserved expansion) |
| `edge-cases.json` | Boolean values, nested primitives, Unicode surrogates |
| `negative-tests.json` | Malformed templates expected to raise `ArgumentError` |

The conformance harness at `spec/conformance_spec.cr` parses each fixture,
converts variables to native Crystal types (transparently unwrapping
`JSON::Any`), calls `StdUriTemplate.expand`, and validates results. For tests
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

## Script-mode harness

`test.sh` and `test_runner.cr` implement the upstream test harness contract
used by `vendor/stduritemplate/tests/test.sh`:

```bash
./test.sh <template_file> <data_file>
```

- Reads template from file (arg 1), JSON substitutions from file (arg 2)
- Prints expanded result to stdout on success
- Prints `"false"` to stdout on error (matching the upstream negative-test convention)
- Errors/details go to stderr
