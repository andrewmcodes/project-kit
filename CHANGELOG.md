# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

## [0.1.0]

### Engine

- Core components: `ProjectKit::CLI`, `Manifest`, `Context`, `Generator`,
  `Initializer`, `TemplatePipeline`, `Renderer`, `MiseWriter`,
  `PatchPipeline`, `Doctor`, `Patchers::Base`.
- Manifest schema v1 with declarative YAML, JSON-Schema-style validation,
  and `{{ var }}` interpolation. Required keys: `version`, `id`,
  `language`, `type`, `templates`.
- Deterministic template overlay pipeline (shared → language →
  project-type → capability sets) with ERB rendering, `__name__`
  filename tokens, and preserved executable bits (only the exec bits
  are propagated; setuid/setgid/sticky are not).
- Project-local `mise.toml` generation from `manifest.mise.tools` and
  `manifest.mise.tasks`. Skipped when the `mise` capability is
  supported and disabled.
- Upstream initializer support with capability-conditional `append_if`
  args. Commands run in the parent directory of the destination via
  an injectable runner (so tests stub it cleanly).
- Patcher pipeline that resolves symbolic references like
  `ruby/gemspec` to `ProjectKit::Patchers::Ruby::Gemspec`.

### Capabilities

`cli`, `typed`, `coverage`, `github-actions`, `mise`. Manifest declares
which it `supports` and which are `default`. Toggle each via
`--<capability>` / `--no-<capability>`. Unsupported flags are rejected
with a clean error.

### Built-in project types

- `ruby-gem` — wraps `bundle gem` (`--test=rspec --mit --no-coc
  --linter=standard --git`); `--cli` appends `--exe`, `--typed`
  appends `--rbs`.
- `rails-app` — wraps `rails new --skip-bundle --skip-git`.
- `ruby-script` — template-only minimal Ruby repo.
- `ts-cli` — template-only TypeScript CLI scaffold using pnpm, with
  vitest tests, tsconfig, and a flat-config eslint setup.

### Built-in patchers

- `ruby/gemspec` — removes the `LICENSE.txt` and
  `.github/workflows/main.yml` duplicates that `bundle gem` produces
  when our shared baseline supplies them.
- `ruby/spec_helper` — prepends a SimpleCov require to
  `spec/spec_helper.rb` when the coverage capability is enabled.
- `rails/rspec` — appends the rspec-rails group to a Rails Gemfile.
- `github_actions/non_blocking_lint` — adds `continue-on-error: true`
  to the Lint step in `.github/workflows/ci.yml`.

### CLI

- `project-kit new TYPE NAME [--<capability>] [-d DIR] [--force]`
- `project-kit list`
- `project-kit doctor [PATH]`

CLI errors derived from `ProjectKit::Error` surface as
`Error: <message>` (no Ruby backtrace) with exit 1. Project names are
validated against `^[a-z][a-z0-9_-]*$`. A non-empty destination is
refused unless `--force` is passed.

### Tests & types

- 73 RSpec examples: unit specs for every core component, direct specs
  for each built-in patcher, and integration snapshot specs for all
  four project types (with mocked `bundle gem` / `rails new`).
- Inline RBS 4 type annotations across the public API. Steep 2
  consumes them directly via `inline: true` in the Steepfile —
  no `rbs-inline` gem required. Type checking is informational while
  RBS 4 inline still doesn't support singleton methods.
- YARD configured for HTML documentation generation.

### Tooling

- `mise.toml` pins Ruby 4.0.3, Node lts, pnpm latest, and ships
  tasks: `install`, `test`, `lint`, `lint:fix`, `typecheck`, `docs`,
  `console`, `check`.
- `bin/console` opens an IRB session with `project_kit` loaded.
- `.github/workflows/ci.yml` runs lint + tests via `mise-action`.
- Documentation site at <https://andrewmcodes.github.io/project-kit/>
  built with Just the Docs (Jekyll remote theme, no Gemfile in
  `/docs`).
