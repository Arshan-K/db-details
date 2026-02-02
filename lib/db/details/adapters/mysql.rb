# frozen_string_literal: true

module Db
  module Details
    module Adapters
      # MySQL adapter for fetching database size details
      class Mysql
        def initialize(connection)
          @connection = connection
        end

        def report
          db = current_database

          {
            database: db,
            total_size_mb: database_size(db),
            tables: table_sizes(db)
          }
        end

        private

        def current_database
          @connection.execute("SELECT DATABASE()").first[0]
        end

        def database_size(db)
          @connection.execute(<<~SQL).first[0]
            SELECT ROUND(SUM(data_length + index_length)/1024/1024, 2)
            FROM information_schema.tables
            WHERE table_schema='#{db}'
          SQL
        end

        def table_sizes(db)
          result = @connection.execute(<<~SQL)
            SELECT table_name,
                  ROUND((data_length + index_length)/1024/1024, 2)
            FROM information_schema.tables
            WHERE table_schema='#{db}'
            ORDER BY 2 DESC
          SQL

          result.map do |row|
            {
              table: row[0],
              size_mb: row[1]
            }
          end
        end
      end
    end
  end
end
