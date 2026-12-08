# Start the server
swift run HolidayTours serve --hostname 127.0.0.1 --port 8080

# Open in a browser or inspect HTML with curl:
# 1) Countries home page
curl -i http://127.0.0.1:8080/

# 2) Destinations in France (seeded UUID)
curl -i http://127.0.0.1:8080/web/countries/11111111-1111-1111-1111-111111111111

# 3) Tours in Paris (seeded UUID)
curl -i http://127.0.0.1:8080/web/destinations/aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa
