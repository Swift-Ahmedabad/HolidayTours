# https://www.swift.org/install/macos/  → "Build a Command-line Tool"
mkdir HolidayTours
cd HolidayTours
swift package init --type executable --name HolidayTours

# ─── expected output (Swift 6.4) ────────────────────────────────────────────
# Creating executable package: HolidayTours
# Creating Package.swift
# Creating .gitignore
# Creating Sources
# Creating Sources/HolidayTours/HolidayTours.swift
# Creating Tests/
# Creating Tests/HolidayToursTests/
# Creating Tests/HolidayToursTests/HolidayToursTests.swift
#
# resulting layout (plus a generated .build/):
#   Package.swift                                 # // swift-tools-version: 6.4
#   Sources/HolidayTours/HolidayTours.swift       # @main ... print("Hello, world!")
#   Tests/HolidayToursTests/HolidayToursTests.swift
#   .gitignore
