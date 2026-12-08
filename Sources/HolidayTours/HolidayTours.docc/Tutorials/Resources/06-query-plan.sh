# Compare the query plan before and after the index migration.
sqlite3 holiday-tours.sqlite \
  "EXPLAIN QUERY PLAN SELECT * FROM tours WHERE destination_id = '00000000-0000-0000-0000-000000000000';"

# Without an index:  SCAN tours
# With the index:    SEARCH tours USING INDEX idx_tours_destination_id (destination_id=?)

# Other handy inspection commands:
sqlite3 holiday-tours.sqlite ".schema tours"
sqlite3 holiday-tours.sqlite "PRAGMA foreign_keys;"
