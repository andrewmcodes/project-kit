# frozen_string_literal: true

require_relative "snapshot_helper"

RSpec.describe "rails-app project type", :integration do
  let(:fake_rails_new) do
    lambda do |dest|
      dest.join("Gemfile").write(<<~RUBY)
        source "https://rubygems.org"
        gem "rails", "~> 8.0"
      RUBY
      dest.join("Rakefile").write("# rake\n")
      dest.join("README.md").write("# my_app (rails new)\n")
      dest.join("config.ru").write("# rack\n")

      FileUtils.mkdir_p(dest.join("app/controllers"))
      FileUtils.mkdir_p(dest.join("config"))
      dest.join("config/application.rb").write("# rails app\n")
    end
  end

  it "overlays shared baseline and adds rspec-rails to the Gemfile" do
    with_tmpdir do |root|
      dest = generate_project(
        type: "rails-app",
        name: "my_app",
        dest_root: root,
        fake_initializer: fake_rails_new
      )

      tree = file_tree(dest)
      expect(tree).to include(
        ".editorconfig",
        ".github/workflows/ci.yml",
        "AGENTS.md",
        "Gemfile",
        "LICENSE",
        "README.md",
        "config/application.rb",
        "mise.toml"
      )

      expect(dest.join("Gemfile").read).to include('gem "rspec-rails"')
      expect(dest.join("mise.toml").read).to include('ruby = "3.4"')
    end
  end
end
