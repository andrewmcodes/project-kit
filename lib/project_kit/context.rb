# frozen_string_literal: true

module ProjectKit
  # Resolves the runtime context for a generation: variables and capabilities.
  #
  # The Context is built from the manifest plus CLI input (name, capability
  # toggles, variable overrides). It is the single source of truth passed to
  # the template pipeline, mise writer, initializer, and patchers.
  class Context
    INTERPOLATION_RE = /\{\{\s*([a-zA-Z_][a-zA-Z0-9_]*)\s*\}\}/

    attr_reader :manifest #: Manifest
    attr_reader :name #: String
    attr_reader :variables #: Hash[String, untyped]
    attr_reader :capabilities #: Array[String]
    attr_reader :destination #: String

    #: (manifest: Manifest, name: String, destination: String, ?capabilities: Hash[String, bool]?, ?variable_overrides: Hash[String, untyped]) -> void
    def initialize(manifest:, name:, destination:, capabilities: nil, variable_overrides: {})
      @manifest = manifest
      @name = name
      @destination = destination
      @variables = resolve_variables(variable_overrides)
      @capabilities = resolve_capabilities(capabilities)
    end

    # Whether the named capability is enabled for this generation.
    #
    # @param name [String, Symbol]
    # @return [Boolean]
    #: (String | Symbol) -> bool
    def capability?(name)
      capabilities.include?(name.to_s)
    end

    # Substitute `{{ var }}` placeholders in a string using current variables.
    # Non-string inputs are returned untouched so callers can call this on
    # mixed structures.
    #
    # @param string [Object]
    # @return [Object]
    #: (untyped) -> untyped
    def interpolate(string)
      return string unless string.is_a?(String)

      string.gsub(INTERPOLATION_RE) do
        key = Regexp.last_match(1)
        if variables.key?(key)
          variables[key].to_s
        else
          raise Error, "Unknown variable in template string: {{ #{key} }}"
        end
      end
    end

    # Returns a plain Hash representation suitable for serialization.
    #
    # @return [Hash{Symbol => Object}]
    #: () -> Hash[Symbol, untyped]
    def to_h
      {
        name: name,
        manifest_id: manifest.id,
        language: manifest.language,
        type: manifest.type,
        subtype: manifest.subtype,
        capabilities: capabilities,
        variables: variables,
        destination: destination.to_s
      }
    end

    private

    #: (Hash[String, untyped]) -> Hash[String, untyped]
    def resolve_variables(overrides)
      vars = {"name" => name} #: Hash[String, untyped]
      manifest.variables_spec.each do |key, spec|
        default = spec.is_a?(Hash) ? spec["default"] : spec
        vars[key.to_s] = default
      end
      overrides.each { |k, v| vars[k.to_s] = v }
      vars
    end

    #: (Hash[String, bool]?) -> Array[String]
    def resolve_capabilities(input)
      enabled = manifest.default_capabilities.dup

      Array(input).each do |cap, on|
        cap = cap.to_s
        unless manifest.supports?(cap)
          raise Error, "Capability #{cap.inspect} is not supported by #{manifest.id}. " \
            "Supported: #{manifest.supported_capabilities.join(", ")}"
        end
        if on
          enabled << cap unless enabled.include?(cap)
        else
          enabled.delete(cap)
        end
      end

      manifest.supported_capabilities.select { |c| enabled.include?(c) }
    end
  end
end
