# frozen_string_literal: true

require "project_kit/patchers"

module ProjectKit
  module Patchers
    module Ruby
      # When the coverage capability is enabled, prepends a SimpleCov require
      # to spec/spec_helper.rb so coverage runs without manual wiring.
      class SpecHelper < Base
        SPEC_HELPER = "spec/spec_helper.rb"
        COVERAGE_BLOCK = <<~RUBY
          require "simplecov"
          SimpleCov.start
        RUBY

        def call
          return unless context.capability?("coverage")
          return unless exists?(SPEC_HELPER)

          edit(SPEC_HELPER) do |content|
            next content if content.include?("SimpleCov.start")

            "#{COVERAGE_BLOCK}\n#{content}"
          end
        end
      end
    end
  end
end
