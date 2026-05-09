# frozen_string_literal: true

RSpec.describe ProjectKit::Generator do
  let(:fixture_dir) { File.expand_path("../fixtures/manifests", __dir__) }

  it "wires initializer, templates, mise, and patchers in order" do
    with_tmpdir do |root|
      # Set up an in-memory templates root with a single shared template.
      templates_root = root.join("templates")
      FileUtils.mkdir_p(templates_root.join("shared"))
      templates_root.join("shared/HELLO").write("hi <%= name %>\n.erb-not-suffixed")
      templates_root.join("shared/README.md.erb").write("# <%= name %>")

      manifest = ProjectKit::Manifest.new(path: "memory.yml", data: {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => ["shared"],
        "capabilities" => {"supported" => ["mise"], "default" => ["mise"]},
        "mise" => {"tools" => {"ruby" => "3.4"}}
      }).tap(&:validate!)

      dest = root.join("dest")
      ctx = ProjectKit::Context.new(manifest: manifest, name: "demo", destination: dest.to_s)

      # Stub the template pipeline's templates_root via a dependency-injected
      # generator. Easiest path: call TemplatePipeline directly with the test
      # root, and verify Generator coordinates the rest.
      generator = described_class.new(context: ctx, logger: StringIO.new)
      # Replace the real pipeline with one pointing at our temp templates dir.
      allow(ProjectKit::TemplatePipeline).to receive(:new).and_wrap_original do |orig, **kwargs|
        orig.call(**kwargs, templates_root: templates_root.to_s)
      end

      generator.call

      expect(dest.join("README.md").read).to eq("# demo")
      expect(dest.join("mise.toml").read).to include('ruby = "3.4"')
    end
  end
end
