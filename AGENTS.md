# AGENTS.md

Guidance for AI agents working in this repository.

## What this project is

`project-kit` is a Ruby gem that scaffolds new repositories from declarative YAML manifests. The architecture has a small core engine plus manifests, templates, capability overlays, and Ruby patchers. **Logic lives in Ruby code, structure lives in manifests.**

## Project layout

- `lib/project_kit/` — core engine
- `lib/project_kit/patchers/` — Ruby patchers, organized by ecosystem (`ruby/`, `rails/`, `github_actions/`)
- `manifests/` — YAML manifests, one per project type
- `templates/` — ERB templates organized by overlay layer
  - `templates/shared/` — applied to every project type
  - `templates/<language>/` — language-specific baseline
  - `templates/<project-type>/` — project-type-specific
  - `templates/capabilities/<capability>/` — applied when capability is enabled
- `spec/` — RSpec tests
- `exe/project-kit` — CLI entry point

## Design principles

- Use ecosystem-native generators first (`bundle gem`, `rails new`).
- Apply shared repo conventions second.
- Keep manifests declarative — no embedded Ruby, no inline patch logic.
- Keep patching and conditionals in Ruby code.
- Prefer composition over branching logic.
- Avoid duplicate full-file templates unless necessary.

## Working in this repo

Use mise for tool versioning. After changes:

```sh
mise run lint        # standardrb
mise run test        # rspec
mise run check       # lint + test
mise run typecheck   # steep (informational only — see "Types" below)
mise run docs        # YARD
```

## Types

This project uses **RBS 4 inline annotations** (the `# @rbs` and `#:` comment
syntax) plus **Steep 2** as the type checker. No separate `sig/*.rbs` files
are needed for instance methods — types live next to the code.

```ruby
class Manifest
  attr_reader :path #: String

  #: (path: String, data: Hash[String, untyped]) -> void
  def initialize(path:, data:)
    ...
  end
end
```

**Known limitation (RBS 4.0.x):** the inline parser does not yet support
singleton (`def self.X`) methods. Files containing class methods produce
a `RBS::InlineDiagnostic` "Singleton method definition is not supported yet"
error. This is why `mise run typecheck` runs informationally (with
`|| true`); we'll tighten it once RBS adds class-method support.

YARD is configured but currently used only for HTML documentation
generation (`mise run docs`). With inline RBS, YARD `@param` types are
redundant — the inline annotations are the source of truth.

## Adding a new project type

1. Add `manifests/<id>.yml` describing the type.
2. Add ERB templates under `templates/<id>/`.
3. Add patchers under `lib/project_kit/patchers/<ecosystem>/` if generated output needs to be normalized.
4. Add a snapshot test in `spec/` covering the generated tree.

## What not to do

- Do not encode conditional logic in YAML manifests. Add a patcher instead.
- Do not duplicate baseline files (README, LICENSE, .editorconfig, etc.) per project type. Put them in `templates/shared/` and let overlays replace specific files when needed.
- Do not couple to a global mise config. Generated `mise.toml` files are project-local.
