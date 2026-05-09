# frozen_string_literal: true

require "erb"

module ProjectKit
  # Renders ERB templates against a Context.
  #
  # The template scope exposes a small, intentional API: `name`, `variables`,
  # `capabilities`, `manifest`, and `cap?(:cli)`. Templates should not reach
  # for arbitrary state — anything they need should be a manifest variable.
  class Renderer
    attr_reader :context #: Context

    #: (Context) -> void
    def initialize(context)
      @context = context
    end

    # Render an ERB template against the current context.
    #
    # @param content [String] template source
    # @param filename [String, nil] optional filename used for ERB error reports
    # @return [String]
    #: (String, ?filename: String?) -> String
    def render(content, filename: nil)
      scope = TemplateScope.new(context)
      erb = ERB.new(content, trim_mode: "-")
      erb.filename = filename if filename
      erb.result(scope.__binding__)
    end

    # Substitute `__var__` placeholders in a path with values from the
    # current context's variables.
    #
    # @param path [String]
    # @return [String]
    #: (String) -> String
    def interpolate_path(path)
      path.gsub(/__([a-zA-Z_][a-zA-Z0-9_]*?)__/) do
        key = Regexp.last_match(1)
        context.variables.fetch(key) do
          raise Error, "Unknown filename variable: __#{key}__"
        end
      end
    end

    # Object exposed as the binding scope for ERB templates.
    class TemplateScope
      #: (Context) -> void
      def initialize(context)
        @context = context
      end

      #: () -> String
      def name = @context.name

      #: () -> Hash[String, untyped]
      def variables = @context.variables

      #: () -> Array[String]
      def capabilities = @context.capabilities

      #: () -> Manifest
      def manifest = @context.manifest

      #: (String | Symbol) -> bool
      def cap?(c) = @context.capability?(c)

      #: (String | Symbol, ?untyped) -> untyped
      def var(key, default = nil) = @context.variables.fetch(key.to_s, default)

      #: () -> Binding
      def __binding__ = binding
    end
  end
end
