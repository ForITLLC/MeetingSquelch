<p align="center"><img src="assets/icon/Squelch-mac-1024.png" alt="Squelch app icon" width="112"></p>

# Squelch

**Mute your call from anywhere on your Mac.** One global shortcut presses the mute control inside
Microsoft Teams, so the other people on the call see your mute state. Outside a call, it controls
your Mac's microphone.

[![Download for Mac](https://img.shields.io/badge/Download%20for%20Mac-latest%20release-2563eb?style=for-the-badge)](https://github.com/ForITLLC/MeetingSquelch/releases/latest)
[Website](https://squelch.forit.io/) · [Release notes](https://github.com/ForITLLC/MeetingSquelch/releases) · [Report an issue](https://github.com/ForITLLC/MeetingSquelch/issues)

![Illustration of Squelch's menu bar showing a Teams call before and after muting with Control + Option + Command + M](assets/menu-bar-demo.svg)

*Illustrated menu bar states, not a live-call screenshot.*

## Install

Free, signed with ForIT's Developer ID and notarized by Apple. The Mac build targets macOS 14.2 or
later, Apple silicon and Intel; older macOS versions have not been verified in real calls.

1. Download **Squelch.dmg** from the [latest release](https://github.com/ForITLLC/MeetingSquelch/releases/latest).
2. Open the DMG, drag Squelch to Applications, and open it.
3. Allow Squelch in System Settings → Privacy & Security → Accessibility.
4. Press **Control + Option + Command + M** to mute or unmute. The old Shift chord is retained as a
   compatibility alias when using the default shortcut.

### Homebrew (ForIT tap, beta)

The ForIT-maintained tap uses the same versioned DMG and verifies its SHA-256.
Installation through Homebrew has not yet been verified on a Mac; the manual download above is the tested path.

```sh
brew tap foritllc/squelch https://github.com/ForITLLC/MeetingSquelch
brew install --cask foritllc/squelch/squelch
```

To update a Homebrew installation, run `brew update && brew upgrade --cask squelch`.
Otherwise, download the new DMG and replace the app. Squelch does not update itself. Tips are optional.

## Features

- **Global shortcut:** no need to switch to the call window first.
- **Call-aware mute:** mute inside the call app itself; Squelch follows the app's own mute state.
- **Menu bar:** see the call and microphone state at a glance.
- **Outside a call:** mute the default microphone using its mute switch or input volume. Some
  microphones support neither; Squelch warns rather than claiming to have muted them.
- **Native:** Swift and AppKit, without an Electron runtime.

## Call app support

| App | Status |
| --- | --- |
| Microsoft Teams (desktop) | Mute tested in real calls |
| Zoom, Webex, Slack, Discord (desktop) | Beta; native routes present, not yet tested in real calls |
| FaceTime | Beta; mute-only route, not yet tested in real calls |
| Google Meet, Teams, Zoom and Webex in Chrome or Edge | Beta; extension required, fixture-tested only |

The browser extension in `extension/` is not yet listed in Chrome Web Store or Edge Add-ons.
To try it, load it from source using the instructions below. Camera, share and leave routes exist,
but are not claimed as verified in real calls. The remote for iPhone, iPad, Apple Watch and Apple
Vision Pro is not released; the iPhone/iPad build is in App Review at 99¢ (USD).

## Why not just mute the Mac?

| | Squelch in a tested Teams call | System microphone mute |
| --- | --- | --- |
| Other participants see muted status | Yes, through Teams | Not necessarily |
| Works without focusing the call window | Yes | Yes, on supported hardware |
| Reflects the call app's mute button | Yes | Not necessarily |
| Outside calls | Controls the default mic if supported | Controls the system mic if supported |

## Privacy

No account, no analytics and no internet connections from the Mac app. The optional browser extension
communicates over loopback only. The local-network remote listens on port 47214 only after Pair iPhone…
is selected (or an existing paired-phone setup is enabled); Turn Off iPhone Remote closes it.
Accessibility is needed to find and operate the call app's controls; the global shortcut itself does
not require that permission.

## Source and contributions

Squelch is GPL-3.0-only. Build instructions follow below. See [CONTRIBUTING.md](CONTRIBUTING.md)
and [SECURITY.md](SECURITY.md).

## Building the Mac app from source

You need a Mac on macOS 14.2 or later with full Xcode (including the App Intents metadata processor) and
Python 3. `openssl` comes with macOS.

Clone this repository (https://github.com/ForITLLC/MeetingSquelch) and, in its folder:

1. Make a key for signing the browser extension. Keep it out of git; it decides your extension's ID.

   ```sh
   mkdir -p ~/.config/squelch
   openssl genrsa -out ~/.config/squelch/extension-signing-key.pem 2048
   ```

2. Build and install. `build.sh` reads the key from `SQUELCH_EXTENSION_KEY` (its default is the path above),
   builds `build/Squelch.app` for Apple silicon (ad-hoc signed), and with `--install` copies it to
   `/Applications` and loads the LaunchAgent `io.forit.squelch` so it starts at login.

   ```sh
   SQUELCH_EXTENSION_KEY=~/.config/squelch/extension-signing-key.pem ./build.sh --install
   ```

   It prints `packed extension <id> <version>`: that ID belongs to the extension packed with your key.
   `SQUELCH_ARCHS="arm64 x86_64"` builds one binary for Apple silicon and Intel.

3. Allow Squelch under System Settings > Privacy & Security > Accessibility. Without that it cannot press
   mute inside the call apps.

### The browser extension

Out of the box the app only talks to ForIT's extension, the one signed with ForIT's key. To use your own:

1. Load it: open `chrome://extensions` (or `edge://extensions`), turn on Developer mode, choose **Load
   unpacked** and pick the `extension/` folder. The page shows the extension's ID. (Chrome and Edge install a
   packed `.crx` from outside their stores only through enterprise policy, `ExtensionInstallForcelist` pointed
   at `file:///Applications/Squelch.app/Contents/Resources/squelch-extension.xml`; that one has the ID
   `build.sh` printed.)
2. Tell the app to accept that ID, then restart it:

   ```sh
   defaults write io.forit.squelch extensionIDs -array <your extension id>
   launchctl kickstart -k gui/$(id -u)/io.forit.squelch
   ```

   The list replaces ForIT's ID; name several IDs to allow several. An empty array
   (`defaults write io.forit.squelch extensionIDs -array`) lets any browser extension connect, which is for
   development only. `defaults delete io.forit.squelch extensionIDs` goes back to ForIT's.

### Tests

- `tests/extension-harness.js` runs the extension's real scripts in Node 22 or later against the running app,
  with fake Meet, Teams and Zoom pages. It connects as ForIT's extension ID unless you give it yours:

  ```sh
  SQUELCH_EXTENSION_ID=<your extension id> node tests/extension-harness.js extension
  ```

  It presses mute, camera, share and leave through `squelch://` URLs, so run it with no call up. It refuses to
  start while a call or a recording is live.
- `tests/remote-harness.sh` builds the app's remote server with a test client and checks the iPhone remote
  protocol on port 47299 (Apple silicon). It leaves the running app alone.
- `cd ios/SquelchKit && swift test` runs the iPhone remote's tests on the Mac, with no signing.

### Your build and ForIT's

A build from this source keeps the bundle ID `io.forit.squelch`, so it shares its settings, its Accessibility
entry and the `squelch://` URL scheme with an installed ForIT build. Run one or the other, not both.

## Building the iPhone remote

You need Xcode 16 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen). The project is signed for
ForIT's Apple team, so before building:

- In `ios/project.yml`, set `DEVELOPMENT_TEAM` to your own team ID for all three targets (the app, its Controls
  extension and the Apple Watch app), change the bundle IDs (`io.forit.squelch`, `io.forit.squelch.controls` and
  `io.forit.squelch.watchkitapp`) to your own, and use your own signing (for example
  `CODE_SIGN_STYLE: Automatic` without the `CODE_SIGN_IDENTITY` and `PROVISIONING_PROFILE_SPECIFIER` lines).
- In `ios/SquelchKit/Sources/SquelchRemote/PairingStore.swift`, set `accessGroup` to
  `<your team ID>.<your app's bundle ID>`, and use the same bundle ID in the `keychain-access-groups` entries of
  `ios/App/Squelch.entitlements` and `ios/Controls/SquelchControls.entitlements`. The app and its Controls
  extension share the pairing through that keychain group.

Then `cd ios && xcodegen` and open `Squelch.xcodeproj`.

## Trademarks

The GPL covers the code, not the names. "ForIT", "Squelch" and the Squelch icon identify ForIT LLC's builds.
If you ship builds of a fork, give it its own name, icon and bundle IDs.

## License

Copyright © 2026 ForIT LLC.

Squelch is free software: you can redistribute it and/or modify it under the terms of the GNU General Public
License, version 3 only (GPL-3.0-only), as published by the Free Software Foundation. It is distributed in the
hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
FITNESS FOR A PARTICULAR PURPOSE. See [LICENSE](LICENSE) for the full text.

Security issues: see [SECURITY.md](SECURITY.md). Contributions: see [CONTRIBUTING.md](CONTRIBUTING.md).
