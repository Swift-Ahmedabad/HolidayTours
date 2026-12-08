DB=holiday-tours.sqlite

# Tables: your three models plus Fluent's migration bookkeeping.
sqlite3 $DB ".tables"
# _fluent_migrations  countries  holiday_destinations  tours

# The schema Fluent generated from your migrations.
sqlite3 $DB ".schema countries"
# CREATE TABLE "countries" ("id" UUID PRIMARY KEY, "name" TEXT NOT NULL,
#   "iso_code" TEXT NOT NULL, CONSTRAINT "uq:countries.iso_code" UNIQUE ("iso_code"));

# Which migrations ran, and in which batch?
sqlite3 -header -column $DB "SELECT name, batch FROM _fluent_migrations;"

# Plain reads.
sqlite3 $DB "SELECT name, iso_code FROM countries;"
# France|FR
# Japan|JP
# Kenya|KE

# Join the three tables: every tour with its destination and country.
sqlite3 -header -column $DB "
SELECT c.name AS country, d.name AS destination, t.name AS tour, t.price_cents
FROM tours t
JOIN holiday_destinations d ON d.id = t.destination_id
JOIN countries c ON c.id = d.country_id
ORDER BY c.name, t.price_cents DESC;"

# Aggregate: tours per destination (LEFT JOIN keeps destinations with none).
sqlite3 -header -column $DB "
SELECT d.name, COUNT(t.id) AS tours
FROM holiday_destinations d
LEFT JOIN tours t ON t.destination_id = d.id
GROUP BY d.id
ORDER BY tours DESC;"

# How does SQLite execute a lookup? (UUIDs are stored as lowercase TEXT.)
sqlite3 $DB "EXPLAIN QUERY PLAN
SELECT * FROM tours WHERE destination_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';"
# `--SCAN tours

# Add an index on the foreign key and compare the plan.
sqlite3 $DB "CREATE INDEX idx_tours_destination_id ON tours(destination_id);"
sqlite3 $DB "EXPLAIN QUERY PLAN
SELECT * FROM tours WHERE destination_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';"
# `--SEARCH tours USING INDEX idx_tours_destination_id (destination_id=?)
