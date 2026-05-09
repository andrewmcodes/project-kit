# frozen_string_literal: true

require "fileutils"

module ProjectKit
  module Patchers
    module Sample
      # Test fixture patcher: writes a marker file that includes the project name.
      class Touch < Base
        def call
          write("PATCHER_TOUCHED", "patched #{name}\n")
        end
      end
    end
  end
end
