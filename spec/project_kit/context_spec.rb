# frozen_string_literal: true

RSpec.describe ProjectKit::Context do
  let(:fixture_dir) { File.expand_path("../fixtures/manifests", __dir__) }
  let(:manifest) { ProjectKit::Manifest.find("sample", dir: fixture_dir) }

  def build_context(**opts)
    described_class.new(
      manifest: manifest,
      name: "my_project",
      destination: "/tmp/my_project",
      **opts
    )
  end

  describe "variables" do
    it "seeds 'name' from the project name" do
      ctx = build_context
      expect(ctx.variables["name"]).to eq("my_project")
    end

    it "applies defaults from the manifest" do
      ctx = build_context
      expect(ctx.variables["ruby_version"]).to eq("3.4")
    end

    it "lets overrides win over defaults" do
      ctx = build_context(variable_overrides: {"ruby_version" => "3.3"})
      expect(ctx.variables["ruby_version"]).to eq("3.3")
    end
  end

  describe "capabilities" do
    it "defaults to manifest defaults" do
      ctx = build_context
      expect(ctx.capabilities).to eq(%w[github-actions mise])
    end

    it "preserves manifest declaration order regardless of input order" do
      ctx = build_context(capabilities: {"cli" => true, "coverage" => true})
      # Sample manifest declares: cli, typed, coverage, github-actions, mise.
      expect(ctx.capabilities).to eq(%w[cli coverage github-actions mise])
    end

    it "removes a capability when toggled off" do
      ctx = build_context(capabilities: {"mise" => false})
      expect(ctx.capabilities).to eq(%w[github-actions])
    end

    it "rejects capabilities not declared as supported" do
      expect { build_context(capabilities: {"release" => true}) }
        .to raise_error(ProjectKit::Error, /not supported by sample/)
    end
  end

  describe "#interpolate" do
    it "substitutes {{ var }} placeholders" do
      ctx = build_context
      expect(ctx.interpolate("ruby {{ ruby_version }}")).to eq("ruby 3.4")
      expect(ctx.interpolate("name={{name}}")).to eq("name=my_project")
    end

    it "raises on unknown variables" do
      ctx = build_context
      expect { ctx.interpolate("{{ unknown }}") }
        .to raise_error(ProjectKit::Error, /Unknown variable/)
    end

    it "passes through non-string values" do
      ctx = build_context
      expect(ctx.interpolate(nil)).to be_nil
      expect(ctx.interpolate(42)).to eq(42)
    end
  end

  describe "#capability?" do
    it "is true for enabled capabilities" do
      ctx = build_context
      expect(ctx.capability?("mise")).to be true
      expect(ctx.capability?("cli")).to be false
    end
  end
end
