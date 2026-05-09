# frozen_string_literal: true

require "project_kit/patchers/github_actions/non_blocking_lint"

RSpec.describe ProjectKit::Patchers::GithubActions::NonBlockingLint do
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

  let(:workflow_path) { ".github/workflows/ci.yml" }

  it "inserts continue-on-error: true after - name: Lint" do
    with_tmpdir do |dest|
      workflow = dest.join(workflow_path)
      workflow.dirname.mkpath
      workflow.write(<<~YAML)
        name: CI
        jobs:
          lint:
            runs-on: ubuntu-latest
            steps:
              - name: Lint
                run: bundle exec rubocop
      YAML
      ctx = build_context(dest)

      described_class.new(context: ctx, logger: StringIO.new).call

      content = workflow.read
      # `continue-on-error: true` is indented to match the step's content
      # (`name:` value), two columns past the dash.
      expect(content).to match(/^( +)- name: Lint\n\1  continue-on-error: true\n\1  run: bundle exec rubocop$/)
    end
  end

  it "is idempotent: already-patched workflow is unchanged" do
    with_tmpdir do |dest|
      workflow = dest.join(workflow_path)
      workflow.dirname.mkpath
      original = <<~YAML
        name: CI
        jobs:
          lint:
            runs-on: ubuntu-latest
            steps:
              - name: Lint
                continue-on-error: true
                run: bundle exec rubocop
      YAML
      workflow.write(original)
      ctx = build_context(dest)

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(workflow.read).to eq(original)
    end
  end

  it "skips when .github/workflows/ci.yml doesn't exist" do
    with_tmpdir do |dest|
      ctx = build_context(dest)

      expect { described_class.new(context: ctx, logger: StringIO.new).call }
        .not_to raise_error
      expect(dest.join(workflow_path)).not_to exist
    end
  end

  it "leaves workflow alone when there's no Lint step" do
    with_tmpdir do |dest|
      workflow = dest.join(workflow_path)
      workflow.dirname.mkpath
      original = <<~YAML
        name: CI
        jobs:
          test:
            runs-on: ubuntu-latest
            steps:
              - name: Test
                run: bundle exec rspec
      YAML
      workflow.write(original)
      ctx = build_context(dest)

      described_class.new(context: ctx, logger: StringIO.new).call

      expect(workflow.read).to eq(original)
    end
  end
end
