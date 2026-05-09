# frozen_string_literal: true

RSpec.describe ProjectKit::Initializer do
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

  it "interpolates variables in the command and runs from the destination's parent" do
    with_tmpdir do |root|
      dest = root.join("my_project")
      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => [],
        "initializer" => {"command" => "echo init {{ name }}"}
      })

      captured = nil
      runner = lambda do |argv, chdir:|
        captured = {argv: argv, chdir: chdir}
        ["ok\n", instance_double(Process::Status, success?: true, exitstatus: 0)]
      end

      described_class.new(context: ctx, runner: runner, logger: StringIO.new).call

      expect(captured[:argv]).to eq(%w[echo init my_project])
      expect(captured[:chdir]).to eq(root.to_s)
    end
  end

  it "appends args from append_if for each enabled capability" do
    with_tmpdir do |root|
      dest = root.join("my_project")
      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => [],
        "capabilities" => {"supported" => %w[cli typed], "default" => []},
        "initializer" => {
          "command" => "bundle gem {{ name }}",
          "append_if" => {"cli" => ["--exe"], "typed" => ["--rbs"]}
        }
      }, capabilities: {"cli" => true, "typed" => true})

      captured = nil
      runner = lambda do |argv, chdir:|
        captured = argv
        ["", instance_double(Process::Status, success?: true, exitstatus: 0)]
      end

      described_class.new(context: ctx, runner: runner, logger: StringIO.new).call

      expect(captured).to eq(%w[bundle gem my_project --exe --rbs])
    end
  end

  it "raises InitializerError when the command exits non-zero" do
    with_tmpdir do |root|
      dest = root.join("my_project")
      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => [],
        "initializer" => {"command" => "false"}
      })

      runner = lambda do |_argv, chdir:|
        _ = chdir
        ["boom\n", instance_double(Process::Status, success?: false, exitstatus: 1)]
      end

      expect { described_class.new(context: ctx, runner: runner, logger: StringIO.new).call }
        .to raise_error(ProjectKit::InitializerError, /boom/)
    end
  end

  it "is a no-op when the manifest declares no initializer" do
    with_tmpdir do |root|
      dest = root.join("my_project")
      ctx = build_context(dest, {
        "version" => 1,
        "id" => "demo",
        "language" => "ruby",
        "type" => "library",
        "templates" => []
      })

      called = false
      runner = lambda do |_a, **_kw|
        called = true
        ["", instance_double(Process::Status, success?: true, exitstatus: 0)]
      end

      described_class.new(context: ctx, runner: runner, logger: StringIO.new).call

      expect(called).to be false
    end
  end
end
