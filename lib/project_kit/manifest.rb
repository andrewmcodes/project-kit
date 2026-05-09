# frozen_string_literal: true

require "yaml"

module ProjectKit
  # Loads, validates, and exposes a project-type manifest.
  #
  # Manifests are declarative YAML files that describe how a project type is
  # generated. Logic lives in Ruby; manifests describe structure only.
  class Manifest
    SCHEMA_VERSION = 1

    REQUIRED_KEYS = %w[version id language type templates].freeze

    KNOWN_KEYS = %w[
      version id language type templates
      name subtype extends
      capabilities variables initializer
      capability_templates mise patchers
    ].freeze

    KNOWN_CAPABILITIES = %w[
      cli typed docs release coverage github-actions mise
    ].freeze

    attr_reader :path #: String
    attr_reader :data #: Hash[String, untyped]

    # Read and validate a manifest from disk.
    #
    # @param path [String]
    # @return [Manifest]
    def self.load(path)
      raw = File.read(path)
      data = YAML.safe_load(raw, permitted_classes: [Symbol], aliases: true) || {}
      new(path: path, data: data).tap(&:validate!)
    end

    # Find a manifest by id in the given directory.
    #
    # @param id [String]
    # @param dir [String]
    # @return [Manifest]
    def self.find(id, dir: ProjectKit::MANIFESTS_DIR)
      path = File.join(dir, "#{id}.yml")
      raise ManifestError, "Unknown project type: #{id.inspect} (looked in #{dir})" unless File.file?(path)

      load(path)
    end

    # List every manifest in a directory.
    #
    # @param dir [String]
    # @return [Array<Manifest>]
    def self.all(dir: ProjectKit::MANIFESTS_DIR)
      Dir[File.join(dir, "*.yml")].sort.map { |path| load(path) }
    end

    #: (path: String, data: Hash[String, untyped]) -> void
    def initialize(path:, data:)
      @path = path
      @data = data
    end

    #: () -> String?
    def id = data["id"]

    #: () -> String?
    def language = data["language"]

    #: () -> String?
    def type = data["type"]

    #: () -> String?
    def subtype = data["subtype"]

    #: () -> String
    def display_name = data["name"] || id

    #: () -> Array[String]
    def extends = Array(data["extends"])

    #: () -> Array[String]
    def template_sets = Array(data["templates"])

    #: () -> Array[String]
    def patchers = Array(data["patchers"])

    #: () -> Hash[String, untyped]
    def variables_spec = data["variables"] || {}

    #: () -> Hash[String, untyped]?
    def initializer_spec = data["initializer"]

    #: () -> Hash[String, Array[String]]
    def capability_templates = data["capability_templates"] || {}

    #: () -> Hash[String, untyped]
    def mise_spec = data["mise"] || {}

    #: () -> Array[String]
    def supported_capabilities
      Array(data.dig("capabilities", "supported"))
    end

    #: () -> Array[String]
    def default_capabilities
      Array(data.dig("capabilities", "default"))
    end

    # Whether this manifest declares the given capability as supported.
    #
    # @param capability [String, Symbol]
    # @return [Boolean]
    #: (String | Symbol) -> bool
    def supports?(capability)
      supported_capabilities.include?(capability.to_s)
    end

    # Validate manifest structure. Raises ValidationError on the first failure
    # batch (all errors are reported together).
    #
    # @return [Boolean] always true on success
    #: () -> bool
    def validate!
      errors = [] #: Array[String]

      REQUIRED_KEYS.each do |key|
        errors << "missing required key: #{key}" unless data.key?(key)
      end

      if (unknown = data.keys - KNOWN_KEYS).any?
        errors << "unknown keys: #{unknown.join(", ")}"
      end

      if data["version"] && data["version"] != SCHEMA_VERSION
        errors << "unsupported manifest version: #{data["version"]} (expected #{SCHEMA_VERSION})"
      end

      %w[id language type].each do |key|
        next unless data[key]
        errors << "#{key} must be a String" unless data[key].is_a?(String)
      end

      if data["templates"] && !data["templates"].is_a?(Array)
        errors << "templates must be an Array"
      end

      if (caps = data["capabilities"])
        errors << "capabilities must be a Hash" unless caps.is_a?(Hash)
        if caps.is_a?(Hash)
          %w[supported default].each do |k|
            next unless caps[k]
            errors << "capabilities.#{k} must be an Array" unless caps[k].is_a?(Array)
          end
          unsupported_defaults = Array(caps["default"]) - Array(caps["supported"])
          if unsupported_defaults.any?
            errors << "capabilities.default contains unsupported values: #{unsupported_defaults.join(", ")}"
          end
        end
      end

      if (init = data["initializer"])
        errors << "initializer must be a Hash" unless init.is_a?(Hash)
        if init.is_a?(Hash) && init["command"] && !init["command"].is_a?(String)
          errors << "initializer.command must be a String"
        end
      end

      raise ValidationError, "#{File.basename(path)}: #{errors.join("; ")}" if errors.any?

      true
    end
  end
end
