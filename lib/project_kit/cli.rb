# frozen_string_literal: true

require "thor"

module ProjectKit
  # Thor-based command-line interface for project-kit.
  class CLI < Thor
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
    def new(type, name)
      manifest = Manifest.find(type)
      caps = capability_overrides_from_options(manifest)
      destination = File.expand_path(File.join(options[:destination] || Dir.pwd, name))

      context = Context.new(
        manifest: manifest,
        name: name,
        destination: destination,
        capabilities: caps
      )

      Generator.new(context: context).call
      say "Created #{type} project at #{destination}", :green
    end

    desc "list", "List available project types"
    def list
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

    desc "doctor [PATH]", "Validate a generated project (defaults to CWD)"
    def doctor(path = Dir.pwd)
      ok = Doctor.new(path: path).call
      exit(ok ? 0 : 1)
    end

    private

    def capability_overrides_from_options(manifest)
      Manifest::KNOWN_CAPABILITIES.each_with_object({}) do |cap, acc|
        # Thor normalizes --github-actions to "github_actions" internally but
        # we register it with the dashed name above, so options[cap] works.
        next unless options.key?(cap)
        acc[cap] = options[cap]
      end
    end
  end
end
