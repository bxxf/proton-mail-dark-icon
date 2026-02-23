# Proton Mail Dark Icon

Every single app on my dock respects dark mode. Every single one. Except Proton Mail, which insists on being a blinding white beacon screaming "HEY LOOK AT ME" at 2am.

So I fixed it.

| Before | After |
|--------|-------|
| ![Light icon](screenshots/before.png) | ![Dark icon](screenshots/after.png) |

## Install

```bash
git clone https://github.com/bxxf/proton-mail-dark-icon.git
cd proton-mail-dark-icon
chmod +x install.sh
./install.sh
```

That's it. Your dock can finally look consistent again.

## Uninstall

If you somehow miss the flashbang:

```bash
./uninstall.sh
```

## Requirements

- macOS (Ventura or later)
- Proton Mail desktop app in `/Applications`

## How it works

macOS applies a `com.apple.provenance` extended attribute to apps installed from the internet, which prevents direct modification of files inside the app bundle. The script works around this by:

1. Backing up the original icon to `~/.proton-mail-icon-backup/`
2. Copying the entire `.app` to a temp directory
3. Replacing the icon in the copy (where provenance doesn't apply)
4. Stripping extended attributes with `xattr -cr`
5. Swapping the original and modified copies via `mv`
6. Ad-hoc re-signing with `codesign --force --deep --sign -`

## Good to know

- The install replaces Proton's original code signature with an ad-hoc one. The app works fine, you might just get a one-time Gatekeeper prompt.
- **Proton's auto-updater replaces the entire app**, so your dark icon will be gone after an update. Just re-run `./install.sh` to get it back - or setup launchd agent which should handle it.
