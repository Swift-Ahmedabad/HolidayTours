import Vapor

// 1. Declare rules on the payload itself.
struct CreateTourRequest: Content, Validatable {
    let name: String
    let details: String
    let durationDays: Int
    let priceCents: Int

    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty)
        validations.add("durationDays", as: Int.self, is: .range(1...))
        validations.add("priceCents", as: Int.self, is: .range(1...))
    }
}

// 2. Validate before you touch the database.
try CreateTourRequest.validate(content: req)

// 3. Define domain errors that Vapor renders as JSON.
struct DestinationNotFound: AbortError {
    let id: UUID?
    var status: HTTPResponseStatus { .notFound }
    var reason: String { "No holiday destination with ID \(id?.uuidString ?? "unknown")." }
}
throw DestinationNotFound(id: destinationID)

// 4. Shape the error body yourself with a custom ErrorMiddleware.
app.middleware.use(ErrorMiddleware { req, error in
    let status = (error as? AbortError)?.status ?? .internalServerError
    let reason = (error as? AbortError)?.reason ?? "Something went wrong."
    return Response(
        status: status,
        headers: ["Content-Type": "application/json"],
        body: .init(string: #"{"error":"\#(reason)"}"#)
    )
})
