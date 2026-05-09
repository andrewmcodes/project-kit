# frozen_string_literal: true

RSpec.describe ProjectKit::Manifest do
  let(:fixture_dir) { File.expand_path("../fixtures/manifests", __dir__) }
  let(:sample_path) { File.join(fixture_dir, "sample.yml") }

  describe ".load" do
    it "loads and validates a manifest" do
      manifest = described_class.load(sample_path)

      expect(manifest.id).to eq("sample")
      expect(manifest.language).to eq("ruby")
      expect(manifest.type).to eq("library")
      expect(manifest.template_sets).to eq(%w[shared ruby sample])
      expect(manifest.supported_capabilities).to include("cli", "mise")
      expect(manifest.default_capabilities).to eq(%w[mise github-actions])
      expect(manifest.patchers).to eq(%w[ruby/spec_helper])
    end

    it "raises ValidationError when required keys are missing" do
      with_tmpdir do |dir|
        path = dir.join("bad.yml")
        path.write("id: bad\nlanguage: ruby\ntype: library\ntemplates: []\n")

        expect { described_class.load(path.to_s) }
          .to raise_error(ProjectKit::ValidationError, /missing required key: version/)
      end
    end

    it "raises ValidationError when default capability is not in supported" do
      with_tmpdir do |dir|
        path = dir.join("bad.yml")
        path.write(<<~YAML)
          version: 1
          id: bad
          language: ruby
          type: library
          templates: []
          capabilities:
            supported: [mise]
            default: [coverage]
        YAML

        expect { described_class.load(path.to_s) }
          .to raise_error(ProjectKit::ValidationError, /capabilities.default contains unsupported values: coverage/)
      end
    end

    it "rejects unknown top-level keys" do
      with_tmpdir do |dir|
        path = dir.join("bad.yml")
        path.write(<<~YAML)
          version: 1
          id: bad
          language: ruby
          type: library
          templates: []
          mystery_key: 1
        YAML

        expect { described_class.load(path.to_s) }
          .to raise_error(ProjectKit::ValidationError, /unknown keys: mystery_key/)
      end
    end
  end

  describe ".find" do
    it "loads by id from a directory" do
      manifest = described_class.find("sample", dir: fixture_dir)
      expect(manifest.id).to eq("sample")
    end

    it "raises when the manifest does not exist" do
      expect { described_class.find("nope", dir: fixture_dir) }
        .to raise_error(ProjectKit::ManifestError, /Unknown project type/)
    end
  end

  describe ".all" do
    it "returns every manifest in the directory" do
      manifests = described_class.all(dir: fixture_dir)
      expect(manifests.map(&:id)).to include("sample")
    end
  end

  describe "#supports?" do
    it "returns true for supported capabilities" do
      manifest = described_class.load(sample_path)
      expect(manifest.supports?("cli")).to be true
      expect(manifest.supports?("release")).to be false
    end
  end
end
