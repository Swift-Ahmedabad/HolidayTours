API=http://127.0.0.1:8080
JSON="Content-Type: application/json"
# Optional here; Chapter 5 requires Authorization: Bearer secret on these POST routes.
TOKEN="Authorization: Bearer secret"

# Create a country. The id is assigned by the server and returned in the 201 body.
curl -i -X POST $API/countries \
  -H "$TOKEN" -H "$JSON" \
  -d '{"name":"Spain","isoCode":"ES"}'
# HTTP/1.1 201 Created
# {"isoCode":"ES","name":"Spain","id":"5FA1E86C-38D2-4771-AFB2-D4A15D393EF7"}

# Create a holiday destination inside a country (use a real country id from GET /countries).
curl -i -X POST $API/countries/11111111-1111-1111-1111-111111111111/destinations \
  -H "$TOKEN" -H "$JSON" \
  -d '{"name":"Barcelona","summary":"Gaudí, beaches, and tapas."}'

# Create a tour at a destination (use a real destination id).
curl -i -X POST $API/destinations/aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa/tours \
  -H "$TOKEN" -H "$JSON" \
  -d '{"name":"Gaudí Walk","details":"Sagrada Família and Park Güell.","durationDays":1,"priceCents":8900}'

# Validation: a body without "name" -> 400 Bad Request
curl -i -X POST $API/countries \
  -H "$TOKEN" -H "$JSON" \
  -d '{"isoCode":"ES"}'

# Unknown parent id -> 404 Not Found
curl -i -X POST $API/countries/00000000-0000-0000-0000-000000000000/destinations \
  -H "$TOKEN" -H "$JSON" \
  -d '{"name":"Nowhere","summary":"..."}'
