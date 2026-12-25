#!/usr/bin/env bash
set -euo pipefail
[ "$(uname -s)" = Darwin ] || { echo "Mac with Xcode is required; Linux cannot build the iOS IPA." >&2; exit 1; }
for cmd in git xcodebuild xcodegen meson ninja pkg-config python3 qemu-img rustup cmake; do
    command -v "$cmd" >/dev/null || { echo "Missing prerequisite: $cmd" >&2; exit 1; }
done
xcodebuild -version
rustup target list --installed | grep -qx aarch64-apple-ios || { echo "Install Rust target with: rustup target add aarch64-apple-ios" >&2; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="${1:-$HERE/husk-android-xs}"
if [ -e "$DEST" ]; then echo "Destination already exists: $DEST" >&2; exit 1; fi
git clone --branch 3.4 --depth 1 https://github.com/Leviidev/Husk.git "$DEST"
cd "$DEST"
[ "$(git rev-parse HEAD)" = acfd7bcb6d1d2f6655a24e43d1d6f87cf142667a ] || { echo "Unexpected upstream revision" >&2; exit 1; }
git apply --check "$HERE/AndroidXS.patch"
git apply "$HERE/AndroidXS.patch"
git diff --check
# Upstream builds and packages the in-process QEMU and iOS app.
# The full build has not been tested on macOS for this patch.
./scripts/ci_build.sh "$HERE/AndroidXS.ipa"
