# frozen_string_literal: true

require "project_kit/patchers"

module ProjectKit
  module Patchers
    module GithubActions
      # Marks the lint step in `.github/workflows/ci.yml` as non-blocking by
      # adding `continue-on-error: true`. Useful when teams want lint output
      # surfaced in CI without failing the build on style issues.
      #
      # Looks for a step named "Lint" and inserts the flag immediately after
      # the `name:` line if not already present.
      class NonBlockingLint < Base
        WORKFLOW = ".github/workflows/ci.yml"

        def call
          return unless exists?(WORKFLOW)

          edit(WORKFLOW) do |content|
            next content if content.match?(/name: Lint\n\s+continue-on-error: true/)

            content.sub(/^([ \t]+)- name: Lint\n/) do
              indent = Regexp.last_match(1)
              "#{indent}- name: Lint\n#{indent}  continue-on-error: true\n"
            end
          end
        end
      end
    end
  end
end
