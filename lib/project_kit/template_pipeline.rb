# frozen_string_literal: true

require "fileutils"

module ProjectKit
  # Walks the configured template sets in deterministic overlay order and
  # renders each file into the destination directory. Later sets win on
  # collisions, which is how capability templates can replace baseline files
  # without conditional logic in the manifest.
  #
  # Overlay order:
  #   1. base sets from `manifest.templates` (e.g. shared, ruby, ruby-gem)
  #   2. capability sets from `manifest.capability_templates[cap]`, walked
  #      in the order capabilities were resolved on the context
  class TemplatePipeline
    ERB_SUFFIX = ".erb"

    attr_reader :context #: Context
    attr_reader :logger #: untyped
    attr_reader :renderer #: Renderer
    attr_reader :templates_root #: String

    #: (context: Context, ?logger: untyped, ?templates_root: String) -> void
    def initialize(context:, logger: $stdout, templates_root: ProjectKit::TEMPLATES_DIR)
      @context = context
      @logger = logger
      @templates_root = templates_root
      @renderer = Renderer.new(context)
    end

    #: () -> self
    def call
      template_dirs.each { |dir| render_set(dir) }
      self
    end

    # Returns the ordered list of source directories that will be applied.
    # Public so callers (and specs) can introspect the resolved overlay.
    #
    # @return [Array<String>]
    #: () -> Array[String]
    def template_dirs
      dirs = [] #: Array[String]
      context.manifest.template_sets.each do |set|
        dirs << File.join(templates_root, set)
      end
      context.capabilities.each do |cap|
        Array(context.manifest.capability_templates[cap]).each do |set|
          dirs << File.join(templates_root, "capabilities", set)
        end
      end
      dirs.select { |d| Dir.exist?(d) }
    end

    private

    #: (String) -> void
    def render_set(source_dir)
      Dir.glob(File.join(source_dir, "**/*"), File::FNM_DOTMATCH).each do |src|
        next if File.directory?(src)
        basename = File.basename(src)
        next if basename == "." || basename == ".."

        write_file(src, source_dir)
      end
    end

    #: (String, String) -> void
    def write_file(src, source_dir)
      relative = src.sub("#{source_dir}/", "")
      relative = renderer.interpolate_path(relative)

      content = File.read(src)
      if relative.end_with?(ERB_SUFFIX)
        relative = relative.sub(/#{Regexp.escape(ERB_SUFFIX)}\z/o, "")
        content = renderer.render(content, filename: src)
      end

      dest = File.join(context.destination, relative)
      FileUtils.mkdir_p(File.dirname(dest))
      File.write(dest, content)
      preserve_executable_bit(src, dest)
    end

    #: (String, String) -> void
    def preserve_executable_bit(src, dest)
      return unless (File.stat(src).mode & 0o111).nonzero?
      File.chmod(File.stat(dest).mode | 0o111, dest)
    end
  end
end
