# Apply pending migrations once (common in deployment scripts):
swift run HolidayTours migrate

# Undo the most recent migration batch:
swift run HolidayTours migrate --revert

# In this app configure(_:) already calls autoMigrate(), so these commands are
# no-ops until you remove that call from configure.
