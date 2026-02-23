#!/usr/bin/env bash
set -euo pipefail

# Proton Mail Dark Icon - Install Script
# Replaces the light Proton Mail icon with a dark variant.

APP_PATH="/Applications/Proton Mail.app"
ICON_REL="Contents/Resources/electron.icns"
BACKUP_DIR="$HOME/.proton-mail-icon-backup"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DARK_ICON="$SCRIPT_DIR/icon.icns"
WORK_DIR=$(mktemp -d)

cleanup() {
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT

# ── Preflight checks ────────────────────────────────────────────────

echo "==> Checking requirements..."

if [[ ! -d "$APP_PATH" ]]; then
    echo "Error: Proton Mail not found at $APP_PATH"
    exit 1
fi

if [[ ! -f "$DARK_ICON" ]]; then
    echo "Error: Dark icon not found at $DARK_ICON"
    exit 1
fi

# ── Backup original icon ────────────────────────────────────────────

echo "==> Backing up original icon..."
mkdir -p "$BACKUP_DIR"

if [[ -f "$BACKUP_DIR/electron.icns" ]]; then
    echo "    Backup already exists at $BACKUP_DIR/electron.icns (skipping)"
else
    cp "$APP_PATH/$ICON_REL" "$BACKUP_DIR/electron.icns"
    echo "    Saved to $BACKUP_DIR/electron.icns"
fi

# ── Replace icon (copy-modify-replace to handle com.apple.provenance) ──

echo "==> Replacing icon in app bundle..."

# Copy entire app to temp where we can modify freely
cp -R "$APP_PATH" "$WORK_DIR/ProtonMail.app"

# Replace the icon in the copy
cp "$DARK_ICON" "$WORK_DIR/ProtonMail.app/$ICON_REL"

# Strip extended attributes from the copy
xattr -cr "$WORK_DIR/ProtonMail.app"

# Swap: move original out, move modified copy in
mv "$APP_PATH" "$WORK_DIR/ProtonMail.app.original"
mv "$WORK_DIR/ProtonMail.app" "$APP_PATH"

# Clean up
rm -rf "$WORK_DIR/ProtonMail.app.original"

# ── Re-sign ─────────────────────────────────────────────────────────

echo "==> Re-signing app (ad-hoc)..."
codesign --force --deep --sign - "$APP_PATH"

# ── Clear caches ────────────────────────────────────────────────────

echo "==> Clearing icon caches..."
rm -rf ~/Library/Caches/com.apple.iconservices.store 2>/dev/null || true
touch "$APP_PATH"

killall Dock 2>/dev/null || true

echo ""
echo "Done! Proton Mail now has a dark icon."
echo "If the icon hasn't changed yet, try opening the app."
