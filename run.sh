#!/bin/bash
# Build Potery with xcodebuild and run the resulting binary.
#
#   ./run.sh [--release] [--build-only] [-- args passed to Potery...]

set -euo pipefail
cd "$(dirname "$0")"

CONFIG=Debug
RUN=1
while [[ $# -gt 0 ]]; do
    case "$1" in
        --release)    CONFIG=Release ;;
        --build-only) RUN=0 ;;
        --)           shift; break ;;
        *)            echo "unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

xcodebuild \
    -project Potery.xcodeproj \
    -scheme Potery \
    -configuration "$CONFIG" \
    -derivedDataPath build \
    -quiet \
    build

if [[ $RUN -eq 1 ]]; then
    exec "build/Build/Products/$CONFIG/Potery" "$@"
fi
