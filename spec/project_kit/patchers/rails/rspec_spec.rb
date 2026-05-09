# frozen_string_literal: true

require "project_kit/patchers/rails/rspec"

RSpec.describe ProjectKit::Patchers::Rails::Rspec do
  def build_context(dest)
    manifest = ProjectKit::Manifest.new(path: "memory.yml", data: {
      "version" => 1,
      "id" => "demo",
      "language" => "ruby",
      "type" => "application",
      "templates" => []
    })
    manifest.validate!
    ProjectKit::Context.new(
      manifest: manifest,
      name: "my_app",
      destination: dest.to_s
    )
  end

  it "appends rspec-rails group block to Gemfile when not already present" do
    with_tmpdir do |dest|
      gemfile = dest.join("Gemfile")
      gemfile.write(<<~RUBY)
        source "https://rubygems.org"

        gem "rails"
      RUBY
      ctx = build_context(dest)

      described_class.new(context: ctx, logger: StringIO.new).call

      content = gemfile.read
      expect(content).to include('gem "rspec-rails"')
      expect(content).to include("group :development, :test do")
      expect(content).to end_with("end\n")
    end
  end

  it "skips when Gemfile already contains rspec-rails" do
    with_tmpdir do |dest|
      gemfile = dest.join("Gemfile")
      original = <<~RUBY
        source "https://rubygems.org"

        gem "rails"

        group :development, :test do
          gem "rspec-rails", "~> 7.0"
        end
      RUBY
      gemfile.write(original)
      ctx = build_context(dest)

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(gemfile.read).to eq(original)
    end
  end

  it "skips when Gemfile doesn't exist" do
    with_tmpdir do |dest|
      ctx = build_context(dest)

      expect { described_class.new(context: ctx, logger: StringIO.new).call }
        .not_to raise_error
      expect(dest.join("Gemfile")).not_to exist
    end
  end
end
