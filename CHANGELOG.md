# Changelog

All notable changes to this project will be documented in this file.

## [0.1.0] - Unreleased

### Added

- Core engine: `ProjectKit::CLI`, `Manifest`, `Context`, `Generator`,
  `Initializer`, `TemplatePipeline`, `Renderer`, `MiseWriter`,
  `PatchPipeline`, `Doctor`.
- Manifest schema v1 with declarative YAML, schema validation, and
  `{{ var }}` interpolation.
- Template overlay pipeline: shared -> language -> project-type ->
  capability sets, with ERB rendering, `__name__` filename tokens, and
  preserved executable bits.
- Project-local `mise.toml` generation from manifest data.
- Capability system: `cli`, `typed`, `docs`, `release`, `coverage`,
  `github-actions`, `mise`. CLI flags toggle each.
- Upstream initializer support with capability-conditional `append_if`
  args.
- Patcher pipeline with symbolic references resolved to Ruby classes.
- Built-in patchers: `ruby/gemspec`, `ruby/spec_helper`, `rails/rspec`,
  `github_actions/non_blocking_lint`.
- Built-in project types: `ruby-gem`, `rails-app`, `ruby-script`, `ts-cli`.
- Shared baseline templates (README, LICENSE, .editorconfig, AGENTS.md)
  plus language baselines for Ruby and TypeScript.
- Snapshot/integration tests covering all four project types (with mocked
  initializers for `bundle gem` and `rails new`).
- Inline RBS 4 type annotations on the public API surface, with Steep 2 as
  the type checker (informational; RBS 4 inline does not yet support
  singleton methods).
- YARD configuration for HTML documentation.
- mise tasks: `install`, `test`, `lint`, `lint:fix`, `typecheck`, `docs`,
  `console`, `check`.
- CLI commands: `new`, `list`, `doctor`.
