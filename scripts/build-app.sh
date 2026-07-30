#!/bin/sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(dirname -- "$SCRIPT_DIR")
APP_DIR="$PROJECT_DIR/dist/Second Brain.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"

cd "$PROJECT_DIR"

swift build -c release
BIN_DIR=$(swift build -c release --show-bin-path)
BINARY="$BIN_DIR/SecondBrain"

if [ ! -x "$BINARY" ]; then
    printf 'Exécutable release introuvable : %s\n' "$BINARY" >&2
    exit 1
fi

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR"
cp "$BINARY" "$MACOS_DIR/SecondBrain"
cp "$PROJECT_DIR/Packaging/Info.plist" "$CONTENTS_DIR/Info.plist"
chmod 755 "$MACOS_DIR/SecondBrain"

plutil -lint "$CONTENTS_DIR/Info.plist"

if command -v codesign >/dev/null 2>&1; then
    codesign --force --sign - --timestamp=none "$APP_DIR"
    printf 'Signature ad hoc appliquée.\n'
else
    printf 'codesign indisponible : bundle créé sans signature.\n'
fi

printf 'Bundle créé : %s\n' "$APP_DIR"
