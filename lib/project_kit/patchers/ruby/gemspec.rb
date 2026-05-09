# frozen_string_literal: true

require "project_kit/patchers"

module ProjectKit
  module Patchers
    module Ruby
      # Normalizes the output of `bundle gem` so it composes cleanly with the
      # shared baseline. Specifically:
      #   - removes the LICENSE.txt duplicate when our shared LICENSE is present
      #   - removes bundle gem's auto-generated CI workflow when our
      #     github-actions overlay supplied one
      class Gemspec < Base
        BUNDLE_GEM_CI = ".github/workflows/main.yml"
        OUR_CI = ".github/workflows/ci.yml"

        def call
          remove_duplicate_license
          remove_duplicate_workflow
        end

        private

        def remove_duplicate_license
          return unless exists?("LICENSE") && exists?("LICENSE.txt")

          File.delete(path("LICENSE.txt"))
          log "removed duplicate LICENSE.txt"
        end

        def remove_duplicate_workflow
          return unless exists?(OUR_CI) && exists?(BUNDLE_GEM_CI)

          File.delete(path(BUNDLE_GEM_CI))
          log "removed duplicate #{BUNDLE_GEM_CI}"
        end
      end
    end
  end
end
