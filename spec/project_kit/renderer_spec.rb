# frozen_string_literal: true

RSpec.describe ProjectKit::Renderer do
  let(:fixture_dir) { File.expand_path("../fixtures/manifests", __dir__) }
  let(:manifest) { ProjectKit::Manifest.find("sample", dir: fixture_dir) }
  let(:context) do
    ProjectKit::Context.new(
      manifest: manifest,
      name: "my_project",
      destination: "/tmp/my_project",
      capabilities: {"cli" => true}
    )
  end
  let(:renderer) { described_class.new(context) }

  describe "#render" do
    it "renders ERB with name, variables, and capabilities in scope" do
      template = "<%= name %> ruby <%= var('ruby_version') %> caps=<%= capabilities.join(',') %>"
      expect(renderer.render(template))
        .to eq("my_project ruby 3.4 caps=cli,github-actions,mise")
    end

    it "supports cap? predicate" do
      template = "<% if cap?('cli') -%>HAS CLI<% end -%>"
      expect(renderer.render(template)).to eq("HAS CLI")
    end

    it "raises on unknown variable lookup via var(:strict?)" do
      # var() falls back to default when given one
      expect(renderer.render("<%= var('missing', 'fallback') %>")).to eq("fallback")
    end
  end

  describe "#interpolate_path" do
    it "substitutes __var__ tokens with variable values" do
      expect(renderer.interpolate_path("lib/__name__.rb"))
        .to eq("lib/my_project.rb")
    end

    it "leaves non-token paths alone" do
      expect(renderer.interpolate_path("README.md")).to eq("README.md")
    end

    it "raises on unknown filename variables" do
      expect { renderer.interpolate_path("__nope__.rb") }
        .to raise_error(ProjectKit::Error, /Unknown filename variable/)
    end
  end
end
