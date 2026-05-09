# frozen_string_literal: true

RSpec.describe ProjectKit::TemplatePipeline do
  def build_context(dest, manifest_data, capabilities: nil)
    manifest = ProjectKit::Manifest.new(path: "memory.yml", data: manifest_data)
    manifest.validate!
    ProjectKit::Context.new(
      manifest: manifest,
      name: "my_project",
      destination: dest.to_s,
      capabilities: capabilities
    )
  end

  it "renders ERB files, strips the .erb suffix, and substitutes filename tokens" do
    with_tmpdir do |root|
      templates_root = root.join("templates")
      dest = root.join("dest")

      FileUtils.mkdir_p(templates_root.join("base"))
      templates_root.join("base/README.md.erb").write("# <%= name %>")
      FileUtils.mkdir_p(templates_root.join("base/lib"))
      templates_root.join("base/lib/__name__.rb").write("# project file\n")

      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => ["base"]
      })

      described_class.new(context: ctx, templates_root: templates_root.to_s).call

      expect(dest.join("README.md").read).to eq("# my_project")
      expect(dest.join("lib/my_project.rb").read).to eq("# project file\n")
    end
  end

  it "applies overlays in order so later sets win" do
    with_tmpdir do |root|
      templates_root = root.join("templates")
      dest = root.join("dest")

      FileUtils.mkdir_p(templates_root.join("base"))
      FileUtils.mkdir_p(templates_root.join("override"))
      templates_root.join("base/README.md").write("base\n")
      templates_root.join("override/README.md").write("override\n")

      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => %w[base override]
      })

      described_class.new(context: ctx, templates_root: templates_root.to_s).call

      expect(dest.join("README.md").read).to eq("override\n")
    end
  end

  it "applies capability templates after base templates" do
    with_tmpdir do |root|
      templates_root = root.join("templates")
      dest = root.join("dest")

      FileUtils.mkdir_p(templates_root.join("base"))
      FileUtils.mkdir_p(templates_root.join("capabilities/cli"))
      templates_root.join("base/README.md").write("base\n")
      templates_root.join("capabilities/cli/README.md").write("cli\n")
      templates_root.join("capabilities/cli/exe").write("#!/usr/bin/env ruby\n")
      FileUtils.chmod(0o755, templates_root.join("capabilities/cli/exe").to_s)

      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => ["base"],
        "capabilities" => {"supported" => ["cli"], "default" => []},
        "capability_templates" => {"cli" => ["cli"]}
      }, capabilities: {"cli" => true})

      described_class.new(context: ctx, templates_root: templates_root.to_s).call

      expect(dest.join("README.md").read).to eq("cli\n")
      mode = File.stat(dest.join("exe")).mode
      expect(mode & 0o111).not_to eq(0)
    end
  end

  it "skips template sets that don't exist on disk" do
    with_tmpdir do |root|
      templates_root = root.join("templates")
      dest = root.join("dest")

      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => %w[ghost]
      })

      expect { described_class.new(context: ctx, templates_root: templates_root.to_s).call }
        .not_to raise_error
    end
  end
end
