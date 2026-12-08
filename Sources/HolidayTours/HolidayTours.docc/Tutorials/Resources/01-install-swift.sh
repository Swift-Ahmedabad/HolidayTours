# ─── macOS: Swiftly (Swift.org toolchain installer) ─────────────────────────
# https://www.swift.org/install/macos/  (Bash shown; Fish variant on the page)

curl -O https://download.swift.org/swiftly/darwin/swiftly.pkg && \
installer -pkg swiftly.pkg -target CurrentUserHomeDirectory && \
~/.swiftly/bin/swiftly init --quiet-shell-followup && \
. "${SWIFTLY_HOME_DIR:-$HOME/.swiftly}/env.sh" && \
hash -r

# Install Swift 6.4 and make it active (`--use` activates it):
swiftly install 6.4.3 --use        # or `swiftly install 6.4 --use` / `swiftly install latest --use`

# ─── Alternatives ───────────────────────────────────────────────────────────
# • macOS Xcode 27+ (App Store): https://developer.apple.com/xcode/
# • macOS standalone package installer (.pkg):
#     https://download.swift.org/swift-6.4.3-release/xcode/swift-6.4.3-RELEASE/swift-6.4.3-RELEASE-osx.pkg
#   then choose it in Xcode → Settings → Components → Toolchains.
# • Linux: https://www.swift.org/install/linux/   (download + `tar`, source `env.sh`, `hash -r`)

# ─── Selecting a toolchain with Swiftly later ───────────────────────────────
# swiftly list                 # installed toolchains
# swiftly use 6.4.3            # activate
