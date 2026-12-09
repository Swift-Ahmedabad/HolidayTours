# 1) Public JSON endpoint
curl -i http://127.0.0.1:8080/countries

# 2) Server-rendered Leaf HTML page
curl -i http://127.0.0.1:8080/

# 3) Protected write endpoint (uses default `secret` API_TOKEN, writes to /data/holiday-tours.sqlite)
curl -i -X POST http://127.0.0.1:8080/countries \
  -H "Authorization: Bearer secret" \
  -H "Content-Type: application/json" \
  -d '{"name":"Spain","isoCode":"ES"}'

# 4) Restart the container and confirm the new country persisted in the volume
docker compose restart app
curl http://127.0.0.1:8080/countries

# 5) Stop the container (keeps the `holiday-tours-data` volume intact)
docker compose down
