# frozen_string_literal: true

module ProjectKit
  # Resolves manifest patcher references (e.g. "ruby/gemspec") to Ruby classes
  # and runs each in declaration order.
  #
  #   ruby/gemspec               -> ProjectKit::Patchers::Ruby::Gemspec
  #   github_actions/non_blocking_lint -> ProjectKit::Patchers::GithubActions::NonBlockingLint
  class PatchPipeline
    attr_reader :context #: Context
    attr_reader :logger #: untyped

    #: (context: Context, ?logger: untyped) -> void
    def initialize(context:, logger: $stdout)
      @context = context
      @logger = logger
    end

    #: () -> self
    def call
      context.manifest.patchers.each do |reference|
        klass = resolve(reference)
        klass.new(context: context, logger: logger).call
      end
      self
    end

    # Resolve a symbolic patcher reference like `ruby/gemspec` to its class.
    #
    # @param reference [String]
    # @return [Class]
    #: (String) -> Class
    def resolve(reference)
      require_path = "project_kit/patchers/#{reference}"
      const_name = reference.split("/").map { |part| classify(part) }.join("::")

      begin
        require require_path
      rescue LoadError => e
        raise PatcherError, "could not load patcher #{reference.inspect}: #{e.message}"
      end

      Object.const_get("ProjectKit::Patchers::#{const_name}")
    rescue NameError => e
      raise PatcherError, "could not resolve patcher class for #{reference.inspect}: #{e.message}"
    end

    private

    #: (String) -> String
    def classify(part)
      part.split(/[-_]/).map(&:capitalize).join
    end
  end
end
