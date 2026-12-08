# Build an optimized binary.
swift build -c release

# Apply migrations once during deploy (instead of autoMigrate on every boot).
swift run HolidayTours migrate

# Start the server; config comes from the environment.
DATABASE_PATH=/var/data/holiday-tours.sqlite \
API_TOKEN=$API_TOKEN \
LOG_LEVEL=info \
./.build/release/HolidayTours serve --hostname 0.0.0.0 --port 8080

# Or in a container:
docker build -t holiday-tours .
docker run -p 8080:8080 -e API_TOKEN=secret -v "$PWD/data:/data" holiday-tours
