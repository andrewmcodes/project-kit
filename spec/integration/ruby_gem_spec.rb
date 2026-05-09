# frozen_string_literal: true

require_relative "snapshot_helper"

RSpec.describe "ruby-gem project type", :integration do
  # Mimics the layout `bundle gem my_gem --test=rspec --mit --linter=standard --git`
  # produces, so we can test our overlay + patcher pipeline without invoking
  # the real bundler.
  let(:fake_bundle_gem) do
    lambda do |dest|
      dest.join("my_gem.gemspec").write("# fake gemspec\n")
      dest.join("Gemfile").write("source 'https://rubygems.org'\n")
      dest.join("Rakefile").write("# rake\n")
      dest.join("README.md").write("# my_gem (from bundle gem)\n")
      dest.join("LICENSE.txt").write("MIT (from bundle gem)\n")
      dest.join("CHANGELOG.md").write("# Changelog\n")
      dest.join(".gitignore").write("/.bundle/\n")
      dest.join(".rspec").write("--require spec_helper\n")
      dest.join(".standard.yml").write("ruby_version: 3.4\n")

      FileUtils.mkdir_p(dest.join("lib/my_gem"))
      dest.join("lib/my_gem.rb").write("module MyGem; end\n")
      dest.join("lib/my_gem/version.rb").write("module MyGem; VERSION = '0.1.0'; end\n")

      FileUtils.mkdir_p(dest.join("spec"))
      dest.join("spec/spec_helper.rb").write("# spec helper\n")
      dest.join("spec/my_gem_spec.rb").write("RSpec.describe MyGem do; end\n")
    end
  end

  it "overlays shared baseline + capability templates and runs patchers on a fake bundle-gem tree" do
    with_tmpdir do |root|
      dest = generate_project(
        type: "ruby-gem",
        name: "my_gem",
        dest_root: root,
        fake_initializer: fake_bundle_gem
      )

      tree = file_tree(dest)

      # Bundle gem output preserved
      expect(tree).to include("my_gem.gemspec", "lib/my_gem.rb", "lib/my_gem/version.rb")

      # Shared baseline applied
      expect(tree).to include(".editorconfig", "AGENTS.md", "LICENSE")

      # Mise written from manifest
      expect(tree).to include("mise.toml")
      expect(dest.join("mise.toml").read).to include('ruby = "3.4"')
      expect(dest.join("mise.toml").read).to include("standardrb")

      # github-actions overlay
      expect(tree).to include(".github/workflows/ci.yml")

      # coverage capability (default-on) -> .simplecov from coverage-ruby template
      expect(tree).to include(".simplecov")

      # ruby/gemspec patcher removes LICENSE.txt when LICENSE exists
      expect(tree).not_to include("LICENSE.txt")

      # ruby/spec_helper patcher prepends SimpleCov when coverage is enabled
      expect(dest.join("spec/spec_helper.rb").read).to include("SimpleCov.start")
    end
  end

  it "supports the --cli capability" do
    with_tmpdir do |root|
      dest = generate_project(
        type: "ruby-gem",
        name: "my_gem",
        dest_root: root,
        capabilities: {"cli" => true},
        fake_initializer: fake_bundle_gem
      )

      # CLI capability is enabled in the resolved set; for v1 the templates
      # directory is empty, so we just confirm no error and the manifest
      # accepted the flag.
      expect(dest.join("mise.toml")).to exist
    end
  end
end
