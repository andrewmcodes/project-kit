# frozen_string_literal: true

module ProjectKit
  # Validates that a generated project contains the expected baseline files.
  #
  # By default checks for shared baseline files (README, LICENSE, mise.toml,
  # etc.). When a manifest is detectable in the path, it can run additional
  # type-specific checks.
  class Doctor
    BASELINE_FILES = %w[
      README.md
      LICENSE
      .editorconfig
      .gitignore
      AGENTS.md
    ].freeze

    attr_reader :path #: String
    attr_reader :logger #: untyped

    #: (path: String, ?logger: untyped) -> void
    def initialize(path:, logger: $stdout)
      @path = File.expand_path(path)
      @logger = logger
    end

    # Run the doctor checks. Returns true when the project passes.
    #
    # @return [Boolean]
    #: () -> bool
    def call
      unless File.directory?(path)
        log "path does not exist: #{path}"
        return false
      end

      missing = BASELINE_FILES.reject { |f| File.exist?(File.join(path, f)) }

      if missing.empty?
        log "ok: #{path}"
        true
      else
        log "missing in #{path}:"
        missing.each { |f| log "  - #{f}" }
        false
      end
    end

    private

    #: (String) -> void
    def log(msg)
      logger.puts(msg)
    end
  end
end
