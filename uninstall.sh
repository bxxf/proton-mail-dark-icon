#!/usr/bin/env bash
set -euo pipefail

# Proton Mail Dark Icon - Uninstall Script
# Restores the original Proton Mail icon from backup.

APP_PATH="/Applications/Proton Mail.app"
ICON_REL="Contents/Resources/electron.icns"
BACKUP_DIR="$HOME/.proton-mail-icon-backup"
WORK_DIR=$(mktemp -d)

cleanup() {
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT

# ── Preflight checks ────────────────────────────────────────────────

if [[ ! -d "$APP_PATH" ]]; then
    echo "Error: Proton Mail not found at $APP_PATH"
    exit 1
fi

if [[ ! -f "$BACKUP_DIR/electron.icns" ]]; then
    echo "Error: No backup found at $BACKUP_DIR/electron.icns"
    echo "Did you run install.sh first?"
    exit 1
fi

# ── Restore icon (copy-modify-replace to handle com.apple.provenance) ──

echo "==> Restoring original icon..."

# Copy entire app to temp where we can modify freely
cp -R "$APP_PATH" "$WORK_DIR/ProtonMail.app"

# Restore the original icon in the copy
cp "$BACKUP_DIR/electron.icns" "$WORK_DIR/ProtonMail.app/$ICON_REL"

# Strip extended attributes from the copy
xattr -cr "$WORK_DIR/ProtonMail.app"

# Swap: move modified out, move restored copy in
mv "$APP_PATH" "$WORK_DIR/ProtonMail.app.dark"
mv "$WORK_DIR/ProtonMail.app" "$APP_PATH"

# Clean up
rm -rf "$WORK_DIR/ProtonMail.app.dark"

# ── Re-sign ─────────────────────────────────────────────────────────

echo "==> Re-signing app (ad-hoc)..."
codesign --force --deep --sign - "$APP_PATH"

# ── Clear caches ────────────────────────────────────────────────────

echo "==> Clearing icon caches..."
rm -rf ~/Library/Caches/com.apple.iconservices.store 2>/dev/null || true
touch "$APP_PATH"

killall Dock 2>/dev/null || true

echo ""
echo "Done! Original Proton Mail icon has been restored."
