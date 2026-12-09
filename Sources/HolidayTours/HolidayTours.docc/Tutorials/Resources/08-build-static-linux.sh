# Cross-compile for x86_64 Linux (most cloud VMs), stripping debug symbols (-Xlinker -s)
swift build -c release \
  --swift-sdk x86_64-swift-linux-musl \
  -Xlinker -s

# Or cross-compile for 64-bit ARM Linux (e.g. AWS Graviton / Ampere / Raspberry Pi):
# swift build -c release \
#   --swift-sdk aarch64-swift-linux-musl \
#   -Xlinker -s

# Locate and verify the statically linked ELF executable
BIN_PATH="$(swift build -c release --swift-sdk x86_64-swift-linux-musl --show-bin-path)"
file "$BIN_PATH/HolidayTours"
# HolidayTours: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), statically linked, stripped
