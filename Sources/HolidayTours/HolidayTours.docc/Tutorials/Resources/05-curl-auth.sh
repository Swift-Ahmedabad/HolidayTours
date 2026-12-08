API=http://127.0.0.1:8080
FR=11111111-1111-1111-1111-111111111111
PARIS=AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA

# 1. Public reads still work without a token -> 200 OK
curl -i $API/countries

# 2. Tours read without a token -> 401 Unauthorized
curl -i $API/countries/$FR/destinations/$PARIS/tours

# 3. Wrong token -> 401 Unauthorized
curl -i -H "Authorization: Bearer wrong-token" \
  $API/countries/$FR/destinations/$PARIS/tours

# 4. Valid token -> 200 OK   (API_TOKEN env var, default "secret")
curl -i -H "Authorization: Bearer secret" \
  $API/countries/$FR/destinations/$PARIS/tours

# 5. Protected POST without a token -> 401 Unauthorized
curl -i -X POST $API/countries \
  -H "Content-Type: application/json" \
  -d '{"name":"Spain","isoCode":"ES"}'

# 6. Protected POST with valid token -> 201 Created
curl -i -X POST $API/countries \
  -H "Authorization: Bearer secret" -H "Content-Type: application/json" \
  -d '{"name":"Spain","isoCode":"ES"}'
