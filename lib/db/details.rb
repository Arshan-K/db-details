# frozen_string_literal: true
# Main namespace for db-details gem
require_relative "details/version"
require_relative "details/runner"

module Db
  module Details
    class Error < StandardError; end

    # Your code goes here...
    def self.report
      Runner.new.call
    end
  end
end
