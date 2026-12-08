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
#   scripts/preview-docs.sh [--port N | -p N | N]     # default port 8081
#   scripts/preview-docs.sh --help
#
# Environment:
#   DOCS_PORT   port for the preview server (overridden by --port)      [default 8081]
#   PORT        alias for DOCS_PORT                                     [default 8081]
#   DOCC_EXEC   path to a `docc` executable. If unset, prefers Xcode's arm64
#               docc on macOS, else `docc` on PATH. (Some toolchains ship an
#               x86_64 `docc`, which fails on arm64 Macs with "Bad CPU type".)
#   DOC_TARGET  documentation target name                              [default HolidayTours]
#   SERVER      static server command                                  [default: python3 -m http.server]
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
DOC_TARGET="${DOC_TARGET:-HolidayTours}"
XCODE_DOCC="/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/docc"

usage() {
    sed -n '2,23p' "${BASH_SOURCE[0]}"
}

# ---------------------------------------------------------------------------
# Parse args: -p/--port N, --port=N, or a bare numeric port. -h/--help.
# ---------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--port)
            [[ $# -ge 2 ]] || { echo "error: $1 requires a value" >&2; exit 2; }
            PORT="$2"; shift 2 ;;
        --port=*)
            PORT="${1#*=}"; shift ;;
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

ARCHIVE="$REPO_ROOT/.build/plugins/Swift-DocC/outputs/${DOC_TARGET}.doccarchive"

echo "▶ Building DocC target '${DOC_TARGET}' -> ${ARCHIVE#"$REPO_ROOT"/}"
env DOCC_EXEC="$DOCC_EXEC" \
    swift package generate-documentation --target "$DOC_TARGET"

if [[ ! -d "$ARCHIVE" ]]; then
    echo "error: expected documentation archive not found at $ARCHIVE" >&2
    exit 1
fi

URL="http://localhost:${PORT}"
echo
echo "▶ Serving $(echo "$DOC_TARGET" | tr 'A-Z' 'a-z') docs at ${URL}"
echo "▶ Page:   ${URL}/documentation/$(echo "$DOC_TARGET" | tr 'A-Z' 'a-z')"
echo "▶ Stop with Ctrl-C"

# Serve the generated .doccarchive. Prefer python3; fall back to `docc` render output via any SERVER.
if [[ -n "${SERVER:-}" ]]; then
    # shellcheck disable=SC2086
    exec $SERVER "$PORT" "$ARCHIVE"
elif command -v python3 >/dev/null 2>&1; then
    exec python3 -m http.server "$PORT" --directory "$ARCHIVE"
elif command -v python >/dev/null 2>&1; then
    exec python -m http.server "$PORT" --directory "$ARCHIVE"
else
    echo "error: no static server found (install python3, or set SERVER)" >&2
    exit 1
fi
