# 1) Install Swiftly (if needed) and switch to an open-source Swift 6.4 toolchain
#    (Static Linux cross-compilation on macOS requires a swift.org toolchain, not Xcode's.)
swiftly install 6.4.3
swiftly use 6.4.3
swift --version

# 2) Install the matching Static Linux SDK artifact bundle
swift sdk install \
  https://download.swift.org/swift-6.4.3-release/static-sdk/swift-6.4.3-RELEASE/swift-6.4.3-RELEASE_static-linux-0.1.0.artifactbundle.tar.gz \
  --checksum 529e6982974de78793c8348c1459105a772f54b464a51edf074e5b9c4bfe7c73

# 3) Confirm the musl SDK targets are available
swift sdk list
# x86_64-swift-linux-musl
# aarch64-swift-linux-musl
