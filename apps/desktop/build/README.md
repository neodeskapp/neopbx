# Where these files come from

The icons are copies from neodeskapp/branding at commit a46653b, folder `neopbx/png`, unchanged:
`app-icon.icns` and `app-icon.ico` as they are, `app-icon-1024.png` as `icon.png`, and
`app-icon-<size>.png` as `icons/<size>x<size>.png` (the names electron-builder looks for on Linux).
`src/pages/app-icon-16.png`, `-32` and `-64` (the tray and the app's own pages) come from the same
folder. To change them, change the logo in the branding repository and copy the files again.

`entitlements.mac.plist` lets the signed and notarised macOS app use the microphone under the
hardened runtime; an unsigned build ignores it.
