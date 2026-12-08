swift --version

# Expected output (macOS; version numbers vary — you need Swift 6.4 or newer):
# Apple Swift version 6.4.x (swift-6.4.x-RELEASE)
# Target: arm64-apple-macosx27.0.0
#
# On Linux, the second line looks like:
# Target: x86_64-unknown-linux-gnu
#
# (A Swift 6.4 toolchain reports `Apple Swift version 6.4...`; `swift-tools-version:6.4` in Package.swift then builds in Swift 6 language mode.)
