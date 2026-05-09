# frozen_string_literal: true

require "fileutils"

module ProjectKit
  # Orchestrates the generation pipeline:
  #   initializer -> ensure dest -> templates -> mise.toml -> patchers
  #
  # The initializer (when declared) typically creates the destination
  # directory itself (via `bundle gem`, `rails new`, etc). `ensure_destination`
  # is idempotent so it works either way.
  class Generator
    attr_reader :context #: Context
    attr_reader :logger #: untyped

    #: (context: Context, ?logger: untyped) -> void
    def initialize(context:, logger: $stdout)
      @context = context
      @logger = logger
    end

    #: () -> self
    def call
      run_initializer
      ensure_destination
      run_template_pipeline
      write_mise
      run_patchers
      self
    end

    private

    #: () -> void
    def ensure_destination
      FileUtils.mkdir_p(context.destination)
    end

    #: () -> void
    def run_initializer
      return unless context.manifest.initializer_spec

      Initializer.new(context: context, logger: logger).call
    end

    #: () -> void
    def run_template_pipeline
      TemplatePipeline.new(context: context, logger: logger).call
    end

    #: () -> void
    def write_mise
      MiseWriter.new(context: context, logger: logger).call
    end

    #: () -> void
    def run_patchers
      return if context.manifest.patchers.empty?

      PatchPipeline.new(context: context, logger: logger).call
    end
  end
end
