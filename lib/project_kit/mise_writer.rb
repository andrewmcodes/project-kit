# frozen_string_literal: true

module ProjectKit
  # Generates a project-local `mise.toml` from manifest data.
  #
  # The manifest declares `mise.tools` (hash) and `mise.tasks` (hash of name
  # -> task body). String values are interpolated through the Context, so
  # placeholders like `"{{ ruby_version }}"` resolve from manifest variables.
  #
  # Skipped when the `mise` capability is supported but disabled.
  class MiseWriter
    FILENAME = "mise.toml"

    attr_reader :context #: Context
    attr_reader :logger #: untyped

    #: (context: Context, ?logger: untyped) -> void
    def initialize(context:, logger: $stdout)
      @context = context
      @logger = logger
    end

    #: () -> self
    def call
      return self unless should_write?

      File.write(File.join(context.destination, FILENAME), build_content)
      self
    end

    #: () -> String
    def build_content
      data = deep_interpolate(context.manifest.mise_spec) #: Hash[String, untyped]
      lines = [] #: Array[String]
      lines.concat(tools_section(data["tools"])) if data["tools"]&.any?
      lines.concat(env_section(data["env"])) if data["env"]&.any?
      data["tasks"]&.each do |name, body|
        lines.concat(task_section(name, body))
      end
      "#{lines.join("\n").rstrip}\n"
    end

    private

    #: () -> bool
    def should_write?
      return false if context.manifest.mise_spec.empty?
      return true unless context.manifest.supports?("mise")

      context.capability?("mise")
    end

    #: (Hash[String, untyped]) -> Array[String]
    def tools_section(tools)
      ["[tools]", *tools.map { |k, v| "#{toml_key(k)} = #{toml_value(v)}" }, ""]
    end

    #: (Hash[String, untyped]) -> Array[String]
    def env_section(env)
      ["[env]", *env.map { |k, v| "#{toml_key(k)} = #{toml_value(v)}" }, ""]
    end

    #: (String, Hash[String, untyped]) -> Array[String]
    def task_section(name, body)
      header = "[tasks.#{toml_section_key(name)}]"
      [header, *body.map { |k, v| "#{toml_key(k)} = #{toml_value(v)}" }, ""]
    end

    #: (untyped) -> untyped
    def deep_interpolate(value)
      case value
      when String then context.interpolate(value)
      when Array then value.map { |v| deep_interpolate(v) }
      when Hash then value.transform_values { |v| deep_interpolate(v) }
      else value
      end
    end

    #: (String | Symbol) -> String
    def toml_key(key)
      key.to_s.match?(/\A[A-Za-z0-9_-]+\z/) ? key.to_s : toml_string(key.to_s)
    end

    #: (String | Symbol) -> String
    def toml_section_key(key)
      key.to_s.match?(/\A[A-Za-z0-9_]+\z/) ? key.to_s : toml_string(key.to_s)
    end

    #: (untyped) -> String
    def toml_value(value)
      case value
      when Array then "[#{value.map { |v| toml_value(v) }.join(", ")}]"
      when Numeric then value.to_s
      when true, false then value.to_s
      when nil then "\"\""
      else toml_string(value.to_s)
      end
    end

    #: (String) -> String
    def toml_string(str)
      escaped = str.gsub("\\", "\\\\").gsub("\"", "\\\"")
      "\"#{escaped}\""
    end
  end
end
