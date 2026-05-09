# frozen_string_literal: true

RSpec.describe ProjectKit::MiseWriter do
  def build(manifest_data, capabilities: nil, dest: "/tmp/x")
    manifest = ProjectKit::Manifest.new(path: "memory.yml", data: manifest_data)
    manifest.validate!
    ProjectKit::Context.new(
      manifest: manifest,
      name: "my_project",
      destination: dest,
      capabilities: capabilities
    )
  end

  it "writes a project-local mise.toml with tools and tasks" do
    with_tmpdir do |dest|
      ctx = build({
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => [],
        "capabilities" => {"supported" => ["mise"], "default" => ["mise"]},
        "variables" => {"ruby_version" => {"default" => "3.4"}},
        "mise" => {
          "tools" => {"ruby" => "{{ ruby_version }}"},
          "tasks" => {
            "test" => {"run" => "bundle exec rspec", "depends" => %w[install]}
          }
        }
      }, dest: dest.to_s)

      described_class.new(context: ctx).call

      content = dest.join("mise.toml").read
      expect(content).to include("[tools]")
      expect(content).to include('ruby = "3.4"')
      expect(content).to include("[tasks.test]")
      expect(content).to include('run = "bundle exec rspec"')
      expect(content).to include('depends = ["install"]')
    end
  end

  it "is skipped when the mise capability is supported but disabled" do
    with_tmpdir do |dest|
      ctx = build({
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => [],
        "capabilities" => {"supported" => ["mise"], "default" => []},
        "mise" => {"tools" => {"ruby" => "3.4"}}
      }, dest: dest.to_s, capabilities: {"mise" => false})

      described_class.new(context: ctx).call

      expect(dest.join("mise.toml")).not_to exist
    end
  end

  it "writes when manifest has mise data and mise is not declared as a capability" do
    with_tmpdir do |dest|
      ctx = build({
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => [],
        "mise" => {"tools" => {"ruby" => "3.4"}}
      }, dest: dest.to_s)

      described_class.new(context: ctx).call

      expect(dest.join("mise.toml").read).to include('ruby = "3.4"')
    end
  end

  it "is a no-op when manifest has no mise data" do
    with_tmpdir do |dest|
      ctx = build({
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => []
      }, dest: dest.to_s)

      described_class.new(context: ctx).call

      expect(dest.join("mise.toml")).not_to exist
    end
  end
end
