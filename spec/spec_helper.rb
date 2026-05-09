# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require "pathname"

require "project_kit"

RSpec.configure do |config|
  config.example_status_persistence_file_path = ".rspec_status"
  config.disable_monkey_patching!
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
  config.order = :random
  Kernel.srand config.seed
end

module SpecHelpers
  def with_tmpdir
    Dir.mktmpdir("project-kit-spec") do |dir|
      yield Pathname.new(dir)
    end
  end
end

RSpec.configure do |config|
  config.include SpecHelpers
end
