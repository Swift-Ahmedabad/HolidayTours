import Vapor

// The API you'll build in this chapter, as route registrations.
// Reads return JSON models; creates decode a JSON DTO and return 201 Created.
let countries = CountriesController()
let destinations = HolidayDestinationsController()
let tours = ToursController()

// MARK: - Countries & Destinations (read routes via RouteCollection; creates on app)

try app.register(collection: countries)
//   GET  /countries
//   GET  /countries/:countryID
app.post("countries", use: countries.create)

try app.register(collection: destinations)
//   GET  /countries/:countryID/destinations
//   GET  /countries/:countryID/destinations/:destinationID
app.post("countries", ":countryID", "destinations", use: destinations.create)

// MARK: - Tours (reads and creates both live inside ToursController.boot)

try app.register(collection: tours)
//   GET  /countries/:countryID/destinations/:destinationID/tours
//   POST /countries/:countryID/destinations/:destinationID/tours
//   GET  /destinations/:destinationID/tours
//   POST /destinations/:destinationID/tours
