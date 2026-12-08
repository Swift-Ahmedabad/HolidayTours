# Default: a file named holiday-tours.sqlite in the working directory
swift run HolidayTours serve

# Or choose where the SQLite file lives
DATABASE_PATH=/tmp/holiday-tours.sqlite swift run HolidayTours serve
