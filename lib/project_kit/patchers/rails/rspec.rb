# frozen_string_literal: true

require "project_kit/patchers"

module ProjectKit
  module Patchers
    module Rails
      # Switches a Rails application from Minitest to RSpec by adding the
      # rspec-rails gem to the development/test group. The user runs
      # `bundle install && bin/rails generate rspec:install` to finish setup.
      #
      # Idempotent: skips if rspec-rails is already in the Gemfile.
      class Rspec < Base
        GEMFILE = "Gemfile"
        SNIPPET = <<~RUBY.strip
          group :development, :test do
            gem "rspec-rails", "~> 7.0"
          end
        RUBY

        def call
          return unless exists?(GEMFILE)

          edit(GEMFILE) do |content|
            next content if content.include?("rspec-rails")

            content.rstrip + "\n\n#{SNIPPET}\n"
          end
        end
      end
    end
  end
end
