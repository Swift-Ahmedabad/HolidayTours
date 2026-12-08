# HolidayTours

A server-side Swift travel app built with **[Vapor](https://vapor.codes)**, backed by **SQLite** via **Fluent**, with a multi-chapter **DocC tutorial**.

The app exposes a read + create JSON API for a simple travel catalog:

```text
Country
  -> HolidayDestination (many per country)
       -> Tour (many per destination)
```

- `GET /countries`
- `GET /countries/:countryID`
- `GET /countries/:countryID/destinations`
- `GET /countries/:countryID/destinations/:destinationID`
- `GET /countries/:countryID/destinations/:destinationID/tours`  *(requires `Authorization: Bearer $API_TOKEN`)*
- `GET /destinations/:destinationID/tours`  *(requires `Authorization: Bearer $API_TOKEN`)*

**Creation (protected, `Authorization: Bearer $API_TOKEN`, returns `201 Created`):**
- `POST /countries`  — body `{ "name": "...", "isoCode": "XX" }`
- `POST /countries/:countryID/destinations`  — body `{ "name": "...", "summary": "..." }`
- `POST /countries/:countryID/destinations/:destinationID/tours`  — body `{ "name": "...", "details": "...", "durationDays": int, "priceCents": int }`

Identifiers are assigned by the server (SQLite/Fluent) on creation; clients never supply them.
- `POST /destinations/:destinationID/tours`  — flat variant

```bash
curl -X POST http://127.0.0.1:8080/countries \
  -H "Authorization: Bearer secret" -H "Content-Type: application/json" \
  -d '{"name":"Spain","isoCode":"ES"}'
```

Cross-cutting concerns are handled with Vapor **middleware** (interceptors): `RequestLoggingMiddleware`, `BearerTokenAuthMiddleware`, and built-in `CORSMiddleware`.

## Server-rendered HTML (Leaf)

Alongside the JSON API, **Leaf** renders browser-friendly HTML pages from `Resources/Views/`:

- `GET /` — countries overview (`index.leaf`)
- `GET /web/countries/:countryID` — holiday destinations for a country (`destinations.leaf`)
- `GET /web/destinations/:destinationID` — tours at a destination (`tours.leaf`)

## API collection (Postman / REST clients)

Ready-to-import request collections are in [`APIsCollection/`](APIsCollection/):

- **`HolidayTours.postman_collection.json`** — Single-file Postman Collection **v2.1** (11 requests: health, countries, holiday destinations, tours; built-in collection variables `baseUrl=http://127.0.0.1:8080`, `apiToken=secret`, and seeded `countryId`/`destinationId` UUIDs; **Bearer** auth on tour routes; scripts that capture server-assigned ids from create responses). Import directly as a single file into **Bruno** (**Import Collection → Postman Collection**), Postman, Insomnia, Hoppscotch, and other REST clients — no separate environment file required.
- **`HolidayTours.http`** — VS Code REST Client / JetBrains HTTP Client version.

Start the server, then run the collection. `apiToken` must match the server's `API_TOKEN` (default `secret`).

## Requirements

- Swift 6.4 toolchain (`// swift-tools-version:6.4`, Swift 6 language mode).
- macOS 13+ (or Linux).

## Run the server

```bash
swift run HolidayTours serve --hostname 127.0.0.1 --port 8080
```

- SQLite file: `DATABASE_PATH` (default `holiday-tours.sqlite`)
- API token for protected routes: `API_TOKEN` (default `secret`)

Fluent migrations create the schema and seed example data on first launch. Example:

```bash
curl http://127.0.0.1:8080/countries
curl http://127.0.0.1:8080/countries/11111111-1111-1111-1111-111111111111/destinations
curl -H "Authorization: Bearer secret" \
  http://127.0.0.1:8080/destinations/AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA/tours
```

## Run tests

```bash
swift test
```

## Read the tutorial (DocC)

This package ships a documentation catalog at `Sources/HolidayTours/HolidayTours.docc`, including an interactive **tutorial** (`table-of-contents.tutorial` + per-chapter `.tutorial`s).

```bash
swift package generate-documentation --target HolidayTours
# Opens the generated .doccarchive in Xcode / renders to .build/plugins/Swift-DocC/outputs
```

> **Note:** `generate-documentation` uses `docc` from your active toolchain. On an arm64 Mac with a toolchain whose `docc` is x86_64, pass an arm64 `docc`, e.g.:
> ```bash
> DOCC_EXEC=/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/docc \
>   swift package generate-documentation --target HolidayTours
> ```

Preview on a custom port or subpath (to simulate GitHub Pages locally):

```bash
make preview-docs PORT=9000            # or: scripts/preview-docs.sh --port 9000
# then open http://localhost:9000/ (redirects to /documentation/holidaytours/)

scripts/preview-docs.sh --base-path HolidayTours
# then open http://localhost:8081/HolidayTours/
```

The `scripts/preview-docs.sh` script builds the static `.doccarchive` (`swift package generate-documentation --transform-for-static-hosting`, honoring `DOCC_EXEC`), adds a root `index.html` redirect to `documentation/holidaytours/`, and serves it on a **different port** (default **8081**, to avoid clashing with the Vapor app on `8080`) using `python3 -m http.server`. Pass `--build-only` to verify the static output without starting the server. (`swift package preview-documentation` / `docc preview` is available in Swift-DocC but its live server can fail in some toolchains.)

GitHub Pages deployment is configured in [`.github/workflows/deploy-docs.yml`](.github/workflows/deploy-docs.yml): on private repositories the workflow builds and validates the static DocC output only, and once the repository is public (with **Settings → Pages → Build and deployment → Source** set to **GitHub Actions**) pushes to `main` publish to GitHub Pages with the root redirect to `documentation/holidaytours/`.

## Project layout

```
Resources/Views/                # Leaf HTML templates (base, index, destinations, tours)
Sources/HolidayTours/
  App.swift                     # @main entry point
  configure.swift               # Leaf + middleware + SQLite + migrations + routes
  routes.swift                  # route registration (+ WebController & auth group)
  Models/                       # Country, HolidayDestination, Tour
  Controllers/                  # Countries/HolidayDestinations/Tours + WebController
  Middleware/                   # RequestLoggingMiddleware, BearerTokenAuthMiddleware
  Migrations/                   # CreateCountry, CreateHolidayDestination, CreateTour, SeedData
  HolidayTours.docc/            # DocC catalog + interactive tutorial
Tests/HolidayToursTests/        # XCTVapor API + Leaf tests
```
