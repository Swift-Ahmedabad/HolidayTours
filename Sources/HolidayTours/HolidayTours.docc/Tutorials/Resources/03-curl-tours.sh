AUTH="Authorization: Bearer secret"   # required once Chapter 5 adds auth; ignored until then

# Tours for a destination (nested form)
curl -H "$AUTH" http://127.0.0.1:8080/countries/11111111-1111-1111-1111-111111111111/destinations/AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA/tours

# Convenience flat form
curl -H "$AUTH" http://127.0.0.1:8080/destinations/AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA/tours

# [{"name":"Paris in a Day","priceCents":12900,"durationDays":1,...}, ...]
