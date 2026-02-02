# frozen_string_literal: true

require "active_record"
require "db/details/adapters/mysql"
require "db/details/adapters/postgres"

module Db
  module Details
    # Orchestrates execution of db-details report
    class Runner
      def call
        connection = ActiveRecord::Base.connection
        adapter = connection.adapter_name.downcase

        case adapter
        when /mysql/
          Adapters::Mysql.new(connection).report
        when /postgres/
          Adapters::Postgres.new(connection).report
        else
          raise "Unsupported database adapter: #{connection.adapter_name}"
        end
      rescue ActiveRecord::ConnectionNotEstablished
        raise "Database connection not established"
      end
    end
  end
end
