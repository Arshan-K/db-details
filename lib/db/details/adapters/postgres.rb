# frozen_string_literal: true

module Db
  module Details
    module Adapters
      # PostgreSQL adapter for fetching database size details
      class Postgres
        def initialize(connection)
          @connection = connection
        end

        def report
          db_name = current_database

          {
            database: db_name,
            total_size: database_size(db_name),
            tables: table_sizes
          }
        end

        private

        def current_database
          @connection.execute("SELECT current_database()").first["current_database"]
        end

        def database_size(db_name)
          result = @connection.execute(<<~SQL)
            SELECT pg_size_pretty(pg_database_size('#{db_name}'))
          SQL

          result.first["pg_size_pretty"]
        end

        def table_sizes
          result = @connection.execute(<<~SQL)
            SELECT
              relname AS table,
              pg_size_pretty(pg_total_relation_size(relid)) AS size
            FROM pg_catalog.pg_statio_user_tables
            ORDER BY pg_total_relation_size(relid) DESC
          SQL

          result.map do |row|
            { table: row["table"], size: row["size"] }
          end
        rescue StandardError
          raise "Insufficient permissions to read table sizes"
        end
      end
    end
  end
end
