# frozen_string_literal: true

require "project_kit/patchers/ruby/spec_helper"

RSpec.describe ProjectKit::Patchers::Ruby::SpecHelper do
  def build_context(dest, coverage:)
    manifest_data = {
      "version" => 1,
      "id" => "demo",
      "language" => "ruby",
      "type" => "library",
      "templates" => [],
      "capabilities" => {
        "supported" => ["coverage"],
        "default" => []
      }
    }
    manifest = ProjectKit::Manifest.new(path: "memory.yml", data: manifest_data)
    manifest.validate!
    ProjectKit::Context.new(
      manifest: manifest,
      name: "my_project",
      destination: dest.to_s,
      capabilities: {"coverage" => coverage}
    )
  end

  it "prepends require simplecov and SimpleCov.start to spec/spec_helper.rb when coverage is enabled" do
    with_tmpdir do |dest|
      spec_dir = dest.join("spec")
      spec_dir.mkpath
      original = "# original spec helper\n"
      spec_dir.join("spec_helper.rb").write(original)
      ctx = build_context(dest, coverage: true)

      described_class.new(context: ctx, logger: StringIO.new).call

      content = spec_dir.join("spec_helper.rb").read
      expect(content).to start_with(%(require "simplecov"\nSimpleCov.start\n))
      expect(content).to include(original)
    end
  end

  it "skips entirely when coverage is disabled" do
    with_tmpdir do |dest|
      spec_dir = dest.join("spec")
      spec_dir.mkpath
      original = "# original spec helper\n"
      spec_dir.join("spec_helper.rb").write(original)
      ctx = build_context(dest, coverage: false)

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(spec_dir.join("spec_helper.rb").read).to eq(original)
    end
  end

  it "skips when spec/spec_helper.rb doesn't exist" do
    with_tmpdir do |dest|
      ctx = build_context(dest, coverage: true)

      expect { described_class.new(context: ctx, logger: StringIO.new).call }
        .not_to raise_error
      expect(dest.join("spec/spec_helper.rb")).not_to exist
    end
  end

  it "is idempotent: already-prepended content is unchanged" do
    with_tmpdir do |dest|
      spec_dir = dest.join("spec")
      spec_dir.mkpath
      spec_dir.join("spec_helper.rb").write(<<~RUBY)
        require "simplecov"
        SimpleCov.start

        # original spec helper
      RUBY
      before = spec_dir.join("spec_helper.rb").read
      ctx = build_context(dest, coverage: true)

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(spec_dir.join("spec_helper.rb").read).to eq(before)
    end
  end
end
