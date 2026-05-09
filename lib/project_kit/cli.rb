# frozen_string_literal: true

require "thor"

module ProjectKit
  # Thor-based command-line interface for project-kit.
  class CLI < Thor
    NAME_REGEX = /\A[a-z][a-z0-9_-]*\z/

    def self.exit_on_failure? = true

    desc "new TYPE NAME", "Scaffold a new project of TYPE called NAME"
    long_desc <<~DESC
      Scaffold a new project. TYPE is a manifest id like ruby-gem, rails-app,
      ruby-script, or ts-cli. NAME is the project name (used as the directory
      name and {{ name }} variable in templates).

      Capability flags map to manifest-supported capabilities. Flags on
      manifests that do not support them are rejected.
    DESC
    Manifest::KNOWN_CAPABILITIES.each do |cap|
      method_option cap, type: :boolean, desc: "Toggle the #{cap} capability"
    end
    method_option :destination, type: :string, aliases: "-d",
      desc: "Parent directory for the new project (defaults to CWD)"
    method_option :force, type: :boolean, default: false,
      desc: "Overwrite a non-empty destination"
    def new(type, name)
      with_clean_errors do
        validate_name!(name)
        manifest = Manifest.find(type)
        caps = capability_overrides_from_options(manifest)
        destination = File.expand_path(File.join(options[:destination] || Dir.pwd, name))
        refuse_non_empty_destination!(destination) unless options[:force]

        context = Context.new(
          manifest: manifest,
          name: name,
          destination: destination,
          capabilities: caps
        )

        Generator.new(context: context).call
        say "Created #{type} project at #{destination}", :green
      end
    end

    desc "list", "List available project types"
    def list
      with_clean_errors do
        manifests = Manifest.all
        if manifests.empty?
          say "No manifests found in #{ProjectKit::MANIFESTS_DIR}"
          return
        end

        width = manifests.map { |m| m.id.length }.max
        manifests.each do |m|
          caps = m.supported_capabilities.join(", ")
          say "  #{m.id.ljust(width)}  #{m.language}  [#{caps}]"
        end
      end
    end

    desc "doctor [PATH]", "Validate a generated project (defaults to CWD)"
    def doctor(path = Dir.pwd)
      ok = Doctor.new(path: path).call
      exit(ok ? 0 : 1)
    end

    no_commands do
      # Wraps a command body so that ProjectKit errors surface as clean
      # "Error: <message>" output with exit 1, instead of a Ruby backtrace.
      def with_clean_errors
        yield
      rescue ProjectKit::Error => e
        say "Error: #{e.message}", :red
        exit 1
      end
    end

    private

    def validate_name!(name)
      return if name.match?(NAME_REGEX)

      raise Error, "Invalid project name: #{name.inspect}. " \
        "Names must start with a lowercase letter and contain only " \
        "lowercase letters, digits, hyphens, and underscores."
    end

    def refuse_non_empty_destination!(dest)
      return unless File.directory?(dest)
      return if Dir.empty?(dest)

      raise Error, "Destination already exists and is not empty: #{dest}. " \
        "Use --force to overwrite."
    end

    def capability_overrides_from_options(manifest)
      _ = manifest
      Manifest::KNOWN_CAPABILITIES.each_with_object({}) do |cap, acc|
        # Thor normalizes --github-actions to "github_actions" internally but
        # we register it with the dashed name above, so options[cap] works.
        next unless options.key?(cap)
        acc[cap] = options[cap]
      end
    end
  end
end
