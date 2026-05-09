require_relative "lib/project_kit/version"

Gem::Specification.new do |spec|
  spec.name = "project_kit"
  spec.version = ProjectKit::VERSION
  spec.authors = ["Andrew Mason"]
  spec.email = ["andrewmcodes@protonmail.com"]

  spec.summary = "Generic project scaffolding platform with manifests, capability overlays, and shared baselines."
  spec.description = "project-kit scaffolds new repositories from declarative manifests. " \
    "It composes shared baseline files, capability overlays, upstream ecosystem generators, " \
    "and code patchers to produce consistent project starts across multiple languages."
  spec.homepage = "https://github.com/andrewmcodes/project-kit"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"
  # Note: developed against Ruby 4.0.3 (see mise.toml).

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.chdir(__dir__) do
    Dir[
      "lib/**/*",
      "manifests/**/*",
      "templates/**/*",
      "exe/*",
      "LICENSE",
      "README.md",
      "CHANGELOG.md"
    ].reject { |f| File.directory?(f) }
  end

  spec.bindir = "exe"
  spec.executables = ["project-kit"]
  spec.require_paths = ["lib"]

  spec.add_dependency "thor", "~> 1.3"
end
