# project-kit

Generic project scaffolding platform built around declarative manifests, shared baseline files, capability overlays, upstream ecosystem generators, and code patchers.

## Why

New repositories repeatedly require the same setup work: README, LICENSE, .editorconfig, .gitignore, AGENTS.md, mise.toml, CI workflows, and project-type-specific bootstrapping. Existing generators like `bundle gem` and `rails new` solve only part of the problem. `project-kit` composes them with shared conventions so every repo starts from the same baseline.

## Install

```sh
gem install project_kit
```

Or with Bundler:

```ruby
gem "project_kit"
```

## Usage

```sh
project-kit new ruby-gem my_gem
project-kit new ruby-gem my_gem --cli --typed
project-kit new rails-app my_app
project-kit new ruby-script my_script
project-kit new ts-cli color-tool
project-kit list
project-kit doctor
```

## Built-in project types

- `ruby-gem` — wraps `bundle gem` with shared baseline + capability overlays.
- `rails-app` — wraps `rails new` with shared baseline + patchers.
- `ruby-script` — minimal non-gem Ruby repo from templates only.
- `ts-cli` — TypeScript CLI scaffold using pnpm.

## Capabilities

Capability flags toggle optional template sets:

- `cli` `typed` `docs` `release` `coverage` `github-actions` `mise`

Each manifest declares `supported` and `default` capabilities. Pass `--<capability>` or `--no-<capability>` to override.

## Development

This repo uses [mise](https://mise.jdx.dev/) for tool versioning, [pnpm](https://pnpm.io/) for any Node-side work, and **RBS 4 inline types** (with [Steep 2](https://github.com/soutaro/steep)) for static type checking.

```sh
mise install
mise run install     # bundle install
mise run lint        # standardrb
mise run test        # rspec
mise run check       # lint + test
mise run typecheck   # steep (informational — RBS 4 inline is experimental)
mise run docs        # YARD HTML docs
```

## License

MIT — see [LICENSE](LICENSE).
