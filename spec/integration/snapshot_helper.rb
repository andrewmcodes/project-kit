# frozen_string_literal: true

module SnapshotHelpers
  # Generate a project end-to-end and return the destination Pathname.
  #
  # @param type [String] manifest id (e.g. "ruby-gem")
  # @param name [String] project name passed to the generator
  # @param dest_root [Pathname] parent directory for the new project
  # @param capabilities [Hash, nil] capability overrides
  # @param fake_initializer [Proc, nil] when provided, replaces the upstream
  #   command (bundle gem / rails new). The proc receives the destination
  #   Pathname and is expected to populate it with files that mimic what
  #   the real tool would produce.
  def generate_project(type:, name:, dest_root:, capabilities: nil, fake_initializer: nil)
    manifest = ProjectKit::Manifest.find(type)
    destination = dest_root.join(name).to_s
    context = ProjectKit::Context.new(
      manifest: manifest,
      name: name,
      destination: destination,
      capabilities: capabilities
    )

    if fake_initializer
      fake = lambda do |_argv, chdir:|
        FileUtils.mkdir_p(File.join(chdir, name))
        fake_initializer.call(Pathname.new(File.join(chdir, name)))
        ["fake initializer ran\n", FakeStatus.new(true, 0)]
      end
      stub_initializer_runner(fake)
    end

    ProjectKit::Generator.new(context: context, logger: StringIO.new).call
    Pathname.new(destination)
  end

  def stub_initializer_runner(runner)
    allow(ProjectKit::Initializer).to receive(:new).and_wrap_original do |orig, **kwargs|
      orig.call(**kwargs.merge(runner: runner))
    end
  end

  def file_tree(dir)
    Pathname.glob(dir.join("**/*"), File::FNM_DOTMATCH)
      .reject { |p| p.directory? || p.basename.to_s == "." || p.basename.to_s == ".." }
      .map { |p| p.relative_path_from(dir).to_s }
      .sort
  end

  FakeStatus = Struct.new(:success?, :exitstatus)
end

RSpec.configure do |config|
  config.include SnapshotHelpers, type: :integration
  config.define_derived_metadata(file_path: %r{spec/integration/}) do |meta|
    meta[:type] = :integration
  end
end
