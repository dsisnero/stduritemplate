# PR Workflow

## Initializing

Set up the repo for the first time:

```bash
git submodule update --init --recursive
make install
```

Verify the baseline:

```bash
./scripts/verify_initialized_project_baseline.sh .
```

## Feature development

1. Pick the next open feature from `plans/parity.md`.
2. Read the upstream Go source (`vendor/stduritemplate/go/stduritemplate.go`)
   and the nearest upstream tests.
3. Port the next failing or missing parity spec first (red-green TDD).
4. Make the smallest behavior change that turns the spec green.
5. Update affected inventory rows in
   `plans/inventory/go_port_inventory.tsv` and check the feature box in
   `plans/parity.md`.
6. Commit when the feature is complete.

## Quality gates

Before pushing or merging:

```bash
crystal tool format --check src spec
ameba src spec
crystal spec
```

Or via Makefile:

```bash
make format && make lint && make test
```

## Commit message format

Prefix porting commits with `port:` and the feature name(s):

```
port: Core types, parser, and string expansion (Level 1–3)

- Op enum, substitution type constants, Expand public API
- expandImpl char-by-char parser with operator extraction
- expandToken, addExpandedValue percent-encoding engine
- All Level 1–3 operators: + # . / ; ? &
```

## Parity tracking

| File | Purpose |
|------|---------|
| `plans/parity.md` | Feature roadmap (curated) |
| `plans/inventory/go_port_inventory.tsv` | Day-to-day working ledger |
| `plans/inventory/go_source_parity.tsv` | Generated source API manifest |
| `plans/inventory/go_test_parity.tsv` | Generated test manifest |

Allowed statuses: `missing`, `in_progress`, `partial`, `ported`, `skipped`,
`intentional_divergence`.

Regenerate manifests only for intentional upstream refresh:

```bash
./scripts/ensure_parity_plan.sh . vendor/stduritemplate/go go auto 0
```

Run drift checks:

```bash
./scripts/check_port_inventory.sh . plans/inventory/go_port_inventory.tsv vendor/stduritemplate/go go
./scripts/check_source_parity.sh . plans/inventory/go_source_parity.tsv vendor/stduritemplate/go go
./scripts/check_test_parity.sh . plans/inventory/go_test_parity.tsv vendor/stduritemplate/go go
```
