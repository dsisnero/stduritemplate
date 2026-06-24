# stduritemplate

Crystal port of [std-uritemplate](https://github.com/std-uritemplate/std-uritemplate) —
a complete, single-file implementation of URI Template expansion
(RFC 6570, Level 4), originally maintained by the [Kiota](https://github.com/microsoft/kiota) project.

Pinned upstream revision: `0276db7` (2026-06-24)

## Upstream README Highlights

std-uritemplate provides a cross-language URI Template expander with a minimal
API surface and zero external dependencies. Each language implementation
exposes a single `expand` function that accepts a template string and a map of
substitution values and returns the expanded URI.

### Supported languages (upstream)

Java, Python, TypeScript, Go, C#, Ruby, PHP, Swift, Dart, Rust.

### API

```crystal
Stduritemplate.expand(template, substitutions)
```

See the [upstream README](https://github.com/std-uritemplate/std-uritemplate) for full details.

## Installation

1. Add the dependency to your `shard.yml`:

   ```yaml
   dependencies:
     stduritemplate:
       github: dsisnero/stduritemplate
   ```

2. Run `shards install`

## Usage

```crystal
require "stduritemplate"
```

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
