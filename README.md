<p align="center">
  <img src="Assets/icon.png" width="128" height="128" alt="App icon: a speaker with a battery badge">
</p>

# JBL Battery

A tiny macOS menu bar app that shows your JBL speaker's battery level, with a ⚡ while it is charging, and warns you when it gets low.

## Why this exists

I keep a JBL speaker connected to my Mac and use it every day, including for meetings. The problem was that I never knew when it was about to run out of battery. macOS shows nothing for it, and the JBL Portable app only exists for phones, so the first sign of a low battery was the speaker going quiet in the middle of a call.

This app puts the battery level in the menu bar and sends a notification at 10%, so there is time to plug it in before that happens.

> **Unofficial.** This project is not affiliated with, endorsed by, or supported by JBL or Harman. "JBL" is a trademark of Harman International Industries. The app relies on undocumented behaviour that a firmware update could change.

## Supported speakers

| Model | Status |
|---|---|
| JBL Go 4 | Confirmed (firmware V1.25) |
| Other JBL Portable app speakers (Charge, Flip, Clip, Xtreme…) | Not supported yet. They probably use the same protocol, but each model has to be confirmed on real hardware before it is added. See [Adding a speaker model](#adding-a-speaker-model). |
| JBL headphones and earbuds | Not supported. They use a different message format. |

## Requirements

- macOS 12 or later
- Xcode Command Line Tools, to build the app: `xcode-select --install`

## Install

There is no ready-made download yet, because distributing a Mac app that opens without security warnings requires a paid Apple Developer account. For now you build it yourself, which takes a few seconds:

```bash
git clone https://github.com/gui-uxdoccom/jbl-battery.git
cd jbl-battery
./build.sh
open "build/JBL Battery.app"
```

On first launch macOS asks two things:

- **Bluetooth:** choose **Allow**; the app cannot read the speaker without it.
- **Notifications:** allow them if you want the low battery warning. The app works without it.

To keep it around:

1. Move `build/JBL Battery.app` to your Applications folder.
2. To start it at login, add it under **System Settings > General > Login Items**.

## Using it

- The menu bar shows a speaker icon and the percentage, for example `60%` or `60%⚡` while charging.
- A dash (`–`) means the speaker is off, out of range, or has not answered yet.
- Click the icon for details, **Refresh Now**, **Forget This Speaker** and **Quit**.
- The app remembers the first supported speaker it finds, so a neighbour's speaker is ignored. Use **Forget This Speaker** to switch to a different one.
- Readings refresh every three minutes.
- When the speaker falls to 10% and is not charging, you get one notification. It will not repeat until the speaker has been charged.
- If macOS is blocking the app's notifications, the menu shows **Low Battery Alerts Are Off. Open Notification Settings…**, which takes you to the place to turn them on.

## How it works

For each reading the app:

1. Listens for the speaker's Bluetooth LE broadcast to find it.
2. Connects for about a second and sends the same battery request the JBL Portable app uses.
3. Reads the reply (percentage plus a charging flag) and disconnects.

Things worth knowing:

- **It does not touch your audio.** The audio link to your Mac is a separate connection.
- **A second Bluetooth entry may flash** in the macOS Bluetooth menu for a moment during a reading. That is the brief data connection, and it goes away by itself.
- **A reading can be missed** if another device, such as the JBL app on your phone, is connected to the speaker at that moment. The app keeps the last value and tries again on the next cycle.

## Privacy

The app talks only to your speaker over Bluetooth. It has no network access code, collects nothing, and stores one setting on your Mac: the identifier of the speaker it should follow.

## Adding a speaker model

Each model identifies itself with a two-byte product ID in its Bluetooth broadcast. Supported IDs are listed in `knownProducts` in [Sources/BatteryProtocol.swift](Sources/BatteryProtocol.swift).

To add one:

1. Find the product ID with a Bluetooth LE scanner app: look for manufacturer data that starts with `57 00` (Harman); the next two bytes are the product ID.
2. Add it to `knownProducts`, rebuild, and check that the percentage matches the JBL Portable app on your phone, both on battery and while charging.
3. Open a pull request, or an issue with the model name, product ID and what you observed.

## Development

```bash
./test.sh    # unit tests for the protocol parsing
./build.sh   # builds build/JBL Battery.app
```

- [Sources/BatteryProtocol.swift](Sources/BatteryProtocol.swift): the protocol details (request bytes, reply parsing, supported models). No Bluetooth calls, so it is unit tested.
- [Sources/LowBatteryAlert.swift](Sources/LowBatteryAlert.swift): the rule for when to warn about a low battery. Also unit tested.
- [Sources/main.swift](Sources/main.swift): the menu bar app, Bluetooth handling and notifications.
- [Tests/main.swift](Tests/main.swift): tests, including frames captured from a real Go 4.

- [Scripts/make-icon.swift](Scripts/make-icon.swift): draws the app icon. Run `swift Scripts/make-icon.swift` to regenerate `Assets/AppIcon.icns` and `Assets/icon.png` after changing it.

The Bluetooth part itself is not covered by automated tests; it needs a real speaker.

To see the low battery notification without draining a speaker:

```bash
open "build/JBL Battery.app" --args --test-notification
```

There is no Docker setup, deployment or environment configuration: this is a native macOS app that runs only on the user's Mac and uses no secrets.

The version lives in [VERSION](VERSION) and follows semantic versioning. Changes are recorded in [CHANGELOG.md](CHANGELOG.md).

## Credits

The battery request and reply format were documented by the [hudsonbrendon/jbl-charge5](https://github.com/hudsonbrendon/jbl-charge5) project, which mapped the protocol from the JBL Portable app and verified it on a Charge 5.

## License

[MIT](LICENSE). Anyone may use, copy, change and share this code, including commercially, as long as the copyright notice is kept. It comes with no warranty.
