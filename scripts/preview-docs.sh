#!/usr/bin/env bash
#
# preview-docs.sh — build the HolidayTours DocC catalog and start a local
# web server for the generated `.doccarchive`, on a *different* port.
#
# Builds with `swift package generate-documentation` (DocC `convert`) and
# serves the rendered site. (We don't use `swift package preview-documentation`
# / `docc preview` here because its live preview server can fail in some
# toolchains; a generated `.doccarchive` is a static site you can serve.)
#
# Usage:
#   scripts/preview-docs.sh [--port N | -p N | N] [--base-path PATH] [--build-only]
#   scripts/preview-docs.sh --help
#
# Environment:
#   DOCS_PORT       port for the preview server (overridden by --port)  [default 8081]
#   PORT            alias for DOCS_PORT                                 [default 8081]
#   DOCS_BASE_PATH  optional subpath (e.g. HolidayTours for GitHub Pages)
#   DOCC_EXEC       path to a `docc` executable. If unset, prefers Xcode's arm64
#                   docc on macOS, else `docc` on PATH. (Some toolchains ship an
#                   x86_64 `docc`, which fails on arm64 Macs with "Bad CPU type".)
#   DOC_TARGET      documentation target name                          [default HolidayTours]
#   SERVER          static server command                              [default: python3 -m http.server]
#
# NOTE: the Vapor API server defaults to port 8080; pick a *different* port
# for DocC (e.g. 8081) to avoid a clash. Stop with Ctrl-C.
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Resolve repo root (directory containing Package.swift), regardless of cwd.
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# ---------------------------------------------------------------------------
# Defaults
# ---------------------------------------------------------------------------
PORT="${DOCS_PORT:-${PORT:-8081}}"
BASE_PATH="${DOCS_BASE_PATH:-}"
DOC_TARGET="${DOC_TARGET:-HolidayTours}"
BUILD_ONLY=false
XCODE_DOCC="/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/docc"

usage() {
    sed -n '2,26p' "${BASH_SOURCE[0]}"
}

# ---------------------------------------------------------------------------
# Parse args: -p/--port N, --base-path PATH, --build-only, or bare port. -h/--help.
# ---------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--port)
            [[ $# -ge 2 ]] || { echo "error: $1 requires a value" >&2; exit 2; }
            PORT="$2"; shift 2 ;;
        --port=*)
            PORT="${1#*=}"; shift ;;
        --base-path)
            [[ $# -ge 2 ]] || { echo "error: $1 requires a value" >&2; exit 2; }
            BASE_PATH="$2"; shift 2 ;;
        --base-path=*)
            BASE_PATH="${1#*=}"; shift ;;
        --build-only)
            BUILD_ONLY=true; shift ;;
        -h|--help)
            usage; exit 0 ;;
        *)
            if [[ "$1" =~ ^[0-9]+$ ]]; then
                PORT="$1"; shift
            else
                echo "error: unknown argument '$1'" >&2; usage; exit 2
            fi ;;
    esac
done

BASE_PATH="${BASE_PATH#/}"
BASE_PATH="${BASE_PATH%/}"

# Validate numeric port.
if ! [[ "$PORT" =~ ^[0-9]+$ ]]; then
    echo "error: port must be a number, got '$PORT'" >&2; exit 2
fi

# ---------------------------------------------------------------------------
# Resolve a working `docc` executable.
# ---------------------------------------------------------------------------
if [[ -z "${DOCC_EXEC:-}" ]]; then
    if [[ -x "$XCODE_DOCC" ]]; then
        DOCC_EXEC="$XCODE_DOCC"
    else
        DOCC_EXEC="$(command -v docc || true)"
    fi
fi

if [[ -z "${DOCC_EXEC:-}" || ! -x "$DOCC_EXEC" ]]; then
    echo "error: no usable 'docc' executable found. Set DOCC_EXEC=/path/to/docc" >&2
    exit 1
fi

cd "$REPO_ROOT"

TARGET_LOWER="$(echo "$DOC_TARGET" | tr 'A-Z' 'a-z')"
ARCHIVE="$REPO_ROOT/.build/plugins/Swift-DocC/outputs/${DOC_TARGET}.doccarchive"
SERVE_ROOT="$ARCHIVE"

DOC_ARGS=(
    generate-documentation
    --target "$DOC_TARGET"
    --transform-for-static-hosting
)

if [[ -n "$BASE_PATH" ]]; then
    PREVIEW_ROOT="$REPO_ROOT/.build/docc-preview"
    SITE_DIR="$PREVIEW_ROOT/$BASE_PATH"
    rm -rf "$PREVIEW_ROOT"
    mkdir -p "$SITE_DIR"
    DOC_ARGS=(
        --allow-writing-to-directory "$SITE_DIR"
        "${DOC_ARGS[@]}"
        --hosting-base-path "$BASE_PATH"
        --output-path "$SITE_DIR"
    )
    ARCHIVE="$SITE_DIR"
    SERVE_ROOT="$PREVIEW_ROOT"
fi

echo "▶ Building DocC target '${DOC_TARGET}' -> ${ARCHIVE#"$REPO_ROOT"/}"
env DOCC_EXEC="$DOCC_EXEC" swift package "${DOC_ARGS[@]}"

if [[ ! -d "$ARCHIVE" ]]; then
    echo "error: expected documentation archive not found at $ARCHIVE" >&2
    exit 1
fi

# Redirect `/` (or `/<base-path>/`) to the module landing page so opening the base URL works directly.
cat <<EOF > "$ARCHIVE/index.html"
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>${DOC_TARGET} Documentation</title>
  <meta http-equiv="refresh" content="0; url=documentation/${TARGET_LOWER}/">
  <script>
    window.location.replace("documentation/${TARGET_LOWER}/" + window.location.search + window.location.hash);
  </script>
</head>
<body>
  <p>Redirecting to <a href="documentation/${TARGET_LOWER}/">${DOC_TARGET} documentation</a>…</p>
</body>
</html>
EOF

if [[ "$BUILD_ONLY" == true ]]; then
    echo "▶ Built static DocC site at ${ARCHIVE#"$REPO_ROOT"/}"
    exit 0
fi

if [[ -n "$BASE_PATH" ]]; then
    URL="http://localhost:${PORT}/${BASE_PATH}/"
    TARGET_URL="http://localhost:${PORT}/${BASE_PATH}/documentation/${TARGET_LOWER}/"
else
    URL="http://localhost:${PORT}/"
    TARGET_URL="http://localhost:${PORT}/documentation/${TARGET_LOWER}/"
fi

echo
echo "▶ Serving ${TARGET_LOWER} docs at ${URL} (redirects to ${TARGET_URL})"
echo "▶ Stop with Ctrl-C"

# Serve the generated static site. Prefer python3; fall back to any SERVER.
if [[ -n "${SERVER:-}" ]]; then
    # shellcheck disable=SC2086
    exec $SERVER "$PORT" "$SERVE_ROOT"
elif command -v python3 >/dev/null 2>&1; then
    exec python3 -m http.server "$PORT" --directory "$SERVE_ROOT"
elif command -v python >/dev/null 2>&1; then
    exec python -m http.server "$PORT" --directory "$SERVE_ROOT"
else
    echo "error: no static server found (install python3, or set SERVER)" >&2
    exit 1
fi
