# frozen_string_literal: true

require "project_kit/patchers/ruby/gemspec"

RSpec.describe ProjectKit::Patchers::Ruby::Gemspec do
  def build_context(dest)
    manifest = ProjectKit::Manifest.new(path: "memory.yml", data: {
      "version" => 1,
      "id" => "demo",
      "language" => "ruby",
      "type" => "library",
      "templates" => []
    })
    manifest.validate!
    ProjectKit::Context.new(
      manifest: manifest,
      name: "my_project",
      destination: dest.to_s
    )
  end

  it "removes LICENSE.txt when both LICENSE and LICENSE.txt exist" do
    with_tmpdir do |dest|
      dest.join("LICENSE").write("MIT\n")
      dest.join("LICENSE.txt").write("Other\n")
      ctx = build_context(dest)

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(dest.join("LICENSE")).to exist
      expect(dest.join("LICENSE.txt")).not_to exist
    end
  end

  it "does not remove LICENSE.txt when LICENSE is absent" do
    with_tmpdir do |dest|
      dest.join("LICENSE.txt").write("Other\n")
      ctx = build_context(dest)

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(dest.join("LICENSE.txt")).to exist
    end
  end

  it "removes .github/workflows/main.yml when both main.yml and ci.yml exist" do
    with_tmpdir do |dest|
      workflows = dest.join(".github/workflows")
      workflows.mkpath
      workflows.join("ci.yml").write("# ours\n")
      workflows.join("main.yml").write("# bundle gem\n")
      ctx = build_context(dest)

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(workflows.join("ci.yml")).to exist
      expect(workflows.join("main.yml")).not_to exist
    end
  end

  it "is idempotent: running twice on a clean tree is a no-op" do
    with_tmpdir do |dest|
      dest.join("LICENSE").write("MIT\n")
      workflows = dest.join(".github/workflows")
      workflows.mkpath
      workflows.join("ci.yml").write("# ours\n")
      ctx = build_context(dest)

      patcher = described_class.new(context: ctx, logger: StringIO.new)
      patcher.call
      expect { patcher.call }.not_to raise_error

      expect(dest.join("LICENSE").read).to eq("MIT\n")
      expect(workflows.join("ci.yml").read).to eq("# ours\n")
      expect(dest.join("LICENSE.txt")).not_to exist
      expect(workflows.join("main.yml")).not_to exist
    end
  end
end
