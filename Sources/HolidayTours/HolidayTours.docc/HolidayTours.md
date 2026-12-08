# ``HolidayTours``

Build a server-side Swift travel app with Vapor: list and create countries, holiday destinations, and tours backed by SQLite.

## Overview

**HolidayTours** is a small, complete [Vapor](https://vapor.codes) server app used as the reference project for an interactive DocC tutorial. It exposes a read + create JSON API for a simple travel catalog:

```text
Country
  -> HolidayDestination (many per country)
       -> Tour (many per destination)
```

- **Countries** are listed with `GET /countries` and created with `POST /countries`.
- **Holiday destinations** for a country are listed with `GET /countries/:countryID/destinations` and created with `POST /countries/:countryID/destinations`.
- **Tours** for a destination are listed with `GET /countries/:countryID/destinations/:destinationID/tours`
  (or `GET /destinations/:destinationID/tours`) and created with `POST /countries/:countryID/destinations/:destinationID/tours`
  (or `POST /destinations/:destinationID/tours`).

Reads of countries and destinations are public; tour reads and all `POST` create routes require `Authorization: Bearer <API_TOKEN>`. Creation returns `201 Created`.

For browser-based exploration alongside the JSON API, `WebController` also renders HTML pages using **Leaf** (`Resources/Views/*.leaf`) at `/`, `/web/countries/:countryID`, and `/web/destinations/:destinationID`.

Data is persisted in a **SQLite** database using **Fluent** (Vapor's ORM), created and populated by **migrations**. A **seed** migration inserts example data so the API returns results immediately.

Cross-cutting concerns such as request logging and authentication are handled with Vapor **middleware** (interceptors): code that runs before and after your route handlers. The tutorial demonstrates a custom `RequestLoggingMiddleware`, a custom `BearerTokenAuthMiddleware`, and Vapor's built-in `CORSMiddleware`.

> Tip: Start with <doc:table-of-contents> to build the app step by step from an empty SwiftPM package. Ready-to-import request collections for Postman, Insomnia, and VS Code REST Client live in `APIsCollection/`, and you can preview this documentation locally with `scripts/preview-docs.sh`.

## Topics

### Interactive tutorial

- <doc:table-of-contents>

### Reference

- <doc:REST-API>

### Next steps

- <doc:WhatToExploreNext>
