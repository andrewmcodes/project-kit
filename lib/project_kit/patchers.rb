# frozen_string_literal: true

module ProjectKit
  # Namespace for built-in patchers. Patchers normalize the output of upstream
  # generators (or template overlays) — anything that needs imperative logic
  # belongs here, not in a manifest.
  module Patchers
    # Base class for patchers. Subclasses override `#call`.
    #
    # Helpers:
    #   path("lib/foo.rb") -> absolute path under context.destination
    #   read(rel)          -> file contents
    #   write(rel, str)    -> overwrite file
    #   edit(rel) { |str| str.sub(...) } -> read, transform, write
    #   exists?(rel)       -> true if the file is present
    class Base
      attr_reader :context #: Context
      attr_reader :logger #: untyped

      #: (context: Context, ?logger: untyped) -> void
      def initialize(context:, logger: $stdout)
        @context = context
        @logger = logger
      end

      #: () -> void
      def call
        raise NotImplementedError, "#{self.class} must implement #call"
      end

      protected

      #: () -> String
      def name = context.name

      #: (String) -> String
      def path(rel)
        File.join(context.destination, rel)
      end

      #: (String) -> bool
      def exists?(rel)
        File.exist?(path(rel))
      end

      #: (String) -> String
      def read(rel)
        File.read(path(rel))
      end

      #: (String, String) -> void
      def write(rel, content)
        FileUtils.mkdir_p(File.dirname(path(rel)))
        File.write(path(rel), content)
      end

      #: (String) { (String) -> String? } -> void
      def edit(rel)
        return unless exists?(rel)

        original = read(rel)
        updated = yield original
        write(rel, updated) if updated && updated != original
      end

      #: (String) -> void
      def log(msg)
        return unless logger.respond_to?(:puts)
        logger.puts(msg)
      end
    end
  end
end
