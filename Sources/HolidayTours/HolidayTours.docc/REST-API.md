# REST API

Every endpoint exposed by the HolidayTours server, with auth requirements, status codes, and example requests.

## Overview

The server listens on `http://127.0.0.1:8080` by default and speaks JSON. Resource ids are UUIDs assigned by the server when a resource is created; clients never send them in create bodies. UUIDs are case-insensitive in URLs.

## Authentication

Tours reads and every `POST` route require a bearer token:

```
Authorization: Bearer <API_TOKEN>
```

`API_TOKEN` defaults to `secret`. A missing or wrong token returns `401 Unauthorized`.

## Endpoints

### Health

- `GET /hello` → `200 OK`, `text/plain` `Hello, world!`

### Countries

- `GET /countries` → `200 OK`, `[Country]`
- `GET /countries/:countryID` → `200 OK`, `Country`, or `404 Not Found`
- `POST /countries` → `201 Created`, `Country` *(auth)*

### Holiday destinations

- `GET /countries/:countryID/destinations` → `200 OK`, `[HolidayDestination]`, or `404 Not Found`
- `GET /countries/:countryID/destinations/:destinationID` → `200 OK`, `HolidayDestination`, or `404 Not Found`
- `POST /countries/:countryID/destinations` → `201 Created`, `HolidayDestination` *(auth)*

### Tours

- `GET /countries/:countryID/destinations/:destinationID/tours` → `200 OK`, `[Tour]` *(auth)*
- `GET /destinations/:destinationID/tours` → `200 OK`, `[Tour]` *(auth)*
- `POST /countries/:countryID/destinations/:destinationID/tours` → `201 Created`, `Tour` *(auth)*
- `POST /destinations/:destinationID/tours` → `201 Created`, `Tour` *(auth)*

## Request bodies

`POST` bodies are JSON DTOs. Ids and parent foreign keys are not accepted in the body: the server assigns the id, and the parent comes from the URL path.

```json
{ "name": "Spain", "isoCode": "ES" }
{ "name": "Barcelona", "summary": "Gaudí, beaches, and tapas." }
{ "name": "Gaudí Walk", "details": "Sagrada Família and Park Güell.", "durationDays": 1, "priceCents": 8900 }
```

## Examples

```bash
# List countries
curl http://127.0.0.1:8080/countries

# Create a country (the server assigns the id)
curl -i -X POST http://127.0.0.1:8080/countries \
  -H "Authorization: Bearer secret" -H "Content-Type: application/json" \
  -d '{"name":"Spain","isoCode":"ES"}'
# HTTP/1.1 201 Created
# {"isoCode":"ES","name":"Spain","id":"5FA1E86C-38D2-4771-AFB2-D4A15D393EF7"}
```

## Responses and errors

Successful responses return the model as JSON. A `@Parent` property encodes as an object holding the foreign key, e.g. `"country": { "id": "..." }`. Errors use Vapor's standard shape:

```json
{ "error": true, "reason": "No country with that ID." }
```

Common status codes: `200 OK`, `201 Created`, `400 Bad Request` (bad JSON or missing fields), `401 Unauthorized` (missing/invalid bearer token), `404 Not Found` (unknown id), `500 Internal Server Error`.
