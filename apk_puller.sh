#!/usr/bin/env bash
# Pull all APK splits for a given Android app by package name or fuzzy search.
set -euo pipefail

usage() {
  echo "Usage: $0 <search-term-or-package> [optional-output-dir]" >&2
  echo ""
  echo "Options:"
  echo "  -h, --h, --help    Show this help message and exit" >&2
  echo ""
  echo "Examples:"
  echo "  $0 chrome               # fuzzy search among third‑party apps" >&2
  echo "  $0 com.android.chrome   # exact package" >&2
  echo "  $0 chrome ./apks        # save into ./apks directory" >&2
}

# If any argument is a help flag, show usage and exit 0
for arg in "$@"; do
  case "$arg" in
    -h|--h|--help)
      usage
      exit 0
      ;;
  esac
done

# --- Args ---
if [[ ${1-} == "" ]]; then
  usage
  exit 1
fi
QUERY="$1"
OUTDIR="${2-}"   # optional

# Ensure adb is available and a device is connected
if ! command -v adb >/dev/null 2>&1; then
  echo "Error: adb not found in PATH" >&2
  exit 1
fi

if ! adb get-state 1>/dev/null 2>&1; then
  echo "Error: no device/emulator detected by adb" >&2
  exit 1
fi

# --- Resolve package name ---
PKG=""
if [[ "$QUERY" == *.* && "$QUERY" != *" "* ]]; then
  # Looks like a full package name
  PKG="$QUERY"
else
  # Fuzzy search third‑party packages first
  PKG=$(adb shell pm list packages -3 | tr -d '\r' | sed 's/^package://g' | grep -i "$QUERY" | head -n1 || true)
  if [[ -z "$PKG" ]]; then
    # Fallback: search all packages
    PKG=$(adb shell pm list packages | tr -d '\r' | sed 's/^package://g' | grep -i "$QUERY" | head -n1 || true)
  fi
fi

PKG="${PKG#package:}"

echo "Found package: $PKG"

if [[ -z "$PKG" ]]; then
  echo "No package found matching: $QUERY" >&2
  exit 1
fi

# --- Prepare output directory ---
if [[ -z "${OUTDIR}" ]]; then
  OUTDIR="${PWD}/${PKG}"
  mkdir -p "$OUTDIR"
else
  mkdir -p "$OUTDIR"
fi

# --- Pull all APK splits ---
# pm path prints lines like: "package:/data/app/.../base.apk" (and split APKs)
adb shell pm path "$PKG" \
  | tr -d '\r' \
  | awk -F':' '{print $2}' \
  | while IFS= read -r APK_PATH; do
      APK_BASENAME=$(basename "$APK_PATH")
      DEST_FILE="${OUTDIR}/${PKG}-${APK_BASENAME}"
      echo "Pulling $APK_PATH -> $DEST_FILE"
      adb pull "$APK_PATH" "$DEST_FILE" >/dev/null
      echo "  ✔ Pulled $(basename "$DEST_FILE")"
    done

echo "Done. Files saved in: $OUTDIR"