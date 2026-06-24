# PR Workflow

## Feature development

1. Pick the next open feature from `plans/parity.md`.
2. Read the upstream source module and nearest upstream tests.
3. Port the next failing or missing parity spec first.
4. Make the smallest behavior change that turns the spec green.
5. Update affected inventory rows and check the feature box.
6. Commit when the feature is complete.

## Quality gates

Before pushing or merging:

```bash
crystal tool format --check src spec
ameba src spec
crystal spec
```

## Commit message format

Prefix porting commits with `port:` and the feature name(s):

```
port: expandImpl core parser

- Character-by-character template parsing with operator extraction
- MaxChar buffer handling for prefix truncation
```

## Parity tracking

- `plans/parity.md` — feature roadmap (curated)
- `plans/inventory/go_port_inventory.tsv` — day-to-day working ledger
- `plans/inventory/go_source_parity.tsv` — generated source manifest
- `plans/inventory/go_test_parity.tsv` — generated test manifest
