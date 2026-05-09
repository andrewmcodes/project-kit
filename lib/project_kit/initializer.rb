# frozen_string_literal: true

require "open3"
require "shellwords"

module ProjectKit
  # Runs an upstream ecosystem generator (e.g. `bundle gem`, `rails new`) so
  # the project starts from native conventions, then leaves the rest of the
  # pipeline (templates, mise, patchers) to normalize and overlay on top.
  #
  # Manifest contract:
  #   initializer:
  #     command: "bundle gem {{ name }} --test=rspec --ci=github --mit --git"
  #     append_if:
  #       cli: ["--exe"]
  #       typed: ["--rbs"]
  #
  # Args from `append_if[<cap>]` are appended for each enabled capability.
  # The command is run in the parent directory of the destination so that
  # generators which create their own subdirectory (most do) write into the
  # expected path.
  class Initializer
    DEFAULT_RUNNER = lambda do |argv, chdir:|
      Open3.capture2e(*argv, chdir: chdir)
    end

    attr_reader :context #: Context
    attr_reader :logger #: untyped
    attr_reader :runner #: ^(Array[String], chdir: String) -> [String, Process::Status]

    #: (context: Context, ?logger: untyped, ?runner: untyped) -> void
    def initialize(context:, logger: $stdout, runner: DEFAULT_RUNNER)
      @context = context
      @logger = logger
      @runner = runner
    end

    #: () -> self
    def call
      spec = context.manifest.initializer_spec
      return self unless spec && spec["command"]

      argv = build_argv(spec)
      cwd = File.dirname(context.destination)
      FileUtils.mkdir_p(cwd)

      log "running: #{argv.join(" ")} (in #{cwd})"
      output, status = runner.call(argv, chdir: cwd)

      unless status.success?
        raise InitializerError, "initializer failed (#{status.exitstatus}): #{output}"
      end

      logger.puts output unless output.empty?
      self
    end

    # Build the argv array for the initializer command, applying variable
    # interpolation and capability-conditional appends.
    #
    # @param spec [Hash]
    # @return [Array<String>]
    #: (Hash[String, untyped]) -> Array[String]
    def build_argv(spec)
      command = context.interpolate(spec["command"])
      argv = Shellwords.split(command)

      append_if = spec["append_if"] || {}
      context.capabilities.each do |cap|
        Array(append_if[cap]).each do |arg|
          argv << context.interpolate(arg)
        end
      end

      argv
    end

    private

    #: (String) -> void
    def log(msg)
      logger.puts(msg) if logger.respond_to?(:puts)
    end
  end
end
