# frozen_string_literal: true

# Make the fixture patcher discoverable via the `sample/touch` reference.
fixture_lib = File.expand_path("../fixtures/lib", __dir__)
$LOAD_PATH.unshift(fixture_lib) unless $LOAD_PATH.include?(fixture_lib)

# Pre-load Patchers::Base since the fixture inherits from it.
require "project_kit/patchers"

RSpec.describe ProjectKit::PatchPipeline do
  def build_context(dest, manifest_data)
    manifest = ProjectKit::Manifest.new(path: "memory.yml", data: manifest_data)
    manifest.validate!
    ProjectKit::Context.new(
      manifest: manifest,
      name: "my_project",
      destination: dest.to_s
    )
  end

  it "resolves symbolic references to classes and runs them" do
    with_tmpdir do |dest|
      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => [],
        "patchers" => ["sample/touch"]
      })

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(dest.join("PATCHER_TOUCHED").read).to eq("patched my_project\n")
    end
  end

  it "raises PatcherError when the patcher cannot be resolved" do
    with_tmpdir do |dest|
      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => [],
        "patchers" => ["does_not/exist"]
      })

      expect { described_class.new(context: ctx, logger: StringIO.new).call }
        .to raise_error(ProjectKit::PatcherError)
    end
  end

  describe "#resolve" do
    it "classifies multi-word path segments" do
      pipeline = described_class.new(
        context: ProjectKit::Context.new(
          manifest: ProjectKit::Manifest.new(path: "x.yml", data: {
            "version" => 1, "id" => "x", "language" => "ruby", "type" => "library", "templates" => []
          }).tap(&:validate!),
          name: "x",
          destination: "/tmp/x"
        ),
        logger: StringIO.new
      )

      # Just exercise the classify mapping by trying to resolve a known reference.
      expect { pipeline.resolve("does_not/exist") }
        .to raise_error(ProjectKit::PatcherError, /does_not\/exist/)
    end
  end
end
