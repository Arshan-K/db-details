# frozen_string_literal: true

require_relative "details/version"
require_relative "details/runner"

module Db
  # Main namespace for db-details gem
  module Details
    class Error < StandardError; end

    # Your code goes here...
    def self.report
      Runner.new.call
    end
  end
end
