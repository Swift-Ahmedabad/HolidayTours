# Default: info-level logs.
swift run HolidayTours serve

# Debug details, including every SQL statement Fluent sends to SQLite:
LOG_LEVEL=debug swift run HolidayTours serve

# Quieter output for a long-running server:
LOG_LEVEL=warning swift run HolidayTours serve

# Levels, from most to least verbose:
# trace < debug < info < notice < warning < error < critical
