# Compile the models.
swift build

# If you see Sendable/conformance errors, check that each model file ends with:
# extension Country: @unchecked Sendable {}
