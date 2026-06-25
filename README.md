# stduritemplate

Crystal port of [std-uritemplate](https://github.com/std-uritemplate/std-uritemplate) —
a complete, single-file implementation of URI Template expansion
(RFC 6570, Level 4), originally maintained by the [Kiota](https://github.com/microsoft/kiota) project.

Pinned upstream revision: `0276db7`

## Status

309 specs passing — full conformance against all upstream test fixtures
(spec-examples.json, spec-examples-by-section.json, extended-tests.json,
edge-cases.json, negative-tests.json).

## API

```crystal
StdUriTemplate.expand(template : String, substitutions : Hash) : String
```

A single public method. No configuration, no options, no regex. Raises
`ArgumentError` on malformed templates.

Substitution values may be `String`, `Number` (Int, Float), `Bool`, `Array`, or
`Hash`. Map keys are sorted alphabetically for deterministic output (matching
the Go reference implementation). `Hash(String, JSON::Any)` from `JSON.parse`
is accepted directly.

```crystal
require "stduritemplate"

# Simple string expansion
StdUriTemplate.expand("{var}", {"var" => "value"})
# => "value"

# With percent-encoding
StdUriTemplate.expand("{hello}", {"hello" => "Hello World!"})
# => "Hello%20World%21"

# List expansion (Level 4)
StdUriTemplate.expand("{list}", {"list" => ["red", "green", "blue"]})
# => "red,green,blue"

# Map expansion with sorted keys (Level 4)
StdUriTemplate.expand("{keys}", {"keys" => {"semi" => ";", "dot" => "."}})
# => "dot,.,semi,%3B"

# Reserved expansion with +
StdUriTemplate.expand("{+var}", {"var" => "value"})
# => "value"

# Query string with ?
StdUriTemplate.expand("{?x,y}", {"x" => "1024", "y" => "768"})
# => "?x=1024&y=768"
```

## Installation

1. Add the dependency to your `shard.yml`:

   ```yaml
   dependencies:
     stduritemplate:
       github: dsisnero/stduritemplate
   ```

2. Run `shards install`

## Documentation

- [Architecture](docs/architecture.md) — design, source layout, internal components
- [Development](docs/development.md) — prerequisites, setup, quality gates
- [Coding Guidelines](docs/coding-guidelines.md) — source of truth, naming, style
- [Testing](docs/testing.md) — conformance fixtures, test structure
- [PR Workflow](docs/pr-workflow.md) — feature development, commit format, parity tracking
- [Changelog](CHANGELOG.md)

## Operators (RFC 6570 Level 4)

| Op | Template | Result |
|----|----------|--------|
| `+` | `{+var}` | `value` (reserved) |
| `#` | `{#var}` | `#value` (fragment) |
| `.` | `X{.var}` | `X.value` (label) |
| `/` | `{/var}` | `/value` (path) |
| `;` | `{;x,y}` | `;x=1024;y=768` (matrix) |
| `?` | `{?x,y}` | `?x=1024&y=768` (query) |
| `&` | `{&x,y}` | `&x=1024&y=768` (continuation) |
| none | `{var}` | `value` (simple) |
| `*`  | `{list*}` | composite explode |

## Development

```bash
make install   # shards install
make update    # shards update
make format    # crystal tool format src spec
make lint      # ameba src spec
make test      # crystal spec
make clean     # rm -rf temp
```

## Contributing

1. Fork it (<https://github.com/dsisnero/stduritemplate/fork>)
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new Pull Request

## Contributors

- [Dominic Sisneros](https://github.com/dsisnero) — creator and maintainer
