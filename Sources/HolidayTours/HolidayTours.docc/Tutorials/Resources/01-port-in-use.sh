# If the server crashes on startup with:
#   bind(descriptor:ptr:bytes:): Address already in use (errno: 48)

# 1. Find the process holding port 8080.
lsof -i :8080

# 2. Stop it: press Ctrl+C in that terminal, or kill the PID from the list.
kill -9 <PID>

# One-liner that does both (add sudo if the process belongs to another user):
kill -9 $(lsof -ti :8080)

# 3. Start the server again, or pick another port.
swift run HolidayTours serve
swift run HolidayTours serve --port 8081
